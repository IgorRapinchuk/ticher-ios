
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

protocol StatisticGeneralLineChartsViewEventsRespondable {
}

final class StatisticGeneralLineChartsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
    }
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space16
    }
    
    private lazy var chartView = UIView().then {
        $0.backgroundColor = .white
    }
        
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralLineChartsViewEventsRespondable.self))
    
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
            stackView
            chartView
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space8)
        }
        
        chartView.snp.makeConstraints { make in
            make.top.equalTo(stackView).offset(grid.space48)
            make.bottom.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureStackView(colors: [UIColor], titles: [String]) {
        stackView.removeAllArrangedViews()
        titles.enumerated().forEach { (index, title) in
            let contentview = UIView()
            let legendView = UIView().then {
                $0.layer.cornerRadius = 4
                $0.backgroundColor = colors[index]
            }
            let legendTitle = UILabel().then {
                $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
                $0.text = title
            }
            contentview.add {
                legendView
                legendTitle
            }
            
            legendView.snp.makeConstraints { make in
                make.top.bottom.leading.equalToSuperview()
                make.size.equalTo(grid.space8)
            }
            
            legendTitle.snp.makeConstraints { make in
                make.leading.equalTo(legendView.snp.trailing).offset(grid.space4)
                make.trailing.equalToSuperview()
                make.centerY.equalTo(legendView)
            }
            
            stackView.add { 
                contentview
                UIView()
            }
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralLineChartsView: Configurable {
    struct ViewModel {
        let title: String
        let legendColors: [UIColor]
        let legendTexts: [String]
        let chart: LineChartView
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        configureStackView(colors: viewModel.legendColors, titles: viewModel.legendTexts)
        
        chartView.removeFromSuperview()
        let hostingViewController = UIHostingController(rootView: viewModel.chart)
        chartView = hostingViewController.view
        addSubviews()
        makeConstraints()
    }
}



