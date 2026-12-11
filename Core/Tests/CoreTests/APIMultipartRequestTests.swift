import XCTest
@testable import Core

final class APIMultipartRequestTests: XCTestCase {
    private struct StubRequest: RequestType {
        let scheme = "https"
        let host = "example.com"
        let path = "/ping"
        let port: Int? = nil
        let method: NewHTTPMethod = .post
        let customHeaders: [String: String] = [:]
        let body: [String: Any]? = nil
        let queryParams: [String: String]? = nil
        let token: String? = nil
        let timeoutInterval: TimeInterval? = nil
    }

    private struct StubBody: MultipartBodyProtocol {
        func asData() -> Data { Data() }
    }

    private struct StubModel: Decodable {
        let value: String
    }

    private final class FakeURLSessionDataTask: URLSessionDataTask {
        override func resume() {}
    }

    private final class SpySession: URLSessionProtocol {
        private(set) var capturedRequest: URLRequest?
        private let statusCode: Int
        private let data: Data

        init(statusCode: Int, data: Data) {
            self.statusCode = statusCode
            self.data = data
        }

        func dataTask(
            with request: URLRequest,
            completionHandler: @escaping @Sendable (Data?, URLResponse?, Error?) -> Void
        ) -> URLSessionDataTask {
            capturedRequest = request
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://example.com")!,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )
            completionHandler(data, response, nil)
            return FakeURLSessionDataTask()
        }
    }

    func test_multipartRequest_usesInjectedSession_insteadOfURLSessionShared() {
        let session = SpySession(statusCode: 200, data: Data(#"{"value":"ok"}"#.utf8))
        let api = API(session: session)

        let exp = expectation(description: "completion")
        api.multipartRequest(service: StubRequest(), with: StubModel.self, body: StubBody()) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 5)

        XCTAssertNotNil(session.capturedRequest, "esperava que a sessão injetada recebesse a request")
    }
}
