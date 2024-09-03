
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol MaterialsCompletedEmptyViewEventsRespondable {
}

final class MaterialsCompletedEmptyView: UIView {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private lazy var cornerInfoView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
        $0.backgroundColor = .bgGray.withAlphaComponent(0.6)
    }
    
    private lazy var infoLabel = LinkActionTextView().then {
        $0.isUserInteractionEnabled = true
        $0.selectionHandler = { [weak self] name in
            // TODO
        }
    }
    
    private lazy var transitionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space34 / 2
    }
    
    private lazy var transitionImageView = UIImageView().then {
        $0.image = UIImage(named: "arrowTopRight")
    }
    
    private lazy var image = UIImageView().then {
        $0.contentMode = .scaleAspectFill
        $0.image = UIImage(named: "completedMaterials")
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MaterialsCompletedEmptyViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        setupInfoText()
    }
    
    private func addSubviews() {
        add {
            cornerInfoView.add {
                infoLabel
                transitionView.add {
                    transitionImageView
                }
            }
            image
        }
    }
    
    private func setupInfoText() {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 16),
            .foregroundColor: UIColor.black
        ]
        
        let linkAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 16),
            .foregroundColor: UIColor.violet
        ]
        
        infoLabel.linkTextAttributes = linkAttributes
        infoLabel.actionTextAttributes = linkAttributes
        let text = "У вас нет завершенных материалов. После прохождения курса ваши материалы будут отображаться в этом разделе."
        let hint = NSAttributedString(string: text, attributes: attributes)
            .addAction(
                Notification.Name.courses,
                forText: "курса"
            )
        infoLabel.configure(with: hint)
    }
    
    private func makeConstraints() {
        cornerInfoView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space8)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        infoLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview().inset(grid.space16)
        }
        
        transitionView.snp.makeConstraints {
            $0.bottom.trailing.equalToSuperview().inset(grid.space24)
            $0.leading.greaterThanOrEqualTo(infoLabel.snp.trailing).offset(grid.space16)
            $0.size.equalTo(grid.space34)
        }
        
        transitionImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        
        image.snp.makeConstraints { make in
            make.top.equalTo(cornerInfoView.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
}

// MARK: - Configurable

extension MaterialsCompletedEmptyView: Configurable {
    struct ViewModel {
        let isInactive: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        transitionView.backgroundColor = viewModel.isInactive ? .violet.withAlphaComponent(0.12) : .violet
    }
}




