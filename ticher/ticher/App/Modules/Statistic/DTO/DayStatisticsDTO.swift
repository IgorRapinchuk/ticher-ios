//
//  DayStatisticsDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct DayStatisticsDTO: Codable {
    let date: String
    let steps: StepsDayStatisticsDTO
    let calories: CaloriesDayStatisticsDTO
    let weight: WeightDayStatisticsDTO
    let activity: ActivityDayStatisticsDTO
    let bodyMassIndex: BodyMassIndexDTO
    let dayResult: DayResultStatisticsDTO
}
