
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space174: CGFloat { 174 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol OnboardingHealthStepViewEventsRespondable {
    func tapDiseaseView()
    func sendedInfo(text: String)
}

final class OnboardingHealthStepView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.numberOfLines = .zero
        $0.text = "Опишите Ваши заболевания"
    }
    
    private lazy var diseaseTextView = InputView().then {
        $0.configure(with: InputView.ViewModel(
            id: .zero,
            keyboardType: .default,
            title: "Выберите ваше заболевание",
            placeholder: ". . .",
//            rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.light)),
            delegate: self,
            isEditingEnabled: true
        ))
    }
    
    private lazy var infoTitle = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textAlignment = .left
        $0.text = "Дополнительная информация"
    }
    
    private lazy var info = UITextView().then {
        $0.backgroundColor = .bgGray
        $0.layer.cornerRadius =  grid.space24
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.text = ". . ."
        $0.textColor = .lightGray
        $0.delegate = self
        $0.textContainerInset = UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: 0, right: 0)
    }
    
    private lazy var emptyView = UIView().then {
        $0.backgroundColor = .white
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: OnboardingHealthStepViewEventsRespondable.self))
    private var type: OnboardingType?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Public Methods
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
//        let genderTapGesture = UITapGestureRecognizer(target: self, action: #selector(tapDiseaseView))
//        diseaseTextView.addGestureRecognizer(genderTapGesture)
    }
    
    private func addSubviews() {
        add() {
            titleLabel
            diseaseTextView
            infoTitle
            info
            emptyView
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        diseaseTextView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space22)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        infoTitle.snp.makeConstraints { make in
            make.top.equalTo(diseaseTextView.snp.bottom).offset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        info.snp.makeConstraints { make in
            make.top.equalTo(infoTitle.snp.bottom).offset(grid.space12)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space174)
        }
        
        emptyView.snp.makeConstraints { make in
            make.top.equalTo(info.snp.bottom)
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func tapDiseaseView() {
        responder.object?.tapDiseaseView()
    }
}

// MARK: - Configurable

extension OnboardingHealthStepView: Configurable {
    struct ViewModel {
    }
    
    func configure(with viewModel: ViewModel) {
    }
}

// MARK: - UITextViewDelegate

extension OnboardingHealthStepView: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .lightGray {
            textView.text = nil
            textView.textColor = UIColor.black
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = ". . ."
            textView.textColor = UIColor.lightGray
        } else {
            responder.object?.sendedInfo(text: textView.text)
        }
    }
}

// MARK: - InputViewDelegate

extension OnboardingHealthStepView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
    }
    
    func textFieldDidEndEditing(id: Int) {
        diseaseTextView.setupValidation(isValid: !(diseaseTextView.textField.text?.isEmpty ?? true))
    }
}


