//
//  UIResponder+KeyboardCache.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 5.03.24.
//

import Foundation
import UIKit

extension UIResponder {
    static private var hasAlreadyCachedKeyboard = false
    
    func cacheKeyboard() {
        cacheKeyboard(onNextRunLoop: false)
    }
    
    private func cacheKeyboard(onNextRunLoop: Bool) {
        if !UIResponder.hasAlreadyCachedKeyboard {
            UIResponder.hasAlreadyCachedKeyboard = true
            
            if onNextRunLoop {
                DispatchQueue.main.asyncAfter(deadline: .now()) {
                    self.cache()
                }
            } else {
                cache()
            }
        }
    }
    
    private func cache() {
        let textField = UITextField()
        UIApplication.shared.windows.last?.addSubview(textField)
        textField.becomeFirstResponder()
        textField.resignFirstResponder()
        textField.removeFromSuperview()
    }
}
