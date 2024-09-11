
import UIKit
import SnapKit

// MARK: - OpenGrid

private extension Grid {
    var space52: CGFloat { 52 }
}

// MARK: - Appearance

private extension Appearance {}

final class StatisticSectionCollectionViewCell: UICollectionViewCell {
    // MARK: - Subview Properties

    private lazy var sectionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space10
    }
    
    private lazy var sectionImageView = UIImageView()
    
    private lazy var sectionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
    }

    // MARK: - UIView

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }

    // MARK: - Private Methods

    private func commonInit() {
        addSubviews()
        makeConstraints()
    }

    private func addSubviews() {
        add {
            sectionView.add {
                sectionImageView
                sectionLabel
            }
        }
    }
    
    private func makeConstraints() {
        sectionView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        sectionImageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(grid.space16)
            make.size.equalTo(grid.space14)
        }
        
        sectionLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(sectionImageView.snp.trailing).offset(grid.space4)
            make.trailing.equalToSuperview().inset(grid.space16)
        }
    }
}

// MARK: - Configurable

extension StatisticSectionCollectionViewCell: Configurable {
    struct ViewModel {
        let image: UIImage
        let title: String
        let isSelect: Bool
        let id: Int
    }

    func configure(with viewModel: ViewModel) {
        sectionImageView.image = viewModel.image
        sectionLabel.text = viewModel.title
        if viewModel.isSelect {
            sectionView.backgroundColor = .violet
            sectionLabel.textColor = .white
        } else {
            sectionView.backgroundColor = .white
            sectionView.layer.borderWidth = grid.space05
            sectionView.layer.borderColor = UIColor.lightGray.cgColor
            sectionLabel.textColor = .black
        }
    }
}
