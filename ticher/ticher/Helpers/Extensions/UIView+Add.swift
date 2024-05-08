//
//  UIView+Add.swift
//  Prinston
//
//  Created by LikoSoft on 11.01.2021.
//

import UIKit
import Foundation

/// Конструктор функций для добавления дочерних вьюшек в иерархичном виде
@resultBuilder
struct AddViewBuilder {
    static func buildBlock(_ views: UIView...) -> [UIView] { views }

    static func buildBlock(_ views: [UIView]) -> [UIView] { views }

    static func buildBlock(_ view: UIView?) -> [UIView] {
        guard let view = view else { return [] }
        return [view]
    }
}

/// Расширение для добавления дочерних вьюшек в иерархичном виде
extension UIView {
    /// Добавить несколько вьюшек
    /// - Parameter block: Блок, возвращающий массив вьюшек
    @discardableResult
    func add(@AddViewBuilder _ block: () -> ([UIView])) -> UIView {
        if let stackView = self as? UIStackView {
            block().forEach { stackView.addArrangedSubview($0) }
        } else {
            block().forEach { addSubview($0) }
        }
        return self
    }

    /// Добавить массив вьюшек
    /// - Parameter views: Массив вьюшек
    @discardableResult
    func add(_ views: [UIView]) -> UIView {
        if let stackView = self as? UIStackView {
            views.forEach { stackView.addArrangedSubview($0) }
        } else {
            views.forEach { addSubview($0) }
        }
        return self
    }

    /// Добавить одну вьюшку
    /// - Parameter block: Блок, возвращающий вьюшку
    @discardableResult
    func add(@AddViewBuilder _ block: () -> (UIView?)) -> UIView {
        guard let view = block() else { return self }
        if let stackView = self as? UIStackView {
            stackView.addArrangedSubview(view)
        } else {
            addSubview(view)
        }
        return self
    }

    /// Добавить одну вьюшку и добавить к ней констреинты, согласно инсетам
    /// - Parameter insets: Инсеты дочерней вьюшки
    /// - Parameter block: Блок, возвращающий вьюшку
    @discardableResult
    func add(insets: UIEdgeInsets, _ block: () -> (UIView)) -> UIView {
        let view = block()
        add { view }
        view.snp.makeConstraints {
            $0.top.equalToSuperview().inset(insets.top)
            $0.bottom.equalToSuperview().inset(insets.bottom)
            $0.leading.equalToSuperview().inset(insets.left)
            $0.trailing.equalToSuperview().inset(insets.right)
        }
        return self
    }

    /// Вставляет одну вьюшку по индексу
    /// - Parameter index: Индекс вставки вьюшки
    /// - Parameter block: Блок, возвращающий вьюшку
    @discardableResult
    func insert(at index: Int, _ block: () -> (UIView)) -> UIView {
        if let stackView = self as? UIStackView {
            stackView.insertArrangedSubview(block(), at: index)
        } else {
            insertSubview(block(), at: index)
        }
        return self
    }
}
