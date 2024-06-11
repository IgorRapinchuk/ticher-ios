//
//  AuthorizationAPIService.swift
//  FKN
//
//  Created by likosoft on 27.04.2022.
//

import Moya

enum OnboardingAPIService {
    case sendOnboardingData(userOnboarding: UserOnboarding)
    case getUserProfile
}

extension OnboardingAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        let baseEndPoint = "users/"
        switch self {
        case .sendOnboardingData:
            return baseEndPoint + "onboarding"
        case .getUserProfile:
            return baseEndPoint + "me"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .sendOnboardingData:
            return .bearer
        case .getUserProfile:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .sendOnboardingData:
            return .post
        case .getUserProfile:
            return .get
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .sendOnboardingData(let userOnboarding):
            let parameters: [String : Any] = [
                "gender": userOnboarding.gender,
                "weight": userOnboarding.weight,
                "height": userOnboarding.height,
                "age": userOnboarding.age,
                "activity": userOnboarding.activity,
                "steps": userOnboarding.steps,
                "sport": userOnboarding.sport,
                "sleep": userOnboarding.sleep,
                "healthProblems": userOnboarding.healthProblems,
//                "healthProblemsDescription": userOnboarding.healthProblemDescription,
                "stress": userOnboarding.stress,
                "goal": userOnboarding.goal,
                "desiredWeight": userOnboarding.desiredWeight
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .getUserProfile:
            let parameters: [String: Any] = [:]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.default)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}

