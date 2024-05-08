//
//  MainError.swift
//  FKN
//
//  Created by Евгений Король on 10.07.2022.
//

import Foundation

struct MainError: Decodable, Error {
    let message: String?
    var statusCode: Int?
}
