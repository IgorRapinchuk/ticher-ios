//
//  MainError.swift
//  FKN
//
//  Created by Евгений Король on 10.07.2022.
//

import Foundation

struct MainError: Decodable, Error {
    let message: MainErrorMessage?
    var statusCode: Int?
}

struct MainErrorMessage: Decodable {
    let text: String?
    let details: MainErrorDetails?
}

struct MainErrorDetails: Decodable {
    let name: [String]?
}
