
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
    var cornerRadius: CGFloat { 16 }
}

protocol TrainingTypeSelectableViewEventsRespondable {
    func tapView(id: Int)
}
 
final class TrainingTypeSelectableView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var contentView = UIView().then {
        $0.layer.cornerRadius = appearance.cornerRadius
    }
    
    private lazy var rightImageView = UIImageView()
        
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
        backgroundColor = .white
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentView.add {
                rightImageView
                title
            }
        }
    }
    
    private func makeConstraints() {
        
        rightImageView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalToSuperview().inset(grid.space8)
        }
        
        title.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space16)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(grid.space8)
            make.leading.equalTo(rightImageView.snp.trailing).offset(grid.space8)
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
        var rightImage: UIImage
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        title.text = viewModel.title
        rightImageView.image = viewModel.rightImage
    }
    
    func setSelected(isSelected: Bool) {
        if isSelected {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = UIColor.violet.cgColor
        } else {
            contentView.layer.borderWidth = .zero
            contentView.layer.borderColor = UIColor.violet.cgColor
        }
    }
}
