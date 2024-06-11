

import Moya

enum FoodDiaryAPIService {
    case getNutritionalIndicators(date: String)
    case getProductsProfile(id: Int)
    case deleteProduct(id: Int)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case let .getNutritionalIndicators(date):
            return "nutritional-indicators/\(date)"
        case let .getProductsProfile(id), let .deleteProduct(id):
            return "products/\(id)"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getNutritionalIndicators, .getProductsProfile, .deleteProduct:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getNutritionalIndicators, .getProductsProfile:
            return .get
        case .deleteProduct:
            return .delete
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getNutritionalIndicators, .getProductsProfile, .deleteProduct:
            return .requestPlain
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

