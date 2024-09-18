
import UIKit
import SnapKit
import Charts
import SwiftUI
import Nuke

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space97: CGFloat { 97 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol StatisticMeasurementPhotoViewEventsRespondable {
}

final class StatisticMeasurementPhotoView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
    }
        
    private lazy var frontPhoto = UIImageView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
        
    private lazy var sidePhoto = UIImageView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
        
    private lazy var backPhoto = UIImageView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
        
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticMeasurementPhotoViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            titleLabel
            frontPhoto
            sidePhoto
            backPhoto
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        frontPhoto.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space8)
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview()
            make.size.equalTo(grid.space97)
        }
        
        sidePhoto.snp.makeConstraints { make in
            make.centerY.equalTo(frontPhoto)
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(frontPhoto.snp.trailing)
            make.size.equalTo(grid.space97)
        }
        
        backPhoto.snp.makeConstraints { make in
            make.centerY.equalTo(sidePhoto)
            make.leading.greaterThanOrEqualTo(sidePhoto.snp.trailing)
            make.trailing.equalToSuperview()
            make.size.equalTo(grid.space97)
        }
    }
}

// MARK: - Configurable

extension StatisticMeasurementPhotoView: Configurable {
    struct ViewModel {
        let title: String
        let frontPhoto: String?
        let sidePhoto: String?
        let backPhoto: String?
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        
        if
            let frontPhoto = viewModel.frontPhoto,
            let url = URL(string: frontPhoto) {
            ImagePipeline.shared.loadImage(with: url) { [weak self] result in
                switch result {
                case .success(let success):
                    self?.frontPhoto.image = success.image
                case .failure(_):
                    self?.frontPhoto.image = UIImage(named: "emptyPhoto")
                }
            }
        } else {
            frontPhoto.image = UIImage(named: "emptyPhoto")
        }
        
        if
            let sidePhoto = viewModel.sidePhoto,
            let url = URL(string: sidePhoto) {
            ImagePipeline.shared.loadImage(with: url) { [weak self] result in
                switch result {
                case .success(let success):
                    self?.sidePhoto.image = success.image
                case .failure(_):
                    self?.sidePhoto.image = UIImage(named: "emptyPhoto")
                }
            }
        } else {
            sidePhoto.image = UIImage(named: "emptyPhoto")
        }
        
        if
            let backPhoto = viewModel.backPhoto,
            let url = URL(string: backPhoto) {
            ImagePipeline.shared.loadImage(with: url) { [weak self] result in
                switch result {
                case .success(let success):
                    self?.backPhoto.image = success.image
                case .failure(_):
                    self?.backPhoto.image = UIImage(named: "emptyPhoto")
                }
            }
        } else {
            backPhoto.image = UIImage(named: "emptyPhoto")
        }
    }
}



