
import UIKit
import Nuke

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space30: CGFloat { 30 }
    var space96: CGFloat { 96 }
    var space148: CGFloat { 148 }
}

protocol FoodTypeViewEventsRespondable: AnyObject {
    func addFoodTapped(id: Int)
}

final class FoodTypeView: UIView {
    private lazy var imageLoadingView = PulsatingGreyView(cornerRadius: 12).then { $0.isHidden = true }
    
    private lazy var iconImageView = UIImageView().then {
        $0.layer.cornerRadius = grid.space12
        $0.clipsToBounds = true
    }
    
    private lazy var titleLoadingView = PulsatingGreyView(cornerRadius: 8).then { $0.isHidden = true }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
    }
    
    private lazy var caloriesLoadingView = PulsatingGreyView(cornerRadius: 8).then { $0.isHidden = true }
    
    private lazy var caloriesLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
    }
    
    private lazy var addButtonImageView = UIImageView()
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space14
    }
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) { nil }
    
    var id: Int?
    private lazy var responder = Weak(firstResponder(of: FoodTypeViewEventsRespondable.self))
    private lazy var fadeTransion: CATransition = {
        let transition = CATransition()
        transition.duration = appearance.defaultAnimationDuration
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        transition.type = .fade
        return transition
    }()
    
    private func commonInit() {
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(viewTapped)))
        backgroundColor = .bgGray.withAlphaComponent(0.6)
        layer.cornerRadius = grid.space16
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            iconImageView
            imageLoadingView
            titleLabel
            titleLoadingView
            caloriesLabel
            caloriesLoadingView
            addButtonImageView
            stackView
        }
    }
    
    private func makeConstraints() {
                
        imageLoadingView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space42)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space42)
        }
        
        titleLoadingView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(imageLoadingView.snp.trailing).offset(grid.space12)
            make.width.equalTo(grid.space96)
            make.height.equalTo(grid.space16)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }
        
        caloriesLoadingView.snp.makeConstraints { make in
            make.top.equalTo(titleLoadingView.snp.bottom).offset(grid.space4)
            make.leading.equalTo(imageLoadingView.snp.trailing).offset(grid.space12)
            make.width.equalTo(grid.space148)
            make.height.equalTo(grid.space16)
        }

        caloriesLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space4)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }
        
        addButtonImageView.snp.makeConstraints { make in
            make.centerY.equalTo(iconImageView)
            make.leading.equalTo(caloriesLabel.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space42)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(caloriesLabel.snp.bottom).offset(grid.space20)
            make.bottom.equalToSuperview().inset(grid.space12)
            make.height.greaterThanOrEqualTo(grid.zero)
            make.leading.trailing.equalToSuperview().inset(grid.space14)
        }
    }
    
    private func setupStack(viewModels: [EatedFoodView.ViewModel]) {
        stackView.removeAllArrangedViews()
        viewModels.forEach { viewModel in
            let view = EatedFoodView().then { $0.configure(with: viewModel) }
            stackView.add { view }
        }
    }
    
    @objc private func viewTapped() {
        guard let id = id else { return }
        responder.object?.addFoodTapped(id: id)
    }
}

// MARK: - Configurable

extension FoodTypeView: Configurable {
    struct ViewModel {
        let id: Int
        let image: UIImage?
        let imageString: String?
        let title: String
        let caloriesTitle: String
        let addButtonColor: UIColor?
        let foodViewModels: [EatedFoodView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        stopAnimation(for: [
            imageLoadingView,
            titleLoadingView,
            caloriesLoadingView
        ])
        id = viewModel.id
        addButtonImageView.image = UIImage(named: "addFood")
        
        titleLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        setupStack(viewModels: viewModel.foodViewModels)
        if viewModel.foodViewModels.isEmpty {
            stackView.isHidden = true
            stackView.snp.updateConstraints { make in
                make.bottom.equalToSuperview().inset(-grid.space4)
            }
        } else {
            stackView.isHidden = false
            stackView.snp.updateConstraints { make in
                make.bottom.equalToSuperview().inset(grid.space12)
            }
        }
        
        if let image = viewModel.image {
            iconImageView.image = image
        }
    }
    
    func setLoadingState() {
        imageLoadingView.isHidden = false
        titleLoadingView.isHidden = false
        caloriesLoadingView.isHidden = false
        
        startAnimation(for: [
            imageLoadingView,
            titleLoadingView,
            caloriesLoadingView
        ])
    }
    
    func setFoodEatingLoadingRow(id: Int) {
        stackView.subviews.forEach { subview in
            guard let view = subview as? EatedFoodView else { return }
            if view.id == id {
                view.setLoadingState()
            }
        }
    }
    
    func setFoodEatingLoadingLabel(id: Int) {
        stackView.subviews.forEach { subview in
            guard let view = subview as? EatedFoodView else { return }
            if view.id == id {
                view.setLabelLoadingState()
            }
        }
    }
    
    private func startAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = false
            view.startAnimation()
        }
        
        stackView.snp.remakeConstraints { make in
            make.top.equalTo(caloriesLabel.snp.bottom).offset(grid.space20)
            make.bottom.equalToSuperview().inset(grid.space12)
            make.height.equalTo(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space14)
        }
    }
    
    private func stopAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = true
            view.stopAnimation()
        }
        
        stackView.snp.remakeConstraints { make in
            make.top.equalTo(caloriesLabel.snp.bottom).offset(grid.space20)
            make.bottom.equalToSuperview().inset(grid.space12)
            make.height.greaterThanOrEqualTo(grid.zero)
            make.leading.trailing.equalToSuperview().inset(grid.space14)
        }
    }
}


