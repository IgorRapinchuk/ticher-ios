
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
    func onBreakfastButtonTapped()
    func onLunchButtonTapped()
    func onAfternoonButtonTapped()
    func onDinnerButtonTapped()
    func doneTapped()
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
    }
    
    private lazy var breakfastButton = UIButton().then {
        $0.setImage(UIImage(named: "breakfast"), for: .normal)
        $0.setTitle("Завтрак", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.addTarget(self, action: #selector(onBreakfastButtonTapped), for: .touchUpInside)
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var lunchButton = UIButton().then {
        $0.setImage(UIImage(named: "lunch"), for: .normal)
        $0.setTitle("Обед", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.addTarget(self, action: #selector(onLunchButtonTapped), for: .touchUpInside)
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var afternoonButton = UIButton().then {
        $0.setImage(UIImage(named: "afternoon"), for: .normal)
        $0.setTitle("Полдник", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.addTarget(self, action: #selector(onAfternoonButtonTapped), for: .touchUpInside)
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var dinnerButton = UIButton().then {
        $0.setImage(UIImage(named: "dinner"), for: .normal)
        $0.setTitle("Ужин", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.addTarget(self, action: #selector(onDinnerButtonTapped), for: .touchUpInside)
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }
    
    private lazy var checkboxImageView = UIImageView().then {
        $0.image = UIImage()
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: FoodDiaryMoveViewEventsRespondable.self))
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
            containerView.add {
                breakfastButton
                lunchButton
                afternoonButton
                dinnerButton
            }
        }
    }
    
    private func makeConstraints() {
        snp.makeConstraints { make in
            make.height.equalTo(grid.space260)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        containerView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        button.snp.makeConstraints { make in
            make.top.equalTo(containerView.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            snp.updateConstraints { make in
                make.height.equalTo(size.height > .zero ? self.grid.space260 + size.height : self.grid.space260)
            }
        }
    }
    
    @objc private func onButtonTapped() {
        responder.object?.doneTapped()
    }
    
    @objc private func onBreakfastButtonTapped() {
        responder.object?.onBreakfastButtonTapped()
        setSelectedView(id: .zero)
    }
    
    @objc private func onLunchButtonTapped() {
        responder.object?.onLunchButtonTapped()
        setSelectedView(id: 1)
    }
    
    @objc private func onAfternoonButtonTapped() {
        responder.object?.onAfternoonButtonTapped()
        setSelectedView(id: 2)
    }
    
    @objc private func onDinnerButtonTapped() {
        responder.object?.onDinnerButtonTapped()
        setSelectedView(id: 3)
    }
    
    private func setSelectedView(id: Int) {
        let view = containerView.arrangedSubviews[id]
        containerView.arrangedSubviews.forEach {
            ($0 as? UIButton)?.setImage(UIImage(), for: .normal)
            ($0 as? UIButton)?.backgroundColor = .lightGray
        }
        (view as? UIButton)?.setImage(UIImage(named: "selectedFood"), for: .normal)
    }
    
}

// MARK: - Configurable

extension FoodDiaryMoveView: Configurable {
    struct ViewModel {
        
    }
    
    func configure(with viewModel: ViewModel) {
    }
}




