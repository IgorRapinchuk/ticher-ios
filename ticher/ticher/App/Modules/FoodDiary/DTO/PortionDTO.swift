
import Foundation
import UIKit

struct PortionDTO: Codable {
    let id: Int
    let unitType: UnitType
    let amount: Int
    let product: ProductDTO?
}

struct UnitType: Codable {
    let id: Int
    let name: String
}
