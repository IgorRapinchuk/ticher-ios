//
//  TrainingCardHorizontalCell.swift
//  FKN
//
//  Created by Евгений Король on 03.10.2023.
//

import UIKit

private extension Grid {
    var space34: CGFloat { 34 }
    var space62: CGFloat { 62 }
    var space170: CGFloat { 170 }
}

private extension Appearance {
    var versionCornerRadius: CGFloat { 10 }
    var cardCornerRadius: CGFloat { 16 }
}

final class MaterialsMainCell: UITableViewCell {
    
    // MARK: - Subviews
    
    private lazy var image = UIImageView().then {
        $0.clipsToBounds = true
        $0.contentMode = .scaleAspectFill
        $0.layer.cornerRadius = appearance.cardCornerRadius
    }
    
    private lazy var versionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = appearance.versionCornerRadius
    }
    
    private lazy var versionLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 10)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.textColor = .white
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 18)
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.textColor = .white
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 13)
    }
    
    private lazy var transitionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space34 / 2
    }
    
    private lazy var transitionImageView = UIImageView().then {
        $0.image = UIImage(named: "arrowTopRight")
    }
    
    private lazy var inactiveView = UIView().then {
        $0.clipsToBounds = true
        $0.contentMode = .scaleAspectFill
        $0.layer.cornerRadius = appearance.cardCornerRadius
        $0.backgroundColor = .minGray.withAlphaComponent(0.6)
        $0.isHidden = true
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private funcs
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add {
            image.add {
                versionView.add {
                    versionLabel
                }
                titleLabel
                descriptionLabel
                transitionView.add {
                    transitionImageView
                }
                inactiveView
            }
        }
    }
    
    private func makeConstraints() {
        image.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space8)
            $0.bottom.equalToSuperview().inset(grid.space8)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
            $0.height.equalTo(grid.space170)
        }
        
        inactiveView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        versionView.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(grid.space16)
            $0.height.equalTo(grid.space20)
        }
        
        versionLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.greaterThanOrEqualToSuperview()
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.trailing.equalToSuperview().inset(grid.space62)
        }
        
        descriptionLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(grid.space8)
            $0.bottom.equalToSuperview().inset(grid.space16)
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.trailing.equalToSuperview().inset(grid.space62)
        }
        
        transitionView.snp.makeConstraints {
            $0.bottom.trailing.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space34)
        }
        
        transitionImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
    }
}

// MARK: - Configurable

extension MaterialsMainCell: Configurable {
    struct ViewModel {
        let image: UIImage
        let isInactive: Bool
        let versionText: String
        let versionColor: UIColor
        let title: String
        let description: String
    }
    
    func configure(with viewModel: ViewModel) {
        image.image = viewModel.image
        inactiveView.isHidden = !viewModel.isInactive
        transitionView.backgroundColor = viewModel.isInactive ? .lightGray.withAlphaComponent(0.6) : .violet
        versionView.backgroundColor = viewModel.versionColor
        versionLabel.text = viewModel.versionText
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
    }
}
