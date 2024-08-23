
import Foundation
import UIKit

struct MaterialsQuestions {
    var id: Int = .zero
    var title: String = ""
    var description: String = ""
    var isOpen: Bool = false
    
    init(id: Int, title: String, description: String, isOpen: Bool) {
        self.id = id
        self.title = title
        self.description = description
        self.isOpen = isOpen
    }
}
