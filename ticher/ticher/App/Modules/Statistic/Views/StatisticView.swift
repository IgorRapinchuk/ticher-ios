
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

protocol StatisticViewEventsRespondable {
}

final class StatisticView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
        $0.delegate = self
    }
    
    private lazy var containerView = UIView()
    
    private lazy var sectionView = StatisticSectionView()
    
    private lazy var contentScrollView = UIScrollView().then {
        $0.isScrollEnabled = false
        $0.isPagingEnabled = true
        $0.showsHorizontalScrollIndicator = false
        $0.showsVerticalScrollIndicator = false
    }
    
    private lazy var contentStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
    }
    
    private lazy var generalView = StatisticGeneralView()
    
    private lazy var nutritionView = StatisticNutritionView()

    private lazy var activityView = StatisticActivityView()

    private lazy var measurementsView = StatisticMeasurementView()
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticViewEventsRespondable.self))
    private var section: StatisticViewController.SectionType?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        var height: CGFloat = 0
        switch section {
        case .general:
            generalView.subviews.forEach { view in
                height += view.frame.height
            }
        case .nutrition:
            nutritionView.subviews.forEach { view in
                height += view.frame.height
            }
        case .activity:
            activityView.subviews.forEach { view in
                height += view.frame.height
            }
        case .measurements:
            measurementsView.subviews.forEach { view in
                height += view.frame.height
            }
        case nil:
            break
        }
        
        height += sectionView.frame.height
        scrollView.isScrollEnabled = height + sectionView.frame.height + 100 >= UIScreen.main.bounds.height
    }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            scrollView.add {
                containerView.add {
                    sectionView
                    contentScrollView.add {
                        contentStackView.add {
                            generalView
                            nutritionView
                            activityView
                            measurementsView
                        }
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        containerView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview()
            make.width.equalTo(self)
            make.height.greaterThanOrEqualToSuperview()
        }
        
        sectionView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        
        contentScrollView.snp.makeConstraints { make in
            make.top.equalTo(sectionView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        contentStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
        
        generalView.snp.makeConstraints { make in
            make.width.equalTo(UIScreen.main.bounds.width)
        }
        
        nutritionView.snp.makeConstraints { make in
            make.width.equalTo(UIScreen.main.bounds.width)
        }
        
        activityView.snp.makeConstraints { make in
            make.width.equalTo(UIScreen.main.bounds.width)
        }
        
        measurementsView.snp.makeConstraints { make in
            make.width.equalTo(UIScreen.main.bounds.width)
        }
    }
}

// MARK: - Configurable

extension StatisticView: Configurable {
    struct ViewModel {
        let sectionViewModel: StatisticSectionView.ViewModel
        let generalViewModel: StatisticGeneralView.ViewModel
        let nutritionViewModel: StatisticNutritionView.ViewModel
        let activityViewModel: StatisticActivityView.ViewModel
        let measurementViewModel: StatisticMeasurementView.ViewModel
        let section: StatisticViewController.SectionType
    }
    
    func configure(with viewModel: ViewModel) {
        section = viewModel.section
        sectionView.configure(with: viewModel.sectionViewModel)
        generalView.configure(with: viewModel.generalViewModel)
        nutritionView.configure(with: viewModel.nutritionViewModel)
        activityView.configure(with: viewModel.activityViewModel)
        measurementsView.configure(with: viewModel.measurementViewModel)
    }
    
    func setContentOffset(page: Int, sectionViewModel: StatisticSectionView.ViewModel) {
        sectionView.configure(with: sectionViewModel)
        let point = CGPoint(
            x: bounds.width * CGFloat(page),
            y: .zero
        )
        contentScrollView.setContentOffset(point, animated: false)
    }
}

// MARK: - UIScrollViewDelegate

extension StatisticView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        scrollView.isScrollEnabled = self.scrollView.contentOffset.y >= .zero
    }
}



