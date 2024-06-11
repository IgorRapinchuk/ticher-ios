
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space150: CGFloat { 150 }
    var space215: CGFloat { 215 }
    var space130: CGFloat { 130 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol FoodDiaryProgressViewEventsRespondable: AnyObject {
}

final class FoodDiaryProgressView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var caloriesCircleView = CircularProgressHeaderView()
    
    private lazy var foodStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
    }
    
    private lazy var proteinsCircleView = CircularProgressSubheaderView()
    
    private lazy var fatsCircleView = CircularProgressSubheaderView()

    private lazy var carbohydratesCircleView = CircularProgressSubheaderView()

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiaryProgressViewEventsRespondable.self))
    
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
            caloriesCircleView
            foodStackView.add {
                proteinsCircleView
                fatsCircleView
                carbohydratesCircleView
            }
        }
    }
    
    private func makeConstraints() {
        caloriesCircleView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space42)
            make.centerX.equalToSuperview()
        }
        
        foodStackView.snp.makeConstraints { make in
            make.top.equalTo(caloriesCircleView.snp.bottom).offset(grid.space32)
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space24)
            make.height.equalTo(grid.space130)
        }
    }

}


// MARK: - Configurable

extension FoodDiaryProgressView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
    
    func configureCalories(with viewModel: CircularProgressHeaderView.ViewModel) {
        caloriesCircleView.configure(with: viewModel)
    }
    
    func configureProteins(with viewModel: CircularProgressSubheaderView.ViewModel) {
        proteinsCircleView.configure(with: viewModel)
    }
    
    func configureFats(with viewModel: CircularProgressSubheaderView.ViewModel) {
        fatsCircleView.configure(with: viewModel)
    }
    
    func configureCarbohydrates(with viewModel: CircularProgressSubheaderView.ViewModel) {
        carbohydratesCircleView.configure(with: viewModel)
    }
    
    func setLoadingState() {
        caloriesCircleView.setLoadingState()
        proteinsCircleView.setLoadingState()
        fatsCircleView.setLoadingState()
        carbohydratesCircleView.setLoadingState()
    }
}



