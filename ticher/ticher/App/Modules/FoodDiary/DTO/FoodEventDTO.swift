//
//  FoodEventDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct FoodEventDTO: Codable {
    let id: Int
    let date: String
    let mealType: MealTypeDTO
    let amount: Int
}
