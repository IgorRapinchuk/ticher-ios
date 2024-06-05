

import Moya

enum FoodDiaryAPIService {
    case sendOnboardingData(userOnboarding: UserOnboarding)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "users/"
        switch self {
        case .sendOnboardingData:
            return baseEndPoint + "onboarding"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .sendOnboardingData:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .sendOnboardingData:
            return .post
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .sendOnboardingData(let userOnboarding):
            let parameters: [String : Any] = [:]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

