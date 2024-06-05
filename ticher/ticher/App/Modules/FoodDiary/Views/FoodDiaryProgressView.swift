
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space150: CGFloat { 150 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol FoodDiaryProgressViewEventsRespondable {
}

final class FoodDiaryProgressView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel =  UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.numberOfLines = .zero
    }
    
    private lazy var contentCaloriesCircleView = UIView()
    
    private lazy var caloriesCircleView = CircularProgressView(sizeType: .caloriesMain, isCircleFull: false)
    
//    private lazy var proteinsCircleView = CircularProgressView(sizeType: .caloriesMain, isCircleFull: false)
//
//    private lazy var fatsCircleView = CircularProgressView(sizeType: .caloriesMain, isCircleFull: false)
//
//    private lazy var carbohydratesCircleView = CircularProgressView(sizeType: .caloriesMain, isCircleFull: false)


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
            titleLabel
            contentCaloriesCircleView.add {
                caloriesCircleView
            }
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentCaloriesCircleView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space150)
        }
        
        caloriesCircleView.snp.makeConstraints { make in
            make.centerY.centerX.equalToSuperview()
//            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }

}


// MARK: - Configurable

extension FoodDiaryProgressView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
}



