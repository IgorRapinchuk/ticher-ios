import UIKit
import DifferenceKit

 protocol ViewModelEquatable {
    func isEqual(to object: ViewModelEquatable) -> Bool
}

extension ViewModelEquatable where Self: Equatable {
     func isEqual(to object: ViewModelEquatable) -> Bool {
        guard let object = object as? Self else { return false }
        return self == object
    }
}

struct DifferentiableTableSection: DifferentiableSection {
    let tableSection: TableSection
    var elements: [DifferentiableTableRow]
    var differenceIdentifier: AnyHashable { tableSection.header?.reuseIdentifier }

    init<C>(source: DifferentiableTableSection, elements: C) where C: Swift.Collection,
        C.Element == DifferentiableTableRow {
        tableSection = TableSection(
            header: source.tableSection.header,
            rows: elements.map { $0.tableRow },
            footer: source.tableSection.footer
        )

        self.elements = elements.map { $0 }
    }

    init(tableSection: TableSection) {
        self.tableSection = tableSection
        elements = tableSection.rows.map { DifferentiableTableRow(tableRow: $0) }
    }

    func isContentEqual(to source: DifferentiableTableSection) -> Bool {
        guard
            tableSection.header?.isEqual(to: source.tableSection.header) ?? (source.tableSection.header == nil),
            tableSection.footer?.isEqual(to: source.tableSection.footer) ?? (source.tableSection.footer == nil)
        else { return false }
        return true
    }
}

struct DifferentiableTableRow: Differentiable {
     let tableRow: TableRowRepresentable

     func isContentEqual(to source: DifferentiableTableRow) -> Bool {
        tableRow.isEqual(to: source.tableRow)
    }

     var differenceIdentifier: AnyHashable { tableRow.reuseIdentifier }
}


// MARK: - ReuseElementRepresentable

protocol ReuseElementRepresentable {
    var kind: String { get }
    var elementType: AnyClass { get }
    var reuseIdentifier: String { get }
}

extension ReuseElementRepresentable {
    var kind: String { "" }
    var reuseIdentifier: String { String(describing: elementType) }
}

// MARK: - TableViewEventsRespondable

protocol TableViewEventsRespondable: AnyObject {
    func didSelect(_ row: AnyTableRow, index: Int)
    func tableScrollViewDidScroll(_ scrollView: UIScrollView)
    func tableWillDisplay(_ scrollView: UITableView, index: Int)
}

extension TableViewEventsRespondable {
    func tableScrollViewDidScroll(_ scrollView: UIScrollView) {}
    func tableWillDisplay(_ scrollView: UITableView, index: Int) {}
}

// MARK: - TableViewManageable

protocol TableViewManageable {
    func update(with sections: [TableSection], indexPath: IndexPath?)
}

struct TableSection {
    let header: TableHeaderFooterRepresentable?
    let rows: [TableRowRepresentable]
    let footer: TableHeaderFooterRepresentable?

    init(
        header: TableHeaderFooterRepresentable? = nil,
        rows: [TableRowRepresentable] = [],
        footer: TableHeaderFooterRepresentable? = nil
    ) {
        self.header = header
        self.rows = rows
        self.footer = footer
    }
}

// MARK: - TableCellConfigurator

protocol TableCellConfigurator {
    func configure(_ cell: UITableViewCell)
}

protocol AnyTableRowRepresentable {
    var any: AnyTableRow { get }
}

// MARK: - Typealias

typealias TableRowRepresentable = ReuseElementRepresentable & TableCellConfigurator & AnyTableRowRepresentable & TableRowEquatable
typealias ConfigurableTableViewCell = UITableViewCell & Configurable

protocol TableRowEquatable {
    func isEqual(to object: TableRowRepresentable?) -> Bool
}

/// Структура, описывающая модель для ячейки таблицы
struct TableRow<CellType: ConfigurableTableViewCell> {
    // MARK: - Properties

    var viewModel: CellType.ViewModel

    // MARK: - TableRow

    init(viewModel: CellType.ViewModel) {
        self.viewModel = viewModel
    }
}

// MARK: - TableRowRepresentable

extension TableRow: TableRowRepresentable {
    var elementType: AnyClass { CellType.self }

    var any: AnyTableRow { .init(self) }

    func configure(_ cell: UITableViewCell) {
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
    
    func isEqual(to object: TableRowRepresentable?) -> Bool {
        guard
            let object = object as? Self,
            let lViewModel = viewModel as? ViewModelEquatable,
            let rViewModel = object.viewModel as? ViewModelEquatable
        else { return false }
        return lViewModel.isEqual(to: rViewModel)
    }
}

// MARK: - HeaderFooterConfigurator

protocol HeaderFooterConfigurator {
    func configure(_ view: UITableViewHeaderFooterView?)
}

// MARK: - HeaderFooterEquatable

protocol HeaderFooterEquatable {
    func isEqual(to object: TableHeaderFooterRepresentable?) -> Bool
}

// MARK: - Typealias

typealias TableHeaderFooterRepresentable = ReuseElementRepresentable & HeaderFooterConfigurator & HeaderFooterEquatable

struct TableHeaderFooter<HeaderFooterType> where HeaderFooterType: UITableViewHeaderFooterView & Configurable {
    // MARK: - Properties

    let viewModel: HeaderFooterType.ViewModel

    // MARK: - TableHeaderFooter

    init(viewModel: HeaderFooterType.ViewModel) {
        self.viewModel = viewModel
    }
}

// MARK: - AnyTableHeaderFooter

extension TableHeaderFooter: TableHeaderFooterRepresentable {
    var elementType: AnyClass { HeaderFooterType.self }

