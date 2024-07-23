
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
    
    private lazy var infoLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.numberOfLines = .zero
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
        let isShowHips: Bool
        let infoText: String
        let infoColor: UIColor
        let title: String
        let neck: InputView.ViewModel
        let waist: InputView.ViewModel
        let hips: InputView.ViewModel?
        let frontPhoto: InputView.ViewModel
        let sidePhoto: InputView.ViewModel
        let backPhoto: InputView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        cornerInfoView.backgroundColor = viewModel.infoColor
        infoLabel.text = viewModel.infoText
        neckInputView.configure(with: viewModel.neck)
        waistInputView.configure(with: viewModel.waist)
        hipsInputView.isHidden = viewModel.hips == nil
        if let hips = viewModel.hips {
            hipsInputView.configure(with: hips)
        }
        frontPhotoInputView.configure(with: viewModel.frontPhoto)
        sidePhotoInputView.configure(with: viewModel.sidePhoto)
        backPhotoInputView.configure(with: viewModel.backPhoto)
    }
}
