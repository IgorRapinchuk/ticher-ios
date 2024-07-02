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
    let id: Int
    let name: String
    let type: String
    let unit: String
    let calories: Int
    let proteins: CGFloat
    let fats: CGFloat
    let carbohydrates: CGFloat
    let status: String
    let barcode: String?
    let country: ProductCountryDTO?
    let brand: ProductBrandDTO?
    let isFavorited: Bool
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
