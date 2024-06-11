//
//  OnboardingNetwork.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import Moya

final class OnboardingNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<OnboardingAPIService>(plugins: [authPlugin])
        
    func sendOnboardingData(userOnboarding: UserOnboarding, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.sendOnboardingData(userOnboarding: userOnboarding)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getUserProfile(completion: @escaping (Result<UserProfileDTO, Error>) -> Void) {
        provider.request(.getUserProfile) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)

        }
    }
}
