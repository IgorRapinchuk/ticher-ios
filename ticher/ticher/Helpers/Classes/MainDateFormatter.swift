//
//  MainDateFormatter.swift
//  FKN
//
//  Created by Евгений Король on 01.06.2022.
//

import Foundation

/// Протокол позволяющий замокать текущую дату (для теста)
protocol MainDateProviderProtocol {
    var currentDate: Date { get }
}

struct MainDateProvider: MainDateProviderProtocol {
    var currentDate: Date { Date() }

    init() {}
}

/// Основной Date formatter для приложения
final class MainDateFormatter {
    /// Формат даты Если нужен новый формат, просто дополнить enum и использовать его
    enum DateFormats: String {
        /// 2 июня
        case formatdMMMM = "d MMMM"
        /// 02 июня
        case formatddMMMM = "dd MMMM"
        /// 02  июн.
        case formatddMMM = "dd MMM"
        /// День в виде числа `2`
        case formatd = "d"
        /// Месяц в виде числа `2`
        case formatM = "M"
        /// Месяц в виде числа `02` или 11
        case formatMM = "MM"
        /// Год в виде строки `2019`
        case formatyyyy = "yyyy"
        /// 02 июня 2019, где год основан на неделе
        case formatddMMMYYYY = "dd MMM YYYY"
        /// 02 июня 2019
        case formatddMMMyyyy = "dd MMM yyyy"
        /// 2 июня, 11:46
        case formatdMMMMHHmm = "d MMMM, HH:mm"
        /// 11:51
        case formatmmss = "mm:ss"
        /// 11:51
        case formatHHmm = "HH:mm"
        /// 11:51:00
        case formatHHmmss = "HH:mm:ss"
        /// Возвращает месяц в именительном падеже `июнь 2019`
        case formatLLLLyyyy = "LLLL yyyy"
        /// 2 июня 2019
        case formatdMMMMyyyy = "d MMMM yyyy"
        /// 2 июня 2019, 11:51
        case formatdMMMMyyyyHHmm = "d MMMM yyyy, HH:mm"
        /// Возвращает месяц в именительном падеже `июнь`
        case formatLLLL = "LLLL"
        /// 02.06.2019
        case formatddMMyyyy = "dd.MM.yyyy"
        /// 2 июня, 2019
        case formatWithCommadMMMMyyyy = "d MMMM, yyyy"
        /// 2 июн., 17:30
        case formatWithCommadMMMHHmm = "d MMM, HH:mm"
        /// 02.06.2019 14:28:35
        case formatddMMyyyyHHmmss = "dd.MM.yyyy HH:mm:ss"
        /// 02.06.2019 14:28
        case formatddMMyyyyHHmm = "dd.MM.yyyy HH:mm"
        /// 2019-06-02
        case formatyyyyMMdd = "yyyy-MM-dd"
        /// 2019-02-06T14:28
        case formatyyyyMMddTHHmm = "yyyy-MM-dd'T'HH:mm"
        /// 2019-02-06T14:28:35
        case formatyyyyMMddTHHmmss = "yyyy-MM-dd'T'HH:mm:ss"
        /// 2019-0602 14:28:35
        case formatyyyyMMddHHmmss = "yyyy-MM-dd HH:mm:ss"
        /// 2019-02-06T14:28:35.836
        case formatyyyyMMddTHHmmssSSS = "yyyy-MM-dd'T'HH:mm:ss.SSS"
        /// 2019-06-02T14:28:35.836+0003
        case formatyyyyMMddTHHmmssSSSzzz = "yyyy-MM-dd'T'HH:mm:ss.SSSZZZZZ"
        /// 2020-08-17T11:53:33.000+0300
        case formatyyyyMMddTHHmmssSSSZ = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        /// 2019-06-02T14:28:35.836+03:00
        case formatyyyyMMddTHHmmssZZZZZ = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
        /// июня
        case formatMMMM = "MMMM"
        /// 02/06/2019
        case formatddMMYYYY = "dd/MM/YYYY"
        /// Пн, 12.12.2016
        case formatEEEddMMyyyy = "EEE, dd.MM.yyyy"
        /// понедельник, 12 октября
        case formatEEEEdMMMM = "EEEE, d MMMM"
        /// Пн, 12 октября
        case formatEEEdMMMM = "EEE, d MMMM"
        /// 06 апреля, cб
        case formatddMMMME = "dd MMMM, E"
        /// cб
        case formatE = "E"
        /// 06/2019
        case formatMMyyyy = "MM/yyyy"
        /// 01.12
        case formatddMM = "dd.MM"
        /// Секунды без первых нулей
        case formats = "s"
        /// 4 дек.
        case formatdMMM = "d MMM"
        /// 4 дек. 2023
        case formatdMMMYYYY = "d MMM YYYY"
    }

