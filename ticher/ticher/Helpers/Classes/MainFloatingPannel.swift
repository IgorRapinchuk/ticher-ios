//
//  MainFloatingPannel.swift
//  FKN
//
//  Created by likosoft on 24.04.2022.
//

import UIKit
import FloatingPanel

// MARK: - Grid

private extension Grid {
    var space45: CGFloat { 45 }
    var space3: CGFloat { 3 }
}

// MARK: - Appearance

private extension Appearance {
    var surfaceCornerRadius: CGFloat { 16 }
}

/// Протокол, который отвечает за изменение состояния FloatingPanel
protocol FloatingPanelMoveStateProtocol: AnyObject {
    /// метод изменения состояния FloatingPanel
    func move(to: FloatingPanelState, animated: Bool)
}

/// Floating Panel
open class MainFloatingPanel<Style: FloatingPanelStyle>: FloatingPanelController {
    // MARK: - Private Properties

    private var surfaceAppearance: SurfaceAppearance
    private let cornerRadius: CGFloat?
    private let grabberHidden: Bool

    // MARK: - FloatingPanelController

    init(surfaceAppearance: SurfaceAppearance, cornerRadius: CGFloat? = nil, grabberHidden: Bool = false) {
        self.cornerRadius = cornerRadius
        self.grabberHidden = grabberHidden
        self.surfaceAppearance = surfaceAppearance
        super.init(delegate: nil)
        layout = Style.layout
        delegate = Style.delegate
    }

    required public init?(coder aDecoder: NSCoder) { nil }

    open override func viewDidLoad() {
        super.viewDidLoad()
        surfaceView.grabberHandle.backgroundColor = .lightGray
        surfaceView.grabberHandleSize = CGSize(width: grid.space45, height: grid.space3)
        surfaceView.grabberHandle.isHidden = grabberHidden
        isRemovalInteractionEnabled = true
        backdropView.dismissalTapGestureRecognizer.isEnabled = true

        surfaceAppearance.cornerRadius = cornerRadius ?? appearance.surfaceCornerRadius
        surfaceView.appearance = surfaceAppearance
    }
    
    open func setCustomLayout(customLayout: FloatingPanelLayout) {
        layout = customLayout
    }
}

// MARK: - FloatingPanelMoveStateProtocol

extension MainFloatingPanel: FloatingPanelMoveStateProtocol {
    func move(to: FloatingPanelState, animated: Bool) {
        super.move(to: to, animated: animated)
    }
}

/// Устанавливает свойства текста для OneLineTextView
public protocol FloatingPanelStyle {
    /// Layout для отображения FloatingPanel
    static var layout: FloatingPanelLayout { get }
    /// Делегат FloatingPanel
    static var delegate: FloatingPanelControllerDelegate { get }
}

/// Стандартный FloatingPanel, адаптирующийся под размеры контента со стандартным поведением
struct IntrinsicStyle: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = AdaptiveFloatingPanelLayout()
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelDefaultDelegate()
}

struct SuperviewIntrinsicStyle: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = SuperviewAdaptiveFloatingPanelLayout()
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelDefaultDelegate()
}

struct FullInitialState: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = FullFloatingPanelLayout()
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelDefaultDelegate()
}

struct HalfInitialState: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = HalfFloatingPanelLayout()
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelDefaultDelegate()
}

struct AudioListInitialState: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = AudioListFloatingPanelLayout()
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelDefaultDelegate()
}


/// FloatingPanel c двумя состояниями: на весь экран и на половину экрана.
/// Состояния не могут быть изменены свайпами, только вызовом метода  func move(to: FloatingPanelState, animated: Bool)
/// Начальное состояние на весь экран
struct TwoFixedStatesStyleWithFullInitialState: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = FullAndHalfStateFloatingPanelLayout(initialState: .full)
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelFixedStateDelegate()
}

/// FloatingPanel c двумя состояниями: на весь экран и на половину экрана.
/// Состояния не могут быть изменены свайпами, только вызовом метода  func move(to: FloatingPanelState, animated: Bool)
/// Начальное состояние на полновину экрана
struct TwoFixedStatesStyleWithHalfInitialState: FloatingPanelStyle {
    static var layout: FloatingPanelLayout = FullAndHalfStateFloatingPanelLayout(initialState: .half)
    static var delegate: FloatingPanelControllerDelegate = FloatingPanelFixedStateDelegate()
}

// MARK: - Appearance

private extension Appearance {
    var fullAbsoluteOffset: CGFloat { 1 }
    var fullFractionalInset: CGFloat { 1 }
    var halfFractionalInset: CGFloat { 0.5 }
    var backdropAlpha: CGFloat { 0.5 }
}

/// Layout для FloatingPanel, адаптирующийся под размеры контента
class AdaptiveFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState = .full

    var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .full: FloatingPanelIntrinsicLayoutAnchor(fractionalOffset: .zero, referenceGuide: .superview)
    ]
}

/// Layout для FloatingPanel с двумя состояниями отображения на весь экран и на полэкрана
final class FullFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState = .full

    lazy var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .full: FloatingPanelLayoutAnchor(
            absoluteInset: UIScreen.main.bounds.height - UIViewController.getStatusBarHeight(),
            edge: .bottom,
            referenceGuide: .superview
        )
    ]
    
    func backdropAlpha(for state: FloatingPanelState) -> CGFloat { 1 }
}