    func configure(_ view: UITableViewHeaderFooterView?) {
        guard let typedHeader = view as? HeaderFooterType else {
            assertionFailure(
                """
                Invalid view type,
                expect: \(String(reflecting: HeaderFooterType.self))
                got: \(String(reflecting: view.self))
                """
            )
            return
        }
        typedHeader.configure(with: viewModel)
    }
    
    func isEqual(to object: TableHeaderFooterRepresentable?) -> Bool {
        guard
            let object = object as? Self,
            let lViewModel = viewModel as? ViewModelEquatable,
            let rViewModel = object.viewModel as? ViewModelEquatable
        else { return false }
        return lViewModel.isEqual(to: rViewModel)
    }
}

class AnyTableRow {
    let value: Any

    init<T: ConfigurableTableViewCell>(_ tableRow: TableRow<T>) {
        value = tableRow
    }
}

final class TableViewDirector: NSObject {
    // MARK: - Private Properties

    var sections: [TableSection] = []
    private var reuseIdentifierIndex: Set<String> = []

    private weak var tableView: UITableView?
    private let estimatedHeightForHeaderInSection: CGFloat?

    // MARK: - TableViewManageable

    init(tableView: UITableView, estimatedHeightForHeaderInSection: CGFloat? = nil) {
        self.estimatedHeightForHeaderInSection = estimatedHeightForHeaderInSection
        self.tableView = tableView
        super.init()
        self.tableView?.dataSource = self
        self.tableView?.delegate = self
    }
    
    func getRow(for cell: UITableViewCell) -> AnyTableRow? {
        guard
            let indexPath = tableView?.indexPath(for: cell),
            let row = sections[safe: indexPath.section]?.rows[safe: indexPath.row]
        else { return nil }
        return row.any
    }

    // MARK: - Private methods

    private func registerIfNeeded(_ representer: ReuseElementRepresentable, with type: AnyObject.Type) {
        let reuseIdentifier = representer.reuseIdentifier
        guard reuseIdentifierIndex.insert(reuseIdentifier).inserted else { return }
        type.self == UITableViewCell.self
            ? tableView?.register(representer.elementType, forCellReuseIdentifier: reuseIdentifier)
            : tableView?.register(representer.elementType, forHeaderFooterViewReuseIdentifier: reuseIdentifier)
    }
}

extension TableViewDirector: TableViewManageable {
    func update(with sections: [TableSection], indexPath: IndexPath? = nil) {
        self.sections = sections
        if let indexPath = indexPath {
            tableView?.reloadRows(at: [IndexPath(row: indexPath.row, section: indexPath.section)], with: .fade)
        } else {
            tableView?.reloadData()
        }
    }
    
    func update(with sections: [TableSection], indexPath: IndexPath? = nil, needsToBecomeFirstResponder: Bool) {
        self.sections = sections
        if let indexPath = indexPath {
            tableView?.reloadRows(at: [IndexPath(row: indexPath.row, section: indexPath.section)], with: .fade)
        } else {
            tableView?.reloadData()
        }
    }
    
     func update(with sections: [TableSection], animated: Bool) {
        guard animated else {
            update(with: sections)
            return
        }

        let changeset = StagedChangeset(
            source: self.sections.map { DifferentiableTableSection(tableSection: $0) },
            target: sections.map { DifferentiableTableSection(tableSection: $0) }
        )

        tableView?.reload(using: changeset, with: .fade, setData: { sections in
            self.sections = sections.map { $0.tableSection }
        })
    }
}

extension TableViewDirector: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections.at(section)?.rows.count ?? .zero
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let row = sections.at(indexPath.section)?.rows.at(indexPath.row) else {
            assertionFailure()
            return UITableViewCell()
        }

        registerIfNeeded(row, with: UITableViewCell.self)

        let cell = tableView.dequeueReusableCell(withIdentifier: row.reuseIdentifier, for: indexPath)
        cell.selectionStyle = .none
        row.configure(cell)
        return cell
    }
}

extension TableViewDirector: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let row = sections.at(indexPath.section)?.rows.at(indexPath.row) else { return }
        tableView.firstResponder(of: TableViewEventsRespondable.self)?.didSelect(row.any, index: indexPath.row)
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let header = sections.at(section)?.header else { return nil }

        registerIfNeeded(header, with: UITableViewHeaderFooterView.self)

        let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: header.reuseIdentifier)
        header.configure(headerView)
        return headerView
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard let footer = sections.at(section)?.footer else { return nil }

        registerIfNeeded(footer, with: UITableViewHeaderFooterView.self)

        let footerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: footer.reuseIdentifier)
        footer.configure(footerView)
        return footerView
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        sections.at(section)?.header == nil ? CGFloat.leastNormalMagnitude : UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        sections.at(section)?.footer == nil ? CGFloat.leastNormalMagnitude : UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        sections.at(section)?.header == nil ? CGFloat.leastNormalMagnitude : (estimatedHeightForHeaderInSection ?? UITableView.automaticDimension)
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForFooterInSection section: Int) -> CGFloat {
        sections.at(section)?.header == nil ? CGFloat.leastNormalMagnitude : UITableView.automaticDimension
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        tableView?.firstResponder(of: TableViewEventsRespondable.self)?.tableScrollViewDidScroll(scrollView)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        tableView.firstResponder(of: TableViewEventsRespondable.self)?.tableWillDisplay(tableView, index: indexPath.row)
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
