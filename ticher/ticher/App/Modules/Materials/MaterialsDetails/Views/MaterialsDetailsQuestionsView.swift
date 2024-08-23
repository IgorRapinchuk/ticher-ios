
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

protocol MaterialsDetailsQuestionsViewEventsRespondable {
    func tapContentQuestionView(id: Int)
}

final class MaterialsDetailsQuestionsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var contentQuestionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 24
        $0.backgroundColor = .bgGray
    }
    
    private lazy var questionStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var titelStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space16
    }
    
    private lazy var titleQuestion = UILabel().then {
        $0.numberOfLines = .zero
    }
    
    private lazy var cornerImageQuestion = UIView()
    
    private lazy var imageQuestion = UIImageView()
    
    private lazy var descriptionQuestion = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MaterialsDetailsQuestionsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private var id: Int?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        questionStackView.addGestureRecognizer(tapGesture)
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentQuestionView.add {
                questionStackView.add {
                    titelStackView.add {
                        titleQuestion
                        cornerImageQuestion.add {
                            imageQuestion
                        }
                    }
                    descriptionQuestion
                }
            }
        }
    }
    
    private func makeConstraints() {
        questionStackView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview().inset(grid.space20)
        }
        
        cornerImageQuestion.snp.makeConstraints { make in
            make.width.equalTo(grid.space32)
        }
        
        imageQuestion.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(grid.space32)
        }
    }
    
    @objc private func tapContentView() {
        responder.object?.tapContentQuestionView(id: id ?? .zero)
    }
}

// MARK: - Configurable

extension MaterialsDetailsQuestionsView: Configurable {
    struct ViewModel {
        let model: MaterialsQuestions
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.model.id
        titleQuestion.text = viewModel.model.title
        titleQuestion.font = viewModel.model.isOpen ? UIFont(font: FontFamily.Geologica.semibold, size: 16) : UIFont(font: FontFamily.Geologica.regular, size: 15)
        descriptionQuestion.text = viewModel.model.description
        imageQuestion.image = UIImage(named: viewModel.model.isOpen ? "minusGreen" : "plusCorner")
        descriptionQuestion.isHidden = !viewModel.model.isOpen
    }
}




