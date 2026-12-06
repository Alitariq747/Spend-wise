//
//  ExportFile.swift
//  SpendSnap
//
//  What an export covers and the CSV it writes (7.5a, D46). Foundation only.
//

import Foundation

/// The periods the export sheet offers.
enum ExportPeriod: CaseIterable, Hashable {
    case thisMonth, lastMonth, thisYear, allTime, custom

    /// `[start, end)` around `now`, or nil for All time. Custom runs from the
    /// start of `from` to the start of the day after `to`, so `to` counts whole.
    /// `calendar` is `MonthUtil.gregorian`, so a month is the one `monthKey` uses.
    func range(now: Date, from: Date, to: Date, calendar: Calendar) -> Range<Date>? {
        switch self {
        case .allTime: return nil
        case .thisMonth: return calendar.dateInterval(of: .month, for: now).map { $0.start..<$0.end }
        case .lastMonth:
            let before = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return calendar.dateInterval(of: .month, for: before).map { $0.start..<$0.end }
        case .thisYear: return calendar.dateInterval(of: .year, for: now).map { $0.start..<$0.end }
        case .custom:
            let start = calendar.startOfDay(for: min(from, to))
            let last = calendar.startOfDay(for: max(from, to))
            return start..<(calendar.date(byAdding: .day, value: 1, to: last) ?? last)
        }
    }
}

/// A spreadsheet of expenses and income (RFC 4180). Column names and the
/// type and method values are English whatever the language, so the file
/// reads the same in any app; names and notes are as the user wrote them.
enum CSVExport {
    enum Kind: String, Sendable { case expense, income }

    struct Row: Equatable, Sendable {
        var date: Date
        var kind: Kind
        var amount: Decimal
        var currency: String
        var merchant = ""
        var category = ""
        /// `cash` or `card` for an expense; empty for income.
        var method = ""
        var card = ""
    }

    static let header = "Date,Type,Amount,Currency,Merchant,Category,Method,Card"

    /// The whole file: a UTF-8 byte order mark (so Excel reads Arabic), the
    /// header, then one line per row, each ending in CRLF.
    static func file(_ rows: [Row]) -> String {
        let lines = rows.map { r in
            [day(r.date), r.kind.rawValue, number(r.amount), r.currency, r.merchant, r.category, r.method, r.card]
                .map(field).joined(separator: ",")
        }
        return "\u{FEFF}" + ([header] + lines).map { $0 + "\r\n" }.joined()
    }

    /// Quoted when it holds a comma, a quote or a line break, or starts or
    /// ends with a space (which spreadsheets would trim); quotes are doubled.
    static func field(_ text: String) -> String {
        let needsQuotes = text.contains { $0 == "," || $0 == "\"" || $0.isNewline }
            || text.first?.isWhitespace == true || text.last?.isWhitespace == true
        return needsQuotes ? "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" : text
    }

    /// `1250.5`: always a `.`, never grouped, whatever the locale.
    static func number(_ amount: Decimal) -> String {
        NSDecimalNumber(decimal: amount).stringValue
    }

    /// `2026-12-06`, the day on this device's clock, on the Gregorian calendar.
    static func day(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    /// "SpendWise 2026-09-01 to 2026-12-06.csv", or one date for one day.
    static func fileName(app: String, from: Date, to: Date, ext: String = "csv") -> String {
        let (a, b) = (day(from), day(to))
        return a == b ? "\(app) \(a).\(ext)" : "\(app) \(a) to \(b).\(ext)"
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
