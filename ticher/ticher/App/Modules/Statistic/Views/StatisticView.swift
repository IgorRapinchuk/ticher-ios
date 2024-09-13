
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

    private lazy var measurementsView = UIView()
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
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
        let activityViewViewModel: StatisticActivityView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        sectionView.configure(with: viewModel.sectionViewModel)
        generalView.configure(with: viewModel.generalViewModel)
        activityView.configure(with: viewModel.activityViewViewModel)
    }
    
    func setContentOffset(page: Int) {
        let point = CGPoint(
            x: bounds.width * CGFloat(page),
            y: .zero
        )
        contentScrollView.setContentOffset(point, animated: false)
    }
}



