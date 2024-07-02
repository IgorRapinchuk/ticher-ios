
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

protocol SelectableModalViewEventsRespondable {
    func doneTapped(id: Int?)
}

final class SelectableModalView: UIView {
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
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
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
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            contentStackView.add {
                titleLabel
                selectableStackView
                button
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

extension SelectableModalView: Configurable {
    struct ViewModel {
        let title: String?
        let selectableViewModel: [SelectableType]
        let titleButton: String?
        let isNeedCheckbox: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        self.viewModel = viewModel
        configureSelectableViews(selectableViewModel: viewModel.selectableViewModel)
        titleLabel.isHidden = viewModel.title == nil
        titleLabel.text = viewModel.title
        button.isHidden = viewModel.titleButton == nil
        button.setTitle(viewModel.titleButton, for: .normal)
    }
}

// MARK: - SelectableViewEventsRespondable

extension SelectableModalView: SelectableViewEventsRespondable {
    func tapView(id: Int) {
        self.id = id
        let view = selectableStackView.arrangedSubviews[id] as? SelectableView
        selectableStackView.arrangedSubviews.forEach {
            ($0 as? SelectableView)?.setSelected(isSelected: false, isNeedChecbox: true)
        }
        view?.setSelected(isSelected: true, isNeedChecbox: viewModel?.isNeedCheckbox == true)
        guard viewModel?.titleButton == nil else { return }
        responder.object?.doneTapped(id: id)
    }
}




