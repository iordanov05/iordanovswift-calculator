import Foundation

enum CalculatorOperation: String {
    case add = "+"
    case subtract = "-"
    case multiply = "x"
    case divide = "/"

    var symbol: String {
        switch self {
        case .add: "+"
        case .subtract: "−"
        case .multiply: "×"
        case .divide: "÷"
        }
    }

    fileprivate func apply(to first: Decimal, and second: Decimal) -> Decimal? {
        var left = first
        var right = second
        var result = Decimal.zero
        let status: Decimal.CalculationError

        switch self {
        case .add:
            status = NSDecimalAdd(&result, &left, &right, .plain)
        case .subtract:
            status = NSDecimalSubtract(&result, &left, &right, .plain)
        case .multiply:
            status = NSDecimalMultiply(&result, &left, &right, .plain)
        case .divide:
            status = NSDecimalDivide(&result, &left, &right, .plain)
        }

        guard status == .noError || status == .lossOfPrecision else { return nil }
        return result.isNaN ? nil : result
    }
}

struct CalculationRecord: Codable, Equatable, Identifiable {
    let id: UUID
    let expression: String
    let result: String
    let value: Decimal
    let createdAt: Date
}

struct CalculatorEngine {
    private enum State {
        case entry(String)
        case finished(Decimal, expression: String)
        case error(expression: String)
    }

    private struct PendingOperation {
        let accumulated: Decimal
        let prefix: String
        var operation: CalculatorOperation

        var expression: String { "\(prefix) \(operation.symbol)" }
    }

    private static let locale = Locale(identifier: "ru_RU")
    private static let maxInputDigits = 30

    private var state = State.entry("")
    private var pending: PendingOperation?

    var displayText: String {
        switch state {
        case .entry(let text): text.isEmpty ? "0" : text
        case .finished(let value, _): Self.format(value)
        case .error: "Ошибка"
        }
    }

    var expressionText: String {
        switch state {
        case .entry(let text):
            guard let pending else { return text }
            return text.isEmpty ? pending.expression : "\(pending.expression) \(text)"
        case .finished(_, let expression):
            return "\(expression) ="
        case .error(let expression):
            return expression
        }
    }

    var justFinished: Bool {
        if case .finished = state { return true }
        return false
    }

    var hasError: Bool {
        if case .error = state { return true }
        return false
    }

    mutating func enterDigit(_ digit: String) {
        guard digit.count == 1, "0123456789".contains(digit) else { return }
        let current = entry == "0" ? "" : entry
        guard current.filter(\.isNumber).count < Self.maxInputDigits else { return }
        state = .entry(current + digit)
    }

    mutating func enterDecimalSeparator() {
        guard !entry.contains(",") else { return }
        state = .entry(entry.isEmpty ? "0," : "\(entry),")
    }

    mutating func chooseOperation(_ operation: CalculatorOperation) {
        if case .entry("") = state {
            pending?.operation = operation
            return
        }
        guard !hasError else { return }
        guard let value = currentValue else {
            fail()
            return
        }

        let prefix = justFinished ? Self.format(value) : expressionText
        pending = PendingOperation(accumulated: value, prefix: prefix, operation: operation)
        state = .entry("")
    }

    mutating func clear() {
        state = .entry("")
        pending = nil
    }

    @discardableResult
    mutating func evaluate() -> CalculationRecord? {
        guard pending != nil else { return nil }
        let expression = expressionText
        guard let value = currentValue else {
            fail()
            return nil
        }

        let record = CalculationRecord(
            id: UUID(),
            expression: expression,
            result: Self.format(value),
            value: value,
            createdAt: Date()
        )
        state = .finished(value, expression: expression)
        pending = nil
        return record
    }

    mutating func loadResult(_ record: CalculationRecord) {
        pending = nil
        state = .finished(record.value, expression: record.expression)
    }

    static func format(_ value: Decimal) -> String {
        NSDecimalNumber(decimal: value).description(withLocale: locale)
    }

    private var entry: String {
        if case .entry(let text) = state { return text }
        return ""
    }

    private var currentValue: Decimal? {
        switch state {
        case .entry(let text):
            guard !text.isEmpty, let number = Decimal(string: text, locale: Self.locale) else { return nil }
            guard let pending else { return number }
            return pending.operation.apply(to: pending.accumulated, and: number)
        case .finished(let value, _):
            return value
        case .error:
            return nil
        }
    }

    private mutating func fail() {
        state = .error(expression: expressionText)
        pending = nil
    }
}
