//
//  UIBarButtonItem.swift
//  FKN
//
//  Created by Евгений Король on 23.12.2022.
//

import UIKit

extension UIBarButtonItem {
    func setEnabled() {
        isEnabled = false
        isEnabled = true
    }
    
    func setDisabled() {
        isEnabled = true
        isEnabled = false
    }
}
