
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

protocol StatisticNutritionViewEventsRespondable {
}

final class StatisticNutritionView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private lazy var containerView = UIView()
        
    private lazy var chartsStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 12
    }
    
    private lazy var caloriesChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var nutritionalValueChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var nutritionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.text = "Пищевой дневник"
    }
    
    private lazy var nutritionView = UIView().then {
        $0.layer.cornerRadius = 16
        $0.backgroundColor = .white
    }
    
    private lazy var nutritionStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionViewEventsRespondable.self))
    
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
            scrollView.add {
                containerView.add {
                    chartsStackView.add {
                        caloriesChartView
                        nutritionalValueChartView
                    }
                    nutritionView.add {
                        nutritionLabel
                        nutritionStackView
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        scrollView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        containerView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview()
            make.width.equalTo(self)
            make.height.greaterThanOrEqualToSuperview()
        }
        
        chartsStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        caloriesChartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
        
        nutritionalValueChartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
        
        nutritionView.snp.makeConstraints { make in
            make.top.equalTo(nutritionalValueChartView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
        
        nutritionLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        nutritionStackView.snp.makeConstraints { make in
            make.top.equalTo(nutritionLabel.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space24)
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionView: Configurable {
    struct ViewModel {
        let caloriesChartViewModel: StatisticGeneralLineChartsView.ViewModel
        let nutritionalValueChartViewModel: StatisticGeneralLineChartsView.ViewModel
        let nutritionLabel: String
        let nutritionDateViewModel: [StatisticNutritionDateView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        caloriesChartView.isHidden = viewModel.caloriesChartViewModel.chart.data.first { $0.value != .zero } == nil
        nutritionalValueChartView.isHidden = viewModel.nutritionalValueChartViewModel.chart.data.first { $0.value != .zero } == nil
        caloriesChartView.configure(with: viewModel.caloriesChartViewModel)
        nutritionalValueChartView.configure(with: viewModel.nutritionalValueChartViewModel)
        nutritionLabel.text = viewModel.nutritionLabel
        nutritionStackView.removeAllArrangedViews()
        viewModel.nutritionDateViewModel.forEach { model in
            let view = StatisticNutritionDateView()
            view.configure(with: model)
            nutritionStackView.add { view }
        }
    }
}



