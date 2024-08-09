//
//  UserOnboardingDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct UserOnboardingDTO: Codable {
    let gender: Int
    let weight: Int
    let height: Int
    let age: Int
    let activity: Int
    let steps: Int
    let sport: Int
    let sleep: Int
    let healthProblems: Bool
    let healthProblemsDescription: String?
    let stress: Int
    let goal: Int
    let desiredWeight: Int
}
