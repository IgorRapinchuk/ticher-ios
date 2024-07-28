
import Foundation
import UIKit

struct CreateMeasurmentEventDTO: Codable {
    let date: Int
    let steps: String
    let weight: Int
    let trainingSession: TrainingSessionDTO
}
