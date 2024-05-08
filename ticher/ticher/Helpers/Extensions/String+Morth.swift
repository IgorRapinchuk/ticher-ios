//
//  String+Morth.swift
//  Prinston
//
//  Created by LikoSoft on 09.09.2021.
//

import Foundation

// MARK: - Constants

private extension Constant {
    /// Количество слов или окончаний для чисел
    static let casesNumber = 3
}

extension String {
    /**
     Склоняет строки в зависимости от числа

     - parameter number: Число на основе которого нужно сформировать окончание
     - parameter cases:  Массив слов или окончаний для чисел (1, 4, 5), например ['яблоко', 'яблока', 'яблок'], должно быть строго 3
     */
    static func declension(_ number: Int, cases: [String]) -> String? {
        guard
            number >= .zero,
            cases.count == Constant.casesNumber
        else { return nil }

        let numberCases = [2, 0, 1, 1, 1, 2]
        let rightStringIndex = (number % 100 > 4 && number % 100 < 20)
            ? 2
            : numberCases[Swift.min(number % 10, 5)]
        return cases[rightStringIndex]
    }
    
    func stringWithCapitalizedFirstCharacter() -> String {
        guard !isEmpty else { return self }

        let first = String(prefix(1)).capitalized
        let other = String(dropFirst())
        return first + other
    }
    
    func removeSpaces() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: " ", with: "")
    }
}
