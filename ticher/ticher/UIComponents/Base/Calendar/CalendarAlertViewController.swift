//
//  CalendarAlertViewController.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 13.10.23.
//

import Foundation
import UIKit
import FSCalendar

private extension Grid {
    var space40: CGFloat { 40 }
    var space1and5: CGFloat { 1.5 }
    var space270: CGFloat { 270 }
}

protocol CalendarAlertViewControllerDelegate: AnyObject {
    func onButtonTapped(selectedDate: Date, id: Int)
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int)
}

private extension Constants {
    var firstDayMonday: UInt { 2 }
}

final class CalendarAlertViewController: UIViewController {
    private lazy var calendarView = FSCalendar(frame: .zero).then {
        $0.delegate = self
        $0.dataSource = self
        $0.backgroundColor = .clear
        $0.placeholderType = .none
        $0.scope = .month
        $0.locale = Locale(identifier: "ru_RU")
        $0.firstWeekday = 2
        // fonts
        $0.appearance.headerTitleFont = UIFont(font: FontFamily.Geologica.semibold, size: 16)
        $0.appearance.weekdayFont = UIFont(font: FontFamily.Geologica.semibold, size: 14)
        $0.appearance.titleFont = UIFont(font: FontFamily.Geologica.semibold, size: 14)
        // colors
        $0.appearance.headerTitleColor = .black
        $0.appearance.weekdayTextColor = .black
        $0.appearance.titleDefaultColor = .black
        $0.appearance.titleSelectionColor = .white
        $0.appearance.titleTodayColor = .black
        $0.appearance.selectionColor = .violet
        $0.appearance.todayColor = .white
        // size
        $0.appearance.headerTitleOffset = .init(x: .zero, y: -10)
        $0.rowHeight = grid.space32
        $0.appearance.headerMinimumDissolvedAlpha = 0
        $0.appearance.headerDateFormat = "LLLL YYYY"
        $0.appearance.caseOptions = [.headerUsesCapitalized]
        $0.swipeToChooseGesture.isEnabled = true
    }
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }
    
    private lazy var selectCurrentDayButton = UIButton().then {
        $0.setTitle("Выбрать сегодняшний день", for: .normal)
        $0.setTitleColor(.black, for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.addTarget(self, action: #selector(onSelectCurrentDateButtonTap), for: .touchUpInside)
    }
    
    private lazy var prevButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.lightGray), for: .normal)
        $0.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
    }
    
    private lazy var nextButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowRight")?.withTintColor(.lightGray), for: .normal)
        $0.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
    }
    
    weak var delegate: CalendarAlertViewControllerDelegate?
    private var selectedDate: Date? = Date()
    private var id: Int?
    
    private var minimumDate: Date?
    private var maximumDate: Date?
    
    private var datesRange: [Date]?
    private var firstDate: Date?
    private var lastDate: Date?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        commonInit()
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        view.add {
            calendarView.add {
                prevButton
                nextButton
            }
            selectCurrentDayButton
            button
        }
    }
    
    private func makeConstraints() {
        calendarView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space28)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space270)
        }

        prevButton.snp.makeConstraints { make in
            make.top.equalTo(calendarView.calendarHeaderView.snp.top).inset(grid.space1and5)
            make.leading.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space20)
        }
        
        nextButton.snp.makeConstraints { make in
            make.top.equalTo(calendarView.calendarHeaderView.snp.top).inset(grid.space1and5)
            make.trailing.equalToSuperview().inset(grid.space14)
            make.size.equalTo(grid.space20)
        }
        
        selectCurrentDayButton.snp.makeConstraints {
            $0.top.equalTo(calendarView.snp.bottom).offset(grid.space16)
            $0.centerX.equalToSuperview()
        }
        
        button.snp.makeConstraints { make in
            make.top.equalTo(selectCurrentDayButton.snp.bottom).offset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space40)
        }
    }
    
    @objc func onSelectCurrentDateButtonTap() {
        selectedDate = Date()
        calendarView.select(Date())
        calendarView.appearance.titleSelectionColor = UIColor.white
        calendarView.appearance.selectionColor = UIColor.violet
        guard
            let selectedDate = selectedDate,
            let id = id
        else { return }
        delegate?.onButtonTapped(selectedDate: selectedDate, id: id)
    }
    
    @objc private func onButtonTapped() {
        if calendarView.allowsMultipleSelection {
            guard
                let firstDate = firstDate,
                let lastDate = lastDate,
                let id = id
            else { return }
            delegate?.rangeSelected(firstDate: firstDate, lastDate: lastDate, id: id)
        } else {
            guard
                let selectedDate = selectedDate,
                let id = id
            else { return }
            delegate?.onButtonTapped(selectedDate: selectedDate, id: id)
        }
    }
    
    @objc private func prevTapped() {
        nextButton.isEnabled = true
        let date = calendarView.currentPage.dateByAddingMonths(-1) ?? Date()
        calendarView.setCurrentPage(
            date,
            animated: true
        )
    }
    
    @objc private func nextTapped() {
        prevButton.isEnabled = true
        let date = calendarView.currentPage.dateByAddingMonths(1) ?? Date()
        calendarView.setCurrentPage(
            date,
            animated: true
        )
        if let maximumDate = maximumDate {
            nextButton.isEnabled = !date.isSameMonth(with: maximumDate)
        }
    }
}

