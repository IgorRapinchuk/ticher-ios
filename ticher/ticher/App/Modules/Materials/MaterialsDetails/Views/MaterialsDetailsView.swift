
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space52: CGFloat { 52 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol MaterialsDetailsViewEventsRespondable {
    func didTapInputCommentView()
    func didTapBackButton()
}

final class MaterialsDetailsView: UIView {
    // MARK: - Types
    
    enum CommentTypes {
        case disabledComment
        case firstComment
        case comments(model: [MaterialsDetailsCommentsView.ViewModel], isCanSendComment: Bool)
    }
    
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
    
    private lazy var backButton = UIButton().then {
        $0.isEnabled = true
        $0.isUserInteractionEnabled = true
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.white), for: .normal)
        $0.addTarget(self, action: #selector(tapBackButton), for: .touchUpInside)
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
    
    private lazy var contentImageView = UIImageView().then {
        $0.image = UIImage(named: "exampleDetailsMaterials")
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
    
    private lazy var commentImage = UIImageView().then {
        $0.image = UIImage(named: "comments")
    }
    
    private lazy var commentTitle = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 18)
    }
    
    private lazy var commentStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var inputCommentView = UIView().then {
        $0.layer.cornerRadius = 16
        $0.backgroundColor = .bgGray
    }
    
    private lazy var inputCommentLabel = UILabel().then {
        $0.text = "Введите комментарий..."
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var comments = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var firstCommentLabel = UILabel().then {
        $0.text = "Оставьте первый комментарий, а остальные подтянутся вслед за вами"
        $0.numberOfLines = .zero
        $0.textAlignment = .center
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var disabledCommentLabel = UILabel().then {
        $0.text = "Комментарии к этому материалу были отключены администратором"
        $0.numberOfLines = .zero
        $0.textAlignment = .center
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var infoView = MaterialsDetailsInfoView().then {
        $0.isHidden = true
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
        containerView.addGestureRecognizer(tapGesture)
        let inputCommentGesture = UITapGestureRecognizer(target: self, action: #selector(tapInputCommentView))
        inputCommentView.addGestureRecognizer(inputCommentGesture)
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    backButton
                    headerView.add {
                        versionView.add {
                            versionLabel
                        }
                        titleLabel
                    }
                    backButton
                    contentCornerView.add {
                        contentLabel
                        contentImageView
                        questionImage
                        questionTitle
                        questionContentStackView
                        commentImage
                        commentTitle
                        commentStackView.add {
                            inputCommentView.add {
                                inputCommentLabel
                            }
                            comments
                            firstCommentLabel
                            disabledCommentLabel
                        }
                    }
                    infoView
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
        
        backButton.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space24)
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
            $0.bottom.equalToSuperview().inset(grid.space48)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentCornerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(-grid.space22)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        contentLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space24)
        }
        
        contentImageView.snp.makeConstraints { make in
            make.top.equalTo(contentLabel.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space24)
        }
        
        questionImage.snp.makeConstraints { make in
            make.top.equalTo(contentImageView.snp.bottom).offset(grid.space48)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        questionTitle.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(grid.space16)
            make.leading.equalTo(questionImage.snp.trailing).offset(grid.space16)
            make.centerY.equalTo(questionImage)
        }
        
        questionContentStackView.snp.makeConstraints { make in
            make.top.equalTo(questionTitle.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        commentImage.snp.makeConstraints { make in
            make.top.equalTo(questionContentStackView.snp.bottom).offset(grid.space48)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        commentTitle.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(grid.space16)
            make.leading.equalTo(commentImage.snp.trailing).offset(grid.space16)
            make.centerY.equalTo(commentImage)
        }
        
        commentStackView.snp.makeConstraints { make in
            make.top.equalTo(commentTitle.snp.bottom).offset(grid.space24)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        inputCommentView.snp.makeConstraints { make in
            make.height.equalTo(grid.space80)
        }
        
        inputCommentLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        infoView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalTo(safeAreaLayoutGuide).inset(grid.space48)
            make.height.equalTo(grid.space52)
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
    
    @objc private func tapBackButton() {
        responder.object?.didTapBackButton()
    }
    
    @objc private func tapInputCommentView() {
        responder.object?.didTapInputCommentView()
    }
    
    private func configureQuestionsView(viewModel: [MaterialsQuestions]) {
        questionContentStackView.removeAllArrangedViews()
        viewModel.forEach { model in
            let view = MaterialsDetailsQuestionsView()
            view.configure(with: MaterialsDetailsQuestionsView.ViewModel(model: model))
            questionContentStackView.add { view }
        }
    }
    
    private func configureCommentsView(viewModel: [MaterialsDetailsCommentsView.ViewModel]) {
        comments.removeAllArrangedViews()
        viewModel.forEach { model in
            let view = MaterialsDetailsCommentsView()
            view.configure(with: model)
            comments.add { view }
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
        let commentType: CommentTypes
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        versionView.backgroundColor = viewModel.versionColor
        versionLabel.text = viewModel.versionText
        headerView.image = viewModel.image
        contentLabel.text = "Слово «протеин» происходит от греческого «proteios», что означает «первостепенный». Белки отвечают за большинство функций всего человеческого организма. Они являются «рабочими пчелками» вашего организма. Более 40% белка в организме содержится в скелетных мышцах, более 25% — в органах тела, а остальное содержится в основном в коже и крови. .\n\nБелки состоят из аминокислот, необходимых организму для создания собственного разнообразия белков и азотсодержащих молекул, которые делают возможной жизнь. Каждый белок организма обладает уникальными хараcontentLabelктеристиками и последовательностью аминокислот, составляющих его структуру."
        contentLabel.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        configureQuestionsView(viewModel: viewModel.questionsModel)
        switch viewModel.commentType {
        case .disabledComment:
            inputCommentView.isHidden = true
            comments.isHidden = true
            firstCommentLabel.isHidden = true
            disabledCommentLabel.isHidden = false
            commentTitle.text = "Комментарии: 0"
        case .firstComment:
            inputCommentView.isHidden = false
            comments.isHidden = true
            firstCommentLabel.isHidden = false
            disabledCommentLabel.isHidden = true
            commentTitle.text = "Комментарии: 0"
        case let .comments(model, isCanSendComment):
            inputCommentView.isHidden = !isCanSendComment
            comments.isHidden = false
            configureCommentsView(viewModel: model)
            firstCommentLabel.isHidden = true
            disabledCommentLabel.isHidden = true
            commentTitle.text = "Комментарии: \(model.count)"
        }
    }
    
    func showInfoView(text: String, isShow: Bool) {
        infoView.configure(with: MaterialsDetailsInfoView.ViewModel(title: text))
        infoView.isHidden = !isShow
    }
}




