
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol StatisticGeneralViewEventsRespondable {
}

final class StatisticGeneralView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var statisticGeneralResultView = StatisticGeneralResultView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 16
    }
    
    private lazy var nutritionFirtsStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
    }
    
    private lazy var nutritionSecondStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
    }
    
    private lazy var weightView = StatisticGeneralNutritionalView()
    
    private lazy var activityView = StatisticGeneralNutritionalView()
    
    private lazy var stepView = StatisticGeneralNutritionalView()

    private lazy var caloriesView = StatisticGeneralNutritionalView()
    
    private lazy var indexWeightView = StatisticGeneralIndexWeightView().then {
        $0.layer.cornerRadius = 16
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .clear
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            statisticGeneralResultView
            nutritionFirtsStackView.add {
                weightView
                activityView
            }
            nutritionSecondStackView.add {
                stepView
                caloriesView
            }
            indexWeightView
        }
    }
    
    private func makeConstraints() {
        statisticGeneralResultView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        nutritionFirtsStackView.snp.makeConstraints { make in
            make.top.equalTo(statisticGeneralResultView.snp.bottom).offset(grid.space12)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        nutritionSecondStackView.snp.makeConstraints { make in
            make.top.equalTo(nutritionFirtsStackView.snp.bottom).offset(grid.space12)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        indexWeightView.snp.makeConstraints { make in
            make.top.equalTo(nutritionSecondStackView.snp.bottom).offset(grid.space12)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space2)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralView: Configurable {
    struct ViewModel {
        let statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel
        let weightViewModel: StatisticGeneralNutritionalView.ViewModel
        let activityViewModel: StatisticGeneralNutritionalView.ViewModel
        let stepViewModel: StatisticGeneralNutritionalView.ViewModel
        let caloriesViewModel: StatisticGeneralNutritionalView.ViewModel
        let indexWeightViewModel: StatisticGeneralIndexWeightView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        statisticGeneralResultView.configure(with: viewModel.statisticGeneralResultViewModel)
        
        weightView.configure(with: viewModel.weightViewModel)
        activityView.configure(with: viewModel.activityViewModel)
        stepView.configure(with: viewModel.stepViewModel)
        caloriesView.configure(with: viewModel.caloriesViewModel)
        
        indexWeightView.configure(with: viewModel.indexWeightViewModel)
    }
}