/// Layout для FloatingPanel с двумя состояниями отображения на весь экран и на полэкрана
final class HalfFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState = .half

    lazy var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .half: FloatingPanelLayoutAnchor(
            fractionalInset: 0.75,
            edge: .bottom,
            referenceGuide: .safeArea
        )
    ]
    
    func backdropAlpha(for state: FloatingPanelState) -> CGFloat { 0.3 }
}

/// Layout для FloatingPanel с двумя состояниями отображения на весь экран и на полэкрана
final class AudioListFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState = .half

    lazy var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .half: FloatingPanelLayoutAnchor(
            fractionalInset: 0.85,
            edge: .bottom,
            referenceGuide: .safeArea
        )
    ]
    
    func backdropAlpha(for state: FloatingPanelState) -> CGFloat { 0.3 }
}

/// Layout для FloatingPanel от супервью, адаптирующийся под размеры контента
class SuperviewAdaptiveFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState = .full

    lazy var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .full: FloatingPanelLayoutAnchor(
            fractionalInset: appearance.fullFractionalInset,
            edge: .bottom,
            referenceGuide: .safeArea
        )
    ]
}

extension SuperviewAdaptiveFloatingPanelLayout: AppearanceCompatible {}

/// Layout для FloatingPanel с двумя состояниями отображения на весь экран и на полэкрана
final class FullAndHalfStateFloatingPanelLayout: FloatingPanelLayout {
    var position: FloatingPanelPosition = .bottom

    var initialState: FloatingPanelState

    lazy var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
        .full: FloatingPanelLayoutAnchor(
            fractionalInset: appearance.fullFractionalInset,
            edge: .bottom,
            referenceGuide: .safeArea
        ),
        .half: FloatingPanelLayoutAnchor(
            fractionalInset: appearance.halfFractionalInset,
            edge: .bottom,
            referenceGuide: .safeArea
        )
    ]

    init(initialState: FloatingPanelState) {
        self.initialState = initialState
    }

    func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
        switch state {
        case .full, .half:
            return appearance.backdropAlpha
        default:
            return .zero
        }
    }
}

extension FullAndHalfStateFloatingPanelLayout: AppearanceCompatible {}

/// Layout для FloatingPanel от супервью, адаптирующийся под размеры контента, если контент -- таблица
public class SuperviewAdaptiveContentFloatingPanelLayout: FloatingPanelLayout {
    public let position: FloatingPanelPosition = .bottom
    public let initialState: FloatingPanelState = .full

    private unowned var targetGuide: UILayoutGuide

    public init(targetGuide: UILayoutGuide) {
        self.targetGuide = targetGuide
    }

    public var anchors: [FloatingPanelState : FloatingPanelLayoutAnchoring] {
        [
            .full: FloatingPanelAdaptiveLayoutAnchor(
                absoluteOffset: .zero,
                contentLayout: targetGuide,
                referenceGuide: .safeArea
            )
        ]
    }
    
    public func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
        0.5
    }
}


// MARK: - Constants

private extension Constant {
    /// Скорость свайпа, превысив которую, FloatingPanel закроется
    static let swipeVelocity = CGFloat(0.5)
    /// Длинна свайпа, превысив которую, FloatingPanel закроется
    static let swipeDistance = CGFloat(200)
}

/// Delegate для FloatingPanel, позволяющий блокировать перемещение floatingPanel выше нормы текущего состояния
/// а также настраивает удаление floatingPanel по свайпу
class FloatingPanelDefaultDelegate: FloatingPanelControllerDelegate {
    /// Блокирует перемещение floatingPanel выше нормы текущего состояния
    func floatingPanelDidMove(_ fpc: FloatingPanelController) {
        guard fpc.isAttracting == false else { return }
        let location = fpc.surfaceLocation
        let minY = fpc.surfaceLocation(for: fpc.state).y
        let maxY = fpc.surfaceLocation(for: .tip).y
        fpc.surfaceLocation = CGPoint(x: location.x, y: min(max(location.y, minY), maxY))
    }

    /// Удаляет floatingPanel, если свайп вниз был больше swipeDistance или быстрее swipeVelocity
    func floatingPanel(
        _ fpc: FloatingPanelController,
        shouldRemoveAt location: CGPoint,
        with velocity: CGVector
    ) -> Bool {
        location.y > fpc.surfaceLocation(for: fpc.state).y + Constant.swipeDistance ||
            velocity.dy > Constant.swipeVelocity
    }
}

/// Delegate для FloatingPanel, позволяющий блокировать для пользователя изменение состояния floatingPanel переменщением панели
final class FloatingPanelFixedStateDelegate: FloatingPanelDefaultDelegate {
    /// Блокирует изменение fpc.state перетаскиванием
    func floatingPanelWillEndDragging(
        _ fpc: FloatingPanelController,
        withVelocity velocity: CGPoint,
        targetState: UnsafeMutablePointer<FloatingPanelState>
    ) {
        targetState.initialize(to: fpc.state)
    }
}
