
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
        
    private lazy var caloriesChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var nutritionalValueChartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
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
            caloriesChartView
            nutritionalValueChartView
        }
    }
    
    private func makeConstraints() {
        caloriesChartView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(350)
        }
        
        nutritionalValueChartView.snp.makeConstraints { make in
            make.top.equalTo(caloriesChartView.snp.bottom).offset(grid.space12)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(350)
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionView: Configurable {
    struct ViewModel {
        let caloriesChartViewModel: StatisticGeneralLineChartsView.ViewModel
        let nutritionalValueChartViewModel: StatisticGeneralLineChartsView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        caloriesChartView.configure(with: viewModel.caloriesChartViewModel)
        nutritionalValueChartView.configure(with: viewModel.nutritionalValueChartViewModel)
    }
}



