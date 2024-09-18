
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

protocol StatisticMeasurementViewEventsRespondable {
    func segmentedValueChanged(index: Int)
}

final class StatisticMeasurementView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private lazy var containerView = UIView()
    
    private lazy var chartStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 12
    }
    
    private lazy var chartView = StatisticGeneralLineChartsView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var titlePhotoLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.text = "Ваши фотографии"
    }
    
    private lazy var segmentControl = MainSegmentControl(items: ["Новые", "Старые"]).then {
        $0.addTarget(self, action: #selector(segmentedValueChanged), for: .valueChanged)
        $0.backgroundColor = .bgGray
        let normalTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.lightGray,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(normalTextAttributes, for:.normal)
        
        let selectedTextAttributes1 = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(selectedTextAttributes1, for:.selected)
    }
    
    private lazy var photoContentView = UIView().then {
        $0.layer.cornerRadius = 16
        $0.backgroundColor = .white
    }
    
    private lazy var photoStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var statisticMeasurementEmptyPhotoView = StatisticMeasurementEmptyPhotoView().then {
        $0.layer.cornerRadius = grid.space16
        $0.backgroundColor = .white
    }
    
    private lazy var statisticMeasurementEmptyView = StatisticMeasurementEmptyView()
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticMeasurementViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            scrollView.add {
                containerView.add {
                    chartStackView.add {
                        chartView
                    }
                    photoContentView.add {
                        titlePhotoLabel
                        segmentControl
                        photoStackView
                    }
                    statisticMeasurementEmptyPhotoView
                    statisticMeasurementEmptyView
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
        
        chartStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.greaterThanOrEqualTo(350)
        }
        
        chartView.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(350)
        }
        
        statisticMeasurementEmptyPhotoView.snp.makeConstraints { make in
            make.top.equalTo(chartView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
        
        photoContentView.snp.makeConstraints { make in
            make.top.equalTo(chartView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
        
        titlePhotoLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        segmentControl.snp.makeConstraints { make in
            make.top.equalTo(titlePhotoLabel.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space24)
        }
        
        photoStackView.snp.makeConstraints { make in
            make.top.equalTo(segmentControl.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space24)
            make.bottom.equalToSuperview().inset(grid.space24)
        }
        
        statisticMeasurementEmptyView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
    }
    
    @objc func segmentedValueChanged() {
        responder.object?.segmentedValueChanged(index: segmentControl.selectedSegmentIndex)
    }
}

// MARK: - Configurable

extension StatisticMeasurementView: Configurable {
    struct ViewModel {
        let chartModel: StatisticGeneralLineChartsView.ViewModel
        let photoViewModel: [StatisticMeasurementPhotoView.ViewModel]
        let statisticMeasurementEmptyViewModel: StatisticMeasurementEmptyView.ViewModel?
        let isEmptyPhotoView: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        chartView.isHidden = viewModel.chartModel.chart.data.first { $0.value != .zero } == nil
        chartView.configure(with: viewModel.chartModel)
        photoStackView.removeAllArrangedViews()
        viewModel.photoViewModel.forEach { model in
            let view = StatisticMeasurementPhotoView()
            view.configure(with: model)
            photoStackView.add { view }
        }
        
        chartView.isHidden = viewModel.statisticMeasurementEmptyViewModel != nil
        photoContentView.isHidden = viewModel.statisticMeasurementEmptyViewModel != nil || viewModel.isEmptyPhotoView
        statisticMeasurementEmptyPhotoView.isHidden = viewModel.statisticMeasurementEmptyViewModel != nil || !viewModel.isEmptyPhotoView
        statisticMeasurementEmptyView.isHidden = viewModel.statisticMeasurementEmptyViewModel == nil
        guard let statisticMeasurementEmptyViewModel = viewModel.statisticMeasurementEmptyViewModel else { return }
        statisticMeasurementEmptyView.configure(with: statisticMeasurementEmptyViewModel)
    }
}



