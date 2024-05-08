//
//  UIResponder+Extensions.swift
//  Prinston
//
//  Created by LikoSoft on 10.01.2021.
//

import UIKit

/// Расширения для поиска респондера по конкретному типу
extension UIResponder {
    /// Первый респондер в responder chain реализующий данный протокол
    func firstResponder<T>(of type: T.Type) -> T? {
        if let responder = self as? T {
            return responder
        } else {
            guard let next = self.next else { return nil }
            return next.firstResponder(of: type)
        }
    }
}
