import Alamofire
import CoreDomain

/// Maps the domain-level HTTPMethodType to Alamofire's HTTPMethod.
func toAlamofire(_ method: HTTPMethodType) -> HTTPMethod {
	switch method {
	case .get: return .get
	case .post: return .post
	case .put: return .put
	case .delete: return .delete
	case .patch: return .patch
	}
}
