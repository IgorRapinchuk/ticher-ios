
import Foundation
import UIKit

struct TrainingSessionDTO: Codable {
    var id: Int? = nil
    var date: String = ""
    var type: String = ""
    var duration: Int = .zero
    var intensity: Int? = nil
    
    init(id: Int? = nil, date: String = "", type: String = "", duration: Int = .zero, intensity: Int? = nil) {
        self.id = id
        self.date = date
        self.type = type
        self.duration = duration
        self.intensity = intensity
    }
}
