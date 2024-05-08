// NVActivityIndicatorView.swift

import UIKit

/**
 Enum of animation types used for activity indicator view.

 - BallRotateChase:         BallRotateChase animation.
 */
enum NVActivityIndicatorType: Int {
    /**
     BallRotateChase.

     - returns: Instance of NVActivityIndicatorAnimationBallRotateChase.
     */
    case ballRotateChase
    case ballSpinFade
    case ballClipRotate
    case lineSpinFade

    static let allTypes: [NVActivityIndicatorType] = [.ballRotateChase, .ballSpinFade, .ballClipRotate, .lineSpinFade]

    func animation() -> NVActivityIndicatorAnimationDelegate {
        switch self {
        case .ballRotateChase:
            return NVActivityIndicatorAnimationBallRotateChase()
        case .ballSpinFade:
            return NVActivityIndicatorAnimationBallSpinFadeLoader()
        case .ballClipRotate:
            return NVActivityIndicatorAnimationBallClipRotate()
        case .lineSpinFade:
            return NVActivityIndicatorAnimationLineSpinFadeLoader()
        }
    }
}

/// Activity indicator view with nice animations
final class NVActivityIndicatorView: UIView {
    /// Default type. Default value is .BallSpinFadeLoader.
    static var defaultType: NVActivityIndicatorType = .lineSpinFade

    /// Default color of activity indicator. Default value is UIColor.white.
    static var defaultColor = UIColor.white

    /// Default color of text. Default value is UIColor.white.
    static var defaultTextColor = UIColor.white

    /// Default padding. Default value is 0.
    static var defaultPadding: CGFloat = 0

    /// Default size of activity indicator view in UI blocker. Default value is 60x60.
    static var defaultBlockerSize = CGSize(width: 60, height: 60)

    /// Default display time threshold to actually display UI blocker. Default value is 0 ms.
    static var defaultBlockerDisplayTimeThreshold = 0

    /// Default minimum display time of UI blocker. Default value is 0 ms.
    static var defaultBlockerMinimumDisplayTime = 0

    /// Default message displayed in UI blocker. Default value is nil.
    static var defaultBlockerMessage: String?

    /// Default font of message displayed in UI blocker. Default value is bold system font, size 20.
    static var defaultBlockerMessageFont = UIFont.boldSystemFont(ofSize: 20)

    /// Default background color of UI blocker. Default value is red: 0, green: 0, blue: 0, alpha: 0.5
    static var defaultBlockerBackgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.5)

    /// Animation type.
    var type: NVActivityIndicatorType = NVActivityIndicatorView.defaultType

    @available(*, unavailable, message: "This property is reserved for Interface Builder. Use 'type' instead.")
    @IBInspectable var typeName: String {
        get {
            getTypeName()
        }
        set {
            _setTypeName(newValue)
        }
    }

    /// Color of activity indicator view.
    @IBInspectable var color: UIColor = NVActivityIndicatorView.defaultColor

    /// Padding of activity indicator view.
    @IBInspectable var padding: CGFloat = NVActivityIndicatorView.defaultPadding

    /// Current status of animation, read-only.
    @available(*, deprecated)
    var animating: Bool { isAnimating }

    /// Current status of animation, read-only.
    private(set) var isAnimating = false

    /**
     Returns an object initialized from data in a given unarchiver.
     self, initialized using the data in decoder.

     - parameter aDecoder: an unarchiver object.

     - returns: self, initialized using the data in decoder.
     */
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        backgroundColor = UIColor.clear
        isHidden = true
    }

    /**
     Create a activity indicator view.

     Appropriate NVActivityIndicatorView.DEFAULT_* values are used for omitted params.

     - parameter frame:   view's frame.
     - parameter type:    animation type.
     - parameter color:   color of activity indicator view.
     - parameter padding: padding of activity indicator view.

     - returns: The activity indicator view.
     */
    init(frame: CGRect, type: NVActivityIndicatorType? = nil, color: UIColor? = nil, padding: CGFloat? = nil) {
        self.type = type ?? NVActivityIndicatorView.defaultType
        self.color = color ?? NVActivityIndicatorView.defaultColor
        self.padding = padding ?? NVActivityIndicatorView.defaultPadding
        super.init(frame: frame)
        isHidden = true
    }

    /**
     Returns the natural size for the receiving view, considering only properties of the view itself.

     A size indicating the natural size for the receiving view based on its intrinsic properties.

     - returns: A size indicating the natural size for the receiving view based on its intrinsic properties.
     */
    override var intrinsicContentSize: CGSize {
        CGSize(width: bounds.width, height: bounds.height)
    }

    /**
     Start animating.
     */
    func startAnimating() {
        isHidden = false
        isAnimating = true
        layer.speed = 2
        setUpAnimation()
    }

    /**
     Stop animating.
     */
    func stopAnimating() {
        isHidden = true
        isAnimating = false
        layer.sublayers?.removeAll()
    }

    // MARK: Internal

    func _setTypeName(_ typeName: String) {
        for item in NVActivityIndicatorType.allTypes {
            if String(describing: item).caseInsensitiveCompare(typeName) == ComparisonResult.orderedSame {
                type = item
                break
            }
        }
    }

    func getTypeName() -> String {
        String(describing: type)
    }

    // MARK: Privates

    private func setUpAnimation() {
        let animation: NVActivityIndicatorAnimationDelegate = type.animation()
        var animationRect = frame.inset(by: UIEdgeInsets(top: grid.space8, left: grid.space8, bottom: grid.space8, right: grid.space8))
        let minEdge = min(animationRect.width, animationRect.height)

        layer.sublayers = nil
        animationRect.size = CGSize(width: minEdge, height: minEdge)
        animation.setUpAnimation(in: layer, size: animationRect.size, color: color)
    }
}
