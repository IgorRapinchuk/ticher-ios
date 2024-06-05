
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

protocol SignInViewEventsRespondable {
    func onSignInButtonTap(user: User)
    func onRegisterButtonTap()
    func onTapRemindPassword()
}

final class SignInView: UIView {
    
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
        $0.text = "Вход"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.text = "Пожалуйста, заполните информацию"
        $0.textColor = .white.withAlphaComponent(0.6)
    }
    
    private lazy var roleView = UIView().then {
        $0.backgroundColor = .violet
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
    
    private lazy var loginTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: AuthorizationInputType.login.rawValue,
            keyboardType: .emailAddress,
            title: "Логин или Email",
            placeholder: ". . .",
            validationText: "Email не найден",
            delegate: self,
            onCheckValidation: { [weak self] email in
                guard self?.canValidateLogin == true else { return true }
                return Validator.isValid(email: email)
            }
        ))
    }
                     
    private lazy var passwordTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: AuthorizationInputType.password.rawValue,
            title: "Пароль",
            rightText: "Напомнить",
            rightTextButtonAction: { [weak self] in
                self?.responder.object?.onTapRemindPassword()
            },
            placeholder: ". . .",
            validationText: "Неверный пароль",
            delegate: self,
            isSensitiveInfo: true
        ))
    }

    private lazy var continueButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Войти", for: .normal)
        $0.setImage(UIImage(named: "userDisabled"), for: .disabled)
        $0.setImage(UIImage(named: "userEnabled"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.addTarget(self, action: #selector(onSignInButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var singInStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space4
    }
    
    private let signInLabel = UILabel().then {
        $0.text = "Нет аккаунта?"
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
    }
    
    private lazy var singInButton = UIButton().then {
        let attributeString = NSMutableAttributedString(
                string: "Перейти к регистрации",
                attributes: customAttributes
             )
        $0.setAttributedTitle(attributeString, for: .normal)
        $0.addTarget(self, action: #selector(onRegisterButtonTap), for: .touchUpInside)
    }
    
    private let customAttributes: [NSAttributedString.Key: Any] = [
        .font: UIFont(font: FontFamily.Geologica.semibold, size: 14),
        .foregroundColor: UIColor.darkGray
    ]

    // MARK: - Private Properties
    
    private var user = User()
    private var isLoginValid = false
    private var canValidateLogin = false
    
    private lazy var responder = Weak(firstResponder(of: SignInViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height >= UIScreen.main.bounds.height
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
                                loginTextView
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
    
    @objc private func onSignInButtonTap() {
        responder.object?.onSignInButtonTap(user: user)
    }
    
    @objc private func onRegisterButtonTap() {
        responder.object?.onRegisterButtonTap()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func validateFields() {
        continueButton.isEnabled = isLoginValid && !user.password.isEmpty
    }
    
    // MARK: - Public Methods
    
    func setupCustomBorderColor(type: AuthorizationInputType, borderWidth: CGFloat = .zero, borderColor: UIColor) {
        switch type {
        case .login:
            loginTextView.setupCustomBorderColor(borderWidth: borderWidth, borderColor: borderColor)
        case .password:
            passwordTextView.setupCustomBorderColor(borderWidth: borderWidth, borderColor: borderColor)
        }
    }
}

extension SignInView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .violet : .white
    }
}

// MARK: - InputViewDelegate

extension SignInView: InputViewDelegate {
    
    func onEditingChanged(with text: String, id: Int) {
        switch AuthorizationInputType(rawValue: id) {
        case .login:
            user.email = text
            isLoginValid = Validator.isValid(email: user.email)
        case .password:
            user.password = text.removeSpaces()
        default:
            break
        }
        validateFields()
    }
    
    func textFieldDidEndEditing(id: Int) {
        switch AuthorizationInputType(rawValue: id) {
        case .login:
            isLoginValid = Validator.isValid(email: loginTextView.textField.text ?? "")
            validateFields()
            loginTextView.setupValidation(isValid: isLoginValid, errorText: "Некорректный e-mail")
            canValidateLogin = true
        default:
            break
        }
    }

}
