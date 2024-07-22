
import UIKit
import SnapKit
import Nuke

private extension Grid {
    var space18: CGFloat { 18 }
    var space23: CGFloat { 23 }
    var space70: CGFloat { 70 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

protocol TrainingTypeSelectableViewEventsRespondable {
    func tapView(id: Int)
}
 
final class TrainingTypeSelectableView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var contentView = UIView()
    
    private lazy var cornerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = appearance.cornerRadius
    }
    
    private lazy var leftImageView = UIImageView()
        
    private let title = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.textColor = .black
        $0.numberOfLines = .zero
    }
    
    var id: Int = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil } 
    
    // MARK: - Private Properties
    
    private lazy var responder = Weak(firstResponder(of: TrainingTypeSelectableViewEventsRespondable.self))

    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        backgroundColor = .clear
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentView.add(insets: .zero) {
                cornerView.add {
                    leftImageView
                    title
                }
            }
        }
    }
    
    private func makeConstraints() {
        leftImageView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space24)
        }
        
        title.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space16)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(grid.space16)
            make.leading.equalTo(leftImageView.snp.trailing).offset(grid.space8)
        }
    }
    
    @objc private func tapContentView() {
        responder.object?.tapView(id: id)
    }
}

// MARK: - Configurable

extension TrainingTypeSelectableView: Configurable {
    
    struct ViewModel {
        let id: Int
        var title: String
        var leftImage: UIImage
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        title.text = viewModel.title
        leftImageView.image = viewModel.leftImage
    }
    
    func setSelected(isSelected: Bool) {
        if isSelected {
            cornerView.layer.borderWidth = 2
            cornerView.layer.borderColor = UIColor.violet.cgColor
        } else {
            cornerView.layer.borderWidth = .zero
            cornerView.layer.borderColor = UIColor.violet.cgColor
        }
    }
}
