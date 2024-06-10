//
//  PulsatingGreyView.swift
//  Prinston
//
//  Created by LikoSoft on 06.04.2021.
//

import UIKit

// MARK: - Appearance

private extension Appearance {
    /// Времменной интервал анимации
    var animationDuration: TimeInterval { 1 }
    /// Ключ анимации
    var animationKey: String { "backgroundColorAnimation" }
    /// Ключ анимации фона
    var backgroundAnimationKeyPath: String { "backgroundColor" }
}

/// Пульсирующая View из одного цвета в другой
open class PulsatingGreyView: UIView {
    // MARK: - Private Properties
    
    private let fromColor: UIColor
    private let toColor: UIColor

    // MARK: - UIView

    init(
        cornerRadius: CGFloat = .zero,
        customFromColor: UIColor = .bgGray.withAlphaComponent(0.6),
        customToColor: UIColor = .bgGray
    ) {
        fromColor = customFromColor
        toColor = customToColor
        super.init(frame: .zero)
        layer.cornerRadius = cornerRadius
        commonInit()
    }

    override init(frame: CGRect = .zero) {
        fromColor = .bgGray.withAlphaComponent(0.6)
        toColor = .bgGray
        super.init(frame: frame)
        commonInit()
    }

    required public init?(coder: NSCoder) {
        fromColor = .bgGray.withAlphaComponent(0.6)
        toColor = .bgGray
        super.init(coder: coder)
        commonInit()
    }

    // MARK: - Methods

    func startAnimation() {
        stopAnimation()
        let animation = CABasicAnimation(keyPath: appearance.backgroundAnimationKeyPath)
        animation.fromValue = fromColor.cgColor
        animation.toValue = toColor.cgColor
        animation.duration = appearance.animationDuration
        animation.autoreverses = true
        animation.repeatCount = Float.infinity
        animation.isRemovedOnCompletion = false

        layer.add(animation, forKey: appearance.animationKey)
    }
    
    func startAnimationWithCustomColors(colors: (UIColor, UIColor)) {
        stopAnimation()
        let animation = CABasicAnimation(keyPath: appearance.backgroundAnimationKeyPath)
        animation.fromValue = colors.0.cgColor
        animation.toValue = colors.1.cgColor
        animation.duration = appearance.animationDuration
        animation.autoreverses = true
        animation.repeatCount = Float.infinity
        animation.isRemovedOnCompletion = false

        layer.add(animation, forKey: appearance.animationKey)
    }

    func stopAnimation() {
        layer.removeAnimation(forKey: appearance.animationKey)
    }

    func commonInit() {
        guard UIView.areAnimationsEnabled else { return }
        startAnimation()
    }
}

