import Foundation
import os
import Testing
@testable import YamiboXCore

struct YamiboAttachmentOriginalImageLoaderTests {
    private typealias API = AttachmentAPIFixture
    private typealias Loader = YamiboAttachmentOriginalImageLoader

    private let referer = YamiboRoute.threadByID(tid: AttachmentAPIFixture.threadID, page: 1, authorID: nil, reverse: false).url

    private let response = AttachmentAPIFixture.response(
        AttachmentAPIFixture.post(
            pid: AttachmentAPIFixture.first.pid,
            first: true,
            attachments: AttachmentAPIFixture.keyed(AttachmentAPIFixture.first, AttachmentAPIFixture.second)
        ),
        AttachmentAPIFixture.post(pid: "41368400", attachments: "[]")
    )

    private var source: YamiboImageSource {
        YamiboImageSource(url: API.first.imageURL, refererPageURL: referer)
    }

    @Test func buildsAPIURLFromThreadRoute() throws {
        let referer = API.forumURL("forum.php?mobile=2&mod=viewthread&ordertype=2&page=3&tid=563489")

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "3"), ("ordertype", "2")
        ])
    }

    @Test func buildsAPIURLFromThreadRouteWithAuthor() throws {
        let referer = YamiboRoute.threadByID(tid: "563489", page: 4, authorID: "251923", reverse: true).url

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "4"),
            ("authorid", "251923"), ("ordertype", "1")
        ])
    }

    @Test func buildsAPIURLFromRewrittenThreadPath() throws {
        let referer = API.forumURL("thread-563489-2-1.html")

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "2")
        ])
    }

    @Test func buildsAPIURLFromPostThreadID() throws {
        let referer = API.forumURL("forum.php?mod=redirect&goto=findpost&ptid=563489&pid=41368331&mobile=2")

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "1")
        ])
    }

    @Test(arguments: ["", "&page=", "&page=abc", "&page=0"])
    func defaultsToFirstPage(_ pageQuery: String) throws {
        let referer = API.forumURL("forum.php?mod=viewthread&tid=563489\(pageQuery)&mobile=2")

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "1")
        ])
    }

    @Test func copiesOnlyNonEmptyAuthorAndOrder() throws {
        let referer = API.forumURL(
            "forum.php?mod=viewthread&tid=563489&page=2&authorid=&ordertype=&extra=page%3D1&mobile=2&forcemobile=1&highlight=x"
        )

        try expectAPIURL(Loader.apiURL(forRefererPage: referer), [
            ("version", "1"), ("module", "viewthread"), ("tid", "563489"), ("page", "2")
        ])
    }

    @Test(arguments: [
        "https://example.com/forum.php?mod=viewthread&tid=563489",
        "https://example.com/thread-563489-1-1.html"
    ])
    func rejectsNonForumReferer(_ referer: String) {
        #expect(Loader.apiURL(forRefererPage: URL(string: referer)!) == nil)
    }

    @Test(arguments: [
        "forum.php?mod=forumdisplay&fid=30&mobile=2",
        "forum.php?mod=viewthread&tid=abc&mobile=2",
        "home.php?mod=space&do=profile&mobile=2"
    ])
    func rejectsForumRefererWithoutThreadID(_ relativeReferer: String) {
        #expect(Loader.apiURL(forRefererPage: API.forumURL(relativeReferer)) == nil)
    }

    @Test func allowsContentAttachmentImageWithThreadReferer() {
        #expect(Loader.canDownloadOriginal(for: source))
    }

    @Test func allowsAttachmentPathCaseInsensitively() {
        let upper = YamiboImageSource(url: API.forumURL("Data/Attachment/forum/" + API.first.path), refererPageURL: referer)

        #expect(Loader.canDownloadOriginal(for: upper))
    }

    @Test(arguments: UnsupportedSourceCase.all)
    func rejectsUnsupportedSource(_ unsupported: UnsupportedSourceCase) {
        #expect(!Loader.canDownloadOriginal(for: unsupported.source))
    }

    @Test(arguments: UnsupportedSourceCase.all)
    func throwsUnsupportedSourceWithoutAnyRequest(_ unsupported: UnsupportedSourceCase) async {
        let images = StubImageLoader(responses: [API.first.downloadURL.absoluteString: .success(TestImage.png)])
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: YamiboAttachmentDownloadError.unsupportedSource) {
            _ = try await loader.downloadInfo(for: unsupported.source)
        }
        await #expect(throws: YamiboAttachmentDownloadError.unsupportedSource) {
            _ = try await loader.originalImage(for: unsupported.source)
        }
        #expect(fetcher.requestedURLs.isEmpty)
        #expect(images.requestedSources.isEmpty)
    }

    @Test func resolvesDownloadInfoFromMobileAPI() async throws {
        let images = StubImageLoader()
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)
        let apiURL = try #require(Loader.apiURL(forRefererPage: referer))

        let info = try await loader.downloadInfo(for: source)

        #expect(info.aid == API.first.aid)
        #expect(info.downloadURL.absoluteString == API.first.downloadURL.absoluteString)
        #expect(info.fileName == API.first.fileName)
        #expect(fetcher.requestedURLs == [apiURL])
        #expect(images.requestedSources.isEmpty)
    }

    @Test func returnsOriginalImageWithFileName() async throws {
        let images = StubImageLoader(responses: [API.first.downloadURL.absoluteString: .success(TestImage.png)])
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)
        let apiURL = try #require(Loader.apiURL(forRefererPage: referer))

        let image = try await loader.originalImage(for: source)

        #expect(image == YamiboOriginalImage(data: TestImage.png, fileName: API.first.fileName))
        #expect(fetcher.requestedURLs == [apiURL])
        let requests = images.requestedSources
        #expect(requests.count == 1)
        let request = try #require(requests.first)
        #expect(request.url.absoluteString == API.first.downloadURL.absoluteString)
        #expect(request.refererPageURL == referer)
        #expect(request.purpose == .content)
    }

    @Test func propagatesAPIFetchError() async throws {
        let images = StubImageLoader()
        let fetcher = StubAPIFetcher(.failure(YamiboError.offline))
        let loader = makeLoader(images: images, fetcher: fetcher)
        let apiURL = try #require(Loader.apiURL(forRefererPage: referer))

        await #expect(throws: YamiboError.offline) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(fetcher.requestedURLs == [apiURL])
        #expect(images.requestedSources.isEmpty)
    }

    @Test func propagatesCancellationFromAPIFetch() async {
        let images = StubImageLoader()
        let fetcher = StubAPIFetcher(.failure(CancellationError()))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: CancellationError.self) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.isEmpty)
    }

    @Test func propagatesInvalidAPIResponse() async {
        let message = Data(#"{"Version":"1","Message":{"messageval":"to_login//1","messagestr":"请先登录后才能继续浏览"}}"#.utf8)
        let images = StubImageLoader()
        let fetcher = StubAPIFetcher(.success(message))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: YamiboAttachmentDownloadError.invalidAPIResponse) {
            _ = try await loader.downloadInfo(for: source)
        }
        await #expect(throws: YamiboAttachmentDownloadError.invalidAPIResponse) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.isEmpty)
    }

    @Test func throwsLinkNotFoundWhenAPIHasNoMatchingAttachment() async {
        let other = API.response(API.post(pid: API.reply.pid, first: true, attachments: API.keyed(API.reply)))
        let images = StubImageLoader()
        let fetcher = StubAPIFetcher(.success(other))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: YamiboAttachmentDownloadError.linkNotFound) {
            _ = try await loader.downloadInfo(for: source)
        }
        await #expect(throws: YamiboAttachmentDownloadError.linkNotFound) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.isEmpty)
    }

    @Test func propagatesDownloadErrorWithoutLoadingDisplayedImage() async {
        let images = StubImageLoader(responses: [
            API.first.downloadURL.absoluteString: .failure(YamiboError.invalidResponse(statusCode: 403))
        ])
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: YamiboError.invalidResponse(statusCode: 403)) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.map(\.url.absoluteString) == [API.first.downloadURL.absoluteString])
    }

    @Test func throwsInvalidImageDataForNonImageBytes() async {
        let errorPage = Data("<!DOCTYPE html><html><body>抱歉，该附件无法读取</body></html>".utf8)
        let images = StubImageLoader(responses: [API.first.downloadURL.absoluteString: .success(errorPage)])
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: YamiboAttachmentDownloadError.invalidImageData) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.map(\.url.absoluteString) == [API.first.downloadURL.absoluteString])
    }

    @Test func propagatesCancellationFromDownload() async {
        let images = StubImageLoader(responses: [API.first.downloadURL.absoluteString: .failure(CancellationError())])
        let fetcher = StubAPIFetcher(.success(response))
        let loader = makeLoader(images: images, fetcher: fetcher)

        await #expect(throws: CancellationError.self) {
            _ = try await loader.originalImage(for: source)
        }
        #expect(images.requestedSources.map(\.url.absoluteString) == [API.first.downloadURL.absoluteString])
    }

    private func makeLoader(images: StubImageLoader, fetcher: StubAPIFetcher) -> YamiboAttachmentOriginalImageLoader {
        YamiboAttachmentOriginalImageLoader(imageLoader: images, fetchAPI: { try await fetcher.fetch($0) })
    }

    private func expectAPIURL(_ url: URL?, _ expectedItems: [(String, String)]) throws {
        let url = try #require(url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: true))
        #expect(components.scheme == YamiboDomain.baseURL.scheme)
        #expect(components.host == YamiboDomain.baseURL.host)
        #expect(components.port == YamiboDomain.baseURL.port)
        #expect(components.path == "/api/mobile/index.php")
        #expect(components.queryItems == expectedItems.map { URLQueryItem(name: $0.0, value: $0.1) })
    }
}

