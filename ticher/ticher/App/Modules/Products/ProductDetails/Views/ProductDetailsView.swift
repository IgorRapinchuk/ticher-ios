
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol ProductDetailsViewEventsRespondable {
    func onBackButtonTapped()
    func onCloseButtonTapped()
}

final class ProductDetailsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .horizontal
        $0.distribution = .fillProportionally
    }
    
    private var title = UILabel().then {
        $0.textAlignment = .center
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private var backButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.black), for: .normal)
        $0.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
    }
    
    private var closeButton = UIButton().then {
        $0.setImage(UIImage(named: "close"), for: .normal)
        $0.addTarget(self, action: #selector(onCloseButtonTapped), for: .touchUpInside)
    }
    
    private lazy var firtsStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space6
        $0.distribution = .fillEqually
    }
    
    private lazy var secondStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space6
        $0.distribution = .fillEqually
    }
    
    private lazy var caloriesView = ProductNutritionalValueDetailsView()
    
    private lazy var proteinsView = ProductNutritionalValueDetailsView()
    
    private lazy var fatsView = ProductNutritionalValueDetailsView()

    private lazy var carbohydratesView = ProductNutritionalValueDetailsView()
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: ProductDetailsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                backButton
                title
                closeButton
            }
            firtsStackView.add {
                caloriesView
                proteinsView
            }
            secondStackView.add {
                fatsView
                carbohydratesView
            }
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        firtsStackView.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        secondStackView.snp.makeConstraints { make in
            make.top.equalTo(firtsStackView.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onCloseButtonTapped() {
        responder.object?.onCloseButtonTapped()
    }
}

// MARK: - Configurable

extension ProductDetailsView: Configurable {
    struct ViewModel {
        let title: String
        let caloriesViewModel: ProductNutritionalValueDetailsView.ViewModel
        let proteinsViewModel: ProductNutritionalValueDetailsView.ViewModel
        let fatsViewModel: ProductNutritionalValueDetailsView.ViewModel
        let carbohydratesViewModel: ProductNutritionalValueDetailsView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        title.text = viewModel.title
        caloriesView.configure(with: viewModel.caloriesViewModel)
        proteinsView.configure(with: viewModel.proteinsViewModel)
        fatsView.configure(with: viewModel.fatsViewModel)
        carbohydratesView.configure(with: viewModel.carbohydratesViewModel)
    }
}



