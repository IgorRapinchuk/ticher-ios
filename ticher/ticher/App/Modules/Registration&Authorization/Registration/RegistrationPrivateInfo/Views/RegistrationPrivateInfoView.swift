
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
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
    var minPasswordCount: Int { 8 }
}

protocol RegistrationPrivateInfoViewEventsRespondable {
    func onContinueButtonTap(user: User)
    func onSignInButtonTap()
}

final class RegistrationPrivateInfoView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.delegate = self
    }
    
    private lazy var containerView = UIView()
    
    private lazy var headerView = UIView().then {
        $0.backgroundColor = .violet
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 28)
        $0.text = "Регистрация"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.text = "Пожалуйста, заполните информацию"
        $0.textColor = .white.withAlphaComponent(0.6)
    }
    
    private lazy var roleView = UIView().then {
        $0.backgroundColor = .clear
    }
    
    private lazy var roleCornerView = UIView().then {
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        $0.backgroundColor = .white
    }
    
    private lazy var inputStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
    }
    
    private lazy var emailTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: RegistrationInputType.email.rawValue,
            keyboardType: .emailAddress,
            title: "Ваш Email",
            placeholder: ". . .",
            validationText: "Некорректный e-mail",
            delegate: self,
            onCheckValidation: { [weak self] email in
                guard self?.canValidateEmail == true else { return true }
                return Validator.isValid(email: email)
            }
        ))
    }
                     
    private lazy var nameTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: RegistrationInputType.name.rawValue,
            keyboardType: .namePhonePad,
            title: "Как можно к вам обращаться?",
            placeholder: ". . .",
            delegate: self
        ))
    }
                     
    private lazy var passwordTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: RegistrationInputType.password.rawValue,
            title: "Придумайте пароль",
            placeholder: ". . .",
            validationText: "Пароль должен содержать не менее 8 символов",
            delegate: self,
            isSensitiveInfo: true,
            onCheckValidation: { [weak self] (password: String) in
                guard 
                    let self = self,
                    self.canValidatePassword == true else { return true }
                return password.count >= self.constants.minPasswordCount
            }
        ))
    }

    private lazy var continueButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Создать аккаунт", for: .normal)
        $0.setImage(UIImage(named: "starDisabled"), for: .disabled)
        $0.setImage(UIImage(named: "starEnabled"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.addTarget(self, action: #selector(onContinueButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var singInStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space4
    }
    
    private let signInLabel = UILabel().then {
        $0.text = "Уже есть аккаунт?"
        $0.textColor = .light
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
    }
    
    private lazy var singInButton = UIButton().then {
        let attributeString = NSMutableAttributedString(
                string: "Войти в систему",
                attributes: customAttributes
             )
        $0.setAttributedTitle(attributeString, for: .normal)
        $0.addTarget(self, action: #selector(onSignInButtonTap), for: .touchUpInside)
    }
    
    private let customAttributes: [NSAttributedString.Key: Any] = [
        .font: UIFont(font: FontFamily.Geologica.semibold, size: 14) ?? UIFont(),
        .foregroundColor: UIColor.dark
    ]

    // MARK: - Private Properties
    
    private var user = User()
    private var isEmailValid = false
    private var isPasswordValid = false
    private var isPasswordSame = false
    private var canValidateEmail = false
    private var canValidatePassword = false
    
    private lazy var responder = Weak(firstResponder(of: RegistrationPrivateInfoViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height != UIScreen.main.bounds.height
    }
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .violet
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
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
                        descriptionLabel
                    }
                    roleView.add(insets: .zero) {
                        roleCornerView.add {
                            inputStackView.add {
                                emailTextView
                                nameTextView
                                passwordTextView
                            }
                            continueButton
                            singInStackView.add {
                                signInLabel
                                singInButton
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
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
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space22)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        roleView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        inputStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        continueButton.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(inputStackView.snp.bottom).offset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        singInStackView.snp.makeConstraints { make in
            make.top.equalTo(continueButton.snp.bottom).offset(grid.space22)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.centerX.equalToSuperview()
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.scrollView.isScrollEnabled = size.height > .zero
            self.scrollView.contentInset.bottom = size.height > .zero ? size.height + self.grid.space32 : .zero
        }
    }
    
    @objc private func onContinueButtonTap() {
        responder.object?.onContinueButtonTap(user: user)
    }
    
    @objc private func onSignInButtonTap() {
        responder.object?.onSignInButtonTap()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func validateFields() {
        continueButton.isEnabled = isEmailValid && isPasswordValid && !user.name.isEmpty
    }
}

extension RegistrationPrivateInfoView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .violet : .white
    }
}

// MARK: - InputViewDelegate

extension RegistrationPrivateInfoView: InputViewDelegate {
    func textFieldDidBeginEditing(id: Int) {
        switch RegistrationInputType(rawValue: id) {
        case .email:
            emailTextView.setupCustomBorderColor(borderWidth: grid.space2, borderColor: .violet)
        case .name:
            nameTextView.setupCustomBorderColor(borderWidth: grid.space2, borderColor: .violet)
        case .password:
            passwordTextView.setupCustomBorderColor(borderWidth: grid.space2, borderColor: .violet)
        default:
            break
        }
    }
    
    func onEditingChanged(with text: String, id: Int) {
        switch RegistrationInputType(rawValue: id) {
        case .email:
            user.email = text
            isEmailValid = Validator.isValid(email: user.email)
        case .name:
            user.name = text
        case .password:
            user.password = text.removeSpaces()
            isPasswordValid = user.password.count >= constants.minPasswordCount
        default:
            break
        }
        validateFields()
    }
    
    func textFieldDidEndEditing(id: Int) {
        emailTextView.setupCustomBorderColor(borderColor: .violet)
        switch RegistrationInputType(rawValue: id) {
        case .email:
            isEmailValid = Validator.isValid(email: emailTextView.textField.text ?? "")
            validateFields()
            emailTextView.setupValidation(isValid: isEmailValid)
            canValidateEmail = true
            emailTextView.setupCustomBorderColor(borderColor: .bg)
        case .name:
            nameTextView.setupCustomBorderColor(borderColor: .bg)
        case .password:
            isPasswordValid = user.password.count >= constants.minPasswordCount
            validateFields()
            passwordTextView.setupValidation(isValid: isPasswordValid)
            canValidatePassword = true
            passwordTextView.setupCustomBorderColor(borderColor: .bg)
        default:
            break
        }
    }

}
