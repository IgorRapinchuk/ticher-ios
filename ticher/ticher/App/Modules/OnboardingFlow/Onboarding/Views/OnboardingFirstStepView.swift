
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

protocol OnboardingFirstStepViewEventsRespondable {
    func tapGenderView()
    func selectedPosition(id: Int, text: String)
}

final class OnboardingFirstStepView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.text = "Основные метрики:"
        $0.numberOfLines = .zero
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
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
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
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
            delegate: self
        ))
    }
    
    private lazy var ageTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.age.rawValue,
            keyboardType: .numberPad,
            title: "Ваш возраст, лет",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
            delegate: self
        ))
    }
    
    private lazy var heightTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: OnboardingFirstStep.height.rawValue,
            keyboardType: .numberPad,
            title: "Ваш рост, см",
            placeholder: ". . .",
            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
            delegate: self
        ))
    }
    
    // MARK: - Public Properties
    
    func setGender(_ gender: OnboardingGender) {
        genderTextView.textField.text = gender.getGenderString()
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: OnboardingFirstStepViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Public Methods
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        let genderTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapGenderView))
        genderTextView.addGestureRecognizer(genderTapGesture)
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add() {
            titleLabel
            inputStackView.add {
                genderTextView
                weightTextView
                ageTextView
                heightTextView
            }
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        inputStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space22)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview()
        }
    }
    
    @objc private func tapGenderView() {
        responder.object?.tapGenderView()
    }
}

// MARK: - InputViewDelegate

extension OnboardingFirstStepView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        responder.object?.selectedPosition(id: id, text: text)
    }
    
    func textFieldDidEndEditing(id: Int) {
        switch OnboardingFirstStep(rawValue: id) {
        case .weight:
            weightTextView.setupValidation(isValid: !(weightTextView.textField.text?.isEmpty ?? true))
        case .age:
            ageTextView.setupValidation(isValid: !(ageTextView.textField.text?.isEmpty ?? true))
        case .height:
            heightTextView.setupValidation(isValid: !(heightTextView.textField.text?.isEmpty ?? true))
        default:
            break
        }
    }
}

