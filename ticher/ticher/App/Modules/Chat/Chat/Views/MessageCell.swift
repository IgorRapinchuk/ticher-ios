
import UIKit

private extension Grid {
    var space18: CGFloat { 18 }
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space62: CGFloat { 62 }
    var space46: CGFloat { 46 }
    var space104: CGFloat { 104 }
    var space88: CGFloat { 88 }
    var space96: CGFloat { 96 }
    var space170: CGFloat { 170 }
}

protocol MessageCellEventsRespondable: AnyObject {
    func onTapEmojiButton()
}

final class MessageCell: UITableViewCell {
    // MARK: - Type
    
    // MARK: - Subviews
    
    private lazy var contentMessageView = UIView().then {
        $0.clipsToBounds = true
    }
    
    private lazy var messageLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var dateLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var emojiButton = UIButton().then {
        $0.addTarget(self, action: #selector(onTapEmojiButton), for: .touchUpInside)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MessageCellEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    // MARK: - Private funcs
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            contentMessageView.add {
                messageLabel
                dateLabel
                emojiButton
            }
        }
    }
    
    private func makeConstraints() {
        messageLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        dateLabel.snp.makeConstraints { make in
            make.top.equalTo(messageLabel.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space16)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        emojiButton.snp.makeConstraints { make in
            make.top.equalTo(messageLabel.snp.bottom).offset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space16)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space18)
        }
    }
    
    @objc private func onTapEmojiButton() {
        responder.object?.onTapEmojiButton()
    }
}

// MARK: - Configurable

extension MessageCell: Configurable {
    struct ViewModel {
        let isMyMessage: Bool
        let message: NSAttributedString
        let emoji: UIImage
        let date: String
    }
    
    func configure(with viewModel: ViewModel) {
        contentMessageView.backgroundColor = viewModel.isMyMessage ? .white : .violet
        contentMessageView.layer.cornerRadius = grid.space24
        contentMessageView.layer.maskedCorners = viewModel.isMyMessage 
        ? [.layerMinXMinYCorner, .layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        : [.layerMaxXMinYCorner, .layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        if viewModel.isMyMessage {
            contentMessageView.snp.makeConstraints { make in
                make.top.bottom.trailing.equalToSuperview()
                make.leading.greaterThanOrEqualToSuperview()
            }
        } else {
            contentMessageView.snp.makeConstraints { make in
                make.top.bottom.leading.equalToSuperview()
                make.trailing.greaterThanOrEqualToSuperview()
            }
        }
        messageLabel.attributedText = viewModel.message
        messageLabel.textColor = viewModel.isMyMessage ? .black : .white
        dateLabel.text = viewModel.date
        dateLabel.textColor = viewModel.isMyMessage ? .lightGray : .white
        emojiButton.setImage(viewModel.emoji, for: .normal)
    }
}
