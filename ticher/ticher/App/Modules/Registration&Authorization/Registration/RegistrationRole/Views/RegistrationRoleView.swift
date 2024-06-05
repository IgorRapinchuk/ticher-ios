
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space46: CGFloat { 46 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {}

protocol RegistrationRoleViewEventsRespondable {
    func setRole(_ role: Role)
    func onContinueButtonTap()
    func onSignInButtonTap()
}

final class RegistrationRoleView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.delegate = self
    }
    
    private lazy var containerView = UIView()
    
    private lazy var headerView = UIView().then {
        $0.backgroundColor = .violet
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 28)
        $0.text = "Регистрация"
        $0.textColor = .white
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.text = "Пожалуйста, выберите роль"
        $0.textColor = .white.withAlphaComponent(0.6)
    }
    
    private lazy var roleView = UIView().then {
        $0.backgroundColor = .clear
    }
    
    private lazy var roleCornerView = UIView().then {
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        $0.backgroundColor = .white
    }
    
    private lazy var clientView = RegistrationSelectableView().then {
        $0.configure(with: RegistrationSelectableView.ViewModel(
            id: Role.curator.rawValue,
            title: "Клиент",
            description: "Консультируется с куратором о подборе питания и тренировок.",
            image: UIImage(named: "сlient") ?? UIImage()
        ))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapClientView))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var curatorView = RegistrationSelectableView().then {
        $0.configure(with: RegistrationSelectableView.ViewModel(
            id: Role.curator.rawValue,
            title: "Куратор",
            description: "Помогает клиентам с подбором правильных методик и диет. ",
            image: UIImage(named: "curator") ?? UIImage()
        ))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapCuratorView))
        $0.addGestureRecognizer(tapGesture)
    }

    private lazy var continueButton = BaseButton<GreenButtonStyle>().then {
        $0.setTitle("Далее", for: .normal)
        $0.addTarget(self, action: #selector(onContinueButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var singInStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space4
    }
    
    private let signInLabel = UILabel().then {
        $0.text = "Уже есть аккаунт?"
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
    }
    
    private lazy var singInButton = UIButton().then {
        let attributeString = NSMutableAttributedString(
                string: "Войти в систему",
                attributes: customAttributes
             )
        $0.setAttributedTitle(attributeString, for: .normal)
        $0.addTarget(self, action: #selector(onSignInButtonTap), for: .touchUpInside)
    }
    
    private let customAttributes: [NSAttributedString.Key: Any] = [
        .font: UIFont(font: FontFamily.Geologica.semibold, size: 14) ?? UIFont(),
        .foregroundColor: UIColor.darkGray
    ]

    // MARK: - Private Properties
    
    private lazy var responder = Weak(firstResponder(of: RegistrationRoleViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height >= UIScreen.main.bounds.height
    }
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .violet
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    headerView.add {
                        titleLabel
                        descriptionLabel
                    }
                    roleView.add(insets: .zero) {
                        roleCornerView.add {
                            clientView
                            curatorView
                            continueButton
                            singInStackView.add {
                                signInLabel
                                singInButton
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(self)
            make.height.greaterThanOrEqualToSuperview()
        }
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space22)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        roleView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        clientView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        curatorView.snp.makeConstraints { make in
            make.top.equalTo(clientView.snp.bottom).offset(grid.space8)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        continueButton.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(clientView.snp.bottom)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        singInStackView.snp.makeConstraints { make in
            make.top.equalTo(continueButton.snp.bottom).offset(grid.space22)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.centerX.equalToSuperview()
        }
    }
    
    @objc private func tapClientView() {
        clientView.setSelected(isSelected: true)
        curatorView.setSelected(isSelected: false)
        continueButton.isEnabled = true
        responder.object?.setRole(.client)
    }
    
    @objc private func tapCuratorView() {
        clientView.setSelected(isSelected: false)
        curatorView.setSelected(isSelected: true)
        continueButton.isEnabled = true
        responder.object?.setRole(.curator)
    }
    
    @objc private func onContinueButtonTap() {
        responder.object?.onContinueButtonTap()
    }
    
    @objc private func onSignInButtonTap() {
        responder.object?.onSignInButtonTap()
    }
    
    // MARK: - Public Methods
    
    func setSelected(role: Role, isSelected: Bool) {
        switch role {
        case .client:
            clientView.setSelected(isSelected: isSelected)
        case .curator:
            curatorView.setSelected(isSelected: isSelected)
        }
        continueButton.isEnabled = true
    }
}

extension RegistrationRoleView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .violet : .white
    }
}
