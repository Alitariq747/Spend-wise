//
//  StatementPDF.swift
//  SpendSnap
//
//  The PDF statement (7.5b, D46): each page a SwiftUI view drawn by
//  `ImageRenderer` into a PDF, so it has the app's fonts, the user's language
//  and right to left in Arabic. Pages are planned by `StatementPages`; every
//  block is a whole number of row units, so what's planned is what fits.
//

import SwiftUI

struct StatementPDF: Sendable {
    let rows: [CSVExport.Row] // oldest first
    let code: String
    let from: Date
    let to: Date
    let direction: LayoutDirection

    private static let unit: CGFloat = 16, margin: CGFloat = 40, footer: CGFloat = 24

    /// US Letter in the US and Canada, A4 elsewhere.
    private static var pageSize: CGSize {
        ["US", "CA"].contains(Locale.current.region?.identifier ?? "") ? CGSize(width: 612, height: 792) : CGSize(width: 595, height: 842)
    }

    @MainActor func write(to url: URL) throws {
        let size = Self.pageSize
        let bodyUnits = Int((size.height - 2 * Self.margin - Self.footer) / Self.unit)
        let categories = categoryLines(max: bodyUnits - 16)
        // Page 1's header, totals and categories: 3 + 1 + 4 + 1 + 2 units, the categories, 1 to space.
        let plan = StatementPages.plan(rows.map(\.date), calendar: MonthUtil.gregorian,
                                       firstPage: bodyUnits - 12 - categories.count, otherPages: bodyUnits)
        var box = CGRect(origin: .zero, size: size)
        guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { throw CocoaError(.fileWriteUnknown) }
        for (index, lines) in plan.enumerated() {
            let page = VStack(alignment: .leading, spacing: 0) {
                if index == 0 { summary(categories) }
                ForEach(lines.indices, id: \.self) { line(lines[$0]) }
                Spacer(minLength: 0)
                HStack {
                    Text(verbatim: AppInfo.name)
                    Spacer()
                    Text("Page \(index + 1) of \(plan.count)")
                }
                .font(.system(size: 8)).foregroundStyle(Color.inkTertiary).frame(height: Self.footer)
            }
            .padding(Self.margin)
            .frame(width: size.width, height: size.height, alignment: .top)
            .background(Color.white)
            .environment(\.layoutDirection, direction)
            .environment(\.colorScheme, .light) // paper
            let renderer = ImageRenderer(content: page)
            pdf.beginPDFPage(nil)
            renderer.render { _, draw in draw(pdf) }
            pdf.endPDFPage()
        }
        pdf.closePDF()
    }

    // MARK: Page 1

