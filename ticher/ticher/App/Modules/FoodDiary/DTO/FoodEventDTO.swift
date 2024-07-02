
import Foundation
import UIKit

struct FoodEventDTO: Codable {
    let id: Int
    let date: String
    let mealType: MealTypeDTO
    let amount: Int
    let portion: PortionDTO?
    let quickRecord: QuickRecordDTO?
}
