//
//  ImageFillerView.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 8.10.23.
//

import Foundation
import UIKit

/// View для заполнения иконок с фоном
public final class ImageFillerView: UIView {
    // MARK: - Subview Properties

    private lazy var iconImageView = UIImageView()

    // MARK: - UIView

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Private Methods

    private func commonInit() {
        addSubviews()
    }

    private func addSubviews() {
        add {
            iconImageView
        }
    }
}

extension ImageFillerView: Configurable {
    public struct ViewModel {
        let image: UIImage
        let imageSize: CGSize
        let insets: CGFloat
        let radius: CGFloat
        let backgroundColor: UIColor
    }

    public func configure(with viewModel: ViewModel) {
        backgroundColor = viewModel.backgroundColor
        layer.cornerRadius = viewModel.radius
        
        iconImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(viewModel.insets)
            make.size.equalTo(viewModel.imageSize)
        }
        
        iconImageView.image = viewModel.image
    }
}
