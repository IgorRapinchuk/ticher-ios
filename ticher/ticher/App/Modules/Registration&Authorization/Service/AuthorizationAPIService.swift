//
//  AuthorizationAPIService.swift
//  FKN
//
//  Created by likosoft on 27.04.2022.
//

import Moya

enum AuthorizationAPIService {
    case register(user: User)
}

extension AuthorizationAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "auth/"
        switch self {
        case .register:
            return baseEndPoint + "registration"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .register:
            return .bearer
        default: return .none
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .register:
            return .post
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .register(let user):
            let parameters: [String : Any] = [
                "role": user.role,
                "email": user.email,
                "name": user.name,
                "password" : user.password
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

