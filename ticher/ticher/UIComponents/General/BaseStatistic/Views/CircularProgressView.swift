//
//  CircularProgressView.swift
//  FKN
//
//  Created by likosoft on 12.03.2022.
//

import UIKit

private extension Appearance {
    /// Времменной интервал анимации
    var animationDuration: TimeInterval { 1 }
}

private extension Constants {
    var divideHalf: CGFloat { 2 }
    var animationSpeed: Float { 1 }
}

protocol CircularProgressViewDelegate: AnyObject {
    func onAnimationDidFinished()
    func onAnimationDidStarted()
}

final class CircularProgressView: UIView {
    enum CircularSizeType {
        case caloriesMain
        case foodMain
        case measure
        
        var lineWidth: CGFloat {
            switch self {
            case .caloriesMain:
                return 10
            case .foodMain:
                return 6
            case .measure:
                return 6
            }
        }
    }
    
    // MARK: - Public Properties
    
    weak var delegate: CircularProgressViewDelegate?
    
    // MARK: - Private Properties
    
    private var progressLoadingLayer = CAShapeLayer()
    private var progressLayer = CAShapeLayer()
    private var trackLayer = CAShapeLayer()
    var isPause = true
    private let isCircleFull: Bool
    
    // MARK: - UIView
    
    private let sizeType: CircularSizeType

    init(sizeType: CircularSizeType, isCircleFull: Bool) {
        self.sizeType = sizeType
        self.isCircleFull = isCircleFull
        super.init(frame: .zero)
        createCircularPath()
    }

    required init?(coder: NSCoder) { nil }
    
    deinit { NotificationCenter.default.removeObserver(self) }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = frame.size.width / constants.divideHalf
        if isCircleFull {
            let circlePath = UIBezierPath(
                arcCenter: CGPoint(
                    x: frame.size.width / constants.divideHalf,
                    y: frame.size.height / constants.divideHalf
                ),
                radius: (frame.size.width - 1.5) / constants.divideHalf,
                startAngle: CGFloat(-grid.space05 * .pi),
                endAngle: CGFloat(1.5 * .pi),
                clockwise: true
            )
            trackLayer.path = circlePath.cgPath
            progressLayer.lineCap = .round
            progressLayer.path = circlePath.cgPath
            progressLoadingLayer.lineCap = .round
            progressLoadingLayer.path = circlePath.cgPath
        } else {
            let circlePath = UIBezierPath(
                arcCenter: CGPoint(
                    x: frame.size.width / constants.divideHalf,
                    y: frame.size.height / constants.divideHalf
                ),
                radius: (frame.size.width - 1.5) / constants.divideHalf,
                startAngle: .pi * -1.18,
                endAngle: .pi * 0.19,
                clockwise: true
            )
            trackLayer.path = circlePath.cgPath
            trackLayer.lineCap = .round
            progressLayer.lineCap = .round
            progressLayer.path = circlePath.cgPath
            progressLoadingLayer.lineCap = .round
            progressLoadingLayer.path = circlePath.cgPath
        }
    }
    
    // MAKR: - Public Properties
    
    var progressColor = UIColor.customGreen {
        didSet { progressLayer.strokeColor = progressColor.cgColor }
    }
    
    var trackColor = UIColor.white.withAlphaComponent(0.3) {
        didSet { trackLayer.strokeColor = trackColor.cgColor }
    }
    
    // MARK: - Public Methods
    
    func setProgressWithAnimation(duration: TimeInterval, value: Float = 1, fromValue: Float = .zero) {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.duration = duration
        animation.fromValue = fromValue
        animation.toValue = value
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.delegate = self
        progressLayer.strokeEnd = CGFloat(value)
        progressLayer.add(animation, forKey: "animateprogress")
        
        progressLoadingLayer.removeAllAnimations()
        progressLoadingLayer.removeFromSuperlayer()
    }
    
    func pauseOrResumeAnimation() {
        if isPause {
            pauseAnimation()
        } else {
            delegate?.onAnimationDidStarted()
            resumeAnimation()
        }
        isPause.toggle()
    }
    
    func resumeAnimation() {
        let pausedTime = layer.timeOffset
        layer.speed = constants.animationSpeed
        layer.timeOffset = .zero
        layer.beginTime = .zero
        let timeSincePause = layer.convertTime(CACurrentMediaTime(), from: nil) - pausedTime
        layer.beginTime = timeSincePause
    }
    
    // MARK: - Private Methods
    
    private func createCircularPath() {
        backgroundColor = UIColor.clear
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = trackColor.cgColor
        trackLayer.lineWidth = sizeType.lineWidth
        trackLayer.strokeEnd = grid.space1
        layer.addSublayer(trackLayer)
        
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = progressColor.cgColor
        progressLayer.lineWidth = sizeType.lineWidth
        progressLayer.strokeEnd = .zero
        layer.addSublayer(progressLayer)
    }
    
    private func pauseAnimation() {
        let pausedTime = layer.convertTime(CACurrentMediaTime(), from: nil)
        layer.speed = .zero
        layer.timeOffset = pausedTime
    }
    
    private func setLoadingAnimationToLoadingProgressLayer(tintColor: UIColor, fromColor: UIColor) {
        let animation = CABasicAnimation(keyPath: "strokeColor")
        animation.fromValue = fromColor.cgColor
        animation.toValue = tintColor.cgColor
        animation.duration = appearance.animationDuration
        animation.autoreverses = true
        animation.repeatCount = Float.infinity
        progressLoadingLayer.add(animation, forKey: nil)
    }
}

// MARK: - CAAnimationDelegate

extension CircularProgressView: CAAnimationDelegate {
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        guard flag else { return }
        delegate?.onAnimationDidFinished()
    }
}

// MARK: - Loading

extension CircularProgressView {
    func setLoadingState() {
        progressLoadingLayer.fillColor = UIColor.clear.cgColor
        progressLoadingLayer.lineWidth = sizeType.lineWidth
        layer.addSublayer(progressLoadingLayer)
        setLoadingAnimationToLoadingProgressLayer(tintColor: .bgGray, fromColor: .minGray)
    }
    
    func setLoadingWithProgress(tintColor: UIColor) {
        progressLoadingLayer.fillColor = UIColor.clear.cgColor
        progressLoadingLayer.lineWidth = sizeType.lineWidth
        layer.insertSublayer(progressLoadingLayer, below: progressLayer)
        setLoadingAnimationToLoadingProgressLayer(tintColor: .bgGray, fromColor: .minGray)
    }
}
