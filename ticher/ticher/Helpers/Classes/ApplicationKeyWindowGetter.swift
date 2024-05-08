//
//  ApplicationKeyWindowGetter.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 18.01.24.
//

import Foundation
import UIKit

final class ApplicationKeyWindowGetter: KeyWindowGetterProtocol {
    func getWindows() -> [UIWindow] {
        UIApplication.shared.windows
    }
}
