
import Foundation
import UIKit

struct MeasurmentEventDTO: Codable {
    let id: Int
    let date: String
    let weight: Int?
    let steps: Int?
    let trainingSessions: [TrainingSessionDTO]
    let additionalTask: MeasurmentAdditionalTaskDTO?
}
