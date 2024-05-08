//
//  Grid.swift
//  Prinston
//
//  Created by LikoSoft on 03.09.2021.
//

import UIKit

/// Пример UIView:
///
/// В private extension выносятся (в исключительных случаях) кастомные размеры (запрещены дробные, с настороженностью к нечетным)
/// private extension Grid {
///     var space66: CGFloat { 66 }
/// }
///
/// final class MyModuleView: UIView {
///     private lazy var subview = UIView()
///
///     func init() {
///         addSubviews()
///         makeConstraints()
///     }
///
///     private func addSubviews() {
///         addSubview(subview)
///     }
///
///     private func makeConstraints() {
///         subview.snp.makeConstraints { make in
///             make.top.leading.trailing.equalToSuperview().inset(grid.space66)
///             make.height.equalTo(grid.space32)
///         }
///     }
/// }

/// Протокол для основных числовых констант для верстки и определяющий правила по которому верстаются визуальные компоненты
protocol Grid {}

/// Содержит основные базовые числовые константы
extension Grid {
    /// Нулевой отступ
    var zero: CGFloat { .zero }
    /// Тонкая линия
    var pixel: CGFloat { 1 / UIScreen.main.nativeScale }
    /// Отступ для сепаратора
    var space05: CGFloat { 0.5 }
    /// Отступ 1
    var space1: CGFloat { 1 }
    /// Отступ 2
    var space2: CGFloat { 2 }
    /// Отступ 4
    var space4: CGFloat { 4 }
    /// Отступ 4
    var space6: CGFloat { 6 }
    /// Отступ 8
    var space8: CGFloat { 8 }
    /// Отступ 10
    var space10: CGFloat { 10 }
    /// Отступ 12
    var space12: CGFloat { 12 }
    /// Отступ 14
    var space14: CGFloat { 14 }
    /// Отступ 16
    var space16: CGFloat { 16 }
    /// Отступ 20
    var space20: CGFloat { 20 }
    /// Отступ 24
    var space24: CGFloat { 24 }
    var space28: CGFloat { 28 }
    /// Отступ 32
    var space32: CGFloat { 32 }
    /// Отступ 36
    var space36: CGFloat { 36 }
    var space42: CGFloat { 42 }
    /// Отступ 48
    var space48: CGFloat { 48 }
    /// Отступ 72
    var space72: CGFloat { 72 }
}

/// Обертка для Grid совместимых типов
struct GridWrapper<Base>: Grid {
    private let base: Base
    init(_ base: Base) {
        self.base = base
    }
}

/// Протокол описывающий которому должны конформить совместимы с Grid типами
protocol GridCompatible: AnyObject {}

extension GridCompatible {
    /// Предоставляет namespace обертку для Grid совместимых типов.
    var grid: GridWrapper<Self> { GridWrapper(self) }
}

extension UIView: GridCompatible {}
extension UIViewController: GridCompatible {}

#if canImport(SwiftUI)
import SwiftUI

@available(iOS 13.0, *) extension View {
    var grid: GridWrapper<Self> { GridWrapper(self) }
}

#endif
