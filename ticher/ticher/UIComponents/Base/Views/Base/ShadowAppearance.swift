//
//  ShadowAppearance.swift
//  FKN
//
//  Created by LikoSoft on 15.02.2022.
//

import Foundation

// ShadowAppearance.swift
// Copyright © PJSC Bank Otkritie. All rights reserved.

import UIKit

/// Объект конфигурации тени у `UIView` элементов
struct ShadowAppearance {
    /// Цвет тени
    let color: UIColor
    /// Прозрачность тени
    let alpha: Float
    /// Сдвиг тени
    let offset: CGPoint
    /// Длинна _хвоста_ тени
    let blur: CGFloat
    /// Ширина размытия тени
    let spread: CGFloat

    /// Конструктор
    ///
    /// - Parameters:
    ///     - color: Цвет тени
    ///     - alpha: Прозрачность тени
    ///     - offset: Сдвиг тени
    ///     - blur: Длинна _хвоста_ тени
    ///     - spread: Ширина размытия тени
    init(color: UIColor, alpha: Float, offset: CGPoint, blur: CGFloat, spread: CGFloat) {
        self.color = color
        self.alpha = alpha
        self.offset = offset
        self.blur = blur
        self.spread = spread
    }
}

/// Расширение с заготовленными ShadowAppearance
extension ShadowAppearance {
    // MARK: - Constants

    private enum Constants {
        /// Сдвиг у принятой в проекте по умолчанию тени
        static let defaultShadowOffset: CGPoint = .init(x: 0, y: 6)
        /// Сдвиг у верхней тени
        static let topShadowOffset: CGPoint = .init(x: 0, y: -1)
        /// Сдвиг у нижней тени
        static let bottomShadowOffset: CGPoint = .init(x: 0, y: 3)
        /// Прозрачность у принятой в проекте по умолчанию тени
        static let defaultShadowOpacity: Float = 0.3
        /// Прозрачность у остальных теней
        static let projectShadowOpacity: Float = 0.2
        /// Используемая по умолчанию длинна _хвоста_ тени
        static let projectShadowBlur: CGFloat = 12.0
        /// Базовый цвет всех теней в проекте
        static let projectShadowColor = UIColor.black
    }

    /// Конфигурация для тени, принятой в проекте по-умолчанию
    static let `default` = ShadowAppearance(
        color: Constants.projectShadowColor,
        alpha: Constants.defaultShadowOpacity,
        offset: Constants.defaultShadowOffset,
        blur: Constants.projectShadowBlur,
        spread: .zero
    )

    /// Конфигурация для тени сверху объекта
    static let top = ShadowAppearance(
        color: Constants.projectShadowColor,
        alpha: Constants.projectShadowOpacity,
        offset: Constants.topShadowOffset,
        blur: Constants.projectShadowBlur,
        spread: .zero
    )

    /// Конфигурация для тени снизу объекта
    static let bottom = ShadowAppearance(
        color: Constants.projectShadowColor,
        alpha: Constants.projectShadowOpacity,
        offset: Constants.bottomShadowOffset,
        blur: Constants.projectShadowBlur,
        spread: .zero
    )

    /// Конфигурация для отсутствия тени
    static let none = ShadowAppearance(
        color: .clear,
        alpha: .zero,
        offset: .zero,
        blur: .zero,
        spread: .zero
    )
}
