
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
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
}

final class RecordingView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var navigationView = CustomNavigationView()

    private lazy var tableView = UITableView().then {
        $0.showsVerticalScrollIndicator = false
        $0.separatorStyle = .none
        $0.backgroundColor = .clear
        $0.keyboardDismissMode = .onDrag
        $0.contentInset = .init(top: -grid.space20, left: .zero, bottom: grid.space16, right: .zero)
    }
    
    private lazy var saveButton = BaseButton<VioletButtonStyle>().then {
        $0.setImage(UIImage(named: "save")?.withTintColor(.white), for: .normal)
        $0.setImage(UIImage(named: "save")?.withTintColor(.bgGray), for: .disabled)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.setTitle("Сохранить", for: .normal)
        $0.addTarget(self, action: #selector(onSaveButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var clearButton = BaseButton<BlackButtonStyle>().then {
        $0.setImage(UIImage(named: "close16"), for: .normal)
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
    }
    
    private func addSubviews() {
        add {
            navigationView
            tableView
            saveButton
            clearButton
        }
    }
    
    private func makeConstraints() {
        navigationView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).inset(grid.space24)
            make.leading.trailing.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationView.snp.bottom).offset(grid.space16)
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
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.tableView.contentInset.bottom = size.height > .zero ? size.height - self.grid.space80 : .zero
        }
    }
    
    @objc private func onSaveButtonTapped() {
        responder.object?.onSaveButtonTapped()
    }
    
    @objc private func onClearButtonTapped() {
        responder.object?.onClearButtonTapped()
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
        let isBackButtonHidden: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        navigationView.configure(with: CustomNavigationView.ViewModel(
            title: viewModel.title,
            titleColor: .black,
            backTintColor: .black, 
            isBackButtonHidden: viewModel.isBackButtonHidden,
            closeTintColor: .black
        ))
        tableDirector.update(with: viewModel.tableSections, animated: false)
    }
    
    func configureTitle(text: String) {
        navigationView.configure(with: CustomNavigationView.ViewModel(
            title: text,
            titleColor: .black,
            backTintColor: .black, 
            isBackButtonHidden: false,
            closeTintColor: .black
        ))
    }
    
    func updateRows(with viewModel: ViewModel, indexPath: IndexPath) {
        tableDirector.update(with: viewModel.tableSections, indexPath: indexPath)
    }
    
    func configureSaveButton(isEnabled: Bool) {
        saveButton.isEnabled = isEnabled
    }
}



