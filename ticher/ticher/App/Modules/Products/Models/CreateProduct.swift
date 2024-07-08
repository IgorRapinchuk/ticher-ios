

import Foundation
import UIKit

struct CreateProduct {
    var name: String = ""
    var typeId: Int? = .zero
    var type: String = "home"
    var brand: CreateBrand? = nil
    var countryId: Int? = nil
    var countryName: String? = nil
    var barcode: String? = nil
    var unitId: Int? = .zero
    var unit: String = "g"
    var calories: Int? = nil
    var proteins: Int? = nil
    var fats: Int? = nil
    var carbohydrates: Int? = nil
    var isPublic: Bool?
    
    init(
        name: String = "",
        type: String = "home",
        brand: CreateBrand? = nil,
        countryId: Int? = nil,
        countryName: String? = nil,
        barcode: String? = nil,
        unit: String = "g",
        calories: Int? = nil,
        proteins: Int? = nil,
        fats: Int? = nil,
        carbohydrates: Int? = nil,
        isPublic: Bool? = nil
    ) {
        self.name = name
        self.type = type
        self.brand = brand
        self.countryId = countryId
        self.countryName = countryName
        self.barcode = barcode
        self.unit = unit
        self.calories = calories
        self.proteins = proteins
        self.fats = fats
        self.carbohydrates = carbohydrates
        self.isPublic = isPublic
    }
}

struct CreateBrand {
    let id: Int
    let name: String
}
