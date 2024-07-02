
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

protocol CustomNavigationViewEventsRespondable {
    func onBackButtonTapped()
    func onCloseButtonTapped()
}

final class CustomNavigationView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillProportionally
    }
    
    private var title = UILabel().then {
        $0.textAlignment = .center
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private var backButton = UIButton().then {
        $0.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
    }
    
    private var closeButton = UIButton().then {
        $0.addTarget(self, action: #selector(onCloseButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: CustomNavigationViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                backButton
                title
                closeButton
            }
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        backButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
        
        closeButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onCloseButtonTapped() {
        responder.object?.onCloseButtonTapped()
    }
    
}

// MARK: - Configurable

extension CustomNavigationView: Configurable {
    struct ViewModel {
        let title: String
        let titleColor: UIColor
        let backTintColor: UIColor
        let isBackButtonHidden: Bool
        let closeTintColor: UIColor
    }
    
    func configure(with viewModel: ViewModel) {
        title.text = viewModel.title
        title.textColor = viewModel.titleColor
        if viewModel.isBackButtonHidden {
            backButton.setImage(UIImage(), for: .normal)
            backButton.isEnabled = false
        } else {
            backButton.setImage(UIImage(named: "arrowLeft")?.withTintColor(viewModel.backTintColor), for: .normal)
            backButton.isEnabled = true
        }
        
        closeButton.setImage(UIImage(named: "close")?.withTintColor(viewModel.closeTintColor), for: .normal)
    }
}



