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
    
    var isRegisterValid: Bool {
        !name.isEmpty && !email.isEmpty && Validator.isValid(email: email) && password.removeSpaces().count > 7
    }
}

enum Role: Int {
    case curator
    case client
}
