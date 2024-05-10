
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
    
    private lazy var imageView = UIImageView().then {
        $0.image = UIImage(named: "start")
    }
    
    private lazy var hasAccountButton = BaseButton<ClearButtonStyle>().then {
        $0.addTarget(self, action: #selector(onHasAccountTapped), for: .touchUpInside)
        $0.setTitle("Вход", for: .normal)
    }
    
    private lazy var createAccountButton = BaseButton<GreenButtonStyle>().then {
        $0.addTarget(self, action: #selector(onCreateAccountTapped), for: .touchUpInside)
        $0.setTitle("Регистрация", for: .normal)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = FontFamily.Geologica.h0
        $0.textAlignment = .center
        $0.textColor = .white
        $0.numberOfLines = .zero
        $0.text = "Cоветы от профессиональных консультантов "
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = FontFamily.Geologica.body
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
    
    private func commonInit() {
        backgroundColor = .violet
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            imageView
            titleLabel
            descriptionLabel
            createAccountButton
            hasAccountButton
        }
    }
    
    private func makeConstraints() {
        imageView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(imageView.snp.bottom)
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
            $0.bottom.equalTo(safeAreaLayoutGuide).inset(grid.space24)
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
