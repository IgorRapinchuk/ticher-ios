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
    static let h0 = UIFont(font: FontConvertible(name: "Geologica-Medium", family: "Geologica", path: "Geologica-Medium.ttf"), size: 28)
    static let h1 = UIFont(font: FontConvertible(name: "Geologica-Bold", family: "Geologica", path: "Geologica-Bold.ttf"), size: 24)
    static let h2 = UIFont(font: FontConvertible(name: "Geologica-Bold", family: "Geologica", path: "Geologica-Bold.ttf"), size: 22)
    static let h3 = UIFont(font: FontConvertible(name: "Geologica-Bold", family: "Geologica", path: "Geologica-Bold.ttf"), size: 20)
    static let body = UIFont(font: FontConvertible(name: "Geologica-ExtraLight", family: "Geologica", path: "Geologica-ExtraLight.ttf"), size: 16)
    static let body15 = UIFont(font: FontConvertible(name: "Geologica-ExtraLight", family: "Geologica", path: "Geologica-ExtraLight.ttf"), size: 15)
    static let mini = UIFont(font: FontConvertible(name: "Geologica-Medium", family: "Geologica", path: "Geologica-Medium.ttf"), size: 13)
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
