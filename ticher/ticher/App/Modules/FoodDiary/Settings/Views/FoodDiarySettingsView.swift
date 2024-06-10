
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
    
}

final class FoodDiarySettingsView: UIView {
    
    // MARK: - Subview Properties

    private lazy var containerView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
    }
    
    private lazy var editButton = UIButton().then {
        $0.setImage(UIImage(named: "editFoodDairy"), for: .normal)
        $0.setTitle("Изменить порцию", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var moveButton = UIButton().then {
        $0.setImage(UIImage(named: "moveFoodDairy"), for: .normal)
        $0.setTitle("Перенести в...", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var deleteButton = UIButton().then {
        $0.setImage(UIImage(named: "deleteFoodDairy"), for: .normal)
        $0.setTitle("Удалить", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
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
        add(insets: .zero) {
            containerView.add {
                editButton
                moveButton
                deleteButton
            }
        }
    }
    
    private func makeConstraints() {
    }
}

// MARK: - Configurable

extension FoodDiarySettingsView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
}



