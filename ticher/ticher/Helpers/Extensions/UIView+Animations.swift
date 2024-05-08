//
//  UIView+Animations.swift
//  Prinston
//
//  Created by LikoSoft on 06.09.2021.
//

import UIKit

/**
 Для удобного анимирования вьюшек
 */
extension UIView {
    public func setHidden(_ isHidden: Bool, animated: Bool = true) {
        guard self.isHidden != isHidden else { return }
        guard animated else {
            self.isHidden = isHidden
            alpha = isHidden ? 0 : 1
            return
        }

        UIView.animate(withDuration: 0.2) {
            self.isHidden = isHidden
            self.alpha = isHidden ? 0 : 1
        }
    }
    
    public var isHiddenInStackView: Bool {
        get {
            isHidden
        }
        set {
            if isHidden != newValue {
                isHidden = newValue
            }
        }
    }

    func animateAlpha(_ alpha: CGFloat, duration: TimeInterval, completion: VoidBlock? = nil) {
        UIView.animate(
            withDuration: duration,
            animations: {
                self.alpha = alpha
            },
            completion: { _ in
                completion?()
            }
        )
    }

    func animateCenter(_ center: CGPoint, duration: TimeInterval, completion: VoidBlock? = nil) {
        UIView.animate(
            withDuration: duration,
            animations: {
                self.center = center
            },
            completion: { _ in
                completion?()
            }
        )
    }

    func animateFrame(
        _ frame: CGRect,
        duration: TimeInterval,
        options: UIView.AnimationOptions = [],
        completion: VoidBlock? = nil
    ) {
        UIView.animate(
            withDuration: duration,
            delay: 0.0,
            options: options,
            animations: {
                self.frame = frame
            },
            completion: { _ in
                completion?()
            }
        )
    }

    func animateTransform(
        _ transform: CGAffineTransform,
        duration: TimeInterval,
        options: UIView.AnimationOptions = [],
        completion: VoidBlock? = nil
    ) {
        UIView.animate(
            withDuration: duration,
            delay: 0.0,
            options: options,
            animations: {
                self.transform = transform
            },
            completion: { _ in
                completion?()
            }
        )
    }

    func animateScale(
        _ scale: CGPoint,
        duration: TimeInterval,
        options: UIView.AnimationOptions = [],
        completion: VoidBlock? = nil
    ) {
        UIView.animate(
            withDuration: duration,
            delay: 0.0,
            options: options,
            animations: {
                self.layer.setAffineTransform(CGAffineTransform(scaleX: scale.x, y: scale.y))
            },
            completion: { _ in
                completion?()
            }
        )
    }

    class func defaultSpringAnimation(
        _ duration: TimeInterval,
        delay: TimeInterval = .zero,
        animations: @escaping VoidBlock,
        completion: ((_ completed: Bool) -> Void)? = nil
    ) {
        UIView.animate(
            withDuration: duration,
            delay: delay,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.6,
            options: [.beginFromCurrentState],
            animations: animations,
            completion: completion
        )
    }
}
