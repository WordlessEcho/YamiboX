import Foundation
import Testing
@testable import YamiboXCore

struct YamiboAttachmentTokenTests {
    @Test(arguments: [
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MTgy",
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MTg",
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MQ",
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MTg=",
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MTg%3D",
        "MTI4MzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MQ%3D%3D",
        "MTI4MzU5MHw/Pz9+fDE3OTY0OTEyODJ8MHw1NDkxODI=",
        "MTI4MzU5MHw%2FPz9%2BfDE3OTY0OTEyODJ8MHw1NDkxODI%3D",
        "MTI4MzU5MHw_Pz9-fDE3OTY0OTEyODJ8MHw1NDkxODI"
    ])
    func decodesAttachmentID(_ token: String) {
        #expect(YamiboAttachmentToken.attachmentID(fromToken: token) == "1283590")
    }

    @Test func decodesMobileAPIAidencode() {
        #expect(YamiboAttachmentToken.attachmentID(
            fromToken: "MTQ4NjY5OHxlNDRkNGNlOHwxNzk2NDkyODUwfDI1MTkyM3w1NjM0ODk%3D"
        ) == "1486698")
        #expect(YamiboAttachmentToken.attachmentID(fromToken: AttachmentAPIFixture.second.encodedToken) == "1486699")
        #expect(YamiboAttachmentToken.attachmentID(fromToken: AttachmentAPIFixture.second.rawToken) == "1486699")
        #expect(YamiboAttachmentToken.attachmentID(fromToken: AttachmentAPIFixture.mismatchedToken) == "1486700")
    }

    @Test(arguments: [
        "",
        "not*base64!",
        "/w==",
        "AAAA",
        "1283590",
        "YWJjfGVmYmI4OTM4fDE3OTY0OTEyODJ8MHw1NDkxODI=",
        "MTJhMzU5MHxlZmJiODkzOHwxNzk2NDkxMjgyfDB8NTQ5MTgy",
        "fGVmYmI4OTM4fDE3OTY0OTEyODJ8MHw1NDkxODI="
    ])
    func rejectsInvalidToken(_ token: String) {
        #expect(YamiboAttachmentToken.attachmentID(fromToken: token) == nil)
    }
}
