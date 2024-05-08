//
//  Configurable.swift
//  Prinston
//
//  Created by LikoSoft on 21.12.2020.
//

import UIKit

/// Небезопасный протокол пригодится для generic collection/table data source
protocol UnsafeConfigurable {
    func _configure(with viewModel: Any)
}

/// Протокол для описания UIComponent'a, который указывает ассоцированный с ним
/// тип ViewModel и имеет метод для конфигурации с экземпляром ViewModel
/// - Note
///
///  Пример использования:
///
/// ```
/// extension SomeView: Configurable {
///    struct ViewModel {
///      let value: String
///    }
///
///    func configure(with viewModel: ViewModel) {
///       valueLabel.text = viewModel.value
///    }
/// }
/// ```
protocol Configurable: UnsafeConfigurable {
    associatedtype ViewModel
    /// Конфигурирует view с экземпляром ассоцированного типа ViewModel
    /// - Parameter viewModel: Экземпляр ViewModel содержащий данные
    /// необходимые для отображения view
    func configure(with viewModel: ViewModel)
}

/// Дефолтная реализация
extension Configurable {
    func _configure(with viewModel: Any) {
        if let concreteViewModel = viewModel as? ViewModel {
            configure(with: concreteViewModel)
        } else {
            assertionFailure(
                """
                    Invalid ViewModel type,
                    expect \(String(reflecting: ViewModel.self))
                    got: \(String(reflecting: viewModel.self))
                """
            )
        }
    }
}

protocol ViewConfigurable: Configurable, UIView {}
