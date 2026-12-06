import Foundation
import Testing
@testable import YamiboXCore

struct ForumRouteResolverRankListTests {
    @Test func resolvesRankListURLWithFilters() {
        #expect(resolve("misc.php?mod=ranklist&type=forum&view=posts&mobile=2")
            == .rankList(ForumRankListTarget(type: .forum, view: "posts")))
        #expect(resolve("misc.php?mod=ranklist&type=thread&view=replies&orderby=thisweek&mobile=2")
            == .rankList(ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")))
    }

    @Test func resolvesBareRankListURLToDefaultTarget() {
        #expect(resolve("misc.php?mod=ranklist") == .rankList(ForumRankListTarget()))
        #expect(resolve("misc.php?mod=ranklist&mobile=2") == .rankList(ForumRankListTarget()))
    }

    @Test func resolvesAbsoluteRankListURL() throws {
        let url = try #require(YamiboDomain.url(forSitePath: "misc.php?mod=ranklist&type=member&view=credit&mobile=2"))

        #expect(ForumRouteResolver.resolve(url: url) == .rankList(ForumRankListTarget(type: .member, view: "credit")))
    }

    @Test(arguments: ForumRankListType.allCases)
    func resolvesRouteURLOfEveryType(_ type: ForumRankListType) {
        let target = ForumRankListTarget(type: type, view: "heats", orderBy: "thismonth")

        #expect(ForumRouteResolver.resolve(url: target.url) == .rankList(target))
        #expect(ForumRouteResolver.supportsNativePage(target.url))
    }

    @Test(arguments: [
        "misc.php?mod=ranklist&type=blog&mobile=2",
        "misc.php?mod=ranklist&type=picture&view=hot&mobile=2"
    ])
    func doesNotResolveUnsupportedRankListTypes(_ path: String) {
        #expect(!isRankList(resolve(path)))
    }

    @Test func stillResolvesTagPages() {
        #expect(resolve("misc.php?mod=tag") == .tag(target: .index, page: 1))
        #expect(resolve("misc.php?mod=tag&id=5&type=thread") == .tag(target: .id("5"), page: 1))
    }

    private func resolve(_ path: String) -> ForumResolvedRoute {
        ForumRouteResolver.resolve(url: URL(string: path, relativeTo: YamiboDomain.baseURL)!)
    }

    private func isRankList(_ route: ForumResolvedRoute) -> Bool {
        if case .rankList = route { return true }
        return false
    }
}
