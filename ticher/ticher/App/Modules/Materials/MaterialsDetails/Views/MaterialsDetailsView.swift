
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol MaterialsDetailsViewEventsRespondable {
}

final class MaterialsDetailsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
        $0.delegate = self
    }
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private lazy var headerView = UIImageView().then {
        $0.image = UIImage(named: "onboardingStep1")
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var versionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 10
    }
    
    private lazy var versionLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 10)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.textColor = .white
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 24)
    }
        
    private lazy var contentCornerView = UIView().then {
        $0.backgroundColor = .white
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
    }
    
    private lazy var contentLabel = UILabel().then {
        $0.numberOfLines = .zero
    }
    
    private lazy var questionImage = UIImageView().then {
        $0.image = UIImage(named: "commonQuestions")
    }
    
    private lazy var questionTitle = UILabel().then {
        $0.text = "Частые вопросы и ответы на них"
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 18)
    }
    
    private lazy var questionContentStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space8
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MaterialsDetailsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    headerView.add {
                        versionView.add {
                            versionLabel
                        }
                        titleLabel
                    }
                    contentCornerView.add {
                        contentLabel
                        questionImage
                        questionTitle
                        questionContentStackView
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview()
            make.width.equalTo(self)
            make.height.greaterThanOrEqualToSuperview()
        }
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        versionView.snp.makeConstraints {
            $0.top.greaterThanOrEqualToSuperview()
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.height.equalTo(grid.space20)
        }
        
        versionLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalTo(versionView.snp.bottom).offset(grid.space8)
            $0.bottom.equalToSuperview().inset(grid.space60)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentCornerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(-grid.space22)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        contentLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        questionImage.snp.makeConstraints { make in
            make.top.equalTo(contentLabel.snp.bottom).offset(grid.space36)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        questionTitle.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(grid.space16)
            make.leading.equalTo(questionImage.snp.trailing).offset(grid.space16)
            make.centerY.equalTo(questionImage)
        }
        
        questionContentStackView.snp.makeConstraints { make in
            make.top.equalTo(questionTitle.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.scrollView.contentInset.bottom = size.height > .zero ? size.height + self.grid.space32 : .zero
        }
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func configureContentView(viewModel: [MaterialsQuestions]) {
        questionContentStackView.removeAllArrangedViews()
        viewModel.forEach { model in
            let view = MaterialsDetailsQuestionsView()
            view.configure(with: MaterialsDetailsQuestionsView.ViewModel(model: model))
            questionContentStackView.add { view }
        }
    }
}


extension MaterialsDetailsView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        backgroundColor = scrollView.contentOffset.y <= .zero ? .black : .white
    }
}


// MARK: - Configurable

extension MaterialsDetailsView: Configurable {
    struct ViewModel {
        let versionText: String
        let versionColor: UIColor
        let title: String
        let image: UIImage
        let contentText: NSAttributedString
        let questionsModel: [MaterialsQuestions]
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        versionView.backgroundColor = viewModel.versionColor
        versionLabel.text = viewModel.versionText
        headerView.image = viewModel.image
        contentLabel.attributedText = viewModel.contentText
        configureContentView(viewModel: viewModel.questionsModel)
    }
}




