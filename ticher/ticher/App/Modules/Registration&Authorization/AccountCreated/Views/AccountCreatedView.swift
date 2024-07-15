
import UIKit

// MARK: - Grid

private extension Grid {
    var space18: CGFloat { 18 }
    var space40: CGFloat { 40 }
    var space30: CGFloat { 30 }
}

protocol AccountCreatedDelegate: AnyObject {
    func onStartTapped()
}

final class AccountCreatedView: UIView {
    weak var delegate: AccountCreatedDelegate?
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = false
    }
    
    private lazy var containerView = UIView()
    
    private lazy var imageView = UIImageView().then {
        $0.image = UIImage(named: "accountCreated")
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var startButton = BaseButton<GreenButtonStyle>().then {
        $0.addTarget(self, action: #selector(onStartButtonTapped), for: .touchUpInside)
        $0.setTitle("Начать", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 30)
        $0.textAlignment = .left
        $0.textColor = .white
        $0.numberOfLines = .zero
        $0.text = "Аккаунт создан"
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.textAlignment = .left
        $0.textColor = UIColor.white.withAlphaComponent(0.6)
        $0.numberOfLines = .zero
        $0.text = "Для построения гибкой диеты и программы тренировок нам нужны основные метрики вашего тела и данные о физической активности. Эти данные можно будет отредактировать позже в личном кабинете в разделе “Мои настройки”."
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
                    startButton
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
            make.top.equalTo(snp.top)
            make.leading.trailing.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(grid.space40).priority(.high)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space18)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        startButton.snp.makeConstraints {
            $0.top.greaterThanOrEqualTo(descriptionLabel.snp.bottom).offset(grid.space40)
            $0.bottom.equalTo(safeAreaLayoutGuide).inset(grid.space48)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onStartButtonTapped() {
        delegate?.onStartTapped()
    }
}
