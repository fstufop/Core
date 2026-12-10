import Foundation

struct ErrorResponseBuilder {
    static func build(from response: HTTPURLResponse, error: Error?, data: Data? = nil) throws {
        guard error == nil else {
            throw HTTPError.unknown
        }

        let statusCode = response.statusCode
        
        switch statusCode {
        case 200...299:
            return
        case 401:
            NotificationCenter.default.post(name: Notification.Name("SessionExpired"), object: nil)
            throw HTTPError.unauthorized
        case 403:
            NotificationCenter.default.post(name: Notification.Name("ExpiredCredentials"), object: nil)
            throw HTTPError.expiredCredentials
        case 422:
            throw HTTPError.invalidCredentials(errorBody(from: data))
        case 500...504:
            throw HTTPError.serverError(statusCode, errorBody(from: data))
        default:
            if let errorObject = errorBody(from: data) {
                throw HTTPError.statusCode(statusCode, errorObject)
            } else {
                throw HTTPError.unknown
            }
        }
    }

    private static func errorBody(from data: Data?) -> Any? {
        guard let data = data else { return nil }
        return try? HTTPDecodeBuilder.buildToDictionary(from: data)
    }
}
