//
//  AuthorizationService.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import Moya

final class AuthorizationNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<AuthorizationAPIService>(plugins: [authPlugin])
        
    func registration(user: User, completion: @escaping (Result<UserDTO, Error>) -> Void) {
        provider.request(.register(user: user)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func login(email: String, password: String, completion: @escaping (Result<UserDTO, Error>) -> Void) {
        provider.request(.login(email: email, password: password)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func refresh(user: UserDTO, completion: @escaping (Result<UserDTO, Error>) -> Void) {
        provider.request(.refresh(userModel: user)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}
