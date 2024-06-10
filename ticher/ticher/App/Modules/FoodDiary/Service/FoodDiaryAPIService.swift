

import Moya

enum FoodDiaryAPIService {
    case getNutritionalIndicators(date: String)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "nutritional-indicators/"
        switch self {
        case .getNutritionalIndicators:
            return baseEndPoint
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getNutritionalIndicators:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getNutritionalIndicators:
            return .get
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
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