// MARK: - Configurable

extension CalendarAlertViewController: Configurable {
    struct ViewModel {
        var preselectedDate: Date? = nil
        let actionTitle: String?
        let id: Int
        var dates: (dateFrom: Date, dateTo: Date)? = nil
        var setOnlyMaximumDate: Date? = nil
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        button.setTitle(viewModel.actionTitle, for: .normal)
        minimumDate = viewModel.dates?.dateFrom
        maximumDate = viewModel.dates?.dateTo
        if let setOnlyMaximumDate = viewModel.setOnlyMaximumDate {
            maximumDate = setOnlyMaximumDate
            if setOnlyMaximumDate.isSameMonth(with: Date()) {
                nextButton.isEnabled = false
            } else {
                nextButton.isEnabled = true
            }
        }
        if viewModel.dates != nil {
            calendarView.allowsMultipleSelection = true
        }
        
        if let preselectedDate = viewModel.preselectedDate {
            let currentDateString = MainDateFormatter.string(from: Date(), with: .formatdMMMMyyyy)
            let preselectedDateString = MainDateFormatter.string(from: preselectedDate, with: .formatdMMMMyyyy)
            
            let currentFormattedDate = MainDateFormatter.date(from: currentDateString, with: .formatdMMMMyyyy)
            let preselectedFormattedDate = MainDateFormatter.date(from: preselectedDateString, with: .formatdMMMMyyyy)
            
            if currentFormattedDate == preselectedFormattedDate {
                calendarView.appearance.titleSelectionColor = .white
                calendarView.appearance.selectionColor = .violet
            } else {
                calendarView.appearance.titleSelectionColor = .white
                calendarView.appearance.selectionColor = .violet
                calendarView.appearance.todayColor = .white
            }
            calendarView.select(preselectedFormattedDate)
            selectedDate = preselectedFormattedDate
        }
    }
}

// MARK: - FSCalendarDelegate

extension CalendarAlertViewController: FSCalendarDelegate {
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        let currentDateString = MainDateFormatter.string(from: Date(), with: .formatdMMMMyyyy)
        let selectedDateString = MainDateFormatter.string(from: date, with: .formatdMMMMyyyy)
        
        let currentFormattedDate = MainDateFormatter.date(from: currentDateString, with: .formatdMMMMyyyy)
        let selectedFormattedDate = MainDateFormatter.date(from: selectedDateString, with: .formatdMMMMyyyy)
        
        if currentFormattedDate == selectedFormattedDate {
            calendarView.appearance.titleSelectionColor = .white
            calendarView.appearance.selectionColor = .violet
        } else {
            calendarView.appearance.titleSelectionColor = .white
            calendarView.appearance.selectionColor = .violet
            calendarView.appearance.todayColor = .white
        }
        
        selectedDate = selectedFormattedDate
        
        if calendar.allowsMultipleSelection {
            // nothing selected:
            if firstDate == nil {
                firstDate = date
                if let firstDate = firstDate {
                    datesRange = [firstDate]
                }
                return
            }
            
            // only first date is selected:
            if firstDate != nil && lastDate == nil {
                // handle the case of if the last date is less than the first date:
                if let firstDate = firstDate {
                    if date <= firstDate {
                        calendar.deselect(firstDate)
                        self.firstDate = date
                        datesRange = [firstDate]
                        return
                    }
                    
                    let range = datesRange(from: firstDate, to: date)
                    
                    lastDate = range.last
                    
                    for d in range {
                        calendar.select(d)
                    }
                    
                    datesRange = range
                    
                    return
                }
            }
            
            // both are selected:
            
            if firstDate != nil && lastDate != nil {
                for d in calendar.selectedDates {
                    calendar.deselect(d)
                }
                
                lastDate = nil
                firstDate = nil
                
                datesRange = []
            }
        }
    }
    
    func calendar(_ calendar: FSCalendar, didDeselect date: Date, at monthPosition: FSCalendarMonthPosition) {
        if firstDate != nil && lastDate != nil {
            for d in calendar.selectedDates {
                calendar.deselect(d)
            }
            
            lastDate = nil
            firstDate = nil
            
            datesRange = []
        }
    }
    
    private func datesRange(from: Date, to: Date) -> [Date] {
        if from > to { return [Date]() }
        
        var tempDate = from
        var array = [tempDate]
        
        while tempDate < to {
            if let newDate = MainDateFormatter.calendar.date(byAdding: .day, value: 1, to: tempDate) {
                tempDate = newDate
                array.append(tempDate)
            }
        }
        
        return array
    }
}

// MARK: - FSCalendarDataSource

extension CalendarAlertViewController: FSCalendarDataSource {
    func minimumDate(for calendar: FSCalendar) -> Date {
        minimumDate ?? calendar.minimumDate
    }
    
    func maximumDate(for calendar: FSCalendar) -> Date {
        maximumDate ?? calendar.maximumDate
    }
}
