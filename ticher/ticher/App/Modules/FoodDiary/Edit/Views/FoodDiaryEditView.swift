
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
}

private extension Constants {
}

protocol FoodDiaryEditViewEventsRespondable {
    func selectWeight(text: String)
    func heightUpdate(to value: CGFloat)
}

final class FoodDiaryEditView: UIView {
    
    // MARK: - Subview Properties

    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.textAlignment = .center
    }
    
    private lazy var weightTextView = InputView()
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.setTitle("Сохранить", for: .normal)
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiaryEditViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            titleLabel
            weightTextView
            button
        }
    }
    
    private func makeConstraints() {
        snp.makeConstraints { make in
            make.height.equalTo(grid.space260)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        weightTextView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        button.snp.makeConstraints { make in
            make.top.equalTo(weightTextView.snp.bottom).offset(grid.space16)
//            make.bottom.equalToSuperview().inset(grid.space48)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            snp.updateConstraints { make in
                make.height.equalTo(size.height > .zero ? self.grid.space260 + size.height : self.grid.space260)
                self.responder.object?.heightUpdate(
                    to: size.height > .zero ? self.grid.space260 + size.height : self.grid.space260
                )
            }
        }
    }
    
    @objc private func onButtonTapped() {
        responder.object?.selectWeight(text: weightTextView.textField.text ?? "")
    }
    
}

// MARK: - Configurable

extension FoodDiaryEditView: Configurable {
    struct ViewModel {
        let title: String
        let weightViewModel: InputView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        weightTextView.configure(with: viewModel.weightViewModel)
    }
}

// MARK: - InputViewDelegate

extension FoodDiaryEditView: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {}
    
    func textFieldDidEndEditing(id: Int) {}
}



