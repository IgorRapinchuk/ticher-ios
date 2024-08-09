//
//  UserOnboardingDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct UserProfileDTO: Codable {
    let id: Int
    let email: String
    let name: String
    let role: String
    let isConfirmed: Bool
    let isOnboarded: Bool
    let isBlocked: Bool
    let isPaid:Bool
    let userOnboarding: UserOnboardingDTO?
}
