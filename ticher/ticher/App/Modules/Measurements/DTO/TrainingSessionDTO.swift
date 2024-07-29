
import Foundation
import UIKit

struct TrainingSessionDTO: Codable {
    var id: Int = .zero
    var date: String = ""
    var type: String = ""
    var typeName: String = ""
    var duration: Int = .zero
    var intensity: Int? = nil
    var intensityName: String? = nil
    
    init(id: Int = .zero, date: String = "", type: String = "", typeName: String = "", duration: Int = .zero, intensity: Int? = nil, intensityName: String? = nil) {
        self.id = id
        self.date = date
        self.type = type
        self.typeName = typeName
        self.duration = duration
        self.intensity = intensity
        self.intensityName = intensityName
    }
}
