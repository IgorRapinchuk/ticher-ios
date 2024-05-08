//
//  ButtonStyles.swift
//  FKN
//
//  Created by LikoSoft on 15.02.2022.
//

import UIKit

protocol ShadowButtonStyle: ButtonStyle {}

extension ShadowButtonStyle {
    static var shadowStyle: ShadowStyle? {
        .init(
            appearance:
            .init(
                color: .black,
                alpha: 0.2,
                offset: .init(x: .zero, y: 6),
                blur: 10,
                spread: .zero
            ),
            cornerRadius: 10
        )
    }
}

struct MainButtonStyle: ShadowButtonStyle {
    static var font: UIFont {
        UIFont.systemFont(ofSize: 16, weight: .bold)
    }
    
    static var height: CGFloat? {
        50
    }
    
    static var contentInsets: UIEdgeInsets {
        .init(top: 16, left: 28, bottom: 16, right: 28)
    }
    
    static var textColor: ButtonTextColorStyle {
        .init(
            normalColor: .white,
            highlightedColor: .white,
            disabledColor: .white
        )
    }
    static var cornerRadius: CGFloat? { 25 }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .black,
            highlightedColor: .black.withAlphaComponent(0.8),
            disabledColor: .lightGray
        )
    }
}
