// RefreshControl.swift
// Copyright © LLC DIGITAL ADVANCE. All rights reserved.
// Any copying of the code and its use for any purpose in other software is prohibited

import UIKit

/// Кастомный контрол обновления
final class RefreshControl: UIRefreshControl {
    // MARK: - Private Properties

    private var activityIndicator: NVActivityIndicatorView?

    // MARK: - UIRefreshControl

    override func beginRefreshing() {
        super.beginRefreshing()
        activityIndicator?.startAnimating()
    }

    override func endRefreshing() {
        super.endRefreshing()
        activityIndicator?.stopAnimating()
    }

    // MARK: - Public Methods

    class func create(for scrollView: UIScrollView) -> RefreshControl {
        let refreshControl = RefreshControl()
        refreshControl.translatesAutoresizingMaskIntoConstraints = false

        scrollView.addSubview(refreshControl)

        NSLayoutConstraint.activate([
            refreshControl.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            refreshControl.heightAnchor.constraint(equalToConstant: 40),
            refreshControl.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: -60)
        ])

        refreshControl.setupActivityIndicator()
        return refreshControl
    }

    // MARK: - Public Methods

    func setCustomColor(_ color: UIColor) {
        activityIndicator?.color = color
    }

    func setColor(forStatusBarStyle statusBarStyle: UIStatusBarStyle) {
        switch statusBarStyle {
        case .default, .blackOpaque:
            activityIndicator?.color = .lightGray
        case .lightContent:
            activityIndicator?.color = .lightGray
        default:
            activityIndicator?.color = .lightGray
        }
    }

    // MARK: - Private Methods

    private func setupActivityIndicator() {
        guard let refreshContainer = subviews.first else {
            return
        }

        refreshContainer.subviews.forEach { $0.isHidden = true }

        let activityIndicator = NVActivityIndicatorView(frame: CGRect.zero, type: .ballClipRotate, color: .lightGray)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        self.activityIndicator = activityIndicator
        refreshContainer.addSubview(activityIndicator)

        let activityIndicatorConstraints = [
            activityIndicator.widthAnchor.constraint(equalToConstant: 40),
            activityIndicator.heightAnchor.constraint(equalToConstant: 40),
            activityIndicator.centerXAnchor.constraint(equalTo: refreshContainer.centerXAnchor),
            activityIndicator.bottomAnchor.constraint(equalTo: refreshContainer.bottomAnchor)
        ]
        NSLayoutConstraint.activate(activityIndicatorConstraints)
    }
}
