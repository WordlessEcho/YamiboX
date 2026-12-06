import Foundation
import Testing
@testable import YamiboXCore

struct UserSpaceReplyLinkParserTests {
    private typealias Fixture = UserSpaceReplyLinkFixture

    @Test func replyRowLinksToTheRepliedPost() throws {
        let page = try UserSpaceHTMLParser.parseReplies(from: Fixture.repliesHTML)
        let reply = try #require(page.replies.first)

        #expect(reply.threadID == Fixture.threadID)
        #expect(reply.threadTitle == "百合會年度最萌投票第三輪第十場")
        #expect(reply.excerpt == "投给八百歲比名子")
        #expect(Fixture.queryValue("ptid", in: reply.threadURL) == Fixture.threadID)
        #expect(Fixture.queryValue("pid", in: reply.threadURL) == Fixture.postID)
    }

    @Test func replyRowWithoutPostIDLinksToTheThread() throws {
        let page = try UserSpaceHTMLParser.parseReplies(from: Fixture.repliesHTML)
        let reply = try #require(page.replies.first { $0.threadID == Fixture.titleOnlyThreadID })

        #expect(reply.threadTitle == "百合會年度最萌投票第三輪第七場")
        #expect(Fixture.queryValue("goto", in: reply.threadURL) == nil)
        #expect(Fixture.queryValue("pid", in: reply.threadURL) == nil)
        #expect(YamiboThreadURLCanonicalizer.threadID(from: reply.threadURL) == Fixture.titleOnlyThreadID)
        guard case .thread = ForumRouteResolver.resolve(url: reply.threadURL) else {
            Issue.record("Expected a native thread route for \(reply.threadURL)")
            return
        }
    }

    @Test(arguments: [
        "forum.php?mod=redirect&goto=findpost&ptid=579833&pid=",
        "forum.php?mod=redirect&goto=findpost&ptid=579833&pid=&mobile=2",
        "forum.php?mod=redirect&goto=findpost&ptid=579833"
    ])
    func findPostLinkWithoutPostIDResolvesToThread(_ relative: String) {
        guard case .thread = ForumRouteResolver.resolve(url: Fixture.forumURL(relative)) else {
            Issue.record("Expected a native thread route for \(relative)")
            return
        }
    }
}

@Suite(.serialized)
struct UserSpaceReplyLinkRouteResolverTests {
    private typealias Fixture = UserSpaceReplyLinkFixture

    @Test func contentRouteOpensFindPostLinkWithoutPostIDInReader() async throws {
        UserSpaceReplyLinkURLProtocol.reset()
        let resolver = try await makeResolver()
        let url = Fixture.forumURL("forum.php?mod=redirect&goto=findpost&ptid=\(Fixture.threadID)&pid=")

        let target = try await resolver.resolve(YamiboThreadRouteRequest(threadURL: url, title: "我的回复"))

        guard case let .thread(payload) = target else {
            Issue.record("Expected native thread reader target, got \(target)")
            return
        }
        #expect(payload.thread.tid == Fixture.threadID)
        #expect(payload.targetPostID == nil)
        #expect(payload.initialPage == 1)
        #expect(Fixture.queryValue("goto", in: payload.requestedURL) == nil)
        #expect(!UserSpaceReplyLinkURLProtocol.requestedURLs.contains { Fixture.queryValue("goto", in: $0) == "findpost" })
    }

    @Test(arguments: [
        "forum.php?mod=redirect&goto=findpost&ptid=579833&pid=",
        "forum.php?mod=redirect&goto=findpost&ptid=579833"
    ])
    func nativeReaderOpensFindPostLinkWithoutPostID(_ relative: String) async throws {
        UserSpaceReplyLinkURLProtocol.reset()
        let resolver = try await makeResolver()

        let target = try await resolver.resolve(YamiboThreadRouteRequest(
            threadURL: Fixture.forumURL(relative), title: "我的回复", intent: .nativeThreadReader
        ))

        guard case let .thread(payload) = target else {
            Issue.record("Expected native thread reader target, got \(target)")
            return
        }
        #expect(payload.thread.tid == Fixture.threadID)
        #expect(payload.targetPostID == nil)
        #expect(UserSpaceReplyLinkURLProtocol.requestedURLs.isEmpty)
    }

    @Test func contentRouteStillLocatesFindPostLinkWithPostID() async throws {
        UserSpaceReplyLinkURLProtocol.reset()
        let resolver = try await makeResolver()
        let url = Fixture.forumURL("forum.php?mod=redirect&goto=findpost&ptid=\(Fixture.threadID)&pid=\(Fixture.postID)")

        let resolution = try await resolver.resolveWithPage(YamiboThreadRouteRequest(threadURL: url, title: "我的回复"))

        guard case let .thread(payload) = resolution.target else {
            Issue.record("Expected native thread reader target, got \(resolution.target)")
            return
        }
        #expect(payload.thread.tid == Fixture.threadID)
        #expect(payload.targetPostID == Fixture.postID)
        #expect(payload.initialPage == 3)
        #expect(UserSpaceReplyLinkURLProtocol.requestedURLs.contains {
            Fixture.queryValue("goto", in: $0) == "findpost" && Fixture.queryValue("ordertype", in: $0) == "2"
        })
    }

    private func makeResolver() async throws -> YamiboThreadRouteResolver {
        let sessionStore = SessionStore(accountStore: .temporary())
        let snapshot = try await sessionStore.snapshot()
        let client = YamiboClient(
            session: UserSpaceReplyLinkURLProtocol.makeSession(),
            context: sessionStore.forumRequestContext(snapshot: snapshot),
            executor: .unavailable
        )
        let defaults = try #require(UserDefaults(suiteName: "YamiboXCoreTests.\(UUID().uuidString)"))
        return YamiboThreadRouteResolver(client: client, settingsStore: SettingsStore(defaults: defaults))
    }
}
