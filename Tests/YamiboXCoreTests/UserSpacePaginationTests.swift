import Foundation
import Testing
@testable import YamiboXCore

struct SimplePagerCase: Sendable, CustomTestStringConvertible {
    let page: Int
    let previous: Int?
    let next: Int?
    let expectedTotal: Int

    var testDescription: String {
        "page \(page) of at least \(expectedTotal)"
    }
}

struct UserSpacePaginationTests {
    @Test(arguments: [
        SimplePagerCase(page: 1, previous: nil, next: 2, expectedTotal: 2),
        SimplePagerCase(page: 2, previous: 1, next: 3, expectedTotal: 3),
        SimplePagerCase(page: 5, previous: 4, next: 6, expectedTotal: 6),
        SimplePagerCase(page: 3, previous: 2, next: nil, expectedTotal: 3)
    ])
    func threadPageReadsCurrentPageFromSimplePager(_ scenario: SimplePagerCase) throws {
        let html = UserSpacePaginationFixture.threadsHTML(
            pager: UserSpacePaginationFixture.simplePager(type: nil, previous: scenario.previous, next: scenario.next)
        )

        let page = try UserSpaceHTMLParser.parseThreads(from: html)

        #expect(page.threads.count == 2)
        #expect(page.pageNavigation == ForumPageNavigation(currentPage: scenario.page, totalPages: scenario.expectedTotal))
    }

    @Test(arguments: [
        SimplePagerCase(page: 1, previous: nil, next: 2, expectedTotal: 2),
        SimplePagerCase(page: 2, previous: 1, next: 3, expectedTotal: 3),
        SimplePagerCase(page: 4, previous: 3, next: nil, expectedTotal: 4)
    ])
    func replyPageReadsCurrentPageFromSimplePager(_ scenario: SimplePagerCase) throws {
        let html = UserSpacePaginationFixture.repliesHTML(
            pager: UserSpacePaginationFixture.simplePager(type: "reply", previous: scenario.previous, next: scenario.next)
        )

        let page = try UserSpaceHTMLParser.parseReplies(from: html)

        #expect(page.replies.count == 2)
        #expect(page.pageNavigation == ForumPageNavigation(currentPage: scenario.page, totalPages: scenario.expectedTotal))
    }

    @Test func singlePageListHasNoPager() throws {
        let threads = try UserSpaceHTMLParser.parseThreads(from: UserSpacePaginationFixture.threadsHTML(pager: ""))
        let replies = try UserSpaceHTMLParser.parseReplies(from: UserSpacePaginationFixture.repliesHTML(pager: ""))

        #expect(threads.pageNavigation == nil)
        #expect(replies.pageNavigation == nil)
    }

    @Test func numberedPagerKeepsMarkedPageAndStatedTotal() throws {
        let html = UserSpacePaginationFixture.threadsHTML(pager: UserSpacePaginationFixture.numberedPager)

        let page = try UserSpaceHTMLParser.parseThreads(from: html)

        #expect(page.pageNavigation == ForumPageNavigation(currentPage: 2, totalPages: 5))
    }
}

enum UserSpacePaginationFixture {
    static func simplePager(type: String?, previous: Int?, next: Int?) -> String {
        let base = "home.php?mod=space&amp;uid=8&amp;do=thread&amp;view=me"
            + (type.map { "&amp;type=\($0)" } ?? "&amp;order=dateline")
            + "&amp;mobile=2"
        let previousLink = previous.map { #"<span class="pgb"><a href="\#(base)&amp;page=\#($0)">上一页</a></span>"# } ?? ""
        let nextLink = next.map { #"<a href="\#(base)&amp;page=\#($0)" class="nxt">下一页</a>"# } ?? ""
        return #"<div class="pg">\#(previousLink)\#(nextLink)</div>"#
    }

    static let numberedPager = """
    <div class="pg">
      <a href="home.php?mod=space&amp;uid=8&amp;do=friend&amp;page=1" class="prev">上一页</a>
      <a href="home.php?mod=space&amp;uid=8&amp;do=friend&amp;page=1">1</a>
      <strong>2</strong>
      <a href="home.php?mod=space&amp;uid=8&amp;do=friend&amp;page=3">3</a>
      <span>共 5 页</span>
      <a href="home.php?mod=space&amp;uid=8&amp;do=friend&amp;page=3" class="nxt">下一页</a>
    </div>
    """

    static func threadsHTML(pager: String) -> String {
        """
        <html>
        <head><title>TA的主题 - 百合会 - 手机版 - Powered by Discuz!</title></head>
        <body>
          <div class="threadlist cl">
            <ul>
              <li class="list">
                <a href="forum.php?mod=viewthread&amp;tid=600001&amp;mobile=2"><div class="threadlist_tit cl"><em>第一篇主题</em></div></a>
                <div class="mtime"><span>2026-12-5 21:30</span></div>
              </li>
              <li class="list">
                <a href="forum.php?mod=viewthread&amp;tid=600002&amp;mobile=2"><div class="threadlist_tit cl"><em>第二篇主题</em></div></a>
                <div class="mtime"><span>2026-12-4 20:15</span></div>
              </li>
            </ul>
          </div>
          \(pager)
        </body>
        </html>
        """
    }

    static func repliesHTML(pager: String) -> String {
        """
        <html>
        <head><title>TA的回复 - 百合会 - 手机版 - Powered by Discuz!</title></head>
        <body>
          <div class="threadlist cl">
            <ul>
              <li class="list">
                <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=600001&amp;pid=" class="mt10"><div class="threadlist_tit cl"><em>第一篇主题</em></div></a>
                <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=600001&amp;pid=41700001"><div class="quote"><blockquote>第一条回复</blockquote></div></a>
                <div class="mtime"><span>2026-12-5 21:30</span></div>
              </li>
              <li class="list">
                <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=600002&amp;pid=" class="mt10"><div class="threadlist_tit cl"><em>第二篇主题</em></div></a>
                <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=600002&amp;pid=41700002"><div class="quote"><blockquote>第二条回复</blockquote></div></a>
                <div class="mtime"><span>2026-12-4 20:15</span></div>
              </li>
            </ul>
          </div>
          \(pager)
        </body>
        </html>
        """
    }
}
