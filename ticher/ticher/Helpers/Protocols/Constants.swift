//
//  Constants.swift
//  Prinston
//
//  Created by LikoSoft on 21.12.2020.
//

import Foundation

import UIKit

/// Протокол для основных числовых констант для верстки, содержащей цвета, альфы и прочее
protocol Constants {}

/// Содержит основные базовые числовые константы
extension Constants {
    /// Нулевое значение
    var zero: Int { 0 }
    /// Максимальное значение процента (alpha, scale и т.д.)
    var maxPercent: CGFloat { 1 }
    /// Базовая длительность анимаций
    var defaultAnimationDuration: TimeInterval { 0.3 }
}

/// Обертка для Constants совместимых типов
struct ConstantsWrapper<Base>: Constants {
    private let base: Base
    init(_ base: Base) {
        self.base = base
    }
}

/// Протокол, который должны конформить совместимые с Constants типы
protocol ConstantsCompatible: AnyObject {}

extension ConstantsCompatible {
    /// Предоставляет namespace обертку для Constants совместимых типов
    var constants: ConstantsWrapper<Self> { ConstantsWrapper(self) }
}

extension UIView: ConstantsCompatible {}
extension UIViewController: ConstantsCompatible {}
