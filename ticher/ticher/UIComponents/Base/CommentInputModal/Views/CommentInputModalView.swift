
import Foundation
import UIKit
import Lottie

private extension Grid {
    var space50: CGFloat { 50 }
    var space40: CGFloat { 40 }
    var space44: CGFloat { 44 }
    var space96: CGFloat { 96 }
    var space74: CGFloat { 74 }
    var space120: CGFloat { 120 }
    var space260: CGFloat { 260 }
}

protocol CommentInputModalViewEventsRespondable: AnyObject {
    func attachButtonTapped()
    func sendTapped()
    func textInputed(text: String)
    func attachCloseTapped()
    func heightUpdate(to value: CGFloat)
}

final class CommentInputModalView: UIView {
    private lazy var stack = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var answerView = CommentInputAnswerModalView()
    
    private lazy var contentAttachImage = UIView()
    
    private lazy var attachImage = UIImageView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var attachCloseButton = UIButton().then {
        $0.setImage(UIImage(named: "closeRound"), for: .normal)
        $0.addTarget(self, action: #selector(attachCloseTapped), for: .touchUpInside)
    }
    
    private lazy var inputStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space14
    }
    
    private lazy var textContainerView = UIView().then {
        $0.layer.cornerRadius = grid.space24
        $0.layer.borderWidth = grid.space1
        $0.layer.borderColor = UIColor.violet.cgColor
        $0.backgroundColor = .white
    }
    
    private lazy var textView = UITextView().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.textColor = .black
        $0.delegate = self
        $0.isScrollEnabled = false
        $0.showsVerticalScrollIndicator = false
    }
    
    private lazy var attachButton = UIButton().then {
        $0.setImage(UIImage(named: "attach"), for: .normal)
        $0.addTarget(self, action: #selector(attachButtonTapped), for: .touchUpInside)
    }
    
    private lazy var buttonContainerView = UIView()
    
    private lazy var sendButton = UIButton().then {
        $0.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        let image = UIImage(named: "sent")
        $0.setImage(image, for: .normal)
    }
    
    private var keyboardHeight: CGFloat = .zero
    private var contentHeight: CGFloat = 96
    private let maxTextViewHeight: CGFloat = 107
    private var oldHeightTextView: CGFloat = 32
    private lazy var responder = Weak(firstResponder(of: CommentInputModalViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add() {
            stack.add {
                answerView
                contentAttachImage.add {
                    attachImage
                    attachCloseButton
                }
                inputStackView.add {
                    textContainerView.add {
                        textView
                        attachButton
                    }
                    buttonContainerView.add {
                        sendButton
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        snp.makeConstraints { make in
            make.height.equalTo(contentHeight)
        }
        
        stack.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        attachImage.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
            make.size.equalTo(grid.space74)
        }
        
        answerView.snp.makeConstraints { make in
            make.height.equalTo(grid.space40)
        }
        
        textView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space8)
            make.leading.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space32)
        }
        
        attachButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.leading.equalTo(textView.snp.trailing).offset(grid.space16)
            make.size.equalTo(grid.space24)
        }
        
        sendButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview()
            make.size.equalTo(grid.space24)
        }
        
        attachCloseButton.snp.makeConstraints { make in
            make.top.equalTo(attachImage).offset(grid.space4)
            make.trailing.equalTo(attachImage).offset(-grid.space4)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            snp.updateConstraints { make in
                self.keyboardHeight = size.height
                make.height.equalTo(size.height > .zero ? self.contentHeight + size.height : self.contentHeight)
                self.responder.object?.heightUpdate(
                    to: size.height > .zero ? self.contentHeight + size.height : self.contentHeight
                )
            }
        }
    }
    
    @objc private func attachButtonTapped() {
        responder.object?.attachButtonTapped()
    }
    
    @objc private func sendButtonTapped() {
        responder.object?.sendTapped()
    }
    
    
    @objc private func attachCloseTapped() {
        responder.object?.attachCloseTapped()
    }
}

extension CommentInputModalView: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {

    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let newSize = textView.sizeThatFits(.init(width: textView.bounds.width, height: .greatestFiniteMagnitude))
        if oldHeightTextView != newSize.height {
            self.textView.snp.remakeConstraints { make in
                make.top.bottom.equalToSuperview().inset(grid.space8)
                make.leading.equalToSuperview().inset(grid.space16)
                make.height.equalTo(min(newSize.height, maxTextViewHeight))
            }
            
            UIView.animate(withDuration: 0.24) {
                self.superview?.layoutIfNeeded()
            }
            responder.object?.heightUpdate(to: keyboardHeight + contentHeight + min(newSize.height, maxTextViewHeight) - grid.space32)
            oldHeightTextView = newSize.height
        }
        textView.isScrollEnabled = min(newSize.height, maxTextViewHeight) != newSize.height
        
        responder.object?.textInputed(text: textView.text)
    }
}

// MARK: - Configurable

extension CommentInputModalView: Configurable {
    struct ViewModel {
        let answerViewModel: CommentInputAnswerModalView.ViewModel?
        let attachImage: UIImage?
        let textComment: String
    }
    
    func configure(with viewModel: ViewModel) {
        if let answerViewModel = viewModel.answerViewModel {
            answerView.configure(with: answerViewModel)
            answerView.isHidden = false
        } else {
            answerView.isHidden = true
        }
        
        if let attachImage = viewModel.attachImage {
            self.attachImage.image = attachImage
            self.contentAttachImage.isHidden = false
        } else {
            self.contentAttachImage.isHidden = true
        }
        
        if viewModel.attachImage != nil && viewModel.answerViewModel == nil {
            contentHeight = grid.space96 + grid.space16 + grid.space74
        } else if viewModel.answerViewModel != nil && viewModel.attachImage == nil {
            contentHeight = grid.space96 + grid.space16 + grid.space44
        } else if viewModel.answerViewModel != nil && viewModel.attachImage != nil {
            contentHeight = grid.space96 + grid.space16 * 2 + grid.space44 + grid.space74
        }
        
        snp.updateConstraints { make in
            make.height.equalTo(contentHeight)
        }
        
        textView.text = viewModel.textComment
    }
}
