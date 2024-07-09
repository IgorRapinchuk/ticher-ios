
import UIKit

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
}

protocol FoodEatingViewEventsRespondable: AnyObject {
}

final class FoodEatingView: UIView {
    
    private lazy var responder = Weak(firstResponder(of: FoodEatingViewEventsRespondable.self))

    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space12
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) { nil }
    
    private lazy var fadeTransion: CATransition = {
        let transition = CATransition()
        transition.duration = appearance.defaultAnimationDuration
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        transition.type = .fade
        return transition
    }()
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func setupStack(viewModels: [FoodTypeView.ViewModel]) {
        stackView.removeAllArrangedViews()
        viewModels.forEach { viewModel in
            let view = FoodTypeView().then { $0.configure(with: viewModel) }
            stackView.add { view }
        }
    }
}

// MARK: - Configurable

extension FoodEatingView: Configurable {
    struct ViewModel {
        let title: String
        let foodViewModels: [FoodTypeView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        layer.add(fadeTransion, forKey: nil)
        setupStack(viewModels: viewModel.foodViewModels)
    }
    
    func setLoadingState() {
        layer.add(fadeTransion, forKey: nil)
        stackView.removeAllArrangedViews()
        let view = FoodTypeView()
        for _ in 0...3 {
            let view = FoodTypeView()
            stackView.add { view }
            view.setLoadingState()
        }
    }
    
    func setFoodEatingLoadingRow(foodSectionID: Int, id: Int) {
        layer.add(fadeTransion, forKey: nil)
        stackView.subviews.forEach { subview in
            guard let view = subview as? FoodTypeView else { return }
            if view.id == foodSectionID {
                view.setFoodEatingLoadingRow(id: id)
            }
        }
    }
    
    func setFoodEatingLoadingLabel(foodSectionID: Int, id: Int) {
        layer.add(fadeTransion, forKey: nil)
        stackView.subviews.forEach { subview in
            guard let view = subview as? FoodTypeView else { return }
            if view.id == foodSectionID {
                view.setFoodEatingLoadingLabel(id: id)
            }
        }
    }
}

