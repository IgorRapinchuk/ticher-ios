
import UIKit
import SnapKit
import Charts
import SwiftUI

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

protocol StatisticGeneralChartsViewEventsRespondable {
}

final class StatisticGeneralChartsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
    }
    
    private lazy var firstLegendView = UIView().then {
        $0.layer.cornerRadius = 4
    }
    
    private lazy var firstLegendTitle = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
    }
    
    private lazy var secondLegendView = UIView().then {
        $0.layer.cornerRadius = 4
    }
    
    private lazy var secondLegendTitle = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
    }
    
    private lazy var chartView = UIView().then {
        $0.backgroundColor = .white
    }
        
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralChartsViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    
    private func commonInit() {
        backgroundColor = .white
    }
    
    private func addSubviews() {
        add {
            titleLabel
            firstLegendView
            firstLegendTitle
            secondLegendView
            secondLegendTitle
            chartView
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        firstLegendView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space8)
        }
        
        firstLegendTitle.snp.makeConstraints { make in
            make.leading.equalTo(firstLegendView.snp.trailing).offset(grid.space4)
            make.centerY.equalTo(firstLegendView)
        }
        
        secondLegendView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.equalTo(firstLegendTitle.snp.trailing).offset(grid.space16)
            make.size.equalTo(grid.space8)
        }
        
        secondLegendTitle.snp.makeConstraints { make in
            make.leading.equalTo(secondLegendView.snp.trailing).offset(grid.space4)
            make.centerY.equalTo(secondLegendView)
        }
        
        chartView.snp.makeConstraints { make in
            make.top.equalTo(firstLegendTitle).offset(grid.space48)
            make.bottom.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralChartsView: Configurable {
    struct ViewModel {
        let title: String
        let firstLegendColor: UIColor
        let firstLegendText: String
        let secondLegendColor: UIColor?
        let secondLegendText: String?
        let chart: LineChartView
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        firstLegendView.backgroundColor = viewModel.firstLegendColor
        firstLegendTitle.text = viewModel.firstLegendText
        if
            let secondLegendColor = viewModel.secondLegendColor,
            let secondLegendText = viewModel.secondLegendText
        {
            secondLegendView.backgroundColor = secondLegendColor
            secondLegendTitle.text = secondLegendText
            secondLegendView.isHidden = false
            secondLegendTitle.isHidden = false
        } else {
            secondLegendView.isHidden = true
            secondLegendTitle.isHidden = true
        }
        
        chartView.removeFromSuperview()
        let hostingViewController = UIHostingController(rootView: viewModel.chart)
        chartView = hostingViewController.view
        addSubviews()
        makeConstraints()
    }
}



