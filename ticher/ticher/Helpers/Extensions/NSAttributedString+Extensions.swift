//
//  NSAttributedString+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 03.01.2023.
//

import Foundation

// Дорбавляет новую расширяемую структуру, которая описывает название действия которое присваеватся в атрибуте
/// `NSAttributedString.Key.internalAction`
public extension NSAttributedString {
    struct ActionName: Hashable, Equatable, RawRepresentable {
        public var rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }

    func addAction(_ actionName: ActionName, forText text: String) -> NSAttributedString {
        let mutableString = NSMutableAttributedString(attributedString: self)
        guard let range = string.range(of: text) else { return self }
        mutableString.addAttribute(.internalAction, value: actionName, range: NSRange(range, in: string))
        return NSAttributedString(attributedString: mutableString)
    }

    func addActionToEnd(_ actionName: ActionName, forText text: String, with actionText: String) -> NSAttributedString {
        let regex = try? NSRegularExpression(pattern: actionText, options: [.caseInsensitive])
        let items = regex?.matches(in: text, options: [], range: NSRange(location: 0, length: text.count)) ?? []
        let ranges: [NSRange] = items.map { $0.range }
        let mutableString = NSMutableAttributedString(attributedString: self)
        guard let range = ranges.last else { return self }
        mutableString.addAttribute(.internalAction, value: actionName, range: range)
        return NSAttributedString(attributedString: mutableString)
    }
}

/// Расширяет `NSAttributedString.Key`
public extension NSAttributedString.Key {
    /// Новый ключ атрибута для `NSAttributedString`, в значении хранится экземляр
    /// `NSAttributedString.ActionName`, описывающий действие внутри приложения по нажатию на текст
    static let internalAction = NSAttributedString.Key("ru.Application.attribute.key.action")
}
