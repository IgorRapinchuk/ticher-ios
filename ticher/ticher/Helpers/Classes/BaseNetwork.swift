//
//  BaseNetwork.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import Moya

private extension Constant {
    static var logoutDelay: TimeInterval { 1 }
}

typealias NetworkFailureBlock = ((PresentableError?) -> ())

class BaseNetwork {
    private let keyWindowGetter: KeyWindowGetterProtocol
    public init(keyWindowGetter: KeyWindowGetterProtocol) {
        self.keyWindowGetter = keyWindowGetter
    }
    
    private let callDebouncer = CallDebouncer(delay: Constant.logoutDelay)

    func processResponse<T>(isValidNeeded: Bool = true, result: Result<Moya.Response, MoyaError>, completion: @escaping (Result<T, Error>) -> Void) where T: Codable {
        switch result {
        case let .success(response):
            if isValidNeeded {
                self.loginValidate(
                    response,
                    success: { () in
                        do {
                            let data = try response.map(T.self)
                            completion(.success(data))
                        }
                        catch let error {
                            print(error)
                            completion(.failure(error))
                        }
                    }
                )
            } else {
                do {
                    let data = try response.map(T.self)
                    completion(.success(data))
                }
                catch let error {
                    print(error)
                    completion(.failure(error))
                }
            }
        case .failure(let error):
            print(error)
            let isLogoutNeeded = TokenKeychainStorage.accessToken == nil || error.response?.statusCode == 401
            if isLogoutNeeded && isValidNeeded  {
                logout()
            } else if error.response?.statusCode == 503 {
                engineeringWorks()
            } else {
                    if let errorResponse = error.response {
                    do {
                        var error = try JSONDecoder().decode(MainError.self, from: errorResponse.data)
                        error.statusCode = errorResponse.statusCode
                        completion(.failure(error))
                    }
                    catch {
                        completion(.failure(error))
                    }
                } else {
                    completion(.failure(error))
                    
                }
            }
        }
    }

    func processEmptyResponse(isValidNeeded: Bool = true, result: Result<Moya.Response, MoyaError>, completion: @escaping (Result<Void, Error>) -> Void) {
        switch result {
        case let .success(response):
            if isValidNeeded {
                self.loginValidate(
                    response,
                    success: { () in
                        completion(.success(()))
                    }
                )
            } else {
                completion(.success(()))
            }
        case .failure(let error):
            print(error)
            let isLogoutNeeded = TokenKeychainStorage.accessToken == nil || error.response?.statusCode == 401
            if isLogoutNeeded && isValidNeeded  {
                logout()
            } else if error.response?.statusCode == 503 {
                engineeringWorks()
            } else {
                if let errorResponse = error.response {
                    do {
                        var mainError = try JSONDecoder().decode(MainError.self, from: errorResponse.data)
                        mainError.statusCode = errorResponse.statusCode
                        completion(.failure(mainError))
                    }
                    catch {
                        completion(.failure(error))
                    }
                } else {
                    completion(.failure(error))
                    
                }
            }
        }
    }

    private func loginValidate(_ response: Response, success: (() -> ())) {
        let isAuthorization = TokenKeychainStorage.accessToken != nil && response.statusCode == 401
        if isAuthorization {
            logout()
        } else {
            success()
        }
    }
    
    private func logout() {
        let keyWindow = keyWindowGetter.getWindows().filter { $0.isKeyWindow }.first
        TokenKeychainStorage.clearTokens()
        
        if var topController = keyWindow?.rootViewController {
            while let presentedViewController = topController.presentedViewController {
                topController = presentedViewController
            }
//            guard !((topController as? UINavigationController)?.viewControllers.first is StartViewControllerProtocol) else { return }
//            callDebouncer.throttle {
//                DispatchQueue.main.async {
//                    NotificationCenter.default.post(name: .logout, object: nil)
//                }
//            }
        }
    }
    
    private func engineeringWorks() {
        let keyWindow = keyWindowGetter.getWindows().filter { $0.isKeyWindow }.first
        if var topController = keyWindow?.rootViewController {
            while let presentedViewController = topController.presentedViewController {
                topController = presentedViewController
            }
//            guard !((topController as? UINavigationController)?.viewControllers.first is EngineeringWorksViewControllerProtocol) else { return }
//            callDebouncer.throttle {
//                DispatchQueue.main.async {
//                    NotificationCenter.default.post(name: .engineeringWorks, object: nil)
//                }
//            }
        }
    }
}
