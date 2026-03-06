import Foundation

public enum APIError: Error, LocalizedError {
    case invalidURL
    case httpError(statusCode: Int, data: Data?)
    case decodingError(Error)
    case noClientID
    case rateLimited
    case unauthorized

    public var errorDescription: String? {
        switch self {
        case .invalidURL: "Некорректный URL"
        case .httpError(let code, _): "HTTP ошибка: \(code)"
        case .decodingError(let err): "Ошибка декодирования: \(err.localizedDescription)"
        case .noClientID: "Не удалось получить client_id"
        case .rateLimited: "Превышен лимит запросов"
        case .unauthorized: "Требуется авторизация"
        }
    }
}
