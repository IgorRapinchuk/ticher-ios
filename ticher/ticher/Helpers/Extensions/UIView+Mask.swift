//
//  UIView+Mask.swift
//  FKN
//
//  Created by likosoft on 10.03.2022.
//

import UIKit
 extension UIView {
    func applyRoundLeftCornersMask(radius: CGFloat) {
        let path = UIBezierPath(
            roundedRect: bounds,
            byRoundingCorners: [.topLeft, .bottomLeft],
            cornerRadii: CGSize(width: radius, height: radius)
        )
        let roundLayer = CAShapeLayer()
        roundLayer.path = path.cgPath
        layer.mask = roundLayer
        layer.masksToBounds = true
    }
}
