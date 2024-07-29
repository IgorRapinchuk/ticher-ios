
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
    var space96: CGFloat { 96 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

protocol TrainingCellEventsRespondable {
    func tapType(id: Int)
    func tapTime(id: Int)
    func tapUniform(id: Int)
    func tapAddTraining()
}

final class TrainingCell: UITableViewCell {
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    private lazy var typeInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapType))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var timeInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapTime))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var uniformInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapUniform))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var button = BaseButton<VioletBorderButtonStyle>().then {
        $0.setImage(UIImage(named: "plusWhite")?.withTintColor(.violet), for: .normal)
        $0.setImage(UIImage(named: "plusWhite")?.withTintColor(.lightGray), for: .disabled)
        $0.setTitleColor(.violet, for: .normal)
        $0.setTitleColor(.lightGray, for: .disabled)
        $0.setTitle("Тренировка", for: .normal)
        $0.imageEdgeInsets = appearance.imageEdgeInsets
        $0.addTarget(self, action: #selector(tapAddTraining), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
        
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }
    
    private lazy var responder = Weak(firstResponder(of: TrainingCellEventsRespondable.self))
    private var id: Int?

    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        selectionStyle = .none
        backgroundColor = .minGray
        contentView.backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: .zero, right: grid.space16)) {
            containerView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space24, right: grid.space16)) {
                stackView.add {
                    titleLabel
                    typeInputView
                    timeInputView
                    uniformInputView
                    button
                }
            }
        }
    }
    
    private func makeConstraints() {
    }
    
    @objc private func tapType() {
        responder.object?.tapType(id: id ?? .zero)
    }
    
    @objc private func tapTime() {
        responder.object?.tapTime(id: id ?? .zero)
    }
    
    @objc private func tapUniform() {
        responder.object?.tapUniform(id: id ?? .zero)
    }
    
    @objc private func tapAddTraining() {
        responder.object?.tapAddTraining()
    }
}

// MARK: - Configurable

extension TrainingCell: Configurable {
    struct ViewModel {
        let id: Int
        let isButtonHidden: Bool
        let isButtonEnabled: Bool
        let title: String
        let type: InputView.ViewModel
        let time: InputView.ViewModel
        let uniform: InputView.ViewModel?
    }
    
    func configure(with viewModel: ViewModel) {
        self.id = viewModel.id
        button.isHidden = viewModel.isButtonHidden
        button.isEnabled = viewModel.isButtonEnabled
        button.layer.borderColor = viewModel.isButtonEnabled ? UIColor.violet.cgColor : UIColor.lightGray.cgColor
        titleLabel.text = viewModel.title
        typeInputView.configure(with: viewModel.type)
        timeInputView.configure(with: viewModel.time)
        uniformInputView.isHidden = viewModel.uniform == nil
        if let uniform = viewModel.uniform {
            uniformInputView.configure(with: uniform)
        }
    }
}
