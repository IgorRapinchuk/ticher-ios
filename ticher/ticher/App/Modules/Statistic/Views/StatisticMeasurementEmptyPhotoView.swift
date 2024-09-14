
import UIKit
import SnapKit
import Charts
import SwiftUI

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

protocol StatisticMeasurementEmptyPhotoViewEventsRespondable {
}

final class StatisticMeasurementEmptyPhotoView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var cornerView = UIView()
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.text = "Ваши фотографии"
    }
        
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
        $0.numberOfLines = .zero
        $0.text = "Здесь будет хранится история ваших фотографий их курса"
    }
    
    private lazy var imageView = UIImageView().then {
        $0.image = UIImage(named: "cornerInfo")
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 12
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
        add(insets: .zero) {
            cornerView.add {
                titleLabel
                imageView
                descriptionLabel
            }
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
 
        imageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(grid.space16)
            make.centerY.equalTo(descriptionLabel)
            make.size.equalTo(grid.space24)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.equalTo(imageView.snp.trailing).offset(grid.space8)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space24)
        }
    }
}

// MARK: - Configurable

extension StatisticMeasurementEmptyPhotoView: Configurable {
    struct ViewModel {
    }
    
    func configure(with viewModel: ViewModel) {
    }
}



