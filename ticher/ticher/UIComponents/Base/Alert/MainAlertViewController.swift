//
//  MainAlertViewController.swift
//  FKN
//
//  Created by likosoft on 11.05.22.
//

import Foundation
import UIKit

private extension Grid {
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

protocol MainAlertViewControllerDelegate: AnyObject {
    func onLeftButtonTapped()
    func onRightButtonTapped()
}

final class MainAlertViewController: UIViewController {
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space24
    }
    
    private let titleLabel = UILabel().then {
        $0.textColor = .black
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.textAlignment = .center
        $0.numberOfLines = .zero
    }
    
    private let descriptionLabel = UILabel().then {
        $0.textColor = .black
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.textAlignment = .center
        $0.numberOfLines = .zero
    }
    
    private lazy var leftButton = UIButton().then {
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.setTitleColor(.lightGray, for: .normal)
        $0.addTarget(self, action: #selector(onLeftButtonTapped), for: .touchUpInside)
    }
    private lazy var rightButton = UIButton().then {
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.setTitleColor(.violet, for: .normal)
        $0.addTarget(self, action: #selector(onRightButtonTapped), for: .touchUpInside)
    }
    
    private var verticalDividerView = UIView().then {
        $0.backgroundColor = .lightGray
    }
    
    private var horizontalDividerView = UIView().then {
        $0.backgroundColor = .lightGray
    }
    
    private lazy var buttonStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
    }
    
    weak var delegate: MainAlertViewControllerDelegate?
    private var id: Int?
    private var additionalValue: Int?
    private var value: Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        commonInit()
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        view.backgroundColor = .black.withAlphaComponent(grid.space05)
    }
    
    private func addSubviews() {
        view.add {
            contentView.add {
                titleLabel
                descriptionLabel
                horizontalDividerView
                buttonStackView.add {
                    leftButton
                    rightButton
                }
                verticalDividerView
            }
        }
    }
    
    private func makeConstraints() {
        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(UIScreen.main.bounds.width * 0.75)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        horizontalDividerView.snp.makeConstraints { make in
            make.top.equalTo(descriptionLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(grid.space05)
        }
        
        buttonStackView.snp.makeConstraints { make in
            make.top.equalTo(horizontalDividerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(grid.space60)
        }
        
        verticalDividerView.snp.makeConstraints { make in
            make.top.equalTo(horizontalDividerView.snp.bottom)
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(grid.space05)
        }
    }
    
    @objc private func onLeftButtonTapped() {
        delegate?.onLeftButtonTapped()
    }
    
    @objc private func onRightButtonTapped() {
        delegate?.onRightButtonTapped()
    }
}

// MARK: - Configurable

extension MainAlertViewController: Configurable {
    struct ViewModel {
        let title: String
        let description: String
        let leftActionTitle: String?
        let rightActionTitle: String?
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        leftButton.setTitle(viewModel.leftActionTitle, for: .normal)
        leftButton.isHidden = viewModel.leftActionTitle == nil
        rightButton.setTitle(viewModel.rightActionTitle, for: .normal)
        rightButton.isHidden = viewModel.rightActionTitle == nil
        titleLabel.isHidden = viewModel.title.isEmpty
        descriptionLabel.isHidden = viewModel.description.isEmpty
    }
}
