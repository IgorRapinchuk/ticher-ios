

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
    var proteins: Float? = nil
    var fats: Float? = nil
    var carbohydrates: Float? = nil
    var isPublic: Bool?
    
    init(
        name: String = "",
        typeId: Int? = .zero,
        type: String = "home",
        brand: CreateBrand? = nil,
        countryId: Int? = nil,
        countryName: String? = nil,
        barcode: String? = nil,
        unitId: Int? = .zero,
        unit: String = "g",
        calories: Int? = nil,
        proteins: Float? = nil,
        fats: Float? = nil,
        carbohydrates: Float? = nil,
        isPublic: Bool? = nil
    ) {
        self.name = name
        self.type = type
        self.brand = brand
        self.countryId = countryId
        self.countryName = countryName
        self.barcode = barcode
        self.unitId = unitId
        self.unit = unit
        self.calories = calories
        self.proteins = proteins
        self.fats = fats
        self.carbohydrates = carbohydrates
        self.isPublic = isPublic
    }
}

struct CreateBrand {
    let id: Int?
    let name: String
}
