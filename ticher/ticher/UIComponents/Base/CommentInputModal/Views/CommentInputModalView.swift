
import Foundation
import UIKit
import Lottie

private extension Grid {
    var space50: CGFloat { 50 }
    var space40: CGFloat { 40 }
}

protocol CommentInputModalViewEventsRespondable: AnyObject {
    func attachButtonTapped()
    func sendTapped()
    func textInputed(text: String)
    func closeImageTapped()
}

final class CommentInputModalView: UIView {
    private lazy var stack = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var answerView = CommentInputAnswerModalView()
    
    private lazy var attachImage = UIImageView().then {
        $0.layer.cornerRadius = grid.space16
    }
    
    private var attachCloseButton = UIButton().then {
        $0.setImage(UIImage(named: "close"), for: .normal)
        $0.addTarget(self, action: #selector(closeImageTapped), for: .touchUpInside)
    }
    
    private lazy var inputStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space14
    }
    
    private lazy var textContainerView = UIView().then {
        $0.layer.cornerRadius = grid.space24
        $0.layer.borderWidth = grid.space16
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
    
    private let maxTextViewHeight: CGFloat = 107
    private var oldHeight: CGFloat = .zero
    private lazy var responder = Weak(firstResponder(of: CommentInputModalViewEventsRespondable.self))
    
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
    }
    
    private func addSubviews() {
        add(insets: UIEdgeInsets(top: grid.space16, left: .zero, bottom: grid.space16, right: .zero)) {
            stack.add {
                answerView
                attachImage.add {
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
        inputStackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        textView.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview().inset(grid.space16)
            make.trailing.equalTo(attachButton.snp.leading).offset(grid.space16)
        }
        
        attachButton.snp.makeConstraints { make in
            make.bottom.trailing.equalToSuperview()
            make.size.equalTo(grid.space24)
        }
        
        sendButton.snp.makeConstraints { make in
            make.bottom.leading.trailing.equalToSuperview()
            make.size.equalTo(grid.space24)
        }
        
        attachCloseButton.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview().inset(grid.space4)
        }
    }
    
    @objc private func attachButtonTapped() {
        responder.object?.attachButtonTapped()
    }
    
    @objc private func sendButtonTapped() {
        responder.object?.sendTapped()
    }
    
    
    @objc private func closeImageTapped() {
        responder.object?.closeImageTapped()
    }
}

extension CommentInputModalView: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {

    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let newSize = textView.sizeThatFits(.init(width: textView.bounds.width, height: .greatestFiniteMagnitude))
        if oldHeight != newSize.height {
            self.textView.snp.remakeConstraints { make in
                make.top.bottom.leading.equalToSuperview()
                make.trailing.equalTo(attachButton.snp.leading)
                make.height.equalTo(min(newSize.height, maxTextViewHeight))
            }
            
            UIView.animate(withDuration: 0.24) {
                self.superview?.layoutIfNeeded()
            }
            oldHeight = newSize.height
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
            self.attachImage.isHidden = false
        } else {
            self.attachImage.isHidden = true
        }
        
        textView.text = viewModel.textComment
    }
}
