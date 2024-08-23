

import Moya

enum MaterailsAPIService {
    case getMaterials
}

extension MaterailsAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case .getMaterials:
            return ""
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getMaterials:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getMaterials:
            return .get
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getMaterials:
            return .requestParameters(parameters: [:], encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

