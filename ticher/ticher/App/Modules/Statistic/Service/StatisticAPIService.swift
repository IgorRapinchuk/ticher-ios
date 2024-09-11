

import Moya

enum StatisticAPIService {
}

extension StatisticAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        return ""
    }
    
    var authorizationType: AuthorizationType? {
        return .bearer
    }
    
    var method: Moya.Method {
        return .get
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        return .requestPlain
    }
    
    var validationType: ValidationType { return .successCodes }
}

