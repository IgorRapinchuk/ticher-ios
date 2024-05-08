//
//  Appearance.swift
//  Prinston
//
//  Created by LikoSoft on 21.12.2020.
//

import UIKit

/// Протокол для основных числовых констант для верстки, содержащей цвета, альфы и прочее
protocol Appearance {}

/// Содержит основные базовые числовые константы
extension Appearance {
    /// Нулевое значение
    var zero: Int { 0 }
    /// Максимальное значение процента (alpha, scale и т.д.)
    var maxPercent: CGFloat { 1 }
    /// Базовая длительность анимаций
    var defaultAnimationDuration: TimeInterval { 0.3 }
}

/// Обертка для Appearance совместимых типов
struct AppearanceWrapper<Base>: Appearance {
    private let base: Base
    init(_ base: Base) {
        self.base = base
    }
}

/// Протокол, который должны конформить совместимые с Appearance типы
protocol AppearanceCompatible: AnyObject {}

extension AppearanceCompatible {
    /// Предоставляет namespace обертку для Appearance совместимых типов
    var appearance: AppearanceWrapper<Self> { AppearanceWrapper(self) }
}

extension UIView: AppearanceCompatible {}
extension UIViewController: AppearanceCompatible {}
