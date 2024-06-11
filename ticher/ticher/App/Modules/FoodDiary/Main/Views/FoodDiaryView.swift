
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol FoodDiaryViewEventsRespondable: AnyObject {
}

final class FoodDiaryView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private lazy var foodDairyProgressView = FoodDiaryProgressView()
    
    private lazy var foodView = FoodEatingView()
    
    private lazy var emptyView = UIView()

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiaryViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    foodDairyProgressView
                    foodView
                    emptyView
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
        
        foodDairyProgressView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        foodView.snp.makeConstraints { make in
            make.top.equalTo(foodDairyProgressView.snp.bottom).offset(grid.space36)
            make.leading.trailing.equalToSuperview()
        }
        
        emptyView.snp.makeConstraints { make in
            make.top.equalTo(foodView.snp.bottom)
            make.bottom.equalToSuperview().inset(grid.space32)
            make.leading.trailing.equalToSuperview()
        }
    }
}

// MARK: - Configurable

extension FoodDiaryView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
        
    }
    
    func configureCalories(with viewModel: CircularProgressHeaderView.ViewModel) {
        foodDairyProgressView.configureCalories(with: viewModel)
    }
    
    func configureProteins(with viewModel: CircularProgressSubheaderView.ViewModel) {
        foodDairyProgressView.configureProteins(with: viewModel)
    }
    
    func configureFats(with viewModel: CircularProgressSubheaderView.ViewModel) {
        foodDairyProgressView.configureFats(with: viewModel)
    }
    
    func configureCarbohydrates(with viewModel: CircularProgressSubheaderView.ViewModel) {
        foodDairyProgressView.configureCarbohydrates(with: viewModel)
    }
    
    func setLoadingState() {
        foodDairyProgressView.setLoadingState()
        foodView.setLoadingState()
    }
    
    func configureFood(with viewModel: FoodEatingView.ViewModel) {
        foodView.configure(with: viewModel)
    }
}



