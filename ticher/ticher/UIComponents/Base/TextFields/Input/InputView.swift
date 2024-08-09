//
//  InputView.swift
//  FKN
//
//  Created by Valeria Pivchik on 04/10/2023.
//

import UIKit

protocol InputViewDelegate: AnyObject {
    func onEditingChanged(with text: String, id: Int)
    func onEditingDidEndOnExit()
    func textFieldDidEndEditing(id: Int)
    func textFieldDidBeginEditing(id: Int)
    func onHeightUpdated()
}

extension InputViewDelegate {
    func textFieldDidEndEditing(id: Int) {}
    func textFieldDidBeginEditing(id: Int) {}
    func onHeightUpdated() {}
    func onEditingDidEndOnExit() {}
}

final class InputView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space4
    }
    
    private lazy var titleStackView = UIStackView().then {
        $0.axis = .horizontal
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textAlignment = .left
    }
    
    private lazy var hintTextLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
        $0.textColor = .lightGray
        $0.numberOfLines = .zero
        $0.isHidden = true
    }
    
    private lazy var rightTextButton = UIButton().then {
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.setTitleColor(.violet, for: .normal)
        $0.titleLabel?.textAlignment = .right
        $0.addTarget(self, action: #selector(onRightTextButtonTapped), for: .touchUpInside)
    }
    
    private lazy var validationTextLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 12)
        $0.textColor = .red
        $0.isHidden = true
        $0.numberOfLines = .zero
    }
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .bgGray
        $0.layer.cornerRadius =  grid.space24
    }
    
    private(set) lazy var textField = UITextField().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.autocorrectionType = .no
        $0.addTarget(self, action: #selector(onEditingChanged), for: .editingChanged)
        $0.addTarget(self, action: #selector(onEditingDidEndOnExit), for: .editingDidEndOnExit)
        $0.delegate = self
    }
    
    private lazy var lookButton = UIButton().then {
        $0.setImage(UIImage(named: "show")?.withRenderingMode(.alwaysTemplate), for: .selected)
        $0.setImage(UIImage(named: "hidden")?.withRenderingMode(.alwaysTemplate), for: .normal)
        $0.tintColor = .darkGray
        $0.addTarget(self, action: #selector(onLookTapped), for: .touchUpInside)
        $0.isHidden = true
    }
    
    private weak var delegate: InputViewDelegate?
    private var customAction: VoidBlock?
    private var customRightViewAction: VoidBlock?
    private var rightTextButtonAction: VoidBlock?
    var onCheckValidation: ((String) -> Bool)?
    private var whiteSpaceCheckingNeeded: Bool = false
    private var maxCharacters: Int?
    
    var id: Int = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubviews()
        makeConstraints()
    }
    
    required init?(coder aDecoder: NSCoder) {
        nil
    }
    
    // MARK: - Public Methods
    
    func updateText(with text: String) {
        textField.text = text
    }
    
    func disableEditingState() {
        validationTextLabel.isHidden = true
        contentView.layer.borderWidth = 0
    }
    
    func setDisabled() {
        textField.isEnabled = false
    }
    
    func beginEditingTextField() {
        textField.becomeFirstResponder()
    }
    
    func setupHintText(text: String?) {
        hintTextLabel.isHidden = text == nil
        hintTextLabel.text = text
    }
    
    func setupCustomBorderColor(borderWidth: CGFloat = .zero, borderColor: UIColor) {
        contentView.layer.borderColor = borderColor.cgColor
        contentView.layer.borderWidth = borderWidth
    }
    
    func setupValidation(isValid: Bool, errorText: String? = nil) {
        if let errorText {
            validationTextLabel.text = errorText
        }
        UIView.animate(
            withDuration: 0.18,
            delay: .zero,
            options: isValid ? .curveEaseIn : .curveEaseOut,
            animations:  { [weak self] in
                self?.validationTextLabel.setHidden(isValid ? true : false, animated: true)
                self?.contentView.layer.borderWidth = isValid ? 0 : 2
                self?.contentView.layer.borderColor = isValid ? UIColor.violet.cgColor : UIColor.red.cgColor
            }
        )
        delegate?.onHeightUpdated()
    }
    
    // MARK: - Private Methods
    
    private func addSubviews() {
        add {
            stackView.add {
                titleStackView.add {
                    titleLabel
                    rightTextButton
                }
                contentView.add {
                    textField
                }
                hintTextLabel
                validationTextLabel
            }
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        textField.snp.makeConstraints {
            $0.height.equalTo(50)
            $0.top.bottom.equalToSuperview()
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.trailing.equalToSuperview().inset(grid.space16)
        }
        stackView.setCustomSpacing(grid.space8, after: contentView)
        stackView.setCustomSpacing(grid.space4, after: hintTextLabel)
    }
    
    @objc private func onEditingChanged() {
        guard let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = UIColor.violet.cgColor
            return
        }
        delegate?.onEditingChanged(with: text, id: id)
        // for cases when validation needed
        
        guard let onCheckValidation else {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = UIColor.violet.cgColor
            return
        }
        UIView.animate(
            withDuration: 0.18,
            delay: .zero,
            options: onCheckValidation(text)  ? .curveEaseIn : .curveEaseOut
        ) { [weak self] in
            self?.validationTextLabel.setHidden(onCheckValidation(text) ? true : false, animated: true) 
            self?.contentView.layer.borderWidth = 2
            self?.contentView.layer.borderColor = onCheckValidation(text) ? UIColor.violet.cgColor : UIColor.red.cgColor
        }
        delegate?.onHeightUpdated()
    }
    
    @objc private func onEditingDidEndOnExit() {
        delegate?.onEditingDidEndOnExit()
    }
    
    @objc private func onLookTapped() {
        textField.isSecureTextEntry = lookButton.isSelected
        lookButton.isSelected.toggle()
    }
    
    @objc private func onRightTextButtonTapped() {
        rightTextButtonAction?()
    }
    
    private func addCustomInputGesture(withAction action: @escaping VoidBlock) {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(customTapHandle))
        textField.addGestureRecognizer(tapGesture)
    }
    
    @objc private func customTapHandle() {
        customAction?()
    }
    
    @objc private func customRightViewTapHandle() {
        if customRightViewAction == nil {
            customAction?()
        } else {
            customRightViewAction?()
        }
    }
    
    @objc func doneButtonAction(){
        textField.resignFirstResponder()
    }
}

