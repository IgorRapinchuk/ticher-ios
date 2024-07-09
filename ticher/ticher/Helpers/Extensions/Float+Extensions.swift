//
//  Float+Extensions.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 26.11.23.
//

import Foundation

extension Float {
    var clean: String? {
       return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(format: "%.2f", self)
    }
    
    var cleanUnwrapped: String {
        return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(self)
    }
}
