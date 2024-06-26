//
//  MainSegmentControl.swift
//  FKN
//
//  Created by Евгений Король on 21.12.2022.
//

import UIKit

private extension Appearance {
    var cornerRadius: CGFloat { 10 }
    var selectedImageViewCornerRadius: CGFloat { 21.5 }
}

private extension Grid {
    var space01: CGFloat { 0.1 }
}

final class MainSegmentControl: UISegmentedControl {
    override init(items: [Any]?) {
        super.init(items: items)
        selectedSegmentIndex = .zero
        backgroundColor = .white.withAlphaComponent(0.1)
        layer.backgroundColor = UIColor.white.withAlphaComponent(0.1).cgColor
        selectedSegmentTintColor = .white
        let normalTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white.withAlphaComponent(0.6),
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        setTitleTextAttributes(normalTextAttributes, for:.normal)
        
        let selectedTextAttributes1 = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        setTitleTextAttributes(selectedTextAttributes1, for:.selected)
        fixWhiteBackground()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = appearance.cornerRadius
        
        guard let selectedSegment = subviews[numberOfSegments] as? UIImageView else {
            return
        }
        
        selectedSegment.image = nil
        selectedSegment.backgroundColor = .white
        selectedSegment.layer.removeAnimation(forKey: "SelectionBounds")
        selectedSegment.layer.cornerRadius = appearance.cornerRadius - layer.borderWidth
        selectedSegment.bounds = CGRect(origin: .zero, size: CGSize(
            width: selectedSegment.bounds.width,
            height: bounds.height - layer.borderWidth * 2
        ))
        
        let normalTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white.withAlphaComponent(0.6),
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        setTitleTextAttributes(normalTextAttributes, for:.normal)
        
        let selectedTextAttributes1 = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        setTitleTextAttributes(selectedTextAttributes1, for:.selected)
    }
}
