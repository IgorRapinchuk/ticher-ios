//
//  NSMutableAttributedString.swift
//  Prinston
//
//  Created by LikoSoft on 23.12.2020.
//

import Foundation
import UIKit

extension NSMutableAttributedString {
    func setColor(color: UIColor, forText stringValue: String) {
        let range: NSRange = mutableString.range(of: stringValue, options: .caseInsensitive)
        addAttribute(NSAttributedString.Key.foregroundColor, value: color, range: range)
    }
}
