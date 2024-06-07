
import UIKit
import Nuke

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space30: CGFloat { 30 }
}

protocol FoodTypeViewEventsRespondable: AnyObject {
    func addFoodTapped(id: Int)
}

final class FoodTypeView: UIView {
    private lazy var imageLoadingView = PulsatingGreyView(cornerRadius: 16).then { $0.isHidden = true }
    private lazy var iconImageView = UIImageView().then {
        $0.layer.cornerRadius = grid.space16
        $0.clipsToBounds = true
    }
    
    private lazy var titleLoadingView = PulsatingGreyView(cornerRadius: 8).then { $0.isHidden = true }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
    }
    
    private lazy var caloriesLoadingLabel = PulsatingGreyView(cornerRadius: 8).then { $0.isHidden = true }
    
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
        backgroundColor = .bgGray
        layer.cornerRadius = grid.space8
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
            addButtonImageView
            stackView
        }
    }
    
    private func makeConstraints() {
        imageLoadingView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space32)
        }
        iconImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space32)
        }
        
        titleLoadingView.snp.makeConstraints { make in
            make.centerY.equalTo(imageLoadingView)
            make.leading.equalTo(imageLoadingView.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space32)
            make.height.equalTo(grid.space16)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(iconImageView)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }
        
        caloriesLabel.snp.makeConstraints { make in
            make.centerY.equalTo(titleLabel)
            make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(grid.space16)
        }
        
        addButtonImageView.snp.makeConstraints { make in
            make.centerY.equalTo(caloriesLabel)
            make.leading.equalTo(caloriesLabel.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space30)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space14)
            make.bottom.equalToSuperview().inset(grid.space12)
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
            titleLoadingView
        ])
        id = viewModel.id
        if let addButtonColor = viewModel.addButtonColor {
            addButtonImageView.isHidden = false
            addButtonImageView.image = UIImage(named: "addFood")?.withTintColor(addButtonColor)
        } else {
            addButtonImageView.isHidden = true
            caloriesLabel.snp.remakeConstraints { make in
                make.centerY.equalTo(titleLabel)
                make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(grid.space16)
                make.trailing.equalToSuperview().inset(grid.space14)
            }
        }
        titleLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        setupStack(viewModels: viewModel.foodViewModels)
        if viewModel.foodViewModels.isEmpty {
            stackView.isHidden = true
            iconImageView.snp.remakeConstraints { make in
                make.top.bottom.equalToSuperview().inset(grid.space12)
                make.leading.equalToSuperview().inset(grid.space14)
                make.size.equalTo(grid.space32)
            }
        } else {
            stackView.isHidden = false
        }
        
        if let image = viewModel.image {
            iconImageView.image = image
        }
        
//        if 
//            let imageString = viewModel.imageString,
//            let url = URL(string: imageString) {
//            Nuke.loadImage(with: url, options: ImageLoadingOptions(placeholder: UIImage(named: "placeholderTrainingDay")), into: iconImageView)
//        }
    }
    
    func setLoadingState() {
        startAnimation(for: [
            imageLoadingView,
            titleLoadingView
        ])
        setupLoadingStack()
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
    
    private func setupLoadingStack() {
        stackView.removeAllArrangedViews()
        (0...2).forEach { _ in
            let loadingView = UIView()
            let pulsatingView = PulsatingGreyView(cornerRadius: 8)
            loadingView.add { pulsatingView }
            pulsatingView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview().inset(grid.space8)
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview().inset(grid.space32)
                make.height.equalTo(grid.space16)
            }
            stackView.add { loadingView }
            pulsatingView.startAnimation()
        }
    }
    
    private func startAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = false
            view.startAnimation()
        }
    }
    
    private func stopAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = true
            view.stopAnimation()
        }
    }
}


