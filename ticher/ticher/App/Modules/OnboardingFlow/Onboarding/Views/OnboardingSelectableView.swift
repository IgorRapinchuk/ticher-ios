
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

protocol OnboardingSelectableViewEventsRespondable {
    func tapView(id: Int)
}
 
final class OnboardingSelectableView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var contentView = UIView().then {
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.borderWidth = grid.space1
        $0.layer.borderColor = UIColor.bgGray.cgColor
    }
    
    private let checkboxImageView = UIImageView().then {
        $0.image = .init(named: "radioOff")
    }
    
    private let checkboxTitle = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.numberOfLines = .zero
    }
    
    var id: Int = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil } 
    
    // MARK: - Private Properties
    
    private lazy var responder = Weak(firstResponder(of: OnboardingSelectableViewEventsRespondable.self))

    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentView.add {
                checkboxImageView
                checkboxTitle
            }
        }
    }
    
    private func makeConstraints() {
        
        checkboxImageView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalToSuperview().inset(grid.space8)
            $0.size.equalTo(grid.space18)
        }
        
        checkboxTitle.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space16)
            make.centerY.equalToSuperview()
            make.leading.equalTo(checkboxImageView.snp.trailing).offset(grid.space8)
            make.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func tapContentView() {
        responder.object?.tapView(id: id)
    }
}

// MARK: - Configurable

extension OnboardingSelectableView: Configurable {
    
    struct ViewModel {
        let id: Int
        var title: String
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        checkboxTitle.text = viewModel.title
    }
    
    func setSelected(isSelected: Bool) {
        if isSelected {
            checkboxImageView.image = .init(named: "radioOn")
            contentView.layer.borderWidth = grid.space2
            contentView.layer.borderColor = UIColor.customGreen.cgColor
        } else {
            checkboxImageView.image = .init(named: "radioOff")
            contentView.layer.borderWidth = grid.space1
            contentView.layer.borderColor = UIColor.bgGray.cgColor
        }
    }
}
