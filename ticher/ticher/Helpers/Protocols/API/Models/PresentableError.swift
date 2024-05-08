//
//  PresentableError.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Foundation

final class PresentableError: Error {
    private(set) var title: String
    private(set) var message: String
    private(set) var code: Int?

    convenience init() {
        self.init(title: "Ошибка!", message: "Что-то пошло не так!")
    }

    convenience init(message: String, code: Int? = nil) {
        self.init(title: "Ошибка!", message: message, code: code)
    }

    init(title: String, message: String, code: Int? = nil) {
        self.message = message
        self.title = title
        self.code = code
    }
}
