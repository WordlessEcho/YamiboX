import Foundation
@testable import YamiboXCore

enum UserSpaceReplyLinkFixture {
    static let threadID = "579833"
    static let postID = "41708556"
    static let titleOnlyThreadID = "579786"

    static let repliesHTML = """
    <html>
    <head><title>我的回复 - 百合会 - 手机版 - Powered by Discuz!</title></head>
    <body>
      <div class="threadlist cl">
        <ul>
          <li class="list">
            <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=\(threadID)&amp;pid=" class="mt10"><div class="threadlist_tit cl"><em>百合會年度最萌投票第三輪第十場</em></div></a>
            <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=\(threadID)&amp;pid=\(postID)"><div class="quote"><blockquote>投给八百歲比名子</blockquote></div></a>
            <div class="mtime"><span>2026-12-5 21:30</span></div>
          </li>
          <li class="list">
            <a href="forum.php?mod=redirect&amp;goto=findpost&amp;ptid=\(titleOnlyThreadID)&amp;pid=" class="mt10"><div class="threadlist_tit cl"><em>百合會年度最萌投票第三輪第七場</em></div></a>
          </li>
        </ul>
      </div>
    </body>
    </html>
    """

    static func threadHTML(tid: String, postIDs: [String]) -> String {
        let posts = postIDs.map { pid in
            """
            <div id="post_\(pid)">
              <div class="authi">
                <a class="author" href="home.php?mod=space&amp;uid=42&amp;mobile=2">回复者</a>
                <em>发表于 2026-12-5 21:30</em>
              </div>
              <div class="message" id="postmessage_\(pid)">楼层内容 \(pid)</div>
            </div>
            """
        }.joined(separator: "\n")
        return """
        <html>
        <head><title>百合會年度最萌投票 - 普通板块 - 百合会 - 手机版 - Powered by Discuz!</title></head>
        <body>
          <div class="header"><h2><a href="forum.php?mod=forumdisplay&amp;fid=999999&amp;mobile=2">普通板块</a></h2></div>
          \(posts)
          <div class="pg"><strong>1</strong></div>
        </body>
        </html>
        """
    }

    static func forumURL(_ relative: String) -> URL {
        URL(string: relative, relativeTo: YamiboDomain.baseURL)!.absoluteURL
    }

    static func queryValue(_ name: String, in url: URL) -> String? {
        URLComponents(url: url, resolvingAgainstBaseURL: true)?.queryItems?.first { $0.name == name }?.value
    }
}

final class UserSpaceReplyLinkURLProtocol: URLProtocol {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var recorded: [URL] = []

    static func reset() {
        lock.withLock { recorded = [] }
    }

    static var requestedURLs: [URL] {
        lock.withLock { recorded }
    }

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [UserSpaceReplyLinkURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        Self.lock.withLock { Self.recorded.append(url) }
        let value = { (name: String) in UserSpaceReplyLinkFixture.queryValue(name, in: url) }

        if value("goto") == "findpost" {
            let tid = value("ptid") ?? ""
            let location: String
            if let pid = value("pid"), !pid.isEmpty {
                let order = value("ordertype").flatMap { $0.isEmpty ? nil : "&ordertype=\($0)" } ?? ""
                location = "forum.php?mod=viewthread&tid=\(tid)&page=3\(order)&mobile=2#pid\(pid)"
            } else {
                location = "forum.php?mod=viewthread&tid=\(tid)&mobile=2"
            }
            let response = HTTPURLResponse(
                url: url, statusCode: 301, httpVersion: "HTTP/1.1", headerFields: ["Location": location]
            )!
            var redirected = request
            redirected.url = URL(string: location, relativeTo: url)!.absoluteURL
            client?.urlProtocol(self, wasRedirectedTo: redirected, redirectResponse: response)
            return
        }

        if value("mod") == "viewthread", let tid = value("tid") {
            let postIDs = tid == UserSpaceReplyLinkFixture.threadID
                ? ["41708500", UserSpaceReplyLinkFixture.postID]
                : ["41700001"]
            send(url: url, statusCode: 200, body: UserSpaceReplyLinkFixture.threadHTML(tid: tid, postIDs: postIDs))
            return
        }

        send(url: url, statusCode: 404, body: "<html><body>not found</body></html>")
    }

    override func stopLoading() {}

    private func send(url: URL, statusCode: Int, body: String) {
        let response = HTTPURLResponse(
            url: url, statusCode: statusCode, httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "text/html; charset=utf-8"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}
