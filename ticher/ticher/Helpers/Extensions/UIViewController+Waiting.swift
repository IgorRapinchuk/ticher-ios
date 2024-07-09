//
//  UIViewController+Waiting.swift
//  Prinston
//
//  Created by LikoSoft on 09.04.2021.
//

import Foundation
import UIKit
import MBProgressHUD

// MARK: - WAITING

protocol Waiting {
    func showSpinner()
    func showSpinnerOnView(_ view: UIView)
    func hideSpinner()
    func hideSpinerForView(_ view: UIView)
}

extension UIViewController: Waiting {
    func showSpinner() {
        DispatchQueue.main.async {
            let _ = MBProgressHUD.showAdded(to: self.view, animated: true)
        }
    }
    
    func showSpinnerOnView(_ view: UIView) {
        DispatchQueue.main.async {
            let _ = MBProgressHUD.showAdded(to: view, animated: true)
        }
    }
    
    func hideSpinner() {
        DispatchQueue.main.async {
            MBProgressHUD.hide(for: self.view, animated: true)
        }
    }
    
    func hideSpinerForView(_ view: UIView) {
        DispatchQueue.main.async {
            MBProgressHUD.hide(for: view, animated: true)
        }
    }
            
    /*!
     * Title with message and 'Done' button
     */
    func alert(_ title: String? = "Ошибка", message: String?) {
        alert(title, message: message, cancel: nil, buttons: nil, completion: nil)
    }
    
    func alert(error: Error, title: String? = "Ошибка") {
        alert(title, message: (error as? MainError)?.message?.details?.name?.first ??
                              (error as? MainError)?.message?.text ??
                               error.userFriendlyMessage
        )
    }
    
    /*!
     * Title with message, 'Done' button and completion block
     */
    func alert(_ title: String?, message: String?, completion: (() -> Void)?) {
        alert(title, message: message, cancel: nil, buttons: nil, completion: { _ in
            if completion != nil {
                completion!()
            }
        })
    }
    
    /*!
     * Title with message and button title
     */
    func alert(_ title: String?, message: String?, cancel: String?) {
        alert(title, message: message, cancel: cancel, buttons: nil, completion: nil)
    }
    
    /*!
     * Title with message, cancel button title and completion block
     */
    func alert(_ title: String?, message: String?, cancel: String?, completion: (() -> Void)?) {
        alert(title, message: message, cancel: cancel, buttons: nil, completion: { _ in
            if completion != nil {
                completion!()
            }
        })
    }
    
    /*!
     * Title with message, cancel button title, others buttons titles array and completion block
     */
    func alert(_ title: String?, message: String?, cancel: String?, buttons: [String]?, completion: ((UIAlertAction) -> Void)?) {
        let alert: UIAlertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        var cancelTitle: String = NSLocalizedString("Понятно", comment:"")
        if cancel != nil {
            cancelTitle = cancel!
        }
        let action: UIAlertAction = UIAlertAction(title: cancelTitle, style: .cancel, handler: nil)
        alert.addAction(action)
        
        if buttons != nil {
            for buttonTitle in buttons! {
                let action: UIAlertAction = UIAlertAction(title: buttonTitle, style: .default, handler: { (alertAction) in
                    if completion != nil {
                        completion!(alertAction)
                    }
                })
                alert.addAction(action)
            }
        }
        
        present(alert, animated: true, completion: nil)
    }
    
    /// Without built-in Cancel
    func alert(_ title: String?, message: String?, buttons: [String]?, completion: ((UIAlertAction) -> Void)?) {
        let alert: UIAlertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        if buttons != nil {
            for buttonTitle in buttons! {
                let action: UIAlertAction = UIAlertAction(title: buttonTitle, style: .default, handler: { (alertAction) in
                    if completion != nil {
                        completion!(alertAction)
                    }
                })
                alert.addAction(action)
            }
        }
        
        present(alert, animated: true, completion: nil)
    }
}


// MARK: - CustomNavController

protocol CurrentNavController {
    var currentNavController: UINavigationController? { get }
}

extension UIViewController: CurrentNavController {
    var currentNavController: UINavigationController? {
        return navigationController
    }
}