    // swiftlint:disable ob_native_date_formatter
    private class var formatter: Foundation.DateFormatter {
        let f = Foundation.DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.timeZone = TimeZone(identifier: TimeZone.current.identifier)
        return f
    }

    // swiftlint:enable ob_native_date_formatter
    class var calendar: Foundation.Calendar {
        var calendar = Calendar.current
        calendar.locale = Locale(identifier: "ru_RU")
        if let timeZone = TimeZone(identifier: TimeZone.current.identifier) {
            calendar.timeZone = timeZone
        }
        return calendar
    }

    static var currentDateProvider: MainDateProviderProtocol = MainDateProvider()

    /// Функция которая возвращает отформатированную дату
    ///
    /// - Parameters:
    ///     - date: Дата, которую нужно отформатировать
    ///     - format: Формат возвращаймой строки
    /// - Returns: Строковое представление даты
    class func string(from date: Date, with format: DateFormats) -> String {
        let formatter = MainDateFormatter.formatter
        formatter.dateFormat = format.rawValue
        return formatter.string(from: date)
    }

    /// Функция которая возвращает дату по строке
    ///
    /// - Parameters:
    ///  - format: Формат даты
    ///  - dateString: Строка, которую необходимо преобразовать в дату
    ///
    class func date(
        from dateString: String,
        with format: DateFormats
    ) -> Date? {
        let formatter = MainDateFormatter.formatter
        formatter.dateFormat = format.rawValue
        return formatter.date(from: dateString)
    }

    /// Форматирует дату в удобный для пользователя формат
    ///
    /// - Parameters:
    ///   - date: Дата, котрую необходимо отформатировать
    ///   - includeTime: Указывает, необходимо ли включать время
    /// - Returns: Строковое представление даты
    ///
    /// * Если дата операции = текущей дате и `includeTime = true`,
    ///  то дата должна отображаться в формате `Сегодня, <время операции>`, иначе `Сегодня`
    /// * Если дата операции = текущая дата -1 и `includeTime = true`,
    ///  то дата должна отображаться в формате `Вчера, <время операции>`, иначе `Вчера`
    /// * Если дата операции != текущей дате и текущей дате -1 и год операции = текущий год,
    ///  то дата должна отображаться в формате `11 июня` или `11 июня, <время операции>`
    /// * Если дата операции != текущей дате и текущей дате -1 и год операции != текущий год,
    ///  то дата должна отображаться в формате `11 июня 2019`  или `11 июня 2019, <время операции>`
    class func userFriendlyString(from date: Date, includeTime: Bool = false) -> String {
        let currentDate = currentDateProvider.currentDate
        let startOfCurrentDay = currentDate.startOfDay
        let currentYear = calendar.component(.year, from: currentDate)
        let dateYear = calendar.component(.year, from: date)
        let hours = MainDateFormatter.string(from: date, with: .formatHHmm)

        if date.startOfDay == startOfCurrentDay {
            return includeTime ? "Сегодня, \(hours)" : "Сегодня"
        } else if date.startOfDay == startOfCurrentDay.dateByAddingDays(-1) {
            return includeTime ? "Вчера, \(hours)" : "Вчера"
        } else if currentYear == dateYear {
            return MainDateFormatter.string(from: date, with: includeTime ? .formatdMMMMHHmm : .formatdMMMM)
        } else {
            return MainDateFormatter.string(from: date, with: includeTime ? .formatdMMMMyyyyHHmm : .formatdMMMMyyyy)
        }
    }

    /// Форматирует дату в удобный для пользователя формат
    ///
    /// - Parameters:
    ///   - date: Дата, котрую необходимо отформатировать
    ///   - includeTime: Указывает, необходимо ли включать время
    /// - Returns: Строковое представление даты
    ///
    /// * Если дата операции = текущей дате и `includeTime = true`,
    ///  то дата должна отображаться в формате `Сегодня, <время операции>`, иначе `Сегодня`
    /// * Если дата операции = текущая дата -1 и `includeTime = true`,
    ///  то дата должна отображаться в формате `Вчера, <время операции>`, иначе `Вчера`
    /// * Если дата операции != текущей дате и текущей дате -1 и год операции = текущий год,
    ///  то дата должна отображаться в формате `11.06` или `11.06, <время операции>`
    /// * Если дата операции != текущей дате и текущей дате -1 и год операции != текущий год,
    ///  то дата должна отображаться в формате `11.06.2019`  или `11.06.2019, <время операции>`
    class func userFriendlyShortString(from date: Date, includeTime: Bool = false) -> String {
        let currentDate = currentDateProvider.currentDate
        let startOfCurrentDay = currentDate.startOfDay
        let hours = MainDateFormatter.string(from: date, with: .formatHHmm)