// MARK: - UITextFieldDelegate

extension InputView: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        delegate?.textFieldDidBeginEditing(id: id)
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        delegate?.textFieldDidEndEditing(id: id)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let maxCharacters = maxCharacters {
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            return updatedText.count <= maxCharacters
        } else {
            if whiteSpaceCheckingNeeded {
                if string.contains(" ") {
                    return false
                } else {
                    return true
                }
            } else {
                return true
            }
        }
    }
}

// MARK: - Configurable

extension InputView: Configurable {
    enum TextFieldRightViewType {
        case image(image: UIImage?)
        case text(text: String)
    }
    
    struct ViewModel {
        var id: Int = .zero
        var keyboardType: UIKeyboardType = .default
        let title: String
        var rightText: String? = nil
        var rightTextButtonAction: VoidBlock? = nil
        var text: String? = nil
        let placeholder: String
        var hintText: String? = nil
        var validationText: String? = nil
        var rightViewType: TextFieldRightViewType? = nil
        var isClearButtonNeeded: Bool = false
        var leftViewImage: UIImage? = nil
        var delegate: InputViewDelegate? = nil
        var isSensitiveInfo: Bool = false
        var onSelect: VoidBlock? = nil
        var onSelectRightView: VoidBlock? = nil
        var onCheckValidation: ((String) -> Bool)? = nil
        var isEditingEnabled: Bool = true
        var isDoneButtonNeeded: Bool = false
        var whiteSpaceCheckingNeeded: Bool = false
        var customTint: UIColor? = nil
        var customBorder: UIColor? = nil
        var maxCharacters: Int? = nil
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        delegate = viewModel.delegate
        titleLabel.text = viewModel.title
        textField.text = viewModel.text
        textField.attributedPlaceholder = NSAttributedString(
            string: viewModel.placeholder ?? "",
            attributes: [
                NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.semibold, size: 16)
            ]
        )
        textField.keyboardType = viewModel.keyboardType
        textField.isSecureTextEntry = viewModel.isSensitiveInfo
        configureAdditionalViews(with: viewModel)
        validationTextLabel.text = viewModel.validationText
        onCheckValidation = viewModel.onCheckValidation
        