struct UnsupportedSourceCase: Sendable, CustomTestStringConvertible {
    let testDescription: String
    let source: YamiboImageSource

    static var all: [UnsupportedSourceCase] {
        let imageURL = AttachmentAPIFixture.first.imageURL
        let referer = YamiboRoute.threadByID(tid: AttachmentAPIFixture.threadID, page: 1, authorID: nil, reverse: false).url
        return [
            UnsupportedSourceCase(
                testDescription: "non-forum image host",
                source: YamiboImageSource(
                    url: URL(string: "https://img.example.com/data/attachment/forum/202510/28/235105kahtyvxhbiyaibog.jpg")!,
                    refererPageURL: referer
                )
            ),
            UnsupportedSourceCase(
                testDescription: "missing referer",
                source: YamiboImageSource(url: imageURL)
            ),
            UnsupportedSourceCase(
                testDescription: "non-forum referer",
                source: YamiboImageSource(
                    url: imageURL,
                    refererPageURL: URL(string: "https://example.com/forum.php?mod=viewthread&tid=563489")!
                )
            ),
            UnsupportedSourceCase(
                testDescription: "forum referer without thread",
                source: YamiboImageSource(
                    url: imageURL,
                    refererPageURL: AttachmentAPIFixture.forumURL("forum.php?mod=forumdisplay&fid=30&mobile=2")
                )
            ),
            UnsupportedSourceCase(
                testDescription: "cover purpose",
                source: YamiboImageSource(url: imageURL, refererPageURL: referer, purpose: .cover)
            ),
            UnsupportedSourceCase(
                testDescription: "static image path",
                source: YamiboImageSource(
                    url: AttachmentAPIFixture.forumURL("static/image/common/none.gif"),
                    refererPageURL: referer
                )
            ),
            UnsupportedSourceCase(
                testDescription: "avatar path",
                source: YamiboImageSource(
                    url: AttachmentAPIFixture.forumURL("uc_server/avatar.php?uid=1&size=middle"),
                    refererPageURL: referer
                )
            )
        ]
    }
}

