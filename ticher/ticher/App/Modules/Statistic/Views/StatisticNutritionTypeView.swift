
import UIKit
import Nuke

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space30: CGFloat { 30 }
    var space96: CGFloat { 96 }
    var space148: CGFloat { 148 }
}

protocol StatisticNutritionTypeViewEventsRespondable: AnyObject {
}

final class StatisticNutritionTypeView: UIView {
    
    private lazy var dividerView = UIView().then {
        $0.backgroundColor = .bgGray
    }
    
    private lazy var iconImageView = UIImageView().then {
        $0.layer.cornerRadius = grid.space12
        $0.clipsToBounds = true
    }
        
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
    }
        
    private lazy var caloriesLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
    }
        
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space14
    }
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) { nil }
    
    var id: Int?
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionTypeViewEventsRespondable.self))
    
    private func commonInit() {
        backgroundColor = .bgGray.withAlphaComponent(0.6)
        layer.cornerRadius = grid.space16
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            dividerView
            iconImageView
            titleLabel
            caloriesLabel
            stackView
        }
    }
    
    private func makeConstraints() {
        dividerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space14)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.top.equalTo(dividerView.snp.bottom).offset(grid.space24)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space42)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(iconImageView)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }

        caloriesLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(titleLabel.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space14)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space20)
            make.bottom.equalToSuperview().inset(grid.space12)
            make.height.greaterThanOrEqualTo(grid.zero)
            make.leading.trailing.equalToSuperview().inset(grid.space14)
        }
    }
    
    private func setupStack(viewModels: [StatisticNutritionEatedView.ViewModel]) {
        stackView.removeAllArrangedViews()
        viewModels.forEach { viewModel in
            let view = StatisticNutritionEatedView().then { $0.configure(with: viewModel) }
            stackView.add { view }
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionTypeView: Configurable {
    struct ViewModel {
        let id: Int
        let image: UIImage?
        let title: String
        let caloriesTitle: String
        let foodViewModels: [StatisticNutritionEatedView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        
        titleLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        setupStack(viewModels: viewModel.foodViewModels)
        if viewModel.foodViewModels.isEmpty {
            stackView.isHidden = true
            stackView.snp.updateConstraints { make in
                make.bottom.equalToSuperview().inset(-grid.space4)
            }
        } else {
            stackView.isHidden = false
            stackView.snp.updateConstraints { make in
                make.bottom.equalToSuperview().inset(grid.space12)
            }
        }
        
        if let image = viewModel.image {
            iconImageView.image = image
        }
    }
}


