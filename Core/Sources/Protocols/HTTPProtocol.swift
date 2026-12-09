import UIKit

public protocol HTTPProtocol {
    func request<Model: Decodable>(
        service: RequestType,
        with model: Model.Type,
        decoder: JSONDecoder,
        completion: @escaping (Result<Model, HTTPError>) -> Void
    )
    
    func multipartRequest<Model: Decodable>(
        service: RequestType,
        with model: Model.Type,
        body: MultipartBodyProtocol,
        decoder: JSONDecoder,
        completion: @escaping (Result<Model?, HTTPError>) -> Void
    )
    
    func downloadImage(
        from urlString: String,
        timeout: TimeInterval,
        completion: @escaping (Result<UIImage?, HTTPError>) -> Void
    )

    func downloadData(
        service: RequestType,
        completion: @escaping (Result<Data, HTTPError>) -> Void
    )

    func cancel(completion: (() -> Void)?)
}

public extension HTTPProtocol {
    func downloadImage(
        from urlString: String,
        completion: @escaping (Result<UIImage?, HTTPError>) -> Void
    ) {
        downloadImage(from: urlString, timeout: 60, completion: completion)
    }
}
