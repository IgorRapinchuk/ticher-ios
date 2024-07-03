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
    var proteins: Int? = nil
    var fats: Int? = nil
    var carbohydrates: Int? = nil
    
    init(
        name: String = "",
        date: String = "",
        mealTypeId: Int? = nil,
        calories: Int? = nil,
        proteins: Int? = nil,
        fats: Int? = nil,
        carbohydrates: Int? = nil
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
