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
    
    private let authorizationNetwork = AuthorizationNetwork()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .violet
        commonInit()
        do {
            sleep(4)
            obtainRefresh()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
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
    
    private func processData(isAuthShow: Bool) {
        if isAuthShow {
            navigationController?.setViewControllers([StartViewController()], animated: true)
        } else {
            showTabBarController()
        }
    }
}

// MARK: - Network

private extension SplashScreenViewController {
    private func obtainRefresh() {
        guard
            let userID = Int(TokenKeychainStorage.userID ?? ""),
            let clientID = TokenKeychainStorage.clientID,
            let refreshToken = TokenKeychainStorage.refreshToken
        else {
            processData(isAuthShow: true)
            return
        }
        showSpinner()
        authorizationNetwork.refresh(
            user: UserDTO(
                userId: userID,
                clientId: clientID,
                accessToken: "",
                refreshToken: refreshToken
            )
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case .success(let user):
                let user = user
                TokenKeychainStorage.accessToken = user.accessToken
                TokenKeychainStorage.refreshToken = user.refreshToken
                TokenKeychainStorage.clientID = user.clientId
                TokenKeychainStorage.userID = "\(user.userId)"
                self?.processData(isAuthShow: false)
            case .failure(let error):
                self?.processData(isAuthShow: true)
            }
        }
    }
}
