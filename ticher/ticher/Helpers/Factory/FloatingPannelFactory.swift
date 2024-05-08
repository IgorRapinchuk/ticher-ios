//
//  FloatingPannelFactory.swift
//  Prinston
//
//  Created by LikoSoft on 08.09.2021.
//

import FloatingPanel

// MARK: - Constants

private extension Constant {
    static var surfaceCornerRadius: CGFloat { 8 }
}

/// Фабрика для создания FloatingPanel
class FloatingPanelFactory {
    func make(
        delegate: FloatingPanelControllerDelegate = ContainerFloatingPanelDelegate(),
        layout: FloatingPanelLayout = ContainerFloatingPanelDelegate.ContainerFloatingPanelLayout(),
        contentViewController: UIViewController
    ) -> FloatingPanelController {
        let floatingPanel = FloatingPanelController(delegate: delegate)
        floatingPanel.layout = layout
        floatingPanel.surfaceView.grabberHandle.isHidden = false
        floatingPanel.isRemovalInteractionEnabled = true
        
        let surfaceAppearance = SurfaceAppearance()
        surfaceAppearance.backgroundColor = .white
        surfaceAppearance.cornerRadius = Constant.surfaceCornerRadius
        floatingPanel.surfaceView.appearance = surfaceAppearance

        floatingPanel.set(contentViewController: contentViewController)
        return floatingPanel
    }
}

//final class ContainerFloatingPanelDelegate: FloatingPanelControllerDelegate {
//    class ContainerFloatingPanelLayout: FloatingPanelLayout {
//        var position: FloatingPanelPosition = .bottom
//
//        var initialState: FloatingPanelState = .full
//
//        var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
//            .full: FloatingPanelIntrinsicLayoutAnchor(absoluteOffset: .zero, referenceGuide: .safeArea)
//        ]
//    }
//}

final class ContainerFloatingPanelDelegate: FloatingPanelControllerDelegate {
    class ContainerFloatingPanelLayout: FloatingPanelLayout {
        var position: FloatingPanelPosition = .bottom

        var initialState: FloatingPanelState = .half

        var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
            .full: FloatingPanelLayoutAnchor(absoluteInset: 0.0, edge: .top, referenceGuide: .safeArea),
            .lastQuart: FloatingPanelLayoutAnchor(fractionalInset: 0.75, edge: .bottom, referenceGuide: .safeArea),
            .half: FloatingPanelLayoutAnchor(fractionalInset: 0.5, edge: .bottom, referenceGuide: .safeArea)
        ]
        
        func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
            return 0.5
        }
    }
}

final class ContainerChangeBodyFloatingPanelDelegate: FloatingPanelControllerDelegate {
    class ContainerFloatingPanelLayout: FloatingPanelLayout {
        var position: FloatingPanelPosition = .bottom

        var initialState: FloatingPanelState = .full

        var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
            .full: FloatingPanelLayoutAnchor(absoluteInset: 8, edge: .top, referenceGuide: .safeArea),
        ]
        
        func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
            return 0.8
        }
    }
}

final class ContainerFoodInfoFloatingPanelDelegate: FloatingPanelControllerDelegate {
    class ContainerFloatingPanelLayout: FloatingPanelLayout {
        var position: FloatingPanelPosition = .bottom

        var initialState: FloatingPanelState = .full

        var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
            .full: FloatingPanelLayoutAnchor(absoluteInset: 8, edge: .top, referenceGuide: .safeArea),
        ]
        
        func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
            return 0.8
        }
    }
}

final class ContainerTrainingInfoFloatingPanelDelegate: FloatingPanelControllerDelegate {
    class ContainerFloatingPanelLayout: FloatingPanelLayout {
        var position: FloatingPanelPosition = .bottom

        var initialState: FloatingPanelState = .full

        var anchors: [FloatingPanelState: FloatingPanelLayoutAnchoring] = [
            .full: FloatingPanelLayoutAnchor(absoluteInset: 8, edge: .top, referenceGuide: .safeArea),
        ]
        
        func backdropAlpha(for state: FloatingPanelState) -> CGFloat {
            return 0.8
        }
    }
}

extension FloatingPanelState {
    static let lastQuart: FloatingPanelState = FloatingPanelState(rawValue: "lastQuart", order: 750)
    static let firstQuart: FloatingPanelState = FloatingPanelState(rawValue: "firstQuart", order: 250)
}
