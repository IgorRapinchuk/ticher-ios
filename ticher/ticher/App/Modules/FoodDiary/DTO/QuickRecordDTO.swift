
import Foundation
import UIKit

struct QuickRecordDTO: Codable {
    let id: Int
    let name: String
    let calories: Int
    let proteins: Float?
    let fats: Float?
    let carbohydrates: Float?
}
