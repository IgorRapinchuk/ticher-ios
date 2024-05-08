//
//  Weak.swift
//  Prinston
//
//  Created by LikoSoft on 07.04.2021.
//

import Foundation

/// Контейнер для хранения слабой ссылки на объект
///
/// Этот класс основывается на статье https://www.swiftbysundell.com/articles/combining-value-and-reference-types-in-swift/
/// но добавляет немного другой init, чтобы избежать проблемы с двойным опционалом, он появлялся если в init передавался Optional объект
struct Weak<Object> {
    typealias ObjectProvider = () -> Object?
    var object: Object? { provider?() }
    private let provider: ObjectProvider?

    init(_ object: Object?) {
        let reference = object as AnyObject

        provider = { [weak reference] in
            reference as? Object
        }
    }
}
