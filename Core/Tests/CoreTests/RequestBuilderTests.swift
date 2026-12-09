import XCTest
@testable import Core

final class RequestBuilderTests: XCTestCase {
    private struct StubRequest: RequestType {
        let scheme = "https"
        let host = "example.com"
        let path = "/ping"
        let port: Int? = nil
        let method: NewHTTPMethod = .get
        let customHeaders: [String: String] = [:]
        let body: [String: Any]? = nil
        let queryParams: [String: String]? = nil
        let token: String? = nil
        var timeoutInterval: TimeInterval?
    }

    func test_build_appliesTimeoutInterval_whenProvided() throws {
        let service = StubRequest(timeoutInterval: 5)

        let request = try RequestBuilder.build(from: service)

        XCTAssertEqual(request.timeoutInterval, 5)
    }

    func test_build_keepsDefaultTimeout_whenNotProvided() throws {
        let service = StubRequest(timeoutInterval: nil)

        let request = try RequestBuilder.build(from: service)

        XCTAssertEqual(request.timeoutInterval, 60)
    }
}
