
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
}

protocol RecoveryPasswordViewEventsRespondable {
    func onConfirmButtonTap(email: String)
}

final class RecoveryPasswordView: UIView {
    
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
        $0.text = "Восстановить пароль"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.text = "Введите email, указанный при регистрации"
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
    
    private lazy var emailTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: AuthorizationInputType.login.rawValue,
            keyboardType: .emailAddress,
            title: "Email",
            placeholder: ". . .",
            hintText: "Мы отправим на этот адрес инструкции по восстановлению доступа к вашему кабинету.",
            validationText: "Некорректный e-mail",
            delegate: self,
            onCheckValidation: { [weak self] email in
                guard self?.canValidateEmail == true else { return true }
                return Validator.isValid(email: email)
            }
        ))
    }

    private lazy var confirmButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Подтвердить", for: .normal)
        $0.setImage(UIImage(named: "checkDisabled"), for: .disabled)
        $0.setImage(UIImage(named: "checkEnabled"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.addTarget(self, action: #selector(onConfirmButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    // MARK: - Private Properties
    
    private var email = String()
    private var isEmailValid = false
    private var canValidateEmail = false
    
    private lazy var responder = Weak(firstResponder(of: RecoveryPasswordViewEventsRespondable.self))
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
                                emailTextView
                            }
                            confirmButton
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
        
        confirmButton.snp.makeConstraints { make in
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
    
    @objc private func onConfirmButtonTap() {
        responder.object?.onConfirmButtonTap(email: email)
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func validateFields() {
        confirmButton.isEnabled = isEmailValid
    }
    
    // MARK: - Public Methods

}

extension RecoveryPasswordView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .violet : .white
    }
}

// MARK: - InputViewDelegate

extension RecoveryPasswordView: InputViewDelegate {
    
    func onEditingChanged(with text: String, id: Int) {
        email = text
        isEmailValid = Validator.isValid(email: email)
        validateFields()
    }
    
    func textFieldDidEndEditing(id: Int) {
        isEmailValid = Validator.isValid(email: email)
        validateFields()
        emailTextView.setupValidation(isValid: isEmailValid)
        canValidateEmail = true
    }

}
