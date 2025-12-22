import Alamofire
import CoreDomain
import Foundation

/// Helper responsible for translating low-level networking / Alamofire
/// errors into the domain-level `CommonError` type.
struct NetworkErrorMapper {
	static func map(_ error: Error) -> CommonError {
		// 1. Direct URLError coming from URLSession / Foundation layer
		if let urlError = error as? URLError {
			if urlError.code == .cancelled {
				return .cancelled
			}
			return .network(underlying: urlError)
		}

		// 2. AFError with underlying URLError
		if let afError = error as? AFError,
			let underlying = afError.underlyingError as? URLError
		{
			if underlying.code == .cancelled {
				return .cancelled
			}
			return .network(underlying: underlying)
		}

		// 3. AFError related to decode
		if let afError = error as? AFError {
			switch afError {
			case .responseSerializationFailed(let reason):
				switch reason {
				case .decodingFailed(let underlyingError):
					return .decoding(underlying: underlyingError)
				default:
					// Các case serialization khác, vẫn coi là lỗi decode
					return .decoding(underlying: afError)
				}

			default:
				break
			}
		}
		// 4. Pure DecodingError
		if error is DecodingError {
			return .decoding(underlying: error)
		}

		// 5. Unknown error
		return .unknown(message: error.localizedDescription)
	}
}
