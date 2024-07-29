
import Foundation
import UIKit

struct FullMeasurmentDTO: Codable {
    let measurments: [MeasurmentDTO]
    let additionalTask: MeasurmentAdditionalTaskDTO?
}
