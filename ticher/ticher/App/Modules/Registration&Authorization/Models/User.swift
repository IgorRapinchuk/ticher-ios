//
//  User.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation

struct User {
    var name = ""
    var email = ""
    var password = ""
    var role: Role = .curator
}

enum Role: Int {
    case curator
    case client
    
    func getRoleString() -> String {
        switch self {
        case .curator:
            return "curator"
        case .client:
            return "client"
        }
    }
}
