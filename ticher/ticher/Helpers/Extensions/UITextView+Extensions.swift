//
//  UITextView+Extensions.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 4.03.24.
//

import UIKit

extension UITextView {
    func centerVertically() {
        let fittingSize = CGSize(width: bounds.width, height: CGFloat.greatestFiniteMagnitude)
        let size = sizeThatFits(fittingSize)
        let topOffset = (bounds.size.height - size.height * zoomScale) / 2
        let positiveTopOffset = abs(topOffset)
        textContainerInset.top = positiveTopOffset
    }
}
