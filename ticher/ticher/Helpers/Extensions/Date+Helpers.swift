//
//  Date+Helpers.swift
//  FKN
//
//  Created by Евгений Король on 01.06.2022.
//

import Foundation

extension Date {
    /// Дата со временем начала дня
    var startOfDay: Date {
        MainDateFormatter.calendar.startOfDay(for: self)
    }

    /// Дата со временем окончания дня
    var endOfDay: Date? {
        var components = DateComponents()
        components.day = 1
        components.second = -1

        return MainDateFormatter.calendar.date(byAdding: components, to: startOfDay)
    }

    /// Начало месяца
    var startOfMonth: Date {
        MainDateFormatter.calendar.date(from: MainDateFormatter.calendar.dateComponents([.year, .month], from: startOfDay))!
    }

    /// Начало года
    var startOfYear: Date {
        var calendar = MainDateFormatter.calendar
        calendar.timeZone = TimeZone(abbreviation: "GMT+0:00") ?? TimeZone.current
        guard let date = DateComponents(
            calendar: calendar,
            year: calendar.component(.year, from: startOfDay),
            month: 1,
            day: 1
        ).date
        else { return Date() }
        return date
    }

    /// Конец года
    var endOfYear: Date {
        startOfDay.startOfYear.dateByAddingYears(1)?.dateByAddingDays(-1) ?? Date()
    }

    /// Конец месяца
    var endOfMonth: Date? {
        var components = DateComponents()
        components.month = 1
        components.day = -1
        return MainDateFormatter.calendar.date(byAdding: components, to: startOfMonth)
    }

    /// Количество дней в месяце
    var daysInMonthCount: Int {
        let range = MainDateFormatter.calendar.range(of: .day, in: .month, for: self)
        return range?.count ?? 0
    }

    /// Дата без времени
    func withoutTime() -> Date {
        guard
            let date = MainDateFormatter.calendar.date(from: MainDateFormatter.calendar.dateComponents([.year, .month, .day], from: self))
        else { fatalError("Failed to strip time from Date object") }
        return date
    }

