//
//  BaseButton.swift
//  FKN
//
//  Created by LikoSoft on 15.02.2022.
//

import UIKit

// MARK: - Appearance

private extension Appearance {
    var speedForAnimation: Float { 1.7 }
    var durationAnimationButton: Double { 0.5 }
    var defaultScaleForButton: Double { 1 }
    var scaleForButton: CGFloat { 0.85 }
    var repeatCountForButton: Float { 1 }
    var initialVelocityForAnimation: CGFloat { 0.3 }
    var dampingForAnimation: CGFloat { 0.3 }
    var delayForStartAnimation: Double { 3 }
    var durationBetweenAnimation: CFTimeInterval { 10 }
    var repeatCountForAnimation: Float { 100000000 }
}

final class BaseButton<Style: ButtonStyle>: UIButton {
    // MARK: - Properties
    
    private var needToSaveTitle = true
    private var savedTitle: String?
    private let circle = NVActivityIndicatorAnimationBallClipRotate()
    
    // MARK: - UIButton
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if Style.shadowStyle != nil {
            applyShadowToLayer(.default)
        }
    }
    
    override func setTitle(_ title: String?, for state: UIControl.State) {
        super.setTitle(title, for: state)
        if needToSaveTitle {
            savedTitle = title
        }
    }
    
    // MARK: - Private Methods
    
    func addAnimation() {
        layer.removeAllAnimations()
        let selectedAnimation = CASpringAnimation(keyPath: "transform.scale")
        selectedAnimation.speed = appearance.speedForAnimation
        selectedAnimation.duration = appearance.durationAnimationButton
        selectedAnimation.fromValue = appearance.defaultScaleForButton
        selectedAnimation.toValue = appearance.scaleForButton
        selectedAnimation.autoreverses = true
        selectedAnimation.repeatCount = appearance.repeatCountForButton
        selectedAnimation.initialVelocity = appearance.initialVelocityForAnimation
        selectedAnimation.damping = appearance.dampingForAnimation
        
        let animationGroup = CAAnimationGroup()
        animationGroup.beginTime = CACurrentMediaTime() + appearance.delayForStartAnimation
        animationGroup.duration = appearance.durationBetweenAnimation
        animationGroup.repeatCount = appearance.repeatCountForAnimation
        animationGroup.animations = [selectedAnimation]

        layer.add(animationGroup, forKey: "selectedAnimation")
    }
    
    public func startLoading(with color: UIColor) {
        needToSaveTitle = false
        setTitle("", for: .normal)
        isUserInteractionEnabled = false
        circle.setUpAnimation(in: layer, size: .init(width: 16, height: 16), color: color)
    }
    
    public func stopLoading() {
        setTitle(savedTitle, for: .normal)
        isUserInteractionEnabled = true
        circle.removeAnimation()
    }
    
    private func commonInit() {
        configureUI()
        setupConstraints()
    }
    
    private func configureUI() {
        contentEdgeInsets = Style.contentInsets
        titleLabel?.font = Style.font
        setBorderIfNeeded()
        setBackgroundImages()
        if let shadowStyle = Style.shadowStyle {
            layer.cornerRadius = shadowStyle.cornerRadius
        }
    }
    
    private func setupConstraints() {
        if let height = Style.height {
            snp.makeConstraints {
                $0.height.equalTo(height)
            }
        }
    }
    
    private func setBorderIfNeeded() {
        if let borderStyle = Style.borderStyle {
            layer.borderWidth = borderStyle.width
            layer.borderColor = borderStyle.color.cgColor
        }
        
        if let cornerRadius = Style.cornerRadius {
            layer.cornerRadius = cornerRadius
        }
        setTitleColor(Style.textColor.normalColor, for: .normal)
        setTitleColor(Style.textColor.highlightedColor, for: .highlighted)
        setTitleColor(Style.textColor.disabledColor, for: .disabled)
    }
    
    private func setBackgroundImages() {
        let style = Style.backgroundStyle
        setBackgroundImage(UIImage.make(with: style.normalColor, cornerRadius: Style.cornerRadius), for: .normal)
        setBackgroundImage(
            UIImage.make(with: style.highlightedColor, cornerRadius: Style.cornerRadius),
            for: .highlighted
        )
        setBackgroundImage(UIImage.make(with: style.disabledColor, cornerRadius: Style.cornerRadius), for: .disabled)
    }
}
