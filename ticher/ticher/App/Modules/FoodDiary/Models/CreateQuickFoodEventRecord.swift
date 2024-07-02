//
//  CreateQuickFoodEventRecord.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation

struct CreateQuickFoodEventRecord {
    var date = ""
    var mealTypeId: Int = .zero
    var calories: Int = .zero
    var proteins: Int = .zero
    var fats: Int = .zero
    var carbohydrates: Int = .zero
    
    init(date: String = "", mealTypeId: Int = .zero, calories: Int = .zero, proteins: Int = .zero, fats: Int = .zero, carbohydrates: Int = .zero) {
        self.date = date
        self.mealTypeId = mealTypeId
        self.calories = calories
        self.proteins = proteins
        self.fats = fats
        self.carbohydrates = carbohydrates
    }
}
