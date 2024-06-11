//
//  AuthorizationAPIService.swift
//  FKN
//
//  Created by likosoft on 27.04.2022.
//

import Moya

enum AuthorizationAPIService {
    case register(user: User)
    case login(email: String, password: String)
    case refresh(userModel: UserDTO)
}

extension AuthorizationAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "auth/"
        switch self {
        case .register:
            return baseEndPoint + "registration"
        case .login:
            return baseEndPoint + "login"
        case .refresh:
            return baseEndPoint + "refresh"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .register, .login, .refresh:
            return .none
        default: return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .register, .login, .refresh:
            return .post
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .register(let user):
            let parameters: [String : Any] = [
                "role": user.role.getRoleString(),
                "email": user.email,
                "name": user.name,
                "password" : user.password
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .login(let email, let password):
            let parameters: [String : Any] = [
                "email": email,
                "password" : password
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .refresh(let user):
            let parameters: [String : Any] = [
                "userId": user.userId,
                "clientId" : user.clientId,
                "refreshToken": user.refreshToken
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)

        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

