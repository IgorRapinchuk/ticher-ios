//
//  ProductDTO.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation
import UIKit

struct ProductLimitDTO: Codable {
    let totalCount: Int
    let offset: Int
    let limit: Int
    let items: [ProductDTO]
}

struct ProductDTO: Codable {
    let name: Int
    let type: String
    let isFavorited: Bool
    let status: String
    let brand: ProductBrandDTO
    let country: ProductCountryDTO
    let barcode: String
    let unit: String
    let calories: Int
    let proteins: Int
    let fats: Int
    let carbohydrates: Int
}

struct ProductCountryDTO: Codable {
    let id: Int
    let code: String
    let name: String
}

struct ProductBrandDTO: Codable {
    let id: Int
    let name: String
    let status: String
}
