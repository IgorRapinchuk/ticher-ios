//
//  ImpassableWindow.swift
//  FKN
//
//  Created by Евгений Король on 08.12.2022.
//

import UIKit

final class ImpassableWindow: UIWindow {
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        super.hitTest(point, with: event) ?? self
    }
}