    private func summary(_ categories: [(name: String, amount: Decimal, percent: Int)]) -> some View {
        let spent = total(.expense), income = total(.income), net = income - spent
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Statement").font(.system(size: 18, weight: .semibold))
                Text("\(day(from, long: true)) – \(day(to, long: true)) · \(code) · made \(day(.now, long: true))")
                    .font(.system(size: 9)).foregroundStyle(Color.inkSecondary)
            }
            .frame(height: Self.unit * 3, alignment: .top)
            HStack(spacing: 8) {
                tile(HomeFigure.incomeTotal, Money.signed(income, code: code, hideable: false), income > 0 ? .juniper : .ink)
                tile("Spent", Money.format(spent, code: code, hideable: false), .ink)
                tile("Net", net > 0 ? Money.signed(net, code: code, hideable: false) : Money.format(net, code: code, hideable: false), .ink)
            }
            .frame(height: Self.unit * 4)
            .padding(.top, Self.unit)
            Text("Spending by category").font(.system(size: 11, weight: .semibold))
                .frame(height: Self.unit * 2, alignment: .bottomLeading)
                .padding(.top, Self.unit)
            ForEach(categories.indices, id: \.self) { i in
                row {
                    Text(verbatim: categories[i].name).frame(maxWidth: .infinity, alignment: .leading)
                    amount(Money.format(categories[i].amount, code: code, hideable: false))
                    Text((Double(categories[i].percent) / 100).formatted(.percent))
                        .foregroundStyle(Color.inkSecondary).frame(width: 40, alignment: .trailing)
                }
            }
            Color.clear.frame(height: Self.unit)
        }
    }

    private func tile(_ title: LocalizedStringResource, _ value: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 9)).foregroundStyle(Color.inkSecondary)
            Text(verbatim: value).font(.system(size: 13, weight: .semibold)).foregroundStyle(tint)
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color.canvas, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    /// Insights' shares, Uncategorized included; past `max`, the rest are one line.
    private func categoryLines(max: Int) -> [(name: String, amount: Decimal, percent: Int)] {
        let totals = Dictionary(grouping: rows.filter { $0.kind == .expense }, by: \.category)
            .map { (key: $0.key, amount: $0.value.reduce(Decimal(0)) { $0 + $1.amount }) }
            .sorted { $0.key < $1.key }
        let shares = SpendingBreakdown.shares(totals).map {
            (name: $0.key.isEmpty ? String(localized: "Uncategorized") : $0.key, amount: $0.amount, percent: $0.percent)
        }
        guard shares.count > max, max > 1 else { return shares }
        let rest = shares.dropFirst(max - 1)
        return Array(shares.prefix(max - 1)) + [(String(localized: "Everything else"), rest.reduce(0) { $0 + $1.amount },
                                          rest.reduce(0) { $0 + $1.percent })]
    }

    // MARK: Entries

    @ViewBuilder private func line(_ line: StatementPages.Line) -> some View {
        switch line {
        case .heading(let month, let continued):
            let start = MonthUtil.gregorian.date(from: DateComponents(year: month.year, month: month.month)) ?? from
            let inMonth = rows.filter { MonthUtil.gregorian.isDate($0.date, equalTo: start, toGranularity: .month) }
            let spent = total(.expense, inMonth), income = total(.income, inMonth)
            HStack(alignment: .lastTextBaseline) {
                Text(start.formatted(gregorian(.dateTime.month(.wide).year()))).font(.system(size: 11, weight: .semibold))
                if continued { Text("(continued)").font(.system(size: 9)).foregroundStyle(Color.inkSecondary) }
                Spacer()
                Group {
                    if income > 0 { Text("Income \(Money.signed(income, code: code, hideable: false))") }
                    if spent > 0 { Text("Spent \(Money.format(spent, code: code, hideable: false))") }
                }
                .font(.system(size: 9)).foregroundStyle(Color.inkSecondary).monospacedDigit()
            }
            .padding(.bottom, 3)
            .background(alignment: .bottom) { Rectangle().fill(Color.ink).frame(height: 1) }
            .frame(height: Self.unit * CGFloat(StatementPages.headingUnits), alignment: .bottom)
        case .entry(let index):
            let r = rows[index]
            row {
                Text(day(r.date, long: false)).frame(width: 44, alignment: .leading)
                Text(verbatim: r.merchant).frame(maxWidth: .infinity, alignment: .leading)
                Group {
                    Text(verbatim: r.category.isEmpty ? String(localized: "Uncategorized") : r.category).frame(width: 110, alignment: .leading)
                    // "Card" when the card was deleted on another device, as in History (12.0b).
                    Text(verbatim: r.kind == .income ? "" : r.method != "card" ? String(localized: "Cash")
                         : r.card.isEmpty ? String(localized: "Card") : r.card)
                        .frame(width: 80, alignment: .leading)
                }
                .foregroundStyle(Color.inkSecondary)
                if r.kind == .income {
                    amount(Money.signed(r.amount, code: code, hideable: false)).foregroundStyle(Color.juniper)
                } else {
                    amount(Money.format(r.amount, code: code, hideable: false))
                }
            }
        }
    }

    /// One line of the unit's height.
    private func row(@ViewBuilder _ content: () -> some View) -> some View {
        HStack(spacing: 8, content: content)
            .font(.system(size: 9)).foregroundStyle(Color.ink).lineLimit(1)
            .frame(height: Self.unit)
    }

    private func amount(_ text: String) -> some View {
        Text(verbatim: text).monospacedDigit().frame(width: 90, alignment: .trailing)
    }

    // MARK: Helpers

    private func total(_ kind: CSVExport.Kind, _ list: [CSVExport.Row]? = nil) -> Decimal {
        (list ?? rows).filter { $0.kind == kind }.reduce(0) { $0 + $1.amount }
    }

    /// Days and months on the Gregorian calendar whatever the user's, as `monthKey` buckets them.
    private func gregorian(_ style: Date.FormatStyle) -> Date.FormatStyle {
        var style = style
        style.calendar = MonthUtil.gregorian
        return style
    }

    /// "6 December 2026", or "6 Dec" in a row.
    private func day(_ date: Date, long: Bool) -> String {
        date.formatted(gregorian(long ? .dateTime.day().month(.wide).year() : .dateTime.day().month(.abbreviated)))
    }
}
