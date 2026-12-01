import Foundation

/// Lỗi chung toàn app. ViewModel chuyển thành thông báo thân thiện, không hiện lỗi kỹ thuật.
enum AppError: Error, Equatable, Sendable {
    case network
    case unauthorized
    case server(code: Int, message: String?)
    case decoding
    case notFound
    case unknown

    /// Thông báo cho người dùng (String Catalog).
    var userMessage: LocalizedStringResource {
        switch self {
        case .network: "You seem to be offline. Check your connection and try again."
        case .unauthorized: "Please sign in again."
        case .server, .unknown: "Something went wrong. Please try again."
        case .decoding: "We couldn't read the data. Please try again."
        case .notFound: "We couldn't find that item."
        }
    }
}
