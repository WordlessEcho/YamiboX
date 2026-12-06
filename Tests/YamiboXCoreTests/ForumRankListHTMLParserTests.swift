import Foundation
import Testing
@testable import YamiboXCore

struct ForumRankListHTMLParserTests {
    private typealias Fixture = ForumRankListFixture

    @Test func parsesThreadRankList() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.thread(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("回复排行", .thread, view: "replies", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("查看排行", .thread, view: "views", orderBy: "thisweek"),
            OptionSnapshot("分享排行", .thread, view: "sharetimes", orderBy: "thisweek"),
            OptionSnapshot("收藏排行", .thread, view: "favtimes", orderBy: "thisweek"),
            OptionSnapshot("热度排行", .thread, view: "heats", orderBy: "thisweek")
        ])
        #expect(page.periodOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .thread, view: "replies", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .thread, view: "replies", orderBy: "thismonth"),
            OptionSnapshot("今日", .thread, view: "replies", orderBy: "today"),
            OptionSnapshot("全部", .thread, view: "replies", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .thread(tid: "900101"), title: "示例主题一",
                          authorName: "测试用户甲", authorID: "1001", details: ["2026-11-30 17:53"]),
            EntrySnapshot(rank: 2, subject: .thread(tid: "900102"), title: "示例主题二",
                          authorName: "测试用户乙", authorID: "1002", details: ["2026-12-4 21:06"]),
            EntrySnapshot(rank: 3, subject: .thread(tid: "900103"), title: "示例主题三",
                          authorName: "测试用户乙", authorID: "1002", details: ["2026-12-5 21:00"]),
            EntrySnapshot(rank: 4, subject: .thread(tid: "900104"), title: "示例主题四 & 附录",
                          authorName: "测试用户丙", authorID: "1003", details: ["2026-12-3 21:04"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesPollRankList() throws {
        let target = ForumRankListTarget(type: .poll, view: "heats", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.poll(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .poll))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("热度排行", .poll, view: "heats", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("收藏排行", .poll, view: "favtimes", orderBy: "thisweek"),
            OptionSnapshot("分享排行", .poll, view: "sharetimes", orderBy: "thisweek")
        ])
        #expect(page.periodOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本周", .poll, view: "heats", orderBy: "thisweek", isSelected: true),
            OptionSnapshot("本月", .poll, view: "heats", orderBy: "thismonth"),
            OptionSnapshot("今日", .poll, view: "heats", orderBy: "today"),
            OptionSnapshot("全部", .poll, view: "heats", orderBy: "all")
        ])
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .thread(tid: "900201"), title: "示例投票一",
                          authorName: "测试用户丙", authorID: "1003",
                          avatarURL: Fixture.siteURLString(Fixture.firstPollAvatarPath),
                          details: ["680人参与", "热度 599", "2026-12-4 21:06"]),
            EntrySnapshot(rank: 2, subject: .thread(tid: "900202"), title: "示例投票二",
                          authorName: "测试用户丁", authorID: "1004",
                          avatarURL: Fixture.siteURLString(Fixture.secondPollAvatarPath),
                          details: ["671人参与", "热度 512", "2026-12-3 20:15"]),
            EntrySnapshot(rank: 3, subject: .thread(tid: "900203"), title: "示例投票三",
                          authorName: "测试用户丙", authorID: "1003",
                          avatarURL: Fixture.siteURLString(Fixture.firstPollAvatarPath),
                          details: ["45人参与", "热度 88", "2026-12-1 09:30"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesForumRankList() throws {
        let target = ForumRankListTarget(type: .forum, view: "threads")
        let page = try ForumRankListHTMLParser.parse(Fixture.forum(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .forum))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("发帖排行", .forum, view: "threads", isSelected: true),
            OptionSnapshot("回复排行", .forum, view: "posts"),
            OptionSnapshot("最近 24 小时发帖排行", .forum, view: "today")
        ])
        #expect(page.periodOptions.isEmpty)
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .board(fid: "9001"), title: "示例版块甲", details: ["发帖 73672"]),
            EntrySnapshot(rank: 2, subject: .board(fid: "9002"), title: "示例版块乙", details: ["发帖 55744"]),
            EntrySnapshot(rank: 3, subject: .board(fid: "9003"), title: "示例版块丙", details: ["发帖 32317"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesMemberRankList() throws {
        let target = ForumRankListTarget(type: .member, view: "credit")
        let page = try ForumRankListHTMLParser.parse(Fixture.member(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .member))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("美女排行", .member, view: "beauty"),
            OptionSnapshot("帅哥排行", .member, view: "handsome"),
            OptionSnapshot("积分排行", .member, view: "credit", isSelected: true),
            OptionSnapshot("好友数排行", .member, view: "friendnum"),
            OptionSnapshot("邀请排行", .member, view: "invite"),
            OptionSnapshot("发帖数排行", .member, view: "post"),
            OptionSnapshot("日志数排行", .member, view: "blog"),
            OptionSnapshot("在线时间排行", .member, view: "onlinetime")
        ])
        #expect(page.periodOptions.isEmpty)
        #expect(page.entries.map(EntrySnapshot.init) == [
            EntrySnapshot(rank: 1, subject: .member(uid: "2001"), title: "示例会员甲",
                          avatarURL: Fixture.siteURLString(Fixture.firstMemberAvatarPath),
                          details: ["粮仓组", "积分数: 204159", "人气: 62133"]),
            EntrySnapshot(rank: 2, subject: .member(uid: "2002"), title: "示例会员乙",
                          avatarURL: Fixture.siteURLString(Fixture.secondMemberAvatarPath),
                          details: ["版主", "积分数: 61935", "人气: 54351"]),
            EntrySnapshot(rank: 3, subject: .member(uid: "2003"), title: "示例会员丙",
                          avatarURL: Fixture.siteURLString(Fixture.thirdMemberAvatarPath),
                          details: ["积分数: 35791", "人气: 52030"])
        ])
        #expect(page.notice == Fixture.notice)
    }

    @Test func parsesEmptyActivityRankList() throws {
        let target = ForumRankListTarget(type: .activity, view: "heats", orderBy: "thismonth")
        let page = try ForumRankListHTMLParser.parse(Fixture.activityWithoutEntries(), target: target)

        #expect(page.target == target)
        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .activity))
        #expect(page.viewOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("热度排行", .activity, view: "heats", orderBy: "thismonth", isSelected: true),
            OptionSnapshot("收藏排行", .activity, view: "favtimes", orderBy: "thismonth"),
            OptionSnapshot("分享排行", .activity, view: "sharetimes", orderBy: "thismonth")
        ])
        #expect(page.periodOptions.map(OptionSnapshot.init) == [
            OptionSnapshot("本月", .activity, view: "heats", orderBy: "thismonth", isSelected: true),
            OptionSnapshot("本周", .activity, view: "heats", orderBy: "thisweek"),
            OptionSnapshot("今日", .activity, view: "heats", orderBy: "today"),
            OptionSnapshot("全部", .activity, view: "heats", orderBy: "all")
        ])
        #expect(page.entries.isEmpty)
        #expect(page.notice == Fixture.notice)
    }

    @Test func skipsTypeLinksWithUnsupportedTypes() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.thread(includingUnsupportedTypes: true), target: target)

        #expect(page.typeOptions.map(OptionSnapshot.init) == OptionSnapshot.typeOptions(selected: .thread))
    }

    @Test func keepsFirstOccurrenceOfDuplicateSubjects() throws {
        let target = ForumRankListTarget(type: .thread, view: "replies", orderBy: "thisweek")
        let page = try ForumRankListHTMLParser.parse(Fixture.threadWithDuplicateRows(), target: target)

        #expect(page.entries.map(\.rank) == [1, 3])
        #expect(page.entries.map(\.subject) == [.thread(tid: "900101"), .thread(tid: "900102")])
        #expect(page.entries.map(\.title) == ["示例主题一", "示例主题二"])
    }

    @Test func rejectsPagesWithoutRankListStructure() {
        #expect(throws: (any Error).self) {
            try ForumRankListHTMLParser.parse(Fixture.nonRankListPage, target: ForumRankListTarget())
        }
    }
}

