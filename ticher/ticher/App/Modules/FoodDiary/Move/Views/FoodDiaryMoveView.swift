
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

protocol FoodDiaryMoveViewEventsRespondable {
    func doneTapped(id: Int?)
}

final class FoodDiaryMoveView: UIView {
    
    // MARK: - Subview Properties

    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.text = "Перенести в..."
        $0.textAlignment = .center
    }
    
    private lazy var containerView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.distribution = .fillEqually
        $0.spacing = grid.space8
    }
    
    private lazy var breakfastView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: .zero, title: "Завтрак", rightImage: UIImage(named: "breakfast") ?? UIImage()))
    }
    
    private lazy var lunchView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: 1, title: "Обед", rightImage: UIImage(named: "lunch") ?? UIImage()))
    }
    
    private lazy var afternoonView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: 2, title: "Полдник", rightImage: UIImage(named: "afternoon") ?? UIImage()))
    }
    
    private lazy var dinnerView = SelectableView().then {
        $0.configure(with: SelectableView.ViewModel(id: 3, title: "Ужин", rightImage: UIImage(named: "dinner") ?? UIImage()))
    }
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.setTitle("Готово", for: .normal)
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiaryMoveViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private var id: Int?
    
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
            titleLabel
            containerView.add {
                breakfastView
                lunchView
                afternoonView
                dinnerView
            }
            button
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        containerView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        button.snp.makeConstraints { make in
            make.top.equalTo(containerView.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space48)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onButtonTapped() {
        responder.object?.doneTapped(id: id)
    }
        
}

// MARK: - Configurable

extension FoodDiaryMoveView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
}

// MARK: - SelectableViewEventsRespondable

extension FoodDiaryMoveView: SelectableViewEventsRespondable {
    func tapView(id: Int) {
        self.id = id
        let view = containerView.arrangedSubviews[id] as? SelectableView
        containerView.arrangedSubviews.forEach {
            ($0 as? SelectableView)?.setSelected(isSelected: false, isNeedChecbox: true)
        }
        view?.setSelected(isSelected: true, isNeedChecbox: true)
    }
}




