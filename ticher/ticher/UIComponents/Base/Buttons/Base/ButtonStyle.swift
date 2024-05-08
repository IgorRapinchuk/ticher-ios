//
//  ButtonStyle.swift
//  FKN
//
//  Created by LikoSoft on 15.02.2022.
//

import UIKit


/// Цвета фона для кнопок
struct ButtonBackgroundStyle {
    /// Цвет, когда кнопка находится в состоянии покоя
    var normalColor: UIColor
    /// Цвет, когда кнопка находится в выделенном состоянии
    var highlightedColor: UIColor
    /// Цвет, когда кнопка находится в выключенном состоянии
    var disabledColor: UIColor
    
    init(normalColor: UIColor, highlightedColor: UIColor, disabledColor: UIColor) {
        self.normalColor = normalColor
        self.highlightedColor = highlightedColor
        self.disabledColor = disabledColor
    }
}

/// Цвета текста для кнопок
struct ButtonTextColorStyle {
    /// Цвет, когда кнопка находится в состоянии покоя
    var normalColor: UIColor
    /// Цвет, когда кнопка находится в выделенном состоянии
    var highlightedColor: UIColor
    /// Цвет, когда кнопка находится в выключенном состоянии
    var disabledColor: UIColor
    
    init(normalColor: UIColor, highlightedColor: UIColor, disabledColor: UIColor) {
        self.normalColor = normalColor
        self.highlightedColor = highlightedColor
        self.disabledColor = disabledColor
    }
}

/// Протокол, описывающий необходимый набор значений описывающий стиль кнопки в различных состояниях
protocol ButtonStyle: ViewStyle {
    static var height: CGFloat? { get }
    static var textColor: ButtonTextColorStyle { get }
    static var backgroundStyle: ButtonBackgroundStyle { get }
    static var contentInsets: UIEdgeInsets { get }
    static var font: UIFont { get }
}
