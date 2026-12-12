enum PiDigits {
    static let maximumPlaces = 2_000

    static func calculate(decimalPlaces: Int) -> String? {
        guard (0...maximumPlaces).contains(decimalPlaces) else { return nil }
        guard decimalPlaces > 0 else { return "3" }

        let outputCount = decimalPlaces + 1
        var guardPlaces = 4
        while true {
            let digits = settledDigits(count: outputCount + guardPlaces)

            // An omitted positive tail could carry past a suffix made entirely of nines.
            if digits.dropFirst(outputCount).contains(where: { $0 != 9 }) {
                let fraction = digits[1..<outputCount].map { $0 + 48 }
                return "3," + String(decoding: fraction, as: UTF8.self)
            }
            guardPlaces *= 2
        }
    }

    private static func settledDigits(count: Int) -> [UInt8] {
        // Four mixed-radix columns per digit bound the omitted tail below one guard unit.
        var columns = Array(repeating: 2, count: count * 4)
        var confirmed: [UInt8] = []
        confirmed.reserveCapacity(count + 1)
        var pendingDigit = 0
        var pendingNines = 0

        while confirmed.count <= count {
            let nextDigit = extractPredigit(from: &columns)
            if nextDigit == 9 {
                pendingNines += 1
                continue
            }

            let carries = nextDigit == 10
            confirmed.append(UInt8(pendingDigit + (carries ? 1 : 0)))
            confirmed.append(contentsOf: repeatElement(carries ? 0 : 9, count: pendingNines))
            pendingDigit = carries ? 0 : nextDigit
            pendingNines = 0
        }

        return Array(confirmed.dropFirst().prefix(count))
    }

    private static func extractPredigit(from columns: inout [Int]) -> Int {
        var carry = 0
        for index in columns.indices.dropFirst().reversed() {
            let expanded = columns[index] * 10 + carry
            let reduction = expanded.quotientAndRemainder(dividingBy: index * 2 + 1)
            columns[index] = reduction.remainder
            carry = reduction.quotient * index
        }

        let leading = (columns[0] * 10 + carry).quotientAndRemainder(dividingBy: 10)
        columns[0] = leading.remainder
        return leading.quotient
    }
}
