//
//  String+Numbers.swift
//  FKN
//
//  Created by Евгений Король on 17.10.2022.
//

import Foundation

extension String {
    var cleanDouble: String? {
        return Double(self)?.clean ?? self
    }
}