        if date.startOfDay == startOfCurrentDay {
            return includeTime ? "Сегодня, в \(hours)" : "Сегодня"
        } else if date.startOfDay == startOfCurrentDay.dateByAddingDays(-1) {
            return includeTime ? "Вчера, в \(hours)" : "Вчера"
        } else {
            return MainDateFormatter.string(from: date, with: includeTime ? .formatddMMyyyyHHmm : .formatddMMyyyy)
        }
    }

    /// Функция которая возвращает месяц переданной в нее даты в удобном для восприятния формате,
    /// например, "Февраль 2018"
    ///
    /// - Parameter date: Дата, которую нужно отформатировать
    /// - Parameter skipCurrentYear: Нужно ли указывать текущий год в дате
    /// - Returns: Строковое представление даты
    class func userFriendlyMonth(_ date: Date, skipCurrentYear: Bool = false) -> String {
        let format: DateFormats = skipCurrentYear && date.isCurrentYear ? .formatLLLL : .formatLLLLyyyy
        return MainDateFormatter
            .string(from: date, with: format)
            .stringWithCapitalizedFirstCharacter()
    }

    /// Функция, которая возвращает день, переданной в нее даты в удобном для восприятния формате,
    /// например, "01 янв. 2018"
    ///
    /// - Parameter date: Дата, которую нужно отформатировать
    /// - Parameter skipCurrentYear: Нужно ли указывать текущий год в дате
    /// - Returns: Строковое представление даты
    class func userFriendlyDay(_ date: Date, skipCurrentYear: Bool = false) -> String {
        let format: DateFormats = skipCurrentYear && date.isCurrentYear ? .formatddMMM : .formatddMMMYYYY
        return MainDateFormatter.string(from: date, with: format)
    }

    /// Возвращает строку в формате "до + дата  c заданным форматом"
    ///
    /// - Parameters:
    ///   - date: Дата для форматирования
    ///   - format: Формат, по котрому нужно отформатировать дату
    /// - Returns: Строковое представление даты
    class func untilStringFromDate(_ date: Date, withFormat format: DateFormats) -> String {
        let formattedDate = string(from: date, with: format)
        return "до \(formattedDate)".replacingOccurrences(of: " ", with: " ")
    }

    /// Трансформирует оставшееся время в читаймый  формат оставшегося времни
    ///
    /// - Parameter secondsRemaining: Количество секунд оставшихся до события
    /// - Returns: Строковое представление даты
    class func string(
        from secondsRemaining: TimeInterval,
        isSecondsShow: Bool = false,
        isShortForm: Bool = false,
        minutesDeclension: [String]? = nil
    ) -> String {
        let hours = Int(secondsRemaining / 3600)
        let minutes = Int((secondsRemaining / 60).truncatingRemainder(dividingBy: 60))
        let seconds = Int(secondsRemaining) % 60

        let word: String
        let value: Int
        var addMinutes: String?
        var addSeconds: String?
        if hours > 0 {
            value = hours
            word = isShortForm
                ? "ч."
                : String.declension(value, cases: ["час", "часа", "часов"]) ?? "час"
            
            if minutes > 0 {
                let declension: String
                if let minutesDeclension {
                    declension = String.declension(minutes, cases: minutesDeclension) ?? "минута"
                } else {
                    declension = String.declension(minutes, cases: ["минуту", "минуты", "минут"]) ?? "минуту"
                }
                let description = isShortForm
                    ? "мин."
                    : declension
                addMinutes = " \(minutes) \(description)"
            }
        } else if minutes > 0 {
            value = minutes
            let declension: String
            if let minutesDeclension {
                declension = String.declension(minutes, cases: minutesDeclension) ?? "минута"
            } else {
                declension = String.declension(value, cases: ["минуту", "минуты", "минут"]) ?? "минуту"
            }
            word = isShortForm
                ? "мин."
                : declension
            if seconds > 0, isSecondsShow {
                let description = isShortForm
                    ? "сек."
                    : String.declension(seconds, cases: ["секунду", "секунды", "секунд"]) ?? "секунду"
                addSeconds = " \(seconds) \(description)"
            }
        } else {
            value = Int(secondsRemaining)
            word = isShortForm
                ? "сек."
                : String.declension(value, cases: ["секунду", "секунды", "секунд"]) ?? "секунду"
        }
        let currentValue = "\(value) \(word)"
        if isSecondsShow {
            let newValue = addMinutes.map { currentValue + $0 } ?? currentValue
            return addSeconds.map { newValue + $0 } ?? newValue
        } else {
            return addMinutes.map { currentValue + $0 } ?? currentValue
        }
    }
    
