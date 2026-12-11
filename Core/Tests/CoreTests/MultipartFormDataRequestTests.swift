import XCTest
@testable import Core

final class MultipartFormDataRequestTests: XCTestCase {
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
        var timeoutInterval: TimeInterval?
    }

    private struct StubBody: MultipartBodyProtocol {
        func asData() -> Data { Data() }
    }

    func test_build_appliesTimeoutInterval_whenProvided() throws {
        let service = StubRequest(timeoutInterval: 25)

        let request = try XCTUnwrap(MultipartFormDataRequest(service: service, body: StubBody()).build())

        XCTAssertEqual(request.timeoutInterval, 25)
    }

    func test_build_keepsDefaultTimeout_whenNotProvided() throws {
        let service = StubRequest(timeoutInterval: nil)

        let request = try XCTUnwrap(MultipartFormDataRequest(service: service, body: StubBody()).build())

        XCTAssertEqual(request.timeoutInterval, 60)
    }
}
