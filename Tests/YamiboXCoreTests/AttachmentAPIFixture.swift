import Foundation
@testable import YamiboXCore

struct AttachmentAPIFixture: Sendable {
    let aid: String
    let pid: String
    let path: String
    let fileName: String
    let rawToken: String

    var encodedToken: String {
        rawToken.addingPercentEncoding(withAllowedCharacters: .alphanumerics)!
    }

    var imageURL: URL {
        Self.forumURL("data/attachment/forum/" + path)
    }

    var downloadURL: URL {
        var components = URLComponents(url: YamiboDomain.baseURL, resolvingAgainstBaseURL: false)!
        components.path = "/forum.php"
        components.percentEncodedQuery = "mod=attachment&aid=\(encodedToken)&nothumb=yes"
        return components.url!
    }

    func object(_ overrides: [String: String?] = [:]) -> String {
        let base: [(String, String)] = [
            ("aid", Self.string(aid)),
            ("tid", Self.string(Self.threadID)),
            ("pid", Self.string(pid)),
            ("uid", Self.string("251923")),
            ("dateline", Self.string("2025-10-28 23:51")),
            ("filename", Self.string(fileName)),
            ("filesize", Self.string("915500")),
            ("attachment", Self.string(path.replacingOccurrences(of: "/", with: #"\/"#))),
            ("remote", Self.string("0")),
            ("description", Self.string("")),
            ("readperm", Self.string("0")),
            ("price", Self.string("0")),
            ("isimage", Self.string("-1")),
            ("width", Self.string("1114")),
            ("height", Self.string("1600")),
            ("thumb", Self.string("0")),
            ("picid", Self.string("0")),
            ("ext", Self.string("jpg")),
            ("imgalt", Self.string("")),
            ("attachicon", Self.string("")),
            ("attachsize", Self.string("894.04 KB")),
            ("attachimg", Self.string("")),
            ("payed", Self.string("0")),
            ("url", Self.string(#"https:\/\/bbs.yamibo.com\/data\/attachment\/forum\/"#)),
            ("dbdateline", Self.string("1761666665")),
            ("aidencode", Self.string(encodedToken)),
            ("downloads", Self.string("6"))
        ]
        let fields = base.compactMap { field -> (String, String)? in
            guard let override = overrides[field.0] else { return field }
            return override.map { (field.0, $0) }
        }
        return "{" + fields.map { "\"\($0.0)\":\($0.1)" }.joined(separator: ",") + "}"
    }

    static let threadID = "563489"

    static let first = AttachmentAPIFixture(
        aid: "1486698",
        pid: "41368331",
        path: "202510/28/235105kahtyvxhbiyaibog.jpg",
        fileName: "006 拷贝.jpg",
        rawToken: "MTQ4NjY5OHxlNDRkNGNlOHwxNzk2NDkyODUwfDI1MTkyM3w1NjM0ODk="
    )

    static let second = AttachmentAPIFixture(
        aid: "1486699",
        pid: "41368331",
        path: "202510/28/235106m3qqzq3ssgsn0n6q.jpg",
        fileName: "007 拷贝.jpg",
        rawToken: "MTQ4NjY5OXw/Pz9+YjJjNHwxNzk2NDkyODUwfDI1MTkyM3w1NjM0ODk="
    )

    static let reply = AttachmentAPIFixture(
        aid: "1486800",
        pid: "41368400",
        path: "202510/29/081512hx8xcg8z8bbg8zcb.png",
        fileName: "reply.png",
        rawToken: "MTQ4NjgwMHw5YTBiMWMyZHwxNzk2NDkyODUwfDI1MTkyM3w1NjM0ODk="
    )

    static let mismatchedToken = "MTQ4NjcwMHxlNDRkNGNlOHwxNzk2NDkyODUwfDI1MTkyM3w1NjM0ODk%3D"

    static func forumURL(_ relativePath: String) -> URL {
        URL(string: relativePath, relativeTo: YamiboDomain.baseURL)!.absoluteURL
    }

    static func string(_ value: String) -> String {
        "\"\(value)\""
    }

    static func keyed(_ fixtures: AttachmentAPIFixture...) -> String {
        keyed(fixtures.map { (key: $0.aid, object: $0.object()) })
    }

    static func keyed(_ entries: [(key: String, object: String)]) -> String {
        "{" + entries.map { "\"\($0.key)\":\($0.object)" }.joined(separator: ",") + "}"
    }

    static func listed(_ objects: String...) -> String {
        "[" + objects.joined(separator: ",") + "]"
    }

    static func post(pid: String, first: Bool = false, attachments: String?) -> String {
        let firstFlag = first ? "1" : "0"
        let attachmentFlag = attachments == nil ? "0" : "2"
        var fields: [String] = [
            #""pid":"\#(pid)""#,
            #""tid":"\#(threadID)""#,
            #""first":"\#(firstFlag)""#,
            #""author":"tester""#,
            #""authorid":"251923""#,
            #""dateline":"2025-10-28 23:51""#,
            #""message":"[attach]1486698[\/attach]""#,
            #""anonymous":"0""#,
            #""attachment":"\#(attachmentFlag)""#,
            #""status":"0""#,
            #""username":"tester""#,
            #""adminid":"0""#,
            #""groupid":"10""#,
            #""memberstatus":"0""#,
            #""number":"1""#,
            #""dbdateline":"1761666665""#
        ]
        if let attachments {
            fields.append(#""attachments":\#(attachments)"#)
        }
        fields.append(#""groupiconid":"10""#)
        return "{" + fields.joined(separator: ",") + "}"
    }

    static func response(_ posts: String...) -> Data {
        Data(responseJSON(posts).utf8)
    }

    private static func responseJSON(_ posts: [String]) -> String {
        let postList = posts.joined(separator: ",")
        return #"{"Version":"1","Charset":"UTF-8","Variables":{"cookiepre":"EeqY_2132_","auth":null,"saltkey":"Xk3fZ2aA","member_uid":"251923","member_username":"tester","member_avatar":"","groupid":"10","formhash":"1a2b3c4d","ismoderator":"0","readaccess":"10","notice":{"newpush":"0","newpm":"0","newprompt":"0","newmypost":"0"},"thread":{"tid":"\#(threadID)","fid":"30","subject":"测试","replies":"1"},"fid":"30","postlist":[\#(postList)],"allowpostcomment":["1"],"comments":[],"commentcount":[],"imagelist":[],"ppp":"20","setting_rewriterule":null,"setting_rewritestatus":"","forum_threadpound":null,"forum":{"password":"0"}}}"#
    }
}
