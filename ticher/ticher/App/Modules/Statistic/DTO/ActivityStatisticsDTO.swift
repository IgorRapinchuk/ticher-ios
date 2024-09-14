//
//  ActivityStatisticsDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct ActivityStatisticsDTO: Codable {
    let date: String
    let easy: Float
    let medium: Float
    let hard: Float
    let cardio: Float
}
