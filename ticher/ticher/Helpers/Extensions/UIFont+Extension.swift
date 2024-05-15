//
//  Font+Extension.swift
//  ticher
//
//  Created by Игорь(англ) on 10.05.24.
//

import UIKit
import Foundation

enum FontFamily {
  enum Geologica {
    static let medium = FontConvertible(name: "Geologica-Medium", family: "Geologica", path: "Geologica-Medium.ttf")
    static let semibold = FontConvertible(name: "Geologica-Semibold", family: "Geologica", path: "Geologica-Semibold.ttf")
    static let regular = FontConvertible(name: "Geologica-Regular", family: "Geologica", path: "Geologica-Regular.ttf")
  }

}

// MARK: - Implementation Details

internal struct FontConvertible {
  internal let name: String
  internal let family: String
  internal let path: String

  internal func font(size: CGFloat) -> UIFont! {
      return UIFont(font: self, size: size)
  }

  internal func register() {
    // swiftlint:disable:next conditional_returns_on_newline
    guard let url = url else { return }
    CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
  }

  fileprivate var url: URL? {
    let bundle = Bundle(for: BundleToken.self)
    return bundle.url(forResource: path, withExtension: nil)
  }
}

internal extension UIFont {
  convenience init!(font: FontConvertible, size: CGFloat) {
    #if os(iOS) || os(tvOS) || os(watchOS)
    if !UIFont.fontNames(forFamilyName: font.family).contains(font.name) {
      font.register()
    }
    #elseif os(OSX)
    if let url = font.url, CTFontManagerGetScopeForURL(url as CFURL) == .none {
      font.register()
    }
    #endif

    self.init(name: font.name, size: size)
  }
}

private final class BundleToken {}
