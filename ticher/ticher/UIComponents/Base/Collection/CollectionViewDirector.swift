//
//  CollectionViewDirector.swift
//  Prinston
//
//  Created by LikoSoft on 10.09.2021.
//

import UIKit

import Foundation

protocol SupplementaryElementConfigurator {
    func configure(_ view: UICollectionReusableView)
}

// MARK: - Typealias

typealias SupplementaryElementRepresentable = ReuseElementRepresentable & SupplementaryElementConfigurator
typealias ConfigurableSupplementaryElement = UICollectionReusableView & Configurable

struct SupplementaryElement<ElementType: ConfigurableSupplementaryElement> {
    // MARK: - Properties

    let viewModel: ElementType.ViewModel

    let kind: String

    // MARK: - TableRow

    init(viewModel: ElementType.ViewModel, kind: String) {
        self.viewModel = viewModel
        self.kind = kind
    }
}

extension SupplementaryElement: SupplementaryElementRepresentable {
    var elementType: AnyClass { ElementType.self }

    func configure(_ view: UICollectionReusableView) {
        guard let typedCell = view as? ElementType else {
            assertionFailure(
                """
                Invalid supplementary view type,
                expect: \(String(reflecting: ElementType.self))
                got: \(String(reflecting: view.self))
                """
            )
            return
        }
        typedCell.configure(with: viewModel)
    }
}

public struct CollectionSection {
    let supplementaryViews: [String: SupplementaryElementRepresentable]
    let rows: [CollectionRowRepresentable]

    init(
        supplementaryViews: [String: SupplementaryElementRepresentable] = [:],
        rows: [CollectionRowRepresentable] = []
    ) {
        self.supplementaryViews = supplementaryViews
        self.rows = rows
    }
}


class AnyCollectionRow {
    let value: Any

    init<T: ConfigurableCollectionViewCell>(_ tableRow: CollectionRow<T>) {
        value = tableRow
    }
}

// MARK: - CollectionCellConfigurator

protocol CollectionCellConfigurator {
    func configure(_ cell: UICollectionViewCell)
}

protocol AnyCollectionRowRepresentable {
    var itemSize: CGSize? { get }
    var any: AnyCollectionRow { get }
}

// MARK: - Typealias

typealias CollectionRowRepresentable =
    ReuseElementRepresentable & CollectionCellConfigurator & AnyCollectionRowRepresentable
typealias ConfigurableCollectionViewCell = UICollectionViewCell & Configurable

/// Структура, описывающая модель для ячейки таблицы
struct CollectionRow<CellType: ConfigurableCollectionViewCell> {
    // MARK: - Properties

    let viewModel: CellType.ViewModel

    let itemSize: CGSize?

    // MARK: - TableRow

    init(viewModel: CellType.ViewModel, itemSize: CGSize? = nil) {
        self.viewModel = viewModel
        self.itemSize = itemSize
    }
}

// MARK: - CollectionRowRepresentable

extension CollectionRow: CollectionRowRepresentable {
    var elementType: AnyClass { CellType.self }

    var any: AnyCollectionRow { .init(self) }

    func configure(_ cell: UICollectionViewCell) {
        guard let typedCell = cell as? CellType else {
            assertionFailure(
                """
                Invalid cell type,
                expect: \(String(reflecting: CellType.self))
                got: \(String(reflecting: cell.self))
                """
            )
            return
        }
        typedCell.configure(with: viewModel)
    }
}


/// Протокол для передачи событий, происходящих с UICollectionView
protocol CollectionViewEventsRespondable: AnyObject {
    /// Была нажата ячейка
    func didSelect(_ cell: AnyCollectionRow, id: Int)
}

protocol CollectionViewScrollEventsRespondable: AnyObject {
    /// Скролл проскролен
    func scrollViewDidScroll(_ scrollView: UIScrollView)
}

// MARK: - TableViewManageable

protocol CollectionViewManageable {
    func update(with sections: [CollectionSection])
}

protocol CollectionViewReloadDataHelper {
    func update(with sections: [CollectionSection], completion: @escaping (() -> Void))
}

/// Класс, покрывающий методы делегатов UICollectionView
final class CollectionViewDirector: NSObject {
    // MARK: - Subview Properties

