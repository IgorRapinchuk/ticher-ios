
import Foundation
import UIKit

struct CreateMeasurmentEventDTO: Codable {
    var date: String = ""
    var steps: Int? = nil
    var weight: Int? = nil
    var trainingSession: [TrainingSessionDTO] = []
    
    init(date: String = "", steps: Int? = nil, weight: Int? = nil, trainingSession: [TrainingSessionDTO] = []) {
        self.date = date
        self.steps = steps
        self.weight = weight
        self.trainingSession = trainingSession
    }
}
