

import Moya

enum FoodDiaryAPIService {
    case getNutritionalIndicators(date: String)
    case getProductsProfile(id: Int)
    case deleteProduct(id: Int)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "nutritional-indicators/"
        let productsEndPoint = "products/"
        switch self {
        case .getNutritionalIndicators:
            return baseEndPoint
        case .getProductsProfile, .deleteProduct:
            return productsEndPoint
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
        case .getNutritionalIndicators(let date):
            let parameters: [String : Any] = [
                "date": date
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.default)
        case .getProductsProfile(let id):
            let parameters: [String : Any] = [
                "id": id
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.default)
        case .deleteProduct(let id):
            let parameters: [String : Any] = [
                "id": id
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.default)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

