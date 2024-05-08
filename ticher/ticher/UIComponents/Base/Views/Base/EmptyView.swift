//
//  EmptyView.swift
//  FKN
//
//  Created by likosoft on 7.09.22.
//

import Foundation
import SnapKit
import UIKit

// MARK: - Grid

private extension Grid {
    var space56: CGFloat { 56 }
}

protocol EmptyViewDelegate: AnyObject {
    func onRetryTapped(type: EmptyView.ViewType)
}

final class EmptyView: UIView {
    enum ViewType {
        case empty
        case error
    }
    weak var delegate: EmptyViewDelegate?

    private lazy var iconImageView = UIImageView().then {
        $0.image = UIImage(named: "notFound")
    }
    
    private lazy var stackView = UIStackView().then {
        $0.spacing = grid.space14
        $0.axis = .vertical
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.textColor = .black
        $0.numberOfLines = .zero
        $0.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        $0.textAlignment = .center
    }
    
    private lazy var subtitleLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.font = UIFont.systemFont(ofSize: 14)
        $0.numberOfLines = .zero
        $0.textAlignment = .center
    }
    
    private lazy var retryButton = BaseButton<MainButtonStyle>().then {
        $0.isHidden = true
        $0.setTitle("Попробовать снова", for: .normal)
        $0.addTarget(self, action: #selector(onRetryTapped), for: .touchUpInside)
    }
    
    private var type: ViewType = .empty
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }

    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            iconImageView
            stackView.add {
                titleLabel
                subtitleLabel
            }
            retryButton
        }
    }
    
    private func makeConstraints() {
        iconImageView.snp.makeConstraints {
            $0.top.greaterThanOrEqualToSuperview().inset(grid.space8)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(grid.space56)
        }
        
        stackView.snp.makeConstraints {
            $0.top.equalTo(iconImageView.snp.bottom).offset(grid.space24)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
            $0.centerY.equalToSuperview().priority(.medium)
        }
        
        retryButton.snp.makeConstraints {
            $0.top.equalTo(stackView.snp.bottom).offset(grid.space24)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onRetryTapped() {
        delegate?.onRetryTapped(type: type)
    }
}


// MARK: - Configurable

extension EmptyView: Configurable {
    struct ViewModel {
        var title: String
        var subTitle: String
        var buttonTitle: String?
        var type = ViewType.empty
        var buttonInsets: CGFloat?
    }
    
    static func makeEmptyViewModel(errorText: String?) -> ViewModel {
        .init(
            title: "Ничего не найдено",
            subTitle: errorText ?? "Что-то пошло не так, попробуйте чуть позже",
            buttonTitle: nil,
            type: .empty
        )
    }
    
    static func makeErrorViewModel(errorText: String?, buttonTitle: String? = "Попробовать снова", buttonHorizontalInsets: CGFloat = 16) -> ViewModel {
        .init(
            title: "Ошибка",
            subTitle: errorText ?? "Что-то пошло не так, попробуйте чуть позже",
            buttonTitle: buttonTitle,
            type: .error,
            buttonInsets: buttonHorizontalInsets
        )
    }
    
    func configure(with viewModel: ViewModel) {
        type = viewModel.type
        titleLabel.text = viewModel.title
        titleLabel.isHidden = viewModel.title.isEmpty
        subtitleLabel.isHidden = viewModel.subTitle.isEmpty
        subtitleLabel.text = viewModel.subTitle
        retryButton.isHidden = viewModel.buttonTitle == nil
        retryButton.setTitle(viewModel.buttonTitle, for: .normal)
        if let buttonInsets = viewModel.buttonInsets {
            retryButton.snp.remakeConstraints { make in
                make.top.equalTo(stackView.snp.bottom).offset(grid.space24)
                make.leading.trailing.equalToSuperview().inset(buttonInsets)
            }
        }
    }
}
