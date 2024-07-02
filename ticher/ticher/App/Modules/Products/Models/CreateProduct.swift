

import Foundation
import UIKit

struct CreateProduct {
    let name: String
    let type: String
    let brand: CreateBrand?
    let countryId: String?
    let barcode: String?
    let unit: String
    let calories: Int
    let proteins: Int
    let fats: Int
    let carbohydrates: Int
    let isPublic: Bool
}

struct CreateBrand {
    let id: Int
    let name: String
}
