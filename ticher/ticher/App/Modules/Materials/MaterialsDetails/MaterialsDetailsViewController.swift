
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .white,
            barTintColor: .clear,
            textColor: .clear,
            isTranslucent: true,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class MaterialsDetailsViewController: UIViewController {
    
    // MARK: - Subview Properties
    
    private let contentView = MaterialsDetailsView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let materialsNetwork = MaterialsNetwork()
    private var materialsQuestions = [MaterialsQuestions]()
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        obtainMaterialsDetails()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    private func configureMaterialsDetails() {
        contentView.configure(with: MaterialsDetailsView.ViewModel(
            versionText: "Бесплатно",
            versionColor: .chat,
            title: "Питание",
            image: UIImage(named: "onboardingStep1") ?? UIImage(),
            contentText: NSAttributedString(string: "Образ жизни – это совокупность привычек, поведения и повседневной деятельности человека, которые определяют его физическое, эмоциональное и социальное благополучие. Каждый человек, сознательно или подсознательно, выбирает тот или иной образ жизни, который формирует его личность, здоровье и общение с окружающим миром."),
            questionsModel: materialsQuestions,
            commentType: .comments(
            model: [
                MaterialsDetailsCommentsView.ViewModel(
                    role: .admin,
                    avatar: UIImage(named: "exampleAvatar") ?? UIImage(),
                    name: "Ангелина Микулина",
                    time: "1 минуту назад",
                    comment: NSAttributedString(string: "Что мне делать чтоб нормализовать сон?"),
                    isMenuViewHidden: false,
                    isPressedLike: false,
                    countLike: 1,
                    answerComments: [
                        MaterialsDetailsCommentsView.ViewModel(
                            role: .curator,
                            avatar: UIImage(named: "exampleAvatar") ?? UIImage(),
                            name: "Ирина Мягкова",
                            time: "1 минуту назад",
                            comment: NSAttributedString(string: "Ничего"),
                            isMenuViewHidden: false,
                            isPressedLike: false,
                            countLike: 0,
                            answerComments: nil
                        )
                    ]
                ),
                MaterialsDetailsCommentsView.ViewModel(
                    role: nil,
                    avatar: UIImage(named: "exampleAvatar") ?? UIImage(),
                    name: "Ангелина Микулина",
                    time: "1 минуту назад",
                    comment: NSAttributedString(string: "Что мне делать чтоб нормализовать сон?"),
                    isMenuViewHidden: false,
                    isPressedLike: true,
                    countLike: 2,
                    answerComments: nil
                )
            ],
            isCanSendComment: true
            )
        ))
    }
}

// MARK: - Network

private extension MaterialsDetailsViewController {
    private func obtainMaterialsDetails() {
        //TODO
        materialsQuestions.append(contentsOf: [
            MaterialsQuestions(
                id: 0,
                title: "Какова роль белков в работе иммунной системы?",
                description: "Сахар, особенно в виде быстрых углеводов (простых сахаров), способствует быстрому увеличению уровня глюкозы в крови, что может привести к избыточному накоплению жира.",
                isOpen: false
            ),
            MaterialsQuestions(
                id: 1,
                title: "Как влияет сахар на здоровье и как ограничить его потребление?",
                description: "Сахар, особенно в виде быстрых углеводов (простых сахаров), способствует быстрому увеличению уровня глюкозы в крови, что может привести к избыточному накоплению жира.",
                isOpen: false
            ),
            MaterialsQuestions(
                id: 2,
                title: "Какой вклад в здоровье оказывает потребление пищевых волокон?",
                description: "Сахар, особенно в виде быстрых углеводов (простых сахаров), способствует быстрому увеличению уровня глюкозы в крови, что может привести к избыточному накоплению жира.",
                isOpen: false
            ),
            MaterialsQuestions(
                id: 3,
                title: "Какие основные пищевые группы существуют?",
                description: "Сахар, особенно в виде быстрых углеводов (простых сахаров), способствует быстрому увеличению уровня глюкозы в крови, что может привести к избыточному накоплению жира.",
                isOpen: false
            )
        ])
        configureMaterialsDetails()
    }
}

// MARK: - MaterialsDetailsQuestionsViewEventsRespondable

extension MaterialsDetailsViewController: MaterialsDetailsQuestionsViewEventsRespondable {
    func tapContentQuestionView(id: Int) {
        materialsQuestions[id].isOpen.toggle()
        configureMaterialsDetails()
    }
}

// MARK: - MaterialsDetailsViewEventsRespondable

extension MaterialsDetailsViewController: MaterialsDetailsViewEventsRespondable {
    func didTapInputCommentView() {
        // TODO
        contentView.showInfoView(text: "Ваше сообщение удалено", isShow: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.contentView.showInfoView(text: "", isShow: false)
        }
    }
    
    func didTapBackButton() {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - MaterialsDetailsCommentsViewEventsRespondable

extension MaterialsDetailsViewController: MaterialsDetailsCommentsViewEventsRespondable {
    func tapLikeView() {
        // TODO
    }
    
    func tapAnswerButton() {
        // TODO
    }
    
    func tapMenuButton() {
        // TODO
    }
}
