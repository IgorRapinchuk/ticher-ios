//
//  PfcExecutionStatisticsDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct PfcExecutionStatisticsDTO: Codable {
    let date: String
    let proteinsExecution: Float
    let fatsExecution: Float
    let carbohydratesExecution: Float
}
