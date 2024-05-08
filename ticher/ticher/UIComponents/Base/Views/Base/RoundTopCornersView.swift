//
//  RoundTopCornersView.swift
//  Prinston
//
//  Created by LikoSoft on 11.01.2021.
//

import UIKit

/// Класс для отображения вью со скругденными верхними углами.
public class RoundTopCornersView: UIView {
    // MARK: - Fields

    var maskEnabled = true {
        didSet { updateMask() }
    }

    // MARK: - UIView

    override init(frame: CGRect) {
        super.init(frame: frame)
        updateMask()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    open override func awakeFromNib() {
        super.awakeFromNib()
        updateMask()
    }

    open override func layoutSubviews() {
        super.layoutSubviews()
        updateMask()
    }

    // MARK: - Masking

    func updateMask() {
        if !maskEnabled {
            layer.mask = nil
        } else {
            let size = CGSize(width: 6, height: 6)
            let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: [.topLeft, .topRight], cornerRadii: size)
            let layer = CAShapeLayer()
            layer.path = path.cgPath
            self.layer.mask = layer
            self.layer.masksToBounds = true
        }
    }
}
