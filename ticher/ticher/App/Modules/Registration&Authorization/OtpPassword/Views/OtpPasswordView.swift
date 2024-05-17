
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
    var inputTextLimit: Int { 6 }
    var incrementCounter: Int { 1 }
}

protocol OtpPasswordViewEventsRespondable {
    func onContinueButtonTap(code: String)
    func onSendOtpButtonTap()
}

final class OtpPasswordView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
    }
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .violet
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 28)
        $0.text = "Введите код"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.numberOfLines = .zero
        $0.textColor = .white.withAlphaComponent(0.6)
    }
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var errorTitle = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
        $0.textColor = .red
        $0.text = "Неверный код"
    }
    
    private lazy var codeStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
        $0.spacing = grid.space16
    }
    
    private lazy var firstTextField = CodeTextField().then {
        $0.tag = 0
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }
    
    private lazy var secondTextField = CodeTextField().then {
        $0.tag = 1
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }
    
    private lazy var thirdTextField = CodeTextField().then {
        $0.tag = 2
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }
    
    private lazy var fourthTextField = CodeTextField().then {
        $0.tag = 3
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }
    
    private lazy var fifthTextField = CodeTextField().then {
        $0.tag = 4
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }
    
    private lazy var sixthTextField = CodeTextField().then {
        $0.tag = 5
        $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        $0.delegate = self
        $0.deleteDelegate = self
        $0.configure(with: CodeTextField.ViewModel(dividerBackgroundColor: UIColor.white.withAlphaComponent(0.6)))
    }

    private lazy var continueButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Продолжить", for: .normal)

        $0.addTarget(self, action: #selector(onContinueButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    
    private lazy var otpStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space4
    }
    
    private let otpLabel = UILabel().then {
        $0.text = "Не получили код?"
        $0.textColor = .white
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
    }
    
    private lazy var otpButton = UIButton().then {
        $0.addTarget(self, action: #selector(onSendOtpButtonTap), for: .touchUpInside)
    }
    
    private let customAttributes: [NSAttributedString.Key: Any] = [
        .font: UIFont(font: FontFamily.Geologica.semibold, size: 14) ?? UIFont(),
        .foregroundColor: UIColor.white.withAlphaComponent(0.6)
    ]

    // MARK: - Private Properties
    
    private var currentSecurityCode: String = ""
    private var isRemoveLetter = false
    private var codeTextFields: [CodeTextField] = []
    
    private lazy var responder = Weak(firstResponder(of: OtpPasswordViewEventsRespondable.self))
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
        addSubviews()
        makeConstraints()
        (codeStackView.arrangedSubviews[safe: .zero] as? UITextField)?.becomeFirstResponder()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    titleLabel
                    descriptionLabel
                    stackView.add {
                        codeStackView.add {
                            firstTextField
                            secondTextField
                            thirdTextField
                            fourthTextField
                            fifthTextField
                            sixthTextField
                        }
                        errorTitle
                    }
                    otpStackView.add {
                        otpLabel
                        otpButton
                    }
                    continueButton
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
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(descriptionLabel.snp.bottom).offset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        continueButton.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        otpStackView.snp.makeConstraints { make in
            make.top.equalTo(continueButton.snp.bottom).offset(grid.space22)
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
    
    @objc private func textFieldDidChange(_ sender: UITextField) {
        if isRemoveLetter {
            let previosTag = sender.tag - constants.incrementCounter
            if let textField = codeStackView.arrangedSubviews[safe: previosTag] as? UITextField {
                textField.becomeFirstResponder()
                if !currentSecurityCode.isEmpty {
                    currentSecurityCode.removeLast()
                }
            }
        } else {
            let nextTag = sender.tag + constants.incrementCounter
            if let textField = codeStackView.arrangedSubviews[safe: nextTag] as? UITextField {
                textField.becomeFirstResponder()
            }
        }
        codeStackView.arrangedSubviews.forEach {
            ($0 as? CodeTextField)?.configure(
                with: CodeTextField.ViewModel(
                    dividerBackgroundColor: ($0 as? CodeTextField)?.text == ""
                    ? UIColor.white.withAlphaComponent(0.6)
                    : .white
                )
            )
        }
        errorTitle.isHidden = true
        continueButton.isEnabled = constants.inputTextLimit == currentSecurityCode.count
    }
    
    @objc private func onContinueButtonTap() {
        responder.object?.onContinueButtonTap(code: currentSecurityCode)
    }
    
    @objc private func onSendOtpButtonTap() {
        responder.object?.onSendOtpButtonTap()
    }

}

// MARK: - OTPCodeInputView

extension OtpPasswordView: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.text = ""
    }
    
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        isRemoveLetter = string.isEmpty
        
        if isRemoveLetter {
            if textField.text?.isEmpty == false && textField.text == " " {
                return true
            } else if textField.text?.isEmpty == false {
                if !currentSecurityCode.isEmpty {
                    textField.text = ""
                    currentSecurityCode.removeLast()
                    continueButton.isEnabled = constants.inputTextLimit == currentSecurityCode.count
                }
                return false
            }
        }
        
        textField.text = ""
        let notAvailableCharacterSet = CharacterSet.decimalDigits.inverted
        let result = string.rangeOfCharacter(from: notAvailableCharacterSet)
        guard result == nil else { return false }
        
        if (currentSecurityCode + string).count > constants.inputTextLimit {
            currentSecurityCode.removeLast()
            currentSecurityCode.append(contentsOf: string)
            return true
        } else {
            currentSecurityCode.append(contentsOf: string)
            return true
        }
    }
}

extension OtpPasswordView: CodeTextFieldDeleteDelegate {
    func didDeleteTapped(sender: UITextField) {
        isRemoveLetter = sender.text?.isEmpty ?? false
        textFieldDidChange(sender)
    }
}

// MARK: - Configurable

extension OtpPasswordView: Configurable {
    struct ViewModel {
        var email: String
        var backgroundDivider: UIColor
        var isErrorTitleHidden: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        descriptionLabel.text = "Пожалуйста, введите 6-значный код, который мы отправили вам почту \(viewModel.email)"
        codeStackView.arrangedSubviews.forEach { ($0 as? CodeTextField)?
                .configure(with: CodeTextField.ViewModel(dividerBackgroundColor: viewModel.backgroundDivider))
        }
        errorTitle.isHidden = viewModel.isErrorTitleHidden
    }
    
    func configureOtpTimer(text: String, isEnabledButton: Bool) {
        let attributeString = NSMutableAttributedString(
                string: text,
                attributes: customAttributes
             )
        otpButton.setAttributedTitle(attributeString, for: .normal)
        otpButton.isEnabled = isEnabledButton
    }
}
