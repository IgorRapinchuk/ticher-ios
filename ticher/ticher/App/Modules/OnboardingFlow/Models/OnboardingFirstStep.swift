//
//  OnboardingFirstStep.swift
//  ticher
//
//  Created by Игорь(англ) on 15.05.24.
//

import Foundation

enum OnboardingFirstStep: Int {
    case gender
    case weight
    case age
    case height
}

enum OnboardingGender: Int {
    case female
    case male
    
    func getGenderString() -> String {
        switch self {
        case .female:
            return "Женщина"
        case .male:
            return "Мужчина"
        }
    }
}
