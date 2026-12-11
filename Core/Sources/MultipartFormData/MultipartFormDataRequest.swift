import Foundation

struct MultipartFormDataRequest {
    private let boundary = MultipartBoundary.boundary
    var body: MultipartBodyProtocol
    let service: RequestType

    init(service: RequestType, body: MultipartBodyProtocol) {
        self.service = service
        self.body = body
    }

    func build() -> URLRequest? {
        guard let url = buildUrl() else {
            return nil
        }
        var request = URLRequest(url: url)

        request.httpMethod = service.method.rawValue

        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        if let token = service.token {
            let authValue = service.tokenPrefix.map { "\($0) \(token)" } ?? token
            request.setValue(authValue, forHTTPHeaderField: "Authorization")
        }
        request.allHTTPHeaderFields?.merge(service.customHeaders) { current, _ in
            current
        }

        if let timeoutInterval = service.timeoutInterval {
            request.timeoutInterval = timeoutInterval
        }

        request.httpBody = body.asData()

        return request
    }

    private func buildUrl() -> URL? {
        var components = URLComponents()
        components.scheme = service.scheme
        components.host = service.host
        components.path = service.path
        components.port = service.port

        if let params = service.queryParams {
            components.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        }

        guard let url = NSString(string: components.url?.absoluteString ?? "").removingPercentEncoding else {
            return nil
        }

        return URL(string: url)
    }
}
