import Foundation
import Testing
@testable import YamiboXCore

struct YamiboAttachmentAPIParserTests {
    private typealias API = AttachmentAPIFixture

    @Test func matchesAttachmentAcrossPostsAndAttachments() throws {
        let data = API.response(
            API.post(pid: API.first.pid, first: true, attachments: API.keyed(API.first, API.second)),
            API.post(pid: API.reply.pid, attachments: API.keyed(API.reply))
        )

        try expectInfo(parse(API.first.imageURL, data), matches: API.first)
        try expectInfo(parse(API.second.imageURL, data), matches: API.second)
        try expectInfo(parse(API.reply.imageURL, data), matches: API.reply)
    }

    @Test func matchesAttachmentsListedAsArray() throws {
        let data = API.response(
            API.post(pid: API.first.pid, first: true, attachments: API.listed(API.first.object(), API.second.object()))
        )

        try expectInfo(parse(API.second.imageURL, data), matches: API.second)
    }

    @Test func skipsPostsWithEmptyMissingOrNullAttachments() throws {
        let data = API.response(
            API.post(pid: "41368330", first: true, attachments: "[]"),
            API.post(pid: "41368332", attachments: nil),
            API.post(pid: "41368333", attachments: "null"),
            API.post(pid: API.reply.pid, attachments: API.keyed(API.reply))
        )

        try expectInfo(parse(API.reply.imageURL, data), matches: API.reply)
    }

    @Test func returnsNilWhenNoPostHasAttachments() throws {
        let data = API.response(
            API.post(pid: "41368330", first: true, attachments: "[]"),
            API.post(pid: "41368332", attachments: nil)
        )

        #expect(try parse(API.first.imageURL, data) == nil)
    }

    @Test func returnsNilForEmptyPostList() throws {
        #expect(try parse(API.first.imageURL, API.response()) == nil)
    }

