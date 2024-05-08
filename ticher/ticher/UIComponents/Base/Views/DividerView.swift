//
//  DividerView.swift
//  FKN
//
//  Created by Евгений Король on 04.10.2023.
//

import UIKit

private extension Grid {
    var space64: CGFloat { 64 }
}

 final class DividerView: UIView {
    enum StyleType {
        case fullWidth
        case veryBig
        case big
        case medium
        case almostFull
        case small
        case vertical
    }
     
    // MARK: - Subview Properties

    private lazy var dividerRectView = UIView()
     
     private let styleType: StyleType

    // MARK: - UIView
     
     init(styleType: StyleType, backgroundColor: UIColor = .lightGray) {
         self.styleType = styleType
         super.init(frame: .zero)
         commonInit()
         dividerRectView.backgroundColor = backgroundColor
     }

     required init?(coder: NSCoder) { nil }

    // MARK: - Private Methods

    private func commonInit() {
        addSubviews()
        makeConstraints()
    }

    private func addSubviews() {
        add {
            dividerRectView
        }
    }

    private func makeConstraints() {
        switch styleType {
        case .fullWidth:
            dividerRectView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
                make.height.equalTo(grid.space1)
            }
        case .veryBig:
            dividerRectView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
                make.height.equalTo(grid.space16)
            }
        case .big:
            dividerRectView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
                make.height.equalTo(grid.space12)
            }
        case .medium:
            dividerRectView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
                make.height.equalTo(grid.space4)
            }
        case .almostFull:
            dividerRectView.snp.makeConstraints { make in
                make.top.bottom.trailing.equalToSuperview()
                make.leading.equalToSuperview().inset(grid.space64)
                make.height.equalTo(grid.space1)
            }
        case .small:
            dividerRectView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.leading.trailing.equalToSuperview().inset(grid.space16)
                make.height.equalTo(grid.space1)
            }
        case .vertical:
            dividerRectView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
                make.width.equalTo(grid.space1)
            }
        }
    }
}

// MARK: - ViewConfigurable

extension DividerView: ViewConfigurable {
     struct ViewModel {
         var color: UIColor

         init(color: UIColor) {
            self.color = color
        }
    }

     func configure(with viewModel: ViewModel) {
        dividerRectView.backgroundColor = viewModel.color
    }
}
