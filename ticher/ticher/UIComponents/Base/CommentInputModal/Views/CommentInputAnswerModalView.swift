//
//  CommentInputView.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 4.03.24.
//

import Foundation
import UIKit
import Lottie

private extension Grid {
    var space50: CGFloat { 50 }
    var space40: CGFloat { 40 }
}

protocol CommentInputAnswerModalViewEventsRespondable: AnyObject {
}

final class CommentInputAnswerModalView: UIView {
    
    private lazy var imageView = UIImageView()
    
    private lazy var dividerView = UIView().then {
        $0.backgroundColor = .violet
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.backgroundColor = .violet
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var responder = Weak(firstResponder(of: CommentInputAnswerModalViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            imageView
            dividerView
            titleLabel
            descriptionLabel
        }
    }
    
    private func makeConstraints() {
        imageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space20)
            make.centerY.equalTo(dividerView)
        }
        
        dividerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.leading.equalTo(imageView.snp.trailing).offset(grid.space16)
            make.width.equalTo(grid.space2)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalTo(dividerView.snp.trailing).offset(grid.space16)
            make.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(titleLabel.snp.bottom)
            make.leading.equalTo(dividerView.snp.trailing).offset(grid.space16)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview()
        }
    }
}

// MARK: - Configurable

extension CommentInputAnswerModalView: Configurable {
    struct ViewModel {
        let image: UIImage
        let title: String
        let description: String
    }
    
    func configure(with viewModel: ViewModel) {
        imageView.image = viewModel.image
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
    }
}


