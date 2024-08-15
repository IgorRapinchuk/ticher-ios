
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
    var space96: CGFloat { 96 }
}

protocol MeasureAdditionalTaskCellEventsRespondable {
    func tapNeck()
    func tapWaist()
    func tapHips()
    func tapFrontPhoto()
    func tapSidePhoto()
    func tapBackPhoto()
}

final class MeasureAdditionalTaskCell: UITableViewCell {
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    private lazy var neckInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapNeck))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var waistInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapWaist))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var hipsInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapHips))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var cornerInfoView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var infoLabel = LinkActionTextView().then {
        $0.isUserInteractionEnabled = true
        $0.selectionHandler = { [weak self] name in
            // TODO
        }
    }
    
    private lazy var frontPhotoInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapFrontPhoto))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var sidePhotoInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapSidePhoto))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var backPhotoInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapBackPhoto))
        $0.addGestureRecognizer(tapGesture)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }
    
    private lazy var responder = Weak(firstResponder(of: MeasureAdditionalTaskCellEventsRespondable.self))

    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        selectionStyle = .none
        backgroundColor = .minGray
        contentView.backgroundColor = .minGray
        addSubviews()
        makeConstraints()
        setupInfoText()
    }
    
    private func addSubviews() {
        contentView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: .zero, right: grid.space16)) {
            containerView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space24, right: grid.space16)) {
                stackView.add {
                    titleLabel
                    neckInputView
                    waistInputView
                    hipsInputView
                    cornerInfoView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space16, right: grid.space16)) {
                        infoLabel
                    }
                    frontPhotoInputView
                    sidePhotoInputView
                    backPhotoInputView
                }
            }
        }
    }
    
    private func setupInfoText() {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 13),
            .foregroundColor: UIColor.black
        ]
        
        let linkAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 13),
            .foregroundColor: UIColor.violet
        ]
        
        infoLabel.linkTextAttributes = linkAttributes
        infoLabel.actionTextAttributes = linkAttributes
        let text = "Внимание: Загрузите три фотографии формата .jpg или .png весом не более 5 MБ каждая. Фотографии должны быть выполнены в полный рост в белье или облегающей одежде при хорошем освещении. Ваши данные надежно защищены и хранятся только у нас политика конфиденциальности."
        let hint = NSAttributedString(string: text, attributes: attributes)
            .addAction(
                Notification.Name.privacy,
                forText: "политика конфиденциальности"
            )
        infoLabel.configure(with: hint)
    }
    
    private func makeConstraints() {
    }
    
    @objc private func tapNeck() {
        responder.object?.tapNeck()
    }
    
    @objc private func tapWaist() {
        responder.object?.tapWaist()
    }
    
    @objc private func tapHips() {
        responder.object?.tapHips()
    }
    
    @objc private func tapFrontPhoto() {
        responder.object?.tapFrontPhoto()
    }
    
    @objc private func tapSidePhoto() {
        responder.object?.tapSidePhoto()
    }
    
    @objc private func tapBackPhoto() {
        responder.object?.tapBackPhoto()
    }
}

// MARK: - Configurable

extension MeasureAdditionalTaskCell: Configurable {
    struct ViewModel {
        let infoColor: UIColor
        let title: String
        let neck: InputView.ViewModel?
        let waist: InputView.ViewModel?
        let hips: InputView.ViewModel?
        let frontPhoto: InputView.ViewModel?
        let sidePhoto: InputView.ViewModel?
        let backPhoto: InputView.ViewModel?
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        cornerInfoView.backgroundColor = viewModel.infoColor
        cornerInfoView.isHidden = viewModel.frontPhoto == nil &&
        viewModel.sidePhoto == nil &&
        viewModel.backPhoto == nil
        neckInputView.isHidden = viewModel.neck == nil
        if let neck = viewModel.neck {
            neckInputView.configure(with: neck)
        }
        waistInputView.isHidden = viewModel.waist == nil
        if let waist = viewModel.waist {
            waistInputView.configure(with: waist)
        }
        hipsInputView.isHidden = viewModel.hips == nil
        if let hips = viewModel.hips {
            hipsInputView.configure(with: hips)
        }
        frontPhotoInputView.isHidden = viewModel.frontPhoto == nil
        if let frontPhoto = viewModel.frontPhoto {
            frontPhotoInputView.configure(with: frontPhoto)
        }
        sidePhotoInputView.isHidden = viewModel.sidePhoto == nil
        if let sidePhoto = viewModel.sidePhoto {
            sidePhotoInputView.configure(with: sidePhoto)
        }
        backPhotoInputView.isHidden = viewModel.backPhoto == nil
        if let backPhoto = viewModel.backPhoto {
            backPhotoInputView.configure(with: backPhoto)
        }
    }
}
