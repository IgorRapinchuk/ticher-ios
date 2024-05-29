//
//  SplashScreenViewController.swift
//  FKN
//
//  Created by Евгений Король on 06.10.2022.
//

import UIKit
import Nuke

final class SplashScreenViewController: UIViewController {
    private lazy var backingView = BackingView(
        contentView: contentView,
        errorView: nil,
        emptyView: nil,
        loadingView: nil
    )
    private let contentView = UIView().then { $0.backgroundColor = .violet }
    private let logoImageView = UIImageView(image: UIImage(named: "start"))
        
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .violet
        commonInit()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        processData()
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        view.add {
            backingView
        }
        
        contentView.add {
            logoImageView
        }
    }
    
    private func makeConstraints() {
        backingView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space12)
            $0.bottom.leading.trailing.equalToSuperview()
        }
        logoImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
    }
    
    private func showTabBarController() {
        let viewController = TabBarController()
        navigationController?.setViewControllers([viewController], animated: false)
    }
    
    private func processData() {
        // TODO: - Добавить проверку прошел ли пользовать авторизацию (сделать проверку на токен)
        if true {
            showTabBarController()
        } else {
            navigationController?.setViewControllers([StartViewController()], animated: true)
        }
    }
}
