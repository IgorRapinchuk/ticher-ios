
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space120: CGFloat { 120 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol RecordingViewEventsRespondable {
    func onSaveButtonTapped()
    func onClearButtonTapped()
    func onBackButtonTapped()
    func onCloseButtonTapped()
}

final class RecordingView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .horizontal
        $0.distribution = .fillProportionally
    }
    
    private var title = UILabel().then {
        $0.textAlignment = .center
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private var backButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.black), for: .normal)
        $0.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
    }
    
    private var closeButton = UIButton().then {
        $0.setImage(UIImage(named: "close"), for: .normal)
        $0.addTarget(self, action: #selector(onCloseButtonTapped), for: .touchUpInside)
    }

    private lazy var tableView = UITableView().then {
        $0.showsVerticalScrollIndicator = false
        $0.separatorStyle = .none
        $0.backgroundColor = .clear
        $0.keyboardDismissMode = .onDrag
        $0.contentInset = .init(top: -grid.space20, left: .zero, bottom: grid.space16, right: .zero)
    }
    
    private lazy var saveButton = BaseButton<VioletButtonStyle>().then {
        $0.setImage(UIImage(named: "save"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.setTitle("Сохранить", for: .normal)
        $0.addTarget(self, action: #selector(onSaveButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var clearButton = BaseButton<BlackButtonStyle>().then {
        $0.setImage(UIImage(named: "close"), for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.setTitle("Очистить форму", for: .normal)
        $0.addTarget(self, action: #selector(onClearButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: RecordingViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private lazy var tableDirector = TableViewDirector(tableView: tableView)
    private var sections: [TableSection]?
    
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
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
//        addGestureRecognizer(tapGesture)
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                backButton
                title
                closeButton
            }
            tableView
            saveButton
            clearButton
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        saveButton.snp.makeConstraints { make in
            make.top.equalTo(tableView.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        clearButton.snp.makeConstraints { make in
            make.top.equalTo(saveButton.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        backButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
        
        closeButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            snp.updateConstraints { make in
                self.tableView.contentInset.bottom = size.height - self.grid.space120
            }
        }
    }
    
    @objc private func onSaveButtonTapped() {
        responder.object?.onSaveButtonTapped()
    }
    
    @objc private func onClearButtonTapped() {
        responder.object?.onClearButtonTapped()
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onCloseButtonTapped() {
        responder.object?.onCloseButtonTapped()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
}

// MARK: - Configurable

extension RecordingView: Configurable {
    struct ViewModel {
        let title: String
        let tableSections: [TableSection]
    }
    
    func configure(with viewModel: ViewModel) {
        self.sections = viewModel.tableSections
        title.text = viewModel.title
        tableDirector.update(with: viewModel.tableSections, animated: false)
    }
    
    func configureTitle(text: String) {
        title.text = text
    }
    
    func configureSaveButton(isEnabled: Bool) {
        saveButton.isEnabled = isEnabled
    }
    
    func setupValidation(isValid: Bool, id: Int) {
        let cell = tableView.cellForRow(at: IndexPath(row: id, section: .zero))
        (cell as? RecordingCell)?.setupValidation(isValid: isValid)
    }
    
    func updateText(text: String, id: Int) {
        let cell = tableView.cellForRow(at: IndexPath(row: id, section: .zero))
        (cell as? RecordingCell)?.updateText(text: text)
    }
}



