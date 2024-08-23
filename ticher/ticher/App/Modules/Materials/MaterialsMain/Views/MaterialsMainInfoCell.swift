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

final class MaterialsMainInfoCell: UITableViewCell {
    
    // MARK: - Subviews
    
    private lazy var cornerInfoView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
        $0.backgroundColor = .customGreen.withAlphaComponent(0.2)
    }
    
    private lazy var infoLabel = LinkActionTextView().then {
        $0.isUserInteractionEnabled = true
        $0.selectionHandler = { [weak self] name in
            // TODO
        }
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
            cornerInfoView.add(insets: UIEdgeInsets(
                top: grid.space16,
                left: grid.space16,
                bottom: grid.space16,
                right: grid.space16
            )) {
                infoLabel
            }
        }
    }
    
    private func makeConstraints() {
        cornerInfoView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space10)
            $0.bottom.equalToSuperview().inset(grid.space10)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func setupInfoText(text: String) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 13),
            .foregroundColor: UIColor.black
        ]
        
        let hint = NSAttributedString(string: text, attributes: attributes)
        infoLabel.configure(with: hint)
    }
}

// MARK: - Configurable

extension MaterialsMainInfoCell: Configurable {
    struct ViewModel {
        let text: String
    }
    
    func configure(with viewModel: ViewModel) {
        setupInfoText(text: viewModel.text)
    }
}
