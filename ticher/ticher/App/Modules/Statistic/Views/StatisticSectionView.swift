
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol StatisticSectionViewEventsRespondable {
}

final class StatisticSectionView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .minGray
    }
    
    private lazy var cornerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
        $0.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
    }
    
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout).then {
        $0.showsVerticalScrollIndicator = false
        $0.showsHorizontalScrollIndicator = false
        $0.isScrollEnabled = true
        $0.isUserInteractionEnabled = true
        $0.alwaysBounceHorizontal = true
    }
    
    private lazy var collectionViewDirector: CollectionViewManageable = CollectionViewDirector(
        collectionView: collectionView,
        itemSize: CGSize(width: grid.space40, height: grid.space34)
    )
    
    private lazy var layout = UICollectionViewFlowLayout().then {
        $0.scrollDirection = .horizontal
        $0.minimumLineSpacing = .zero
        $0.minimumInteritemSpacing = .zero
        $0.sectionInset = UIEdgeInsets(top: .zero, left: grid.space8, bottom: .zero, right: grid.space8)
        $0.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticSectionViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            contentView.add(insets: .zero) {
                cornerView.add {
                    collectionView
                }
            }
        }
    }
    
    private func makeConstraints() {
        contentView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        collectionView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space36)
        }
    }
}

// MARK: - Configurable

extension StatisticSectionView: Configurable {
    struct ViewModel {
        let sections: [CollectionSection]
        let selectType: StatisticViewController.SectionType
    }
    
    func configure(with viewModel: ViewModel) {
        collectionViewDirector.update(with: viewModel.sections)
        
        collectionView.scrollToItem(
            at: IndexPath(
                item: viewModel.selectType.rawValue,
                section: .zero
            ),
            at: .left,
            animated: true
        )
    }
}



