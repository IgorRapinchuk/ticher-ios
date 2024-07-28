
import Foundation
import UIKit

struct MeasurmentAdditionalTaskDTO: Codable {
    let id: Int
    let date: String
    let neck: Int
    let waist: Int
    let hips: Int
    let neckMedia: MeasurmentMediaDTO
    let waistMedia: MeasurmentMediaDTO
    let hipsMedia: MeasurmentMediaDTO
}