private enum TestImage {
    static let png = Data(
        base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="
    )!
}

private enum StubFailure: Error {
    case unsupported
    case unexpectedSource
}

private final class StubImageLoader: YamiboImageDataLoading {
    let initialLoadEpoch = UUID()
    private let responses: [String: Result<Data, any Error>]
    private let requests = OSAllocatedUnfairLock<[YamiboImageSource]>(initialState: [])

    init(responses: [String: Result<Data, any Error>] = [:]) {
        self.responses = responses
    }

    var requestedSources: [YamiboImageSource] {
        requests.withLock { $0 }
    }

    func data(for source: YamiboImageSource) async throws -> Data {
        requests.withLock { $0.append(source) }
        guard let response = responses[source.url.absoluteString] else { throw StubFailure.unexpectedSource }
        return try response.get()
    }

    func cachedData(for source: YamiboImageSource) -> Data? {
        nil
    }

    func loadContext(for source: YamiboImageSource) async throws -> YamiboImageLoadContext {
        throw StubFailure.unsupported
    }

    func data(for source: YamiboImageSource, context: YamiboImageLoadContext) async throws -> Data {
        throw StubFailure.unsupported
    }

    func isCurrent(_ context: YamiboImageLoadContext, source: YamiboImageSource) async -> Bool {
        false
    }

    func didDecodeImage(for source: YamiboImageSource, context: YamiboImageLoadContext) async {}

    func loadChanges() -> AsyncStream<YamiboImageLoadRevision> {
        AsyncStream { $0.finish() }
    }
}

private final class StubAPIFetcher: Sendable {
    private let result: Result<Data, any Error>
    private let requests = OSAllocatedUnfairLock<[URL]>(initialState: [])

    init(_ result: Result<Data, any Error>) {
        self.result = result
    }

    var requestedURLs: [URL] {
        requests.withLock { $0 }
    }

    func fetch(_ url: URL) async throws -> Data {
        requests.withLock { $0.append(url) }
        return try result.get()
    }
}