    private weak var collectionView: UICollectionView?

    // MARK: - Private Properties

    private var sections: [CollectionSection] = []
    private var reuseIdentifierIndex: Set<String> = []

    private let itemSize: CGSize?

    // MARK: - Methods

    init(collectionView: UICollectionView, itemSize: CGSize? = nil) {
        self.collectionView = collectionView
        self.itemSize = itemSize
        super.init()
        self.collectionView?.dataSource = self
        self.collectionView?.delegate = self
    }

    // MARK: - Private Methods

    private func registerIfNeeded(_ representer: ReuseElementRepresentable, with type: AnyObject.Type) {
        let reuseIdentifier = representer.reuseIdentifier
        guard reuseIdentifierIndex.insert(reuseIdentifier).inserted else { return }
        type.self == UICollectionViewCell.self
            ? collectionView?.register(
                representer.elementType,
                forCellWithReuseIdentifier: reuseIdentifier
            )
            : collectionView?.register(
                representer.elementType,
                forSupplementaryViewOfKind: representer.kind,
                withReuseIdentifier: reuseIdentifier
            )
    }
}

// MARK: - CollectionViewManageable

extension CollectionViewDirector: CollectionViewManageable {
    func update(with sections: [CollectionSection]) {
        self.sections = sections
        collectionView?.reloadData()
    }
}

// MARK: - UICollectionViewDataSource

extension CollectionViewDirector: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int { sections.count }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        sections[section].rows.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let row = sections.at(indexPath.section)?.rows.at(indexPath.row) else {
            assertionFailure()
            return UICollectionViewCell()
        }

        registerIfNeeded(row, with: UICollectionViewCell.self)

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: row.reuseIdentifier, for: indexPath)
        row.configure(cell)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard let supplementaryElement = sections.at(indexPath.section)?.supplementaryViews[kind] else {
            assertionFailure()
            return UICollectionReusableView()
        }

        registerIfNeeded(supplementaryElement, with: UICollectionReusableView.self)

        let view = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: supplementaryElement.reuseIdentifier,
            for: indexPath
        )
        supplementaryElement.configure(view)
        return view
    }
}

// MARK: - UICollectionViewDelegate

extension CollectionViewDirector: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let row = sections.at(indexPath) else { return }
        collectionView.firstResponder(of: CollectionViewEventsRespondable.self)?.didSelect(row.any, id: indexPath.row)
    }
}

// MARK: - UIScrollViewDelegate

extension CollectionViewDirector: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let responser = scrollView.firstResponder(of: CollectionViewScrollEventsRespondable.self)
        responser?.scrollViewDidScroll(scrollView)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension CollectionViewDirector: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize { itemSize ?? sections.at(indexPath)?.itemSize ?? .zero }
}

// MARK: - CollectionViewReloadDataHelper

extension CollectionViewDirector: CollectionViewReloadDataHelper {
    public func update(with sections: [CollectionSection], completion: @escaping (() -> Void)) {
        self.sections = sections
        collectionView?.reloadData {
            completion()
        }
    }
}

// MARK: - Array

private extension Array {
    func indexOutOfRange(_ index: Int) -> Bool { index < .zero || index >= count }

    func at(_ index: Int) -> Element? {
        if indexOutOfRange(index) { return nil }
        return self[index]
    }
}

// MARK: - Array where Element == CollectionSection

private extension Array where Element == CollectionSection {
    func at(_ indexPath: IndexPath) -> CollectionRowRepresentable? {
        let sectionIndex = indexPath.section
        guard indexOutOfRange(sectionIndex) == false else { return nil }
        let section = self[sectionIndex]
        let itemIndex = indexPath.item
        guard section.rows.indexOutOfRange(itemIndex) == false else { return nil }
        return section.rows[itemIndex]
    }
}

/// Расширение объявляет вспомогательный метод для вызова метода обновления данных коллекшина с блоком завершения.
extension UICollectionView {
    public func reloadData(completion: @escaping (() -> Void)) {
        CATransaction.begin()
        CATransaction.setCompletionBlock(completion)
        reloadData()
        CATransaction.commit()
    }
}
