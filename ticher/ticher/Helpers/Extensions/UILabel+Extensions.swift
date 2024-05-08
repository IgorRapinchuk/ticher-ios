//
//  UILabel+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 23.10.2022.
//

import UIKit

extension String {
    func makeMaxNumberOfLines(maxWidth: CGFloat, font: UIFont) -> Int {
        let maxSize = CGSize(width: maxWidth, height: CGFloat(MAXFLOAT))
        let text = self as NSString
        let textHeight = text.boundingRect(with: maxSize, options: .usesLineFragmentOrigin, attributes: [.font: font as Any], context: nil).height
        let lineHeight = font.lineHeight
        return Int(ceil(textHeight / lineHeight))
    }
}
