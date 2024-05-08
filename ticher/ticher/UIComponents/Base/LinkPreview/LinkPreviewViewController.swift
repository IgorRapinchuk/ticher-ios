//
//  LinkPreviewViewController.swift
//  FKN
//
//  Created by Евгений Король on 20.02.2023.
//

import Foundation
import UIKit
import WebKit

// MARK: - Appearance

private extension Appearance {
    var centerMultiplier: CGFloat { 0.8 }
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .black,
            barTintColor: .white,
            textColor: .black,
            isTranslucent: false,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

// MARK: - LinkPreviewViewController

/// View Controller который отображает в web view переданную ссылку
/// также уже реализованна возможность шаринга ссылки, которую отображает контроллер
/// и добавлена кнопка закрытия, которая вызывает dismis
final class LinkPreviewViewController: UIViewController {
    private let urlRequest: URLRequest
    private lazy var webView = WKWebView()
    private var closeHandler: VoidBlock?
    private var isPresented = true
    private var isShowError = false
    private var isShowActivity = false
    private lazy var errorView = EmptyView().then {
        $0.configure(with: EmptyView.makeErrorViewModel(errorText: "Не удалось загрузить страницу"))
    }
    private var navigationTitle: String = ""

    init(
        url: URL,
        title: String,
        isShowShare: Bool = true,
        isShowLinkInSafari: Bool = false,
        isPresented: Bool = true,
        isShowError: Bool = false,
        isShowActivity: Bool = false,
        closeHandler: VoidBlock? = nil
    ) {
        urlRequest = URLRequest(url: url)
        navigationTitle = title
        self.closeHandler = closeHandler
        self.isPresented = isPresented
        self.isShowError = isShowError
        self.isShowActivity = isShowActivity
        super.init(nibName: nil, bundle: nil)
        guard isShowLinkInSafari else { return }
        webView.navigationDelegate = self
        guard isShowActivity else { return }
        showSpinner()
    }

    public init(urlRequest: URLRequest, title: String) {
        self.urlRequest = urlRequest
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable) required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func loadView() {
        view = webView
        addSubviews()
    }

    override public func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
    }

    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        title = navigationTitle
        webView.load(urlRequest)
        updateNavgationAppearance()
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    private func addSubviews() {
        guard isShowError else { return }
        view.add { errorView }
        errorView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().multipliedBy(appearance.centerMultiplier)
        }
    }

    private func updateNavgationAppearance() {
        setNavigationBarTint(
            with: appearance.navigationBarConfiguration,
            coordinatedTransition: false
        )
    }

    @objc private func close() {
        navigationController?.popViewController(animated: true)
        closeHandler?()
    }

    @objc private func share() {
        guard let url = urlRequest.url else { return }
        let activityViewController = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        present(activityViewController, animated: true, completion: nil)
    }
}

// MARK: - WKNavigationDelegate

extension LinkPreviewViewController: WKNavigationDelegate {
    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        hideSpinner()
    }

    public func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        errorView.isHidden = false
        hideSpinner()
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        errorView.isHidden = false
        hideSpinner()
    }
}

// MARK: - IconTitleDescriptionButtonErrorPartRespondable

extension LinkPreviewViewController: EmptyViewDelegate {
    func onRetryTapped(type: EmptyView.ViewType) {
        errorView.isHidden = true
        webView.load(urlRequest)
        guard isShowActivity else { return }
        showSpinner()
    }
}
