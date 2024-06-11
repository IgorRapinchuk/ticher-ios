
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol FoodDiarySettingsViewEventsRespondable {
    func tapView(id: Int)
}

final class FoodDiarySettingsView: UIView {
    
    // MARK: - Subview Properties

    private lazy var containerView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.distribution = .fillEqually
        $0.spacing = grid.space8
    }
    
    private lazy var editView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: .zero, title: "Изменить порцию", rightImage: UIImage(named: "editFoodDairy") ?? UIImage()))
    }
    
    private lazy var moveView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: 1, title: "Перенести в...", rightImage: UIImage(named: "moveFoodDairy") ?? UIImage()))
    }
    
    private lazy var deleteView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: 2, title: "Удалить", rightImage: UIImage(named: "deleteFoodDairy") ?? UIImage()))
    }

        
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiarySettingsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space48, right: grid.space16)) {
            containerView.add {
                editView
                moveView
                deleteView
            }
        }
    }
    
    private func makeConstraints() {
        editView.snp.makeConstraints { make in
            make.height.equalTo(grid.space48)
        }
        
        moveView.snp.makeConstraints { make in
            make.height.equalTo(grid.space48)
        }
        
        deleteView.snp.makeConstraints { make in
            make.height.equalTo(grid.space48)
        }
    }
}

// MARK: - Configurable

extension FoodDiarySettingsView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
}

// MARK: - SelectableViewEventsRespondable

extension FoodDiarySettingsView: SelectableViewEventsRespondable {
    func tapView(id: Int) {
        let view = containerView.arrangedSubviews[id] as? SelectableView
        containerView.arrangedSubviews.forEach {
            ($0 as? SelectableView)?.setSelected(isSelected: false, isNeedChecbox: false)
        }
        view?.setSelected(isSelected: true, isNeedChecbox: false)
        responder.object?.tapView(id: id)
    }
}