        if let onSelect = viewModel.onSelect {
            customAction = onSelect
            addCustomInputGesture(withAction: onSelect)
        }
        
        if let hintText = viewModel.hintText {
            hintTextLabel.text = hintText
            hintTextLabel.isHidden = false
        } else {
            hintTextLabel.isHidden = true
        }
        
        rightTextButtonAction = viewModel.rightTextButtonAction
        
        if let rightText = viewModel.rightText {
            rightTextButton.setTitle(rightText, for: .normal)
        }
        
        if !viewModel.isEditingEnabled {
            textField.isEnabled = false
        } else {
            textField.isEnabled = true
        }
        
        if let maxCharacters = viewModel.maxCharacters {
            self.maxCharacters = maxCharacters
        }
        
        if let customTint = viewModel.customTint {
            textField.textColor = customTint
        }
        
        if let customBorder = viewModel.customBorder {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = customBorder.cgColor
        }
        
        if viewModel.isDoneButtonNeeded {
            let doneToolbar: UIToolbar = UIToolbar(frame: CGRect.init(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50))
            doneToolbar.barStyle = .default

            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let done: UIBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(self.doneButtonAction))

            let items = [flexSpace, done]
            doneToolbar.items = items
            doneToolbar.sizeToFit()

            textField.inputAccessoryView = doneToolbar
            
            if viewModel.title.isEmpty {
                titleLabel.isHidden = true 
            }
        }
        whiteSpaceCheckingNeeded = viewModel.whiteSpaceCheckingNeeded
    }
    
    private func configureAdditionalViews(with viewModel: ViewModel) {
        if viewModel.isSensitiveInfo {
            lookButton.isHidden = false
            textField.rightView = lookButton
            textField.rightViewMode = .always
        } else if viewModel.isClearButtonNeeded {
            textField.clearButtonMode = .whileEditing
        } else {
            switch viewModel.rightViewType {
            case let .image(image):
                let imageView = UIImageView(image: image)
                imageView.isUserInteractionEnabled = false
                let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
                paddingView.add { imageView }
                if let onSelectRightView = viewModel.onSelectRightView {
                    customRightViewAction = onSelectRightView
                }
                imageView.frame = .init(origin: .zero, size: .init(width: 20, height: 20))
                textField.rightView = paddingView
                textField.rightView?.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(customRightViewTapHandle)))
                textField.rightViewMode = .always
            case let .text(text):
                let label = UILabel()
                label.text = text
                label.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
                textField.rightView = label
                textField.rightViewMode = .always
            case .none:
                textField.rightView = nil
                break
            }
        }
        
        if let image = viewModel.leftViewImage {
            let imageView = UIImageView(image: image)
            let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 28, height: 20))
            paddingView.add { imageView }
            imageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
            textField.leftView = paddingView
            textField.leftViewMode = .always
        } else {
            textField.leftView = nil
        }
        guard viewModel.keyboardType == .emailAddress else { return }
        textField.autocapitalizationType = .none
    }
}
