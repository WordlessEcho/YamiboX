import Foundation
import Testing
@testable import YamiboXCore

struct ForumRankListTargetTests {
    @Test func parsesRelativeRankListURLWithAllFilters() {
        #expect(target("misc.php?mod=ranklist&type=thread&view=replies&orderby=thisweek&mobile=2")
            == ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek"))
    }

    @Test func parsesAbsoluteRankListURL() throws {
        let url = try #require(YamiboDomain.url(forSitePath: "misc.php?mod=ranklist&type=member&view=credit&mobile=2"))

        #expect(ForumRankListTarget(url: url) == ForumRankListTarget(type: .member, view: "credit"))
    }

    @Test func parsesEverySupportedType() {
        for type in ForumRankListType.allCases {
            #expect(target("misc.php?mod=ranklist&type=\(type.rawValue)&mobile=2") == ForumRankListTarget(type: type))
        }
    }

    @Test func defaultsMissingTypeToThread() {
        #expect(target("misc.php?mod=ranklist&mobile=2") == ForumRankListTarget(type: .thread))
        #expect(target("misc.php?mod=ranklist") == ForumRankListTarget())
    }

    @Test func treatsBlankFiltersAsServerDefaults() {
        #expect(target("misc.php?mod=ranklist&type=forum&view=&orderby=&mobile=2") == ForumRankListTarget(type: .forum))
    }

    @Test func ignoresUnrelatedQueryItems() {
        #expect(target("misc.php?mod=ranklist&type=poll&view=heats&orderby=thisweek&mobile=2&page=3")
            == ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek"))
    }

    @Test(arguments: [
        "misc.php?mod=ranklist&type=blog&view=hot&orderby=thisweek&mobile=2",
        "misc.php?mod=ranklist&type=picture&view=hot&mobile=2",
        "misc.php?mod=ranklist&type=group&mobile=2"
    ])
    func rejectsUnsupportedTypes(_ path: String) {
        #expect(target(path) == nil)
    }

    @Test(arguments: [
        "misc.php?mod=tag&type=thread",
        "misc.php?type=thread&view=replies",
        "forum.php?mod=ranklist&type=thread",
        "home.php?mod=space&uid=1001&mobile=2"
    ])
    func rejectsNonRankListURLs(_ path: String) {
        #expect(target(path) == nil)
    }

    @Test(arguments: [
        ForumRankListTarget(),
        ForumRankListTarget(type: .member),
        ForumRankListTarget(type: .member, view: "credit"),
        ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek"),
        ForumRankListTarget(type: .poll, view: "heats", orderBy: "all"),
        ForumRankListTarget(type: .activity, view: "heats", orderBy: "thismonth"),
        ForumRankListTarget(type: .forum, view: "posts")
    ])
    func roundTripsThroughURL(_ target: ForumRankListTarget) {
        #expect(ForumRankListTarget(url: target.url) == target)
    }

    @Test func routeURLIncludesProvidedFiltersAndMobileFlag() {
        let url = ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek").url

        expectForumOrigin(url)
        #expect(url.path == "/misc.php")
        #expect(queryItems(of: url) == [
            "mod": "ranklist",
            "type": "poll",
            "view": "heats",
            "orderby": "thisweek",
            "mobile": "2"
        ])
    }

    @Test func routeURLOmitsMissingFilters() {
        let memberURL = ForumRankListTarget(type: .member).url
        let defaultURL = ForumRankListTarget().url
        let viewOnlyURL = ForumRankListTarget(type: .forum, view: "threads").url

        expectForumOrigin(memberURL)
        #expect(memberURL.path == "/misc.php")
        #expect(queryItems(of: memberURL) == ["mod": "ranklist", "type": "member", "mobile": "2"])
        #expect(queryItems(of: defaultURL) == ["mod": "ranklist", "type": "thread", "mobile": "2"])
        #expect(queryItems(of: viewOnlyURL) == ["mod": "ranklist", "type": "forum", "view": "threads", "mobile": "2"])
    }

    @Test func routeCaseMatchesTargetURLAndIsRetryableRead() {
        let target = ForumRankListTarget(type: .thread, view: "views", orderBy: "today")
        let route = YamiboRoute.rankList(target)

        #expect(route.url == target.url)
        #expect(route.requestDefinition.effect == .read)
        #expect(route.requestDefinition.allowsAutomaticRetry)
    }

    private func target(_ path: String) -> ForumRankListTarget? {
        ForumRankListTarget(url: URL(string: path, relativeTo: YamiboDomain.baseURL)!)
    }

    private func queryItems(of url: URL) -> [String: String] {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems ?? []
        #expect(Set(items.map(\.name)).count == items.count)
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }

    private func expectForumOrigin(_ url: URL) {
        #expect(url.scheme == YamiboDomain.baseURL.scheme)
        #expect(url.host == YamiboDomain.baseURL.host)
        #expect(url.port == YamiboDomain.baseURL.port)
    }
}
