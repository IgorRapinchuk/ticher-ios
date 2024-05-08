//
//  KeyboardHelper.swift
//  Prinston
//
//  Created by LikoSoft on 29.12.2020.
//

import UIKit

typealias VoidHandler = () -> Void

final class KeyboardHelper {
    typealias KeyboardHelperCallback = (CGSize, TimeInterval, UIView.AnimationOptions) -> Void

    // MARK: - Private Properties

    private let keyboardHelperCallback: KeyboardHelperCallback
    private var keyboardHidden = true

    // MARK: - Init

    /**
     Инициализатор.

     @param listenerCallback - Блок, возвращающий результат
     */
    init(listenerCallback: @escaping KeyboardHelperCallback) {
        keyboardHelperCallback = listenerCallback
        subscribe()
    }

    deinit {
        unsubscribe()
    }

    // MARK: - Private

    private func subscribe() {
        let defaultCenter = NotificationCenter.default

        defaultCenter.addObserver(
            self,
            selector: #selector(recieveNotification),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        defaultCenter.addObserver(
            self,
            selector: #selector(hideKeyboard),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    private func unsubscribe() {
        let defaultCenter = NotificationCenter.default

        defaultCenter.removeObserver(
            self,
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        defaultCenter.removeObserver(
            self,
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func recieveNotification(notification: NSNotification) {
        keyboardHidden = false

        guard let userInfo = notification.userInfo else { return }

        guard
            let duration = (userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue,
            let keyboardEndFrame = (userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue,
            let animationCurve = (userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.uintValue
        else {
            return
        }

        let options = UIView.AnimationOptions(rawValue: (animationCurve as UInt) << 16)
        keyboardHelperCallback(keyboardEndFrame.size, duration, options)
    }

    @objc private func hideKeyboard(notification: NSNotification) {
        if keyboardHidden { return }

        guard let userInfo = notification.userInfo else { return }

        guard
            let duration = (userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue,
            let animationCurve = (userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.uintValue
        else {
            return
        }

        let options = UIView.AnimationOptions(rawValue: (animationCurve as UInt) << 16)
        keyboardHelperCallback(CGSize.zero, duration, options)

        keyboardHidden = true
    }
}

