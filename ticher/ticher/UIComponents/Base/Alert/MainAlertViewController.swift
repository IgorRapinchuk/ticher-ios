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
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int)
}

final class MainAlertViewController: UIViewController {
    // MARK: - Types
    
    enum AlertType {
        case deleteProduct
        case notSaveMeasure
        case successAddProduct
        case successEditProduct
        case successSaveMeasure
    }
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space24
    }
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private let contentImageView = UIImageView()
    
    private let imageView = UIImageView()
    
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
    var type: AlertType?
    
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
                stackView.add {
                    contentImageView.add {
                        imageView
                    }
                    titleLabel
                    descriptionLabel
                }
                horizontalDividerView
                buttonStackView
                verticalDividerView
            }
        }
    }
    
    private func makeConstraints() {
        imageView.snp.makeConstraints { make in
            make.top.equalTo(grid.space12)
            make.bottom.equalTo(grid.space8)
            make.centerX.equalToSuperview()
        }
        
        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(UIScreen.main.bounds.width * 0.75)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        horizontalDividerView.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space16)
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
    
    @objc private func onButtonTapped(_ button: UIButton) {
        guard 
            let id = buttonStackView.arrangedSubviews.firstIndex(of: button),
            let type = type
        else { return }
        delegate?.onButtonTapped(type: type, id: id)
    }
    
    private func configureSelectableViews(buttonsTitle: [String]) {
        buttonsTitle.enumerated().forEach { (index, title) in
            let button = UIButton()
            button.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
            button.setTitleColor(index == buttonsTitle.count - 1 ? .violet : .lightGray, for: .normal)
            button.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
            button.setTitle(title, for: .normal)
            buttonStackView.addArrangedSubview(button)
        }
    }
}

// MARK: - Configurable

extension MainAlertViewController: Configurable {
    struct ViewModel {
        let image: UIImage?
        let title: String
        let description: String?
        let buttonsTitle: [String]
    }
    
    func configure(with viewModel: ViewModel) {
        configureSelectableViews(buttonsTitle: viewModel.buttonsTitle)
        imageView.image = viewModel.image
        imageView.isHidden = viewModel.image == nil
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        descriptionLabel.isHidden = viewModel.description == nil
        verticalDividerView.isHidden = viewModel.buttonsTitle.count == 1
    }
}
