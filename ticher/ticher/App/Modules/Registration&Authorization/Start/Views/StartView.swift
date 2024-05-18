
import UIKit

// MARK: - Grid

private extension Grid {
    var space18: CGFloat { 18 }
    var space40: CGFloat { 40 }
    var space30: CGFloat { 30 }
}

protocol StartViewDelegate: AnyObject {
    func onHasAccountTapped()
    func onCreateAccountTapped()
}

final class StartView: UIView {
    weak var delegate: StartViewDelegate?
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
    }
    
    private lazy var containerView = UIView()
    
    private lazy var imageView = UIImageView().then {
        $0.image = UIImage(named: "start")
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var hasAccountButton = BaseButton<ClearButtonStyle>().then {
        $0.addTarget(self, action: #selector(onHasAccountTapped), for: .touchUpInside)
        $0.setTitle("Вход", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var createAccountButton = BaseButton<GreenButtonStyle>().then {
        $0.addTarget(self, action: #selector(onCreateAccountTapped), for: .touchUpInside)
        $0.setTitle("Регистрация", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 30)
        $0.textAlignment = .center
        $0.textColor = .white
        $0.numberOfLines = .zero
        $0.text = "Cоветы от профессиональных консультантов "
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.textAlignment = .center
        $0.textColor = UIColor.white.withAlphaComponent(0.6)
        $0.numberOfLines = .zero
        $0.text = "Получай полезные советы от кураторов каждый день"
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height >= UIScreen.main.bounds.height
    }
    
    private func commonInit() {
        backgroundColor = .violet
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    imageView
                    titleLabel
                    descriptionLabel
                    createAccountButton
                    hasAccountButton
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
        
        imageView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(grid.space40).priority(.high)
            make.leading.trailing.equalToSuperview()
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space18)
            make.leading.trailing.equalToSuperview()
        }
        
        createAccountButton.snp.makeConstraints {
            $0.top.equalTo(descriptionLabel.snp.bottom).offset(grid.space40)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        hasAccountButton.snp.makeConstraints {
            $0.top.equalTo(createAccountButton.snp.bottom).offset(grid.space16)
            $0.bottom.equalToSuperview().inset(grid.space48).priority(.low)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onCreateAccountTapped() {
        delegate?.onCreateAccountTapped()
    }
    
    @objc private func onHasAccountTapped() {
        delegate?.onHasAccountTapped()
    }
}
