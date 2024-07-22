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
        UIFont(font: FontFamily.Geologica.regular, size: 16)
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
            disabledColor: .black
        )
    }
}

struct GreenButtonStyle: ButtonStyle {
    static var font: UIFont {
        UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    static var height: CGFloat? {
        50
    }
    
    static var contentInsets: UIEdgeInsets {
        .init(top: 16, left: 28, bottom: 16, right: 28)
    }
    
    static var textColor: ButtonTextColorStyle {
        .init(
            normalColor: .darkGray,
            highlightedColor: .darkGray,
            disabledColor: .textDisabledGray
        )
    }
    static var cornerRadius: CGFloat? { 25 }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .customGreen,
            highlightedColor: .customGreen,
            disabledColor: .greenDesabled
        )
    }
}

struct BlackButtonStyle: ButtonStyle {
    static var font: UIFont {
        UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    static var height: CGFloat? {
        50
    }
    
    static var contentInsets: UIEdgeInsets {
        .init(top: 16, left: 28, bottom: 16, right: 28)
    }
    
    static var textColor: ButtonTextColorStyle {
        .init(
            normalColor: .black,
            highlightedColor: .black,
            disabledColor: .black
        )
    }
    static var cornerRadius: CGFloat? { 25 }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .clear,
            highlightedColor: .clear,
            disabledColor: .clear
        )
    }
}

struct VioletButtonStyle: ButtonStyle {
    static var font: UIFont {
        UIFont(font: FontFamily.Geologica.regular, size: 16)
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
            highlightedColor: .bgGray,
            disabledColor: .bgGray
        )
    }
    static var cornerRadius: CGFloat? { 25 }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .violet,
            highlightedColor: .violet,
            disabledColor: .violetDisabled
        )
    }
}

struct VioletBorderButtonStyle: ButtonStyle {
    static var font: UIFont {
        UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    static var height: CGFloat? {
        50
    }
    
    static var contentInsets: UIEdgeInsets {
        .init(top: 16, left: 28, bottom: 16, right: 28)
    }
    
    static var textColor: ButtonTextColorStyle {
        .init(
            normalColor: .black,
            highlightedColor: .black,
            disabledColor: .lightGray
        )
    }
    static var cornerRadius: CGFloat? { 25 }
    static var borderStyle: BorderStyle? { BorderStyle(color: .violet, width: 2) }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .clear,
            highlightedColor: .clear,
            disabledColor: .clear
        )
    }
}

struct ClearButtonStyle: ButtonStyle {
    static var font: UIFont {
        UIFont(font: FontFamily.Geologica.regular, size: 16)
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
    static var borderStyle: BorderStyle? { BorderStyle(color: .white, width: 2) }
    static var backgroundStyle: ButtonBackgroundStyle {
        .init(
            normalColor: .clear,
            highlightedColor: .clear,
            disabledColor: .clear
        )
    }
}
