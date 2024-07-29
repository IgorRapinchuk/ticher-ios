
import Foundation
import UIKit

struct MeasurmentMediaDTO: Codable {
    var id: Int = .zero
    var type: String = ""
    var url: String = ""
    var size: Int = .zero
    
    init(id: Int = .zero, type: String = "", url: String = "", size: Int = .zero) {
        self.id = id
        self.type = type
        self.url = url
        self.size = size
    }
}
