//
//  Double+UserFriendly.swift
//  FKN
//
//  Created by Евгений Король on 22.06.2022.
//

import Foundation

extension Double {
    var clean: String? {
       return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(self)
    }
    
    var cleanUnwrapped: String {
        return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(self)
    }
}