    @Test func acceptsNumericAttachmentID() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.keyed([
            (key: API.first.aid, object: API.first.object(["aid": API.first.aid]))
        ])))

        try expectInfo(parse(API.first.imageURL, data), matches: API.first)
    }

    @Test func skipsAttachmentWhoseTokenDoesNotMatchAttachmentID() throws {
        let mismatched = API.first.object(["aidencode": API.string(API.mismatchedToken)])
        let alone = API.response(API.post(pid: API.first.pid, first: true, attachments: API.listed(mismatched)))
        let followed = API.response(
            API.post(pid: API.first.pid, first: true, attachments: API.listed(mismatched)),
            API.post(pid: API.reply.pid, attachments: API.listed(API.first.object()))
        )

        #expect(try parse(API.first.imageURL, alone) == nil)
        try expectInfo(parse(API.first.imageURL, followed), matches: API.first)
    }

    @Test func skipsAttachmentWithEmptyOrMissingToken() throws {
        let empty = API.first.object(["aidencode": API.string("")])
        let missing = API.first.object(["aidencode": nil])
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.listed(empty, missing)))

        #expect(try parse(API.first.imageURL, data) == nil)
    }

    @Test func doesNotReturnNeighbouringAttachment() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.keyed(API.second)))

        #expect(try parse(API.first.imageURL, data) == nil)
    }

    @Test func returnsNilForUnknownImage() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.keyed(API.first, API.second)))
        let unknown = API.forumURL("data/attachment/forum/202510/30/000000unknownunknown00.jpg")

        #expect(try parse(unknown, data) == nil)
    }

    @Test func requiresAttachmentDirectoryInImagePath() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.keyed(API.first)))
        let outside = API.forumURL("static/forum/" + API.first.path)
        let upper = API.forumURL("Data/Attachment/forum/" + API.first.path)

        #expect(try parse(outside, data) == nil)
        try expectInfo(parse(upper, data), matches: API.first)
    }

    @Test func ignoresEmptyAttachmentPath() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.listed(
            API.first.object(["attachment": API.string("")])
        )))

        #expect(try parse(API.forumURL("data/attachment/forum/"), data) == nil)
        #expect(try parse(API.first.imageURL, data) == nil)
    }

    @Test func matchesPercentEncodedImagePath() throws {
        let attachment = AttachmentAPIFixture(
            aid: API.first.aid,
            pid: API.first.pid,
            path: "202510/28/235105 图片.jpg",
            fileName: API.first.fileName,
            rawToken: API.first.rawToken
        )
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.keyed(attachment)))
        let imageURL = API.forumURL("data/attachment/forum/202510/28/235105%20%E5%9B%BE%E7%89%87.jpg")

        try expectInfo(parse(imageURL, data), matches: attachment)
    }

    @Test func buildsDownloadURLWithEscapedToken() throws {
        let data = API.response(API.post(pid: API.second.pid, first: true, attachments: API.keyed(API.second)))

        let info = try #require(try parse(API.second.imageURL, data))
        let components = try #require(URLComponents(url: info.downloadURL, resolvingAgainstBaseURL: true))

        #expect(components.scheme == YamiboDomain.baseURL.scheme)
        #expect(components.host == YamiboDomain.baseURL.host)
        #expect(components.port == YamiboDomain.baseURL.port)
        #expect(components.path == "/forum.php")
        #expect(components.queryItems == [
            URLQueryItem(name: "mod", value: "attachment"),
            URLQueryItem(name: "aid", value: API.second.rawToken),
            URLQueryItem(name: "nothumb", value: "yes")
        ])
        #expect(!(components.queryItems ?? []).contains { $0.name == "noupdate" })
        let encodedAid = try #require(components.percentEncodedQueryItems?.first { $0.name == "aid" }?.value)
        #expect(encodedAid == API.second.encodedToken)
        #expect(!encodedAid.contains("+"))
        #expect(!encodedAid.contains("/"))
        #expect(!encodedAid.contains("="))
        #expect(info.downloadURL.absoluteString == API.second.downloadURL.absoluteString)
    }

    @Test func trimsFileName() throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.listed(
            API.first.object(["filename": API.string(#"  006 拷贝.jpg\n"#)])
        )))

        let info = try #require(try parse(API.first.imageURL, data))

        #expect(info.fileName == "006 拷贝.jpg")
    }

    @Test(arguments: ["\"   \"", "\"\"", "null", nil] as [String?])
    func returnsNilFileNameWhenBlankOrMissing(_ fileName: String?) throws {
        let data = API.response(API.post(pid: API.first.pid, first: true, attachments: API.listed(
            API.first.object(["filename": fileName])
        )))

        let info = try #require(try parse(API.first.imageURL, data))

        #expect(info.aid == API.first.aid)
        #expect(info.fileName == nil)
    }

    @Test(arguments: [
        "not json",
        "<!DOCTYPE html><html><head><title>提示信息 - 百合会</title></head><body><div id=\"messagetext\">抱歉，您尚未登录</div></body></html>",
        #"{"Version":"1","Message":{"messageval":"to_login//1","messagestr":"请先登录后才能继续浏览"}}"#,
        #"{"Version":"1","Charset":"UTF-8","Variables":{"member_uid":"0"}}"#,
        #"{"Version":"1","Variables":{"postlist":{}}}"#,
        #"{"Version":"1","Variables":[]}"#,
        "[]",
        ""
    ])
    func throwsForInvalidAPIResponse(_ body: String) {
        #expect(throws: YamiboAttachmentDownloadError.invalidAPIResponse) {
            _ = try YamiboAttachmentAPIParser.downloadInfo(
                forImageURL: API.first.imageURL,
                inAPIResponse: Data(body.utf8),
                baseURL: YamiboDomain.baseURL
            )
        }
    }

    private func parse(_ imageURL: URL, _ data: Data) throws -> YamiboAttachmentDownloadInfo? {
        try YamiboAttachmentAPIParser.downloadInfo(forImageURL: imageURL, inAPIResponse: data, baseURL: YamiboDomain.baseURL)
    }

    private func expectInfo(_ info: YamiboAttachmentDownloadInfo?, matches fixture: AttachmentAPIFixture) throws {
        let info = try #require(info)
        #expect(info.aid == fixture.aid)
        #expect(info.downloadURL.absoluteString == fixture.downloadURL.absoluteString)
        #expect(info.fileName == fixture.fileName)
    }
}
