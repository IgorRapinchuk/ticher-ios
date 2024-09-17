
import Foundation
import UIKit

struct FoodEventDTO: Codable {
    let id: Int
    let date: String
    var mealType: MealTypeDTO
    let amount: Int
    let portion: PortionDTO?
    let quickRecord: QuickRecordDTO?
    var isOpen: Bool? = false
}
