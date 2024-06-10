//
//  NutritionalIndicatorsDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct NutritionalIndicatorsDTO: Codable {
    let id: Int
    let calories: Int
    let proteins: Int
    let fats: Int
    let carbohydrates: Int
}
