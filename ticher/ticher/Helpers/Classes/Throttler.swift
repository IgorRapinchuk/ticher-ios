//
//  Throttler.swift
//  Prinston
//
//  Created by LikoSoft on 03.05.2021.
//

import Foundation

/// Класс, который позволяет делать вызовы метода только если между вызовами прошло больше чем delay, либо сбратывает таймер при вызове, если время не пришло
final class CallDebouncer {
    // MARK: - Private Properties

    private let queue = DispatchQueue(label: "com.fkn.throttler", qos: .default)

    private var job = DispatchWorkItem(block: {})
    private var delay: TimeInterval

    // MARK: - Methods

    init(delay: TimeInterval) {
        self.delay = delay
    }

    func throttle(block: @escaping VoidBlock) {
        job.cancel()
        job = DispatchWorkItem { [weak self] in
            guard self?.job.isCancelled == false else { return }
            block()
        }
        queue.asyncAfter(deadline: .now() + delay, execute: job)
    }

    func flush() {
        job.cancel()
    }
}

/// Класс, который позволяет делать вызовы метода не чаще чем в n секунд
final class CallThrottler {
    // MARK: - Private Properties

    private let queue = DispatchQueue(label: "com.fkn.throttler", qos: .default)

    private var job = DispatchWorkItem(block: {})
    private var previousRun = Date.distantPast
    private var maxInterval: Double

    // MARK: - Methods

    init(seconds: Double) {
        maxInterval = seconds
    }

    func throttle(block: @escaping VoidBlock) {
        job.cancel()
        job = DispatchWorkItem { [weak self] in
            guard self?.job.isCancelled == false else { return }
            self?.previousRun = Date()
            block()
        }
        let delay = Date.second(from: previousRun) > maxInterval ? 0 : maxInterval
        queue.asyncAfter(deadline: .now() + Double(delay), execute: job)
    }

    func flush() {
        job.cancel()
    }
}

/// Класс, который позволяет делать вызовы метода только если между вызовами прошло больше чем delay
final class DelayThrottler {
    // MARK: - Private Properties

    private var fireTime = Date.distantPast
    private var delay: Int

    // MARK: - Methods

    init(delay: Int) {
        self.delay = delay
    }

    func throttle(block: @escaping VoidBlock) {
        guard fireTime < Date() - TimeInterval(delay) else { return }
        fireTime = Date()
        block()
    }
}

/// Обеспечивает минимальную гарантированную длительность работы метода
final class Throttler {
    // MARK: - Private Properties

    private let minRequestTime: Double
    private var startTimestamp = Date().timeIntervalSince1970

    // MARK: - Methods

    init(minRequestTime: Double) {
        self.minRequestTime = minRequestTime
    }

    func reset() {
        startTimestamp = Date().timeIntervalSince1970
    }

    func dispatchAfterGuarantedDelay(block: @escaping VoidBlock) {
        let currentTimestamp = Date().timeIntervalSince1970
        let requestTime = currentTimestamp - startTimestamp
        let additionalDelay = Int((minRequestTime - requestTime) * 1000)
        guard additionalDelay > 0 else {
            block()
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(additionalDelay)) {
            block()
        }
    }
}

// MARK: - Date + Seconds Calculator

/// Расширение даты для работы троттлера
private extension Date {
    /// Кол-во секунд с указанной даты
    static func second(from referenceDate: Date) -> Double {
        Double(Date().timeIntervalSince(referenceDate))
    }
}
