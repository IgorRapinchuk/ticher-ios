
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
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol ProductDetailsViewEventsRespondable {
    func onBackButtonTapped()
    func onCloseButtonTapped()
    func eatingViewTapped()
    func saveQuantity(_ text: String)
    func addButtonTapped()
    func addFavouriteTapped()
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
    
    private lazy var quantityView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: .zero,
            keyboardType: .numberPad,
            title: "Количество, гр",
            placeholder: ". . .",
            validationText: "Введите количество",
            delegate: self
        ))
    }
    
    private lazy var eatingView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: 1,
            keyboardType: .default,
            title: "Прием пищи*",
            placeholder: ". . .",
            validationText: "Выберите прием пищи",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
            delegate: self,
            isEditingEnabled: false
        ))
    }
    
    private lazy var addButton = BaseButton<VioletButtonStyle>().then {
        $0.setTitle("Добавить", for: .normal)
        $0.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    private lazy var addFavouriteButton = BaseButton<VioletBorderButtonStyle>().then {
        $0.setImage(UIImage(named: "like"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.setTitle("Добавить в избранное", for: .normal)
        $0.addTarget(self, action: #selector(addFavouriteTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: ProductDetailsViewEventsRespondable.self))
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
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(eatingViewTapped))
        eatingView.addGestureRecognizer(tapGesture)
        let contentTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(contentTapGesture)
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
            quantityView
            eatingView
            addButton
            addFavouriteButton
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
        
        quantityView.snp.makeConstraints { make in
            make.top.equalTo(secondStackView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        eatingView.snp.makeConstraints { make in
            make.top.equalTo(quantityView.snp.bottom).offset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        addButton.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(eatingView.snp.bottom).offset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        addFavouriteButton.snp.makeConstraints { make in
            make.top.equalTo(addButton.snp.bottom).offset(grid.space22)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onCloseButtonTapped() {
        responder.object?.onCloseButtonTapped()
    }
    
    @objc private func eatingViewTapped() {
        responder.object?.eatingViewTapped()
    }
    
    @objc private func addButtonTapped() {
        responder.object?.addButtonTapped()
    }
    
    @objc private func addFavouriteTapped() {
        responder.object?.addFavouriteTapped()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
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
    
    func configureAddButton(isEnabled: Bool) {
        addButton.isEnabled = isEnabled
    }
    
    func configureText(_ text: String, id: Int) {
        switch id {
        case .zero:
            break
        case 1:
            eatingView.updateText(with: text)
        default:
            break
        }
    }
    
    func setupValidation(isValid: Bool, id: Int) {
        switch id {
        case .zero:
            quantityView.setupValidation(isValid: isValid)
        case 1:
            eatingView.setupValidation(isValid: isValid)
        default:
            break
        }
    }
}

// MARK: - InputViewDelegate

extension ProductDetailsView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        responder.object?.saveQuantity(text)
    }
    
    func textFieldDidEndEditing(id: Int) {
        quantityView.setupValidation(isValid: quantityView.textField.text != "")
    }
}



