//
//  ScreenShotable.swift
//  FKN
//
//  Created by Евгений Король on 08.12.2022.
//

import UIKit

/// Протокол для создания изображения из view
public protocol ScreenShotable: UIView {
    func takeScreenshot() -> UIImage
}

/// Дефолтная реализация
public extension ScreenShotable {
    func takeScreenshot() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image ?? UIImage()
    }

    func takeScreenshot(frame: CGRect) -> UIImage {
        let screenshot = takeScreenshot()
        guard let image = screenshot.cgImage?.cropping(to: frame * screenshot.scale) else { return screenshot }
        return UIImage(cgImage: image, scale: screenshot.scale, orientation: .up)
    }
}

extension CGRect {
    static func * (lhs: CGRect, rhs: CGFloat) -> CGRect {
        CGRect(x: lhs.minX * rhs, y: lhs.minY * rhs, width: lhs.width * rhs, height: lhs.height * rhs)
    }
}

// MARK: - UIView + Screenshotable

extension UIView: ScreenShotable {}
