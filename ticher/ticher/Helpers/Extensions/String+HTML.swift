//
//  String+HTML.swift
//  FKN
//
//  Created by Евгений Король on 19.05.2022.
//

import Foundation
import UIKit

extension String {
    func htmlToAttributedString(font: UIFont, alignment: NSTextAlignment? = nil, isNewLineNeeded: Bool = true) -> NSAttributedString? {        
        let modifiedFont = String(format:"<span style=\"font-family: '-apple-system', 'SanFrancisco'; font-size: \(font.pointSize)\">%@</span>", self)
        guard let data = modifiedFont.data(using: .utf8) else { return nil }
        do {
            let attributedString = try NSMutableAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
            )
            if let alignment = alignment {
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.lineSpacing = 2
                paragraphStyle.alignment = alignment
                paragraphStyle.lineBreakMode = .byTruncatingTail
                attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSMakeRange(0, attributedString.length))
            }
            return attributedString
        } catch {
            return nil
        }
    }
    
    static func fromHTMLAsync(_ html: String, font: UIFont, alignment: NSTextAlignment? = nil, completion: @escaping (NSAttributedString?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let modifiedFont = String(format:"<span style=\"font-family: '-apple-system', 'SanFrancisco'; font-size: \(font.pointSize)\">%@</span>", html)
            guard let data = modifiedFont.data(using: String.Encoding.unicode, allowLossyConversion: true) else { return }
            let result = try? NSMutableAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil
            )
            if let alignment = alignment {
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.lineSpacing = 2
                paragraphStyle.alignment = alignment
                paragraphStyle.lineBreakMode = .byTruncatingTail
                result?.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSMakeRange(0, result?.length ?? .zero))
            }

            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
    
}
