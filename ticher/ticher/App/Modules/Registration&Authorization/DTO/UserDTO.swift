//
//  User.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct UserDTO: Codable {
    let userId: Int
    let clientId: String
    let accessToken: String
    let refreshToken: String
}
