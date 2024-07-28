
import Foundation
import UIKit

struct MeasurmentEventDTO: Codable {
    let id: Int
    let date: String
    let weight: Int
    let steps: Int
    let trainingSession: TrainingSessionDTO
    let additionalTask: MeasurmentAdditionalTaskDTO
}
