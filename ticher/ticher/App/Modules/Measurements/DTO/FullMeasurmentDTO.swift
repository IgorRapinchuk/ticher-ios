
import Foundation
import UIKit

struct FullMeasurmentDTO: Codable {
    let measurments: [MeasurmentDTO]
    var additionalTask: MeasurmentAdditionalTaskDTO?
}
