

import Moya

enum FoodDiaryAPIService {
    case mealTypes
    case getNutritionalIndicators(date: String)
    case getFoodEvents(date: String)
    case getProductsProfile(id: Int)
    case deleteProduct(id: Int)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case .mealTypes:
            return "meal-types"
        case let .getNutritionalIndicators(date):
            return "nutrition-indicators/\(date)"
        case let .getFoodEvents(date):
            return "food-events/\(date)"
        case let .getProductsProfile(id), let .deleteProduct(id):
            return "products/\(id)"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .getProductsProfile, .deleteProduct, .mealTypes:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .getProductsProfile, .mealTypes:
            return .get
        case .deleteProduct:
            return .delete
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .getProductsProfile, .deleteProduct, .mealTypes:
            return .requestPlain
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

