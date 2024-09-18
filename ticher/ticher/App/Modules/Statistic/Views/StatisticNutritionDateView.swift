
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

protocol StatisticNutritionDateViewEventsRespondable {
    func tapContentView(date: String)
}

final class StatisticNutritionDateView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var contentView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 24
        $0.backgroundColor = .bgGray.withAlphaComponent(0.6)
    }
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space48
    }
    
    private lazy var titleStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space16
    }
    
    private lazy var title = UILabel().then {
        $0.numberOfLines = .zero
    }
    
    private lazy var cornerImage = UIView()
    
    private lazy var imageView = UIImageView()
    
    private lazy var firtsStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
    }
    
    private lazy var secondStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space12
        $0.distribution = .fillEqually
    }
    
    private lazy var caloriesView = StatisticNutritionPfcView()
    
    private lazy var proteinsView = StatisticNutritionPfcView()

    private lazy var carbohyratesView = StatisticNutritionPfcView()

    private lazy var fatsView = StatisticNutritionPfcView()

    private lazy var nutritionEatedStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionDateViewEventsRespondable.self))
    private var date: String?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        stackView.addGestureRecognizer(tapGesture)
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentView.add {
                stackView.add {
                    titleStackView.add {
                        title
                        cornerImage.add {
                            imageView
                        }
                    }
                    firtsStackView.add {
                        caloriesView
                        proteinsView
                    }
                    secondStackView.add {
                        carbohyratesView
                        fatsView
                    }
                    nutritionEatedStackView
                }
            }
        }
        
        stackView.setCustomSpacing(grid.space24, after: firtsStackView)
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview().inset(grid.space20)
        }
        
        cornerImage.snp.makeConstraints { make in
            make.width.equalTo(grid.space32)
        }
        
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(grid.space32)
        }
    }
    
    @objc private func tapContentView() {
        responder.object?.tapContentView(date: date ?? "")
    }
}

// MARK: - Configurable

extension StatisticNutritionDateView: Configurable {
    struct ViewModel {
        let date: String
        let title: String
        let caloriesViewModel: StatisticNutritionPfcView.ViewModel
        let proteinsViewModel: StatisticNutritionPfcView.ViewModel
        let carbohydratesViewModel: StatisticNutritionPfcView.ViewModel
        let fatsViewModel: StatisticNutritionPfcView.ViewModel
        let nutritionEatedViewModel: [StatisticNutritionTypeView.ViewModel]
        let isOpen: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        date = viewModel.date
        title.text = viewModel.title
        title.font = viewModel.isOpen ? UIFont(font: FontFamily.Geologica.semibold, size: 16) : UIFont(font: FontFamily.Geologica.regular, size: 15)
        caloriesView.configure(with: viewModel.caloriesViewModel)
        proteinsView.configure(with: viewModel.proteinsViewModel)
        carbohyratesView.configure(with: viewModel.carbohydratesViewModel)
        fatsView.configure(with: viewModel.fatsViewModel)
        nutritionEatedStackView.removeAllArrangedViews()
        viewModel.nutritionEatedViewModel.forEach { model in
            let view = StatisticNutritionTypeView()
            view.configure(with: model)
            nutritionEatedStackView.add { view }
        }
        imageView.image = UIImage(named: viewModel.isOpen ? "minusGreen" : "plusCorner")
        firtsStackView.isHidden = !viewModel.isOpen
        secondStackView.isHidden = !viewModel.isOpen
        nutritionEatedStackView.isHidden = !viewModel.isOpen
    }
}