    class func timeRemaining(seconds: TimeInterval, minutesDeclension: [String]?, isNeedToShowOnlyBiggest: Bool = false) -> String {
        let daysCount = (seconds / 86400).rounded(.down)
        let hoursMod = seconds.truncatingRemainder(dividingBy: 86400)
        let hoursCount = (hoursMod / 3600).rounded(.down)
        let minutesMod = hoursMod.truncatingRemainder(dividingBy: 3600)
        let minutesCount = (minutesMod / 60).rounded(.down)
        let secondsCount = (minutesMod.truncatingRemainder(dividingBy: 60)).rounded(.down)
        
        var fullString: String = ""
        var days: String?
        var hours: String?
        var minutes: String?
        var seconds: String?
        
        if daysCount > .zero {
            let declension = String.declension(Int(daysCount), cases: ["день", "дня", "дней"]) ?? "день"
            days = "\(Int(daysCount)) \(declension)"
        }
        
        if hoursCount > .zero {
            let declension = String.declension(Int(hoursCount), cases: ["час", "часа", "часов "]) ?? "час"
            hours = "\(Int(hoursCount)) \(declension)"
        }
        
        if minutesCount > .zero {
            let declension: String
            if let minutesDeclension {
                declension = String.declension(Int(minutesCount), cases: minutesDeclension) ?? "минута"
            } else {
                declension = String.declension(Int(minutesCount), cases: ["минуту", "минуты", "минут"]) ?? "минута"
            }
            minutes = "\(Int(minutesCount)) \(declension)"
        }
        
        if secondsCount > .zero {
            let declension = String.declension(Int(secondsCount), cases: ["секунда", "секунды", "секунд"]) ?? "секунда"
            seconds = "\(Int(secondsCount)) \(declension)"
        }
        
        if isNeedToShowOnlyBiggest {
            if let days {
                fullString = "\(days)"
            } else if let hours {
                fullString = "\(hours)"
            } else if let minutes {
                fullString = "\(minutes)"
            } else if let seconds {
                fullString = "\(seconds)"
            }
        } else {
            fullString = "\(days ?? "") \(hours ?? "")\(minutes ?? "") \(seconds ?? "")"
        }
        
        return fullString
    }

    /// Быстрый способ создания даты
    ///
    /// - Parameters:
    ///   - day: день
    ///   - month: месяц
    ///   - year: год
    class func dateFrom(day: Int = 1, month: Int = 1, year: Int = 2000) -> Date? {
        let dateComponent = DateComponents(calendar: calendar, year: year, month: month, day: day)
        return calendar.date(from: dateComponent)
    }

    /// Получить месяц в родительном падеже
    ///
    /// - Parameters:
    ///     - date: Дата для выдачи месяца
    /// - Returns: Месяц в родительном падеже если дата корректно сформирована, в противном случае `nil`
    class func monthInGenitiveFrom(_ date: Date) -> String? {
        guard
            let monthInt = MainDateFormatter.calendar.dateComponents([.month], from: date).month
        else { return nil }
        return MainDateFormatter.formatter.monthSymbols[safe: monthInt - 1]
    }

    /// Получаем массив дней, с короткими названиями, в нужном порядке
    /// - Returns: Массив дней, если символы полученны, в противном случае []
    class func shortWeekdaySymbols() -> [String] {
        let firstWeekday = 2 // -> Monday
        let formatter = MainDateFormatter.formatter
        let shortWeekdaySymbols = formatter.shortWeekdaySymbols

        guard let symbols = shortWeekdaySymbols else { return [] }

        let currectRangeSymbols = Array(symbols[firstWeekday - 1 ..< symbols.count]) + symbols[0 ..< firstWeekday - 1]
        return currectRangeSymbols
    }
    
    class func secondsToHoursMinutesSeconds(_ seconds: Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
}