private struct OptionSnapshot: Equatable {
    var title: String
    var target: ForumRankListTarget
    var isSelected: Bool

    init(_ option: ForumRankListOption) {
        title = option.title
        target = option.target
        isSelected = option.isSelected
    }

    init(
        _ title: String,
        _ type: ForumRankListType,
        view: String? = nil,
        orderBy: String? = nil,
        isSelected: Bool = false
    ) {
        self.title = title
        target = ForumRankListTarget(type: type, view: view, orderBy: orderBy)
        self.isSelected = isSelected
    }

    static func typeOptions(selected: ForumRankListType) -> [OptionSnapshot] {
        [
            OptionSnapshot("用户", .member, isSelected: selected == .member),
            OptionSnapshot("帖子", .thread, view: "replies", orderBy: "thisweek", isSelected: selected == .thread),
            OptionSnapshot("投票", .poll, view: "heats", orderBy: "thisweek", isSelected: selected == .poll),
            OptionSnapshot("活动", .activity, view: "heats", orderBy: "thismonth", isSelected: selected == .activity),
            OptionSnapshot("版块", .forum, view: "threads", isSelected: selected == .forum)
        ]
    }
}

private struct EntrySnapshot: Equatable {
    var rank: Int
    var subject: ForumRankListSubject
    var title: String
    var authorName: String?
    var authorID: String?
    var avatarURL: String?
    var details: [String]

    init(
        rank: Int,
        subject: ForumRankListSubject,
        title: String,
        authorName: String? = nil,
        authorID: String? = nil,
        avatarURL: String? = nil,
        details: [String]
    ) {
        self.rank = rank
        self.subject = subject
        self.title = title
        self.authorName = authorName
        self.authorID = authorID
        self.avatarURL = avatarURL
        self.details = details
    }

    init(_ entry: ForumRankListEntry) {
        self.init(
            rank: entry.rank,
            subject: entry.subject,
            title: entry.title,
            authorName: entry.authorName,
            authorID: entry.authorID,
            avatarURL: entry.avatarURL?.absoluteString,
            details: entry.details
        )
    }
}
