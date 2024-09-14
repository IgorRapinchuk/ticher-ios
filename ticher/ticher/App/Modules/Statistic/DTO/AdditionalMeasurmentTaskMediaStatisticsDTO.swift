//
//  AdditionalMeasurmentTaskMediaStatisticsDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct AdditionalMeasurmentTaskMediaStatisticsDTO: Codable {
    let date: String
    let neckMedia: AdditionalMeasurmentTaskMediaValueStatisticsDTO
    let waistMedia: AdditionalMeasurmentTaskMediaValueStatisticsDTO
    let hipsMedia: AdditionalMeasurmentTaskMediaValueStatisticsDTO
}

struct AdditionalMeasurmentTaskMediaValueStatisticsDTO: Codable {
    let id: Int
    let type: String
    let url: String
    let size: Int
    let name: String
    let entityId: Int
    let entityName: String
    let collectionName: String
    let mimeType: String
}
