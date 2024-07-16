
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

protocol TrainingTypeModalViewEventsRespondable {
    func doneTapped(id: Int?)
}

final class TrainingTypeModalView: UIView {
    // MARK: - Types
    
    struct SelectableType {
        let title: String
        let image: UIImage
    }
    
    // MARK: - Subview Properties
    
    private lazy var contentStackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }

    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.textAlignment = .center
    }
    
    private lazy var selectableStackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.distribution = .fillEqually
        $0.spacing = grid.space8
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: SelectableModalViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private var id: Int?
    private var viewModel: ViewModel?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .minGray.withAlphaComponent(0.6)
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            contentStackView.add {
                titleLabel
                selectableStackView
            }
        }
    }
    
    private func makeConstraints() {
        contentStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.bottom.equalToSuperview().inset(grid.space48)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onButtonTapped() {
        responder.object?.doneTapped(id: id)
    }
    
    private func configureSelectableViews(selectableViewModel: [SelectableType]) {
        selectableViewModel.enumerated().forEach { (index, model) in
            let view = SelectableView()
            view.configure(with: SelectableView.ViewModel(
                id: index,
                title: model.title,
                rightImage: model.image
            ))
            selectableStackView.addArrangedSubview(view)
        }
    }
        
}

// MARK: - Configurable

extension TrainingTypeModalView: Configurable {
    struct ViewModel {
        let title: String?
        let selectableViewModel: [SelectableType]
    }
    
    func configure(with viewModel: ViewModel) {
        self.viewModel = viewModel
        configureSelectableViews(selectableViewModel: viewModel.selectableViewModel)
        titleLabel.isHidden = viewModel.title == nil
        titleLabel.text = viewModel.title
    }
}

// MARK: - SelectableViewEventsRespondable

extension TrainingTypeModalView: TrainingTypeSelectableViewEventsRespondable {
    func tapView(id: Int) {
        self.id = id
        let view = selectableStackView.arrangedSubviews[id] as? TrainingTypeSelectableView
        selectableStackView.arrangedSubviews.forEach {
            ($0 as? TrainingTypeSelectableView)?.setSelected(isSelected: false)
        }
        view?.setSelected(isSelected: true)
        responder.object?.doneTapped(id: id)
    }
}




