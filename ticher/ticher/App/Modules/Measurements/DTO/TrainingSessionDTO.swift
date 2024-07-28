
import Foundation
import UIKit

struct TrainingSessionDTO: Codable {
    let id: Int
    let date: String
    let type: [String]
    let duration: Int
    let intensity: Int
}
