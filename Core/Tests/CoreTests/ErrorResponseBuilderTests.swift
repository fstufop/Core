import XCTest
@testable import Core

final class ErrorResponseBuilderTests: XCTestCase {
    private func makeResponse(statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    func test_build_with422AndJSONBody_throwsInvalidCredentialsCarryingBody() {
        let data = Data(#"{"errors":{"cpf":"CPF inválido"}}"#.utf8)

        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 422), error: nil, data: data)
        ) { error in
            guard case .invalidCredentials(let body) = error as? HTTPError else {
                return XCTFail("esperava invalidCredentials, recebeu \(error)")
            }
            let errors = (body as? [String: Any])?["errors"] as? [String: Any]
            XCTAssertEqual(errors?["cpf"] as? String, "CPF inválido")
        }
    }

    func test_build_with422AndNoBody_throwsInvalidCredentialsWithNilBody() {
        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 422), error: nil, data: nil)
        ) { error in
            guard case .invalidCredentials(let body) = error as? HTTPError else {
                return XCTFail("esperava invalidCredentials, recebeu \(error)")
            }
            XCTAssertNil(body)
        }
    }

    func test_build_with422_stillMatchesBareInvalidCredentialsPattern() {
        let data = Data(#"{"errors":{"cpf":"CPF inválido"}}"#.utf8)

        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 422), error: nil, data: data)
        ) { error in
            guard case .invalidCredentials = error as? HTTPError else {
                return XCTFail("esperava invalidCredentials, recebeu \(error)")
            }
        }
    }

    func test_build_with500AndJSONBody_throwsServerErrorCarryingBody() {
        let data = Data(#"{"message":"Estamos em manutenção"}"#.utf8)

        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 500), error: nil, data: data)
        ) { error in
            guard case .serverError(let statusCode, let body) = error as? HTTPError else {
                return XCTFail("esperava serverError, recebeu \(error)")
            }
            XCTAssertEqual(statusCode, 500)
            XCTAssertEqual((body as? [String: Any])?["message"] as? String, "Estamos em manutenção")
        }
    }

    func test_build_with503AndNoBody_throwsServerErrorWithNilBody() {
        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 503), error: nil, data: nil)
        ) { error in
            guard case .serverError(let statusCode, let body) = error as? HTTPError else {
                return XCTFail("esperava serverError, recebeu \(error)")
            }
            XCTAssertEqual(statusCode, 503)
            XCTAssertNil(body)
        }
    }

    func test_build_with500_stillMatchesLegacySingleValueServerErrorPattern() {
        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 500), error: nil, data: nil)
        ) { error in
            guard case .serverError(500, _) = error as? HTTPError else {
                return XCTFail("esperava serverError(500), recebeu \(error)")
            }
        }
    }

    func test_build_with2xx_doesNotThrow() {
        XCTAssertNoThrow(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 200), error: nil, data: nil)
        )
    }

    func test_build_with401_throwsUnauthorized() {
        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 401), error: nil, data: nil)
        ) { error in
            guard case .unauthorized = error as? HTTPError else {
                return XCTFail("esperava unauthorized, recebeu \(error)")
            }
        }
    }

    func test_build_withUnmappedStatusAndJSONBody_throwsStatusCodeCarryingBody() {
        let data = Data(#"{"message":"teapot"}"#.utf8)

        XCTAssertThrowsError(
            try ErrorResponseBuilder.build(from: makeResponse(statusCode: 418), error: nil, data: data)
        ) { error in
            guard case .statusCode(let statusCode, let body) = error as? HTTPError else {
                return XCTFail("esperava statusCode, recebeu \(error)")
            }
            XCTAssertEqual(statusCode, 418)
            XCTAssertEqual((body as? [String: Any])?["message"] as? String, "teapot")
        }
    }
}
