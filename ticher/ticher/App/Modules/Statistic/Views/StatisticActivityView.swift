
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

protocol StatisticActivityViewEventsRespondable {
}

final class StatisticActivityView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var chartView = StatisticGeneralBarChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticActivityViewEventsRespondable.self))
    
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
            chartView
        }
    }
    
    private func makeConstraints() {
        chartView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.greaterThanOrEqualTo(350)
        }
    }
}

// MARK: - Configurable

extension StatisticActivityView: Configurable {
    struct ViewModel {
        let chartModel: StatisticGeneralBarChartsView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        chartView.isHidden = viewModel.chartModel.chart.data.first { $0.value.contains { $0.value != .zero } } == nil
        chartView.configure(with: viewModel.chartModel)
    }
}



