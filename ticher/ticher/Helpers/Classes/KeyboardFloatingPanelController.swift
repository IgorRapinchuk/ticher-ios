//
//  KeyboardFloatingPanelController.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 23.11.23.
//

import Foundation
import FloatingPanel

// MARK: - Constants

private extension Grid {
    var space45: CGFloat { 45 }
    var space3: CGFloat { 3 }
}

/// Модалка для работы с клавиатурой
final class KeyboardFloatingPanelController: FloatingPanelController {
    public init() {
        super.init(delegate: nil)
        delegate = FullInitialState.delegate
        layout = KeyboardFloatingLayout()
        surfaceView.grabberHandleSize = CGSize(width: grid.space45, height: grid.space3)
        surfaceView.grabberHandle.isHidden = false
        isRemovalInteractionEnabled = true
        backdropView.dismissalTapGestureRecognizer.isEnabled = true
        let surfaceAppearance = SurfaceAppearance()
        surfaceAppearance.cornerRadius = grid.space16
        surfaceView.appearance = surfaceAppearance
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updateHeight(height: CGFloat) {
        let panelLayout = KeyboardFloatingLayout()
        panelLayout.updateState(height: height)
        layout = panelLayout
        UIView.animate(withDuration: 0.3) {
            self.invalidateLayout()
        }
    }
}

class KeyboardFloatingLayout: FloatingPanelLayout {
    public var position: FloatingPanelPosition = .bottom
    public var initialState: FloatingPanelState = .full
    
    func updateState(height: CGFloat) {
        anchors[.full] = FloatingPanelLayoutAnchor(absoluteInset: height, edge: .bottom, referenceGuide: .superview)
    }

    var anchors: [FloatingPanelState : FloatingPanelLayoutAnchoring] = [
        .full: FloatingPanelIntrinsicLayoutAnchor(absoluteOffset: .zero)
    ]
}

// MARK: - FloatingPanelMoveStateProtocol

extension KeyboardFloatingPanelController: FloatingPanelMoveStateProtocol {
    func move(to: FloatingPanelState, animated: Bool) {
        super.move(to: to, animated: animated)
    }
}
