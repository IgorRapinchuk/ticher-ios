//
//  HitButton.swift
//  FKN
//
//  Created by Евгений Король on 03.07.2023.
//

import UIKit

final class HitButton: UIButton {
    private let insets: UIEdgeInsets
    
    init(insets: UIEdgeInsets) {
        self.insets = insets
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let increasedEdgeInsets = insets
        let increasedArea = bounds.inset(by: increasedEdgeInsets)
        return increasedArea.contains(point)
    }
}
