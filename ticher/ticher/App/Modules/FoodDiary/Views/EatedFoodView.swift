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

private extension Appearance {
    /// Времменной интервал анимации
    var animationDuration: TimeInterval { 1 }
    /// Ключ анимации
    var animationKey: String { "backgroundColorAnimation" }
    /// Ключ анимации фона
    var backgroundAnimationKeyPath: String { "backgroundColor" }
}

protocol EatedFoodViewEventsRespondable: AnyObject {
    func foodTapped(sectionID: Int, id: Int)
    func deleteFoodTapped(foodSectionID: Int, id: Int)
}

final class EatedFoodView: UIView {
    private lazy var textLoadingView = PulsatingGreyView(cornerRadius: 6).then { $0.isHidden = true}
    private lazy var textLabel = UILabel().then {
        $0.font = .systemFont(ofSize: 14, weight: .regular)
        $0.textColor = UIColor("4B4C44")
        $0.numberOfLines = .zero
        $0.lineBreakMode = .byWordWrapping
    }
    
    private lazy var caloriesLoadingView = PulsatingGreyView(cornerRadius: 6).then { $0.isHidden = true }
    private lazy var caloriesLabel = UILabel().then {
        $0.font = .systemFont(ofSize: 14, weight: .regular)
        $0.textColor = UIColor("4B4C44")
    }
    
    private lazy var deleteButton = HitButton(insets: UIEdgeInsets(top: -10, left: -10, bottom: -10, right: .zero)).then {
        $0.setImage(UIImage(named: "closeSmall"), for: .normal)
        $0.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) { nil }
    
    var id: Int?
    var foodSectionID: Int?
    private lazy var responder = Weak(firstResponder(of: EatedFoodViewEventsRespondable.self))
    
    private func commonInit() {
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(viewTapped)))
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            textLabel
            textLoadingView
            caloriesLabel
            caloriesLoadingView
            deleteButton
        }
    }
    
    private func makeConstraints() {
        textLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space8)
            make.leading.equalToSuperview()
            make.trailing.lessThanOrEqualTo(caloriesLabel.snp.leading).offset(-grid.space8)
        }
        
        textLoadingView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space8)
            make.leading.equalToSuperview()
            make.width.equalTo(textLabel.snp.width)
            make.trailing.lessThanOrEqualTo(caloriesLoadingView.snp.leading).offset(-grid.space8)
        }
        
        caloriesLabel.snp.makeConstraints { make in
            make.centerY.equalTo(textLabel)
            make.leading.greaterThanOrEqualTo(textLabel.snp.trailing).offset(grid.space8)
        }
        
        caloriesLoadingView.snp.makeConstraints { make in
            make.centerY.equalTo(textLabel)
            make.height.equalTo(grid.space12)
            make.width.equalTo(caloriesLabel.snp.width)
            make.trailing.equalTo(deleteButton.snp.leading).offset(-grid.space8)
        }
        
        deleteButton.snp.makeConstraints { make in
            make.centerY.equalTo(caloriesLabel)
            make.leading.equalTo(caloriesLabel.snp.trailing).offset(grid.space8)
            make.trailing.equalToSuperview()
            make.size.equalTo(grid.space34)
        }
        
        caloriesLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        caloriesLabel.setContentHuggingPriority(.required, for: .horizontal)
    }
    
    @objc private func viewTapped() {
        guard 
            let id = id,
            let foodSectionID = foodSectionID
        else { return }
        responder.object?.foodTapped(sectionID: foodSectionID, id: id)
    }
    
    @objc private func deleteTapped() {
        guard
            let id = id,
            let foodSectionID = foodSectionID
        else { return }
        responder.object?.deleteFoodTapped(foodSectionID: foodSectionID, id: id)
    }
}

// MARK: - Configurable

extension EatedFoodView: Configurable {
    struct ViewModel {
        let foodSectionID: Int
        let id: Int
        let title: String
        let caloriesTitle: String
    }
    
    func configure(with viewModel: ViewModel) {
        //textLabel.layer.mask = nil
        deleteButton.isUserInteractionEnabled = true
        foodSectionID = viewModel.foodSectionID
        id = viewModel.id
        textLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        caloriesLabel.isHidden = false
        caloriesLoadingView.isHidden = true
        textLoadingView.isHidden = true
        caloriesLoadingView.stopAnimation()
        textLoadingView.stopAnimation()
    }
    
    func setLoadingState() {
        //textLabel.layer.mask = nil
        caloriesLabel.isHidden = true
        caloriesLoadingView.isHidden = false
        caloriesLoadingView.startAnimation()
    }
    
    func setLabelLoadingState() {
        deleteButton.isUserInteractionEnabled = false
        caloriesLabel.isHidden = true
        textLabel.isHidden = true
        
        caloriesLoadingView.isHidden = false
        caloriesLoadingView.startAnimation()
        
        textLoadingView.isHidden = false
        textLoadingView.startAnimation()
        
        // Старая анимация с градиентом передвигающимся по тексту
//        textLabel.layer.mask = nil
//        let light = UIColor(red: 0, green: 0, blue: 0, alpha: 0.1).cgColor
//        let dark = UIColor.black.cgColor
//        
//        let gradient: CAGradientLayer = CAGradientLayer()
//        gradient.colors = [dark, light, dark]
//        gradient.frame = textLabel.bounds
//        gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
//        gradient.endPoint = CGPoint(x: 1.0, y: 0.525)
//        gradient.locations = [0.4, 0.5, 0.6]
//        textLabel.layer.mask = gradient
//        
//        let animation: CABasicAnimation = CABasicAnimation(keyPath: "locations")
//        animation.fromValue = [0.0, 0.1, 0.2]
//        animation.toValue = [0.8, 0.9, 1.0]
//        animation.duration = appearance.animationDuration
//        animation.repeatCount = Float.infinity
//        gradient.add(animation, forKey: "shimmer")
    }
}


