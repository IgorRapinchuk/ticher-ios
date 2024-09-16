//
//  EatedFoodView.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 30.11.23.
//

import UIKit

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space60: CGFloat { 60 }
    var space44: CGFloat { 44 }
}

protocol StatisticNutritionEatedViewEventsRespondable: AnyObject {
}

final class StatisticNutritionEatedView: UIView {
    private lazy var textLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.numberOfLines = .zero
        $0.lineBreakMode = .byWordWrapping
    }
    
    private lazy var caloriesLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
        $0.numberOfLines = .zero
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) { nil }
    
    var id: Int?
    var foodSectionID: Int?
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionEatedViewEventsRespondable.self))
    
    private func commonInit() {
//        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(viewTapped)))
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            textLabel
            caloriesLabel
        }
    }
    
    private func makeConstraints() {
        textLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space8)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview().inset(grid.space16)
        }
        
        caloriesLabel.snp.makeConstraints { make in
            make.top.equalTo(textLabel.snp.bottom).offset(grid.space12)
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview()
            make.leading.equalToSuperview().inset(grid.space16)
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionEatedView: Configurable {
    struct ViewModel {
        let id: Int
        let title: String
        let caloriesTitle: String
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        textLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
    }
}


