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
    private let titleLabel = UILabel().then {
        $0.textColor = .black
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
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
        $0.titleLabel?.textColor = .lightGray
        $0.addTarget(self, action: #selector(onLeftButtonTapped), for: .touchUpInside)
    }
    private lazy var rightButton = UIButton().then {
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.titleLabel?.textColor = .lightGray
        $0.addTarget(self, action: #selector(onRightButtonTapped), for: .touchUpInside)
    }
    
    private lazy var textStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
    }
    
    private var buttonDividerView = UIView().then {
        $0.backgroundColor = .lightGray
    }
    
    private lazy var buttonStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = 20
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
    }
    
    private func addSubviews() {
        view.add {
            textStackView.add {
                titleLabel
                descriptionLabel
            }
            buttonDividerView
            buttonStackView.add {
                leftButton
                rightButton
            }
        }
    }
    
    private func makeConstraints() {
        textStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        buttonDividerView.snp.makeConstraints { make in
            make.top.equalTo(textStackView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(grid.space05)
        }
        
        buttonStackView.snp.makeConstraints { make in
            make.top.equalTo(buttonDividerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(grid.space60)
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
