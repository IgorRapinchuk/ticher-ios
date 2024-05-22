
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space46: CGFloat { 46 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol OnboardingViewEventsRespondable {
    func onPreviousButtonTap()
    func onContinueButtonTap(user: UserOnboarding)
    func tapGender()
}

final class OnboardingView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private lazy var headerView = UIImageView().then {
        $0.image = UIImage(named: "onboardingStep1")
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 28)
        $0.text = "Онбординг"
        $0.textColor = .white
    }
    
    private lazy var contentCornerView = UIView().then {
        $0.backgroundColor = .white
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
    }
    
    private lazy var inputStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
    }
    
    private lazy var genderTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.gender.rawValue,
            keyboardType: .default,
            title: "Ваш пол",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.light)),
            delegate: self,
            onSelect: { [weak self] in
            },
            onSelectRightView: { [weak self] in
            },
            isEditingEnabled: false
        ))
    }
                     
    private lazy var weightTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.weight.rawValue,
            keyboardType: .numberPad,
            title: "Ваш вес, кг",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.light)),
            delegate: self
        ))
    }
    
    private lazy var ageTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.age.rawValue,
            keyboardType: .numberPad,
            title: "Ваш возраст, лет",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.light)),
            delegate: self
        ))
    }
    
    private lazy var heightTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.height.rawValue,
            keyboardType: .numberPad,
            title: "Ваш рост, см",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.light)),
            delegate: self
        ))
    }
    
    private lazy var buttonStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
        $0.spacing = 16
    }
    
    private lazy var previousButton = BaseButton<VioletBorderButtonStyle>().then {
        $0.setImage(UIImage(named: "onboardingArrowLeft"), for: .normal)
        $0.addTarget(self, action: #selector(onPreviousButtonTap), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    private lazy var continueButton = BaseButton<VioletButtonStyle>().then {
        $0.setImage(UIImage(named: "onboardingArrowRight"), for: .normal)
        $0.addTarget(self, action: #selector(onContinueButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: OnboardingViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private var userOnboarding = UserOnboarding()
    private var isGenderEntered = false
    private var isAgeEntered = false
    private var isWeightEntered = false
    private var isHeightEntered = false
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height >= UIScreen.main.bounds.height
    }
    
    // MARK: - Public Methods
    
    func setGender(_ gender: OnboardingGender) {
        genderTextView.textField.text = gender.getGenderString()
        isGenderEntered = true
        validateFields()
    }
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
        let genderTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapGenderView))
        genderTextView.addGestureRecognizer(genderTapGesture)
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    headerView.add {
                        titleLabel
                    }
                    contentCornerView.add {
                        inputStackView.add {
                            genderTextView
                            weightTextView
                            ageTextView
                            heightTextView
                        }
                        buttonStackView.add {
                            previousButton
                            continueButton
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
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentCornerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(-grid.space22)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        inputStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        buttonStackView.snp.makeConstraints { make in
            make.top.equalTo(inputStackView.snp.bottom).offset(grid.space40)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.scrollView.contentInset.bottom = size.height > .zero ? size.height + self.grid.space32 : .zero
        }
    }
    
    @objc private func onContinueButtonTap() {
        responder.object?.onContinueButtonTap(user: userOnboarding)
    }
    
    @objc private func tapGenderView() {
        responder.object?.tapGender()
    }
    
    @objc private func onPreviousButtonTap() {
        responder.object?.onPreviousButtonTap()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func validateFields() {
        continueButton.isEnabled = isGenderEntered && isAgeEntered && isWeightEntered && isHeightEntered
    }
}

// MARK: - InputViewDelegate

extension OnboardingView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        switch OnboardingFirstStep(rawValue: id) {
        case .weight:
            isWeightEntered = true
            userOnboarding.weight = Int(text) ?? .zero
        case .age:
            isAgeEntered = true
            userOnboarding.age = Int(text) ?? .zero
        case .height:
            isHeightEntered = true
            userOnboarding.height = Int(text) ?? .zero
        default:
            break
        }
        validateFields()
    }
    
    func textFieldDidEndEditing(id: Int) {
        switch OnboardingFirstStep(rawValue: id) {
        case .weight:
            weightTextView.setupValidation(isValid: isWeightEntered)
        case .age:
            ageTextView.setupValidation(isValid: isAgeEntered)
        case .height:
            heightTextView.setupValidation(isValid: isHeightEntered)
        default:
            break
        }
        validateFields()
    }
}