    /// Отеделяем дату от времени
    func clean() -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)
        let dateComponents = (calendar as NSCalendar).components(
            [NSCalendar.Unit.year, NSCalendar.Unit.month, NSCalendar.Unit.day],
            from: self
        )

        return calendar.date(from: dateComponents)!
    }

    /// Получаем понедельник той недели, в которую попадает дата
    func thisWeekMonday() -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)
        let weekdayComponents = (calendar as NSCalendar).components(NSCalendar.Unit.weekday, from: self)

        // для правильой работы с воскресением
        var weeday = weekdayComponents.weekday
        weeday = weeday == 1 ? 8 : weeday

        let daysTillMonday = -1 * weeday! + 2

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.day,
            value: daysTillMonday,
            to: self,
            options: []
        )!
    }
    
    /// Получаем предыдущее воскресенье от даты
    func lastWeekSunday() -> Date {
        let thisWeekMonday = self.thisWeekMonday()
        return thisWeekMonday.dateByAddingDays(-1)
    }

    /// Получаем воскресенье той недели, в которую попадает дата
    func thisWeekSunday() -> Date {
        let thisWeekMonday = self.thisWeekMonday()
        return thisWeekMonday.dateByAddingDays(6)
    }

    /// Получаем дату — текущая +/- минуты
    func dateByAddingMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.minute,
            value: minutes,
            to: self,
            options: []
        )!
    }
    
    /// Получаем дату — текущая +/- секунды
    func dateByAddingSeconds(_ seconds: Int) -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.second,
            value: seconds,
            to: self,
            options: []
        )!
    }

    /// Получаем дату — текущая +/- дни
    func dateByAddingDays(_ days: Int) -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.day,
            value: days,
            to: self,
            options: []
        )!
    }

    /// Получаем дату — текущая +/- недели
    func dateByAddingWeeks(_ weeks: Int) -> Date {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.weekOfYear,
            value: weeks,
            to: self,
            options: []
        )!
    }

    /// Получаем дату — текущая +/- месяцы
    func dateByAddingMonths(_ months: Int) -> Date? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.month,
            value: months,
            to: self,
            options: []
        )
    }

    /// Получаем дату — текущая +/- год
    func dateByAddingYears(_ years: Int) -> Date? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        return (calendar as NSCalendar).date(
            byAdding: NSCalendar.Unit.year,
            value: years,
            to: self,
            options: []
        )
    }

    /// Получаем массив из семи дат, начиная с текущей
    func getWeek() -> [Date] {
        let future = dateByAddingWeeks(1)
        var week: [Date] = []

        var date = self
        while date.compare(future) != .orderedSame {
            week.append(date)
            date = date.dateByAddingDays(1)
        }

        return week
    }

    /// Проверяем, что текущая дата является сегодняшней
    func isToday() -> Bool {
        let calendar = Calendar(identifier: .gregorian)
        return calendar.isDateInToday(self)
    }

    /// Проверяем, что текщая дата лежит между заданными
    func isBetweeen(date date1: Date, andDate date2: Date) -> Bool {
        date1.compare(self).rawValue * compare(date2).rawValue >= 0
    }

    /// Получаем количество дней между двумя датами
    static func daysBetween(_ startDate: Date, endDate: Date) -> Int {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        let components = (calendar as NSCalendar).components(
            NSCalendar.Unit.day,
            from: startDate,
            to: endDate,
            options: NSCalendar.Options(rawValue: 0)
        )

        return components.day!
    }

    /// Получаем количество месяцев между двумя датами
    static func monthsBetween(_ startDate: Date, endDate: Date) -> Int? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        let components = (calendar as NSCalendar).components(
            NSCalendar.Unit.month,
            from: startDate,
            to: endDate,
            options: NSCalendar.Options(rawValue: 0)
        )
        return components.month
    }

    /// Кол-во месяцев между двумя датами
    func monthsBetweenDates(to date: Date) -> Int {
        let calendar = MainDateFormatter.calendar
        let components = calendar.dateComponents([.month], from: self, to: date)
        return components.month ?? .zero
    }

    /// Получаем количество лет между двумя датами
    static func yearsBetween(_ startDate: Date, endDate: Date = Date()) -> Int? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)
        return calendar.dateComponents([.year], from: startDate, to: endDate).year
    }

    /// Получаем количество секунд между двумя датами
    static func secondsBetween(_ startDate: Date, endDate: Date) -> Int? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)

        let components = (calendar as NSCalendar).components(
            NSCalendar.Unit.second,
            from: startDate,
            to: endDate,
            options: NSCalendar.Options(rawValue: 0)
        )
        return components.second
    }

    /// Получаем количество дней до указанной даты
    func daysTillDate(_ endDate: Date) -> Int {
        Date.daysBetween(self, endDate: endDate)
    }

    /// Получаем первый день того месяца, который был раньше/позднее текущего на указанное количество месяцев
    func firstDayOfMonth(byAddingMonths months: Int) -> Date? {
        let calendar = Calendar(identifier: Calendar.Identifier.gregorian)
        let wrappedMonth = calendar.date(byAdding: .month, value: months, to: self)
        if let month = wrappedMonth {
            var components = calendar.dateComponents([.day, .month, .year], from: month)
            components.day = 1

            let firstDayOfMonth = calendar.date(from: components)
            return firstDayOfMonth
        }

        return nil
    }

    /// Получаем первый день следующего месяца
    static func firstDayOfNextMonth() -> Date {
        let calendar = MainDateFormatter.calendar
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: Date())!
        var components = calendar.dateComponents([.day, .month, .year], from: nextMonth)
        components.day = 1
        let firstDayOfMonth = calendar.date(from: components)!
        return firstDayOfMonth
    }

    /// Получаем текущий месяц в предложном падеже
    static func currentMonthInPrepositionalCase() -> String {
        let today = Date()
        let result = today.monthInPrepositionalCase()
        return result
    }

    /// Получаем следующий месяц в предложном падеже
    static func nextMonthInPrepositionalCase() -> String {
        let nextMonth = MainDateFormatter.calendar.date(byAdding: .month, value: 1, to: Date())!
        let result = nextMonth.monthInPrepositionalCase()
        return result
    }

    /// Получаем следующий месяц в именительном падеже
    static func nextMonth() -> String {
        let nextMonth = MainDateFormatter.calendar.date(byAdding: .month, value: 1, to: Date())!
        let result = MainDateFormatter.string(from: nextMonth, with: .formatLLLL)
        return result
    }

    /// Возвращает месяц в именительном падеже
    func month() -> String {
        let month = MainDateFormatter.string(from: self, with: .formatLLLL)
        return month
    }

    var isCurrentYear: Bool {
        let year = MainDateFormatter.calendar.component(.year, from: self)
        let currentYear = MainDateFormatter.calendar.component(.year, from: Date())
        return year == currentYear
    }

    /// Возвращает месяц в предложном падеже
    func monthInPrepositionalCase() -> String {
        let month = MainDateFormatter.string(from: self, with: .formatLLLL)
        let months = [
            "январь": "январе",
            "февраль": "феврале",
            "март": "марте",
            "апрель": "апреле",
            "май": "мае",
            "июнь": "июне",
            "июль": "июле",
            "август": "августе",
            "сентябрь": "сентябре",
            "октябрь": "октябре",
            "ноябрь": "ноябре",
            "декабрь": "декабре"
        ]
        return months[month] ?? ""
    }

    /// Возвращает месяц в предложном падеже
    func monthInParentalCase() -> String {
        let month = MainDateFormatter.string(from: self, with: .formatLLLL)
        let months = [
            "январь": "января",
            "февраль": "февраля",
            "март": "марта",
            "апрель": "апреля",
            "май": "мая",
            "июнь": "июня",
            "июль": "июля",
            "август": "августа",
            "сентябрь": "сентября",
            "октябрь": "октября",
            "ноябрь": "ноября",
            "декабрь": "декабря"
        ]
        return months[month] ?? ""
    }

    /// Возвращает номер деня недели
    func dayNumberOfWeek() -> Int? {
        MainDateFormatter.calendar.dateComponents([.weekday], from: self).weekday
    }
    
    func correctDayNumberOfWeek() -> Int? {
        let calendar = MainDateFormatter.calendar
        var dayOfWeek = calendar.component(.weekday, from: Date()) + 1 - calendar.firstWeekday
        if dayOfWeek <= 0 {
            dayOfWeek += 7
        }
        return dayOfWeek
    }

    /// Проверяет на равенство даты без учета времени
    func isEqualDiscardingTime(to date: Date) -> Bool {
        withoutTime() == date.withoutTime()
    }

    /// Кол-во дней между двумя датами
    func daysBetweenDates(to date: Date) -> Int {
        let calendar = MainDateFormatter.calendar
        let components = calendar.dateComponents([.day], from: self, to: date)
        return components.day ?? .zero
    }

    /// Являются ли даты датами одного года и месяца
    func isSameMonth(with date: Date) -> Bool {
        MainDateFormatter.calendar.dateComponents([.month, .year], from: self)
            == MainDateFormatter.calendar.dateComponents([.month, .year], from: date)
    }

    /// Получаем массив из дат всех дней месяца
    func getMonth() -> [Date] {
        guard let future = startOfMonth.dateByAddingMonths(1) else { return [] }
        var month: [Date] = []
        var date = startOfMonth
        while date.compare(future) != .orderedSame {
            month.append(date)
            date = date.dateByAddingDays(1)
        }
        return month
    }
    
    func isInSameWeek(customDate: Date) -> Bool {
        return MainDateFormatter.calendar.component(.weekOfYear, from: self) == MainDateFormatter.calendar.component(.weekOfYear, from: customDate)
    }

    func isNextWeek(customDate: Date) -> Bool {
        return MainDateFormatter.calendar.component(.weekOfYear, from: customDate) == MainDateFormatter.calendar.component(.weekOfYear, from: self) + 1
    }

    func isPreviousWeek(customDate: Date) -> Bool {
        return  MainDateFormatter.calendar.component(.weekOfYear, from: customDate) ==  MainDateFormatter.calendar.component(.weekOfYear, from: self) - 1
    }
}
