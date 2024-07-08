//
//  CreateQuickFoodEventRecord.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation

struct CreateQuickFoodEventRecord {
    var name = ""
    var date = ""
    var mealTypeId: Int? = nil
    var calories: Int? = nil
    var proteins: Float? = nil
    var fats: Float? = nil
    var carbohydrates: Float? = nil
    
    init(
        name: String = "",
        date: String = "",
        mealTypeId: Int? = nil,
        calories: Int? = nil,
        proteins: Float? = nil,
        fats: Float? = nil,
        carbohydrates: Float? = nil
    ) {
        self.name = name
        self.date = date
        self.mealTypeId = mealTypeId
        self.calories = calories
        self.proteins = proteins
        self.fats = fats
        self.carbohydrates = carbohydrates
    }
}
