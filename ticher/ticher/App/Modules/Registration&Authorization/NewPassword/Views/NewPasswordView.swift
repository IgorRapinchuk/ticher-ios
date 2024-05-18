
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

protocol NewPasswordViewEventsRespondable {
    func onSaveButtonTap(password: String)
}

final class NewPasswordView: UIView {
    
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
        $0.text = "Новый пароль"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.text = "Пожалуйста, введите новый пароль"
        $0.textColor = .white.withAlphaComponent(0.6)
    }
    
    private lazy var roleView = UIView().then {
        $0.backgroundColor = .violet
    }
    
    private lazy var roleCornerView = UIView().then {
        $0.backgroundColor = .white
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
    }
    
    private lazy var inputStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
    }
                     
    private lazy var newPasswordTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: NewPasswordInputType.newPassword.rawValue,
            title: "Придумайте пароль",
            placeholder: ". . .",
            hintText: "Пароль должен содержать не менее 8 символов, минимум одну заглавную букву и цифру",
            validationText: "Некорректный пароль",
            delegate: self,
            isSensitiveInfo: true,
            onCheckValidation: { [weak self] (password: String) in
                guard 
                    let self = self,
                    self.canValidatePassword == true else { return true }
                return 
                    password.count >= self.constants.minPasswordCount &&
                    password.filter { $0.isUppercase }.count > .zero &&
                    password.filter { $0.isNumber }.count > .zero
            }
        ))
    }
    
    private lazy var confirmPasswordTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: NewPasswordInputType.confirmPassword.rawValue,
            title: "Повторите пароль",
            placeholder: ". . .",
            validationText: "Пароли не совпадают",
            delegate: self,
            isSensitiveInfo: true,
            onCheckValidation: { [weak self] (password: String) in
                guard
                    let self = self,
                    self.canValidateConfirmPassword == true else { return true }
                return self.confirmPassword == self.newPassword
            }
        ))
    }


    private lazy var continueButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Сохранить", for: .normal)
        $0.setImage(UIImage(named: "checkDisabled"), for: .disabled)
        $0.setImage(UIImage(named: "checkEnabled"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.addTarget(self, action: #selector(onSaveButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    // MARK: - Private Properties
    
    private var newPassword = String()
    private var confirmPassword = String()
    private var isConfirmPasswordValid = false
    private var isPasswordValid = false
    private var canValidateConfirmPassword = false
    private var canValidatePassword = false
    
    private lazy var responder = Weak(firstResponder(of: NewPasswordViewEventsRespondable.self))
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
                                newPasswordTextView
                                confirmPasswordTextView
                            }
                            continueButton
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
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.scrollView.isScrollEnabled = size.height > .zero
            self.scrollView.contentInset.bottom = size.height > .zero ? size.height + self.grid.space32 : .zero
        }
    }
    
    @objc private func onSaveButtonTap() {
        responder.object?.onSaveButtonTap(password: newPassword)
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func validateFields() {
        continueButton.isEnabled = isPasswordValid && isConfirmPasswordValid
    }
}

extension NewPasswordView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .violet : .white
    }
}

// MARK: - InputViewDelegate

extension NewPasswordView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        switch NewPasswordInputType(rawValue: id) {
        case .newPassword:
            newPassword = text.removeSpaces()
            isPasswordValid =
            newPassword.count >= self.constants.minPasswordCount &&
            newPassword.filter { $0.isUppercase }.count > .zero &&
            newPassword.filter { $0.isNumber }.count > .zero
        case .confirmPassword:
            confirmPassword = text.removeSpaces()
            isConfirmPasswordValid = confirmPassword == newPassword
        default:
            break
        }
        validateFields()
    }
    
    func textFieldDidEndEditing(id: Int) {
        switch NewPasswordInputType(rawValue: id) {
        case .newPassword:
            isPasswordValid =
            newPassword.count >= self.constants.minPasswordCount &&
            newPassword.filter { $0.isUppercase }.count > .zero &&
            newPassword.filter { $0.isNumber }.count > .zero
            validateFields()
            newPasswordTextView.setupValidation(isValid: isPasswordValid)
            canValidatePassword = true
        case .confirmPassword:
            isConfirmPasswordValid = confirmPassword == newPassword
            validateFields()
            confirmPasswordTextView.setupValidation(isValid: isConfirmPasswordValid)
            canValidateConfirmPassword = true
        default:
            break
        }
    }

}
