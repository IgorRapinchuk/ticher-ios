
import Foundation
import UIKit

struct MeasurmentDTO: Codable {
    let id: Int?
    let date: String
    let percentage: Float
    let indicators: AllMeasurmentIndicatorsDTO
    let calories: Int?
    let weight: Int?
    let steps: Int?
    let trainingSessions: [TrainingSessionDTO]
}
