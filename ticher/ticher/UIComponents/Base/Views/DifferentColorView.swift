
import UIKit

class DifferentColorView: UIView {
    
    var width: CGFloat = .zero
    var color: UIColor = .black
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)

        let customRect = CGRect(x: 0, y: 0, width: width, height: bounds.height)
        color.set()
        guard let topContext = UIGraphicsGetCurrentContext() else { return }
        topContext.fill(customRect)
    }
}
