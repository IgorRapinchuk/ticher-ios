//
//  UserOnboarding.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation

struct UserOnboarding {
    var gender: Int = .zero
    var weight: Int = .zero
    var height: Int = .zero
    var age: Int = .zero
    var activity: Int = .zero
    var steps: Int = .zero
    var sport: Int = .zero
    var sleep: Int = .zero
    var healthProblems: Bool = false
    var healthProblemsSecription: String = ""
    var stress: Int = .zero
    var goal: Int = .zero
    var desiredWeight: Int = .zero
}

enum OnboardingTitle: Int {
    case metric = 1
    case activity
    case want
    case sport
    case sleep
    case health
    case stress
    case goal
    
    func getTitleString() -> String {
        switch self {
        case .metric:
            "1. Метрики"
        case .activity:
            "2. Активность"
        case .want:
            "3. Хотьба"
        case .sport:
            "4. Спорт"
        case .sleep:
            "5. Сон"
        case .health:
            "6. Здровье"
        case .stress:
            "7. Стресс"
        case .goal:
            "8. Цель"
        }
    }
}
