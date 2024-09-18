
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
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private lazy var containerView = UIView()
        
    private lazy var statisticGeneralResultView = StatisticGeneralResultView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 16
        $0.isHidden = true
    }
    
    private lazy var nutritionFirtsStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
        $0.isHidden = true
    }
    
    private lazy var nutritionSecondStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
        $0.isHidden = true
    }
    
    private lazy var weightView = StatisticGeneralValueView()
    
    private lazy var activityView = StatisticGeneralValueView()
    
    private lazy var stepView = StatisticGeneralValueView()

    private lazy var caloriesView = StatisticGeneralValueView()
    
    private lazy var indexWeightView = StatisticGeneralIndexWeightView().then {
        $0.layer.cornerRadius = 16
        $0.isHidden = true
    }
    
    private lazy var chartsStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 12
        $0.isHidden = true
    }
    
    private lazy var execitionChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var stepsChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var weightChartView = StatisticGeneralLineChartsView().then {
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
            scrollView.add {
                containerView.add {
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
                    chartsStackView.add {
                        execitionChartView
                        stepsChartView
                        weightChartView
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
        }
        
        chartsStackView.snp.makeConstraints { make in
            make.top.equalTo(indexWeightView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
        
        execitionChartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
        
        stepsChartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
        
        weightChartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralView: Configurable {
    struct ViewModel {
        let statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel
        let weightViewModel: StatisticGeneralValueView.ViewModel
        let activityViewModel: StatisticGeneralValueView.ViewModel
        let stepViewModel: StatisticGeneralValueView.ViewModel
        let caloriesViewModel: StatisticGeneralValueView.ViewModel
        let indexWeightViewModel: StatisticGeneralIndexWeightView.ViewModel
        let execitionChart: StatisticGeneralLineChartsView.ViewModel
        let stepsChart: StatisticGeneralLineChartsView.ViewModel
        let weightChart: StatisticGeneralLineChartsView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        statisticGeneralResultView.configure(with: viewModel.statisticGeneralResultViewModel)
        
        weightView.configure(with: viewModel.weightViewModel)
        activityView.configure(with: viewModel.activityViewModel)
        stepView.configure(with: viewModel.stepViewModel)
        caloriesView.configure(with: viewModel.caloriesViewModel)
        
        indexWeightView.configure(with: viewModel.indexWeightViewModel)
        execitionChartView.configure(with: viewModel.execitionChart)
        stepsChartView.configure(with: viewModel.stepsChart)
        weightChartView.configure(with: viewModel.weightChart)
        
        statisticGeneralResultView.isHidden = false
        nutritionFirtsStackView.isHidden = false
        nutritionSecondStackView.isHidden = false
        indexWeightView.isHidden = false
        chartsStackView.isHidden = false
        
        execitionChartView.isHidden = viewModel.execitionChart.chart.data.first { $0.value != .zero } == nil
        stepsChartView.isHidden = viewModel.stepsChart.chart.data.first { $0.value != .zero } == nil
        weightChartView.isHidden = viewModel.weightChart.chart.data.first { $0.value != .zero } == nil
    }
}



