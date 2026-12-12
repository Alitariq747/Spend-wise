//
//  ExportSheet.swift
//  SpendSnap
//
//  Export a period's expenses and income as a CSV file (7.5a, D46, Pro).
//  Opened from Settings → Data once `requirePro` has passed.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Environment(\.layoutDirection) private var direction
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]

    @State private var period = ExportPeriod.thisMonth
    @State private var from = MonthUtil.gregorian.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var to = Date.now
    @State private var asPDF = false
    /// Plain values, never models, so nothing here outlives "Delete all data".
    @State private var rows: [CSVExport.Row] = []

    private var code: String { settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var range: Range<Date>? { period.range(now: .now, from: from, to: to, calendar: MonthUtil.gregorian) }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Export Data", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s12) {
                    Text("Period").font(.smallLabel).foregroundStyle(Color.inkSecondary)
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Space.s8) {
                                ForEach(ExportPeriod.allCases, id: \.self) { p in
                                    Button { period = p } label: { name(p) }
                                        .buttonStyle(.chip(selected: period == p))
                                        .id(p)
                                }
                            }
                        }
                        // Runs to the sheet's edges, so a chip past the margin shows there's more.
                        .contentMargins(.horizontal, Space.margin, for: .scrollContent)
                        .padding(.horizontal, -Space.margin)
                        // The chosen chip comes fully into view.
                        .onChange(of: period) { withAnimation { proxy.scrollTo(period) } }
                    }
                    if period == .custom {
                        HStack(spacing: Space.s12) {
                            dateField("From") { DateChip(date: $from, range: Date.distantPast...to) }
                            dateField("To") { DateChip(date: $to, range: from...Date.now) }
                        }
                    }
                    Text("Format").font(.smallLabel).foregroundStyle(Color.inkSecondary)
                    Picker("Format", selection: $asPDF) {
                        Text("Spreadsheet").tag(false)
                        Text("PDF statement").tag(true)
                    }
                    .pickerStyle(.segmented)
                    summary
                }
                .padding(Space.margin)
            }
            footer.padding(Space.margin)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .onAppear(perform: refresh)
        .onChange(of: period) { refresh() }
        .onChange(of: from) { refresh() }
        .onChange(of: to) { refresh() }
    }

    private func name(_ p: ExportPeriod) -> Text {
        switch p {
        case .thisMonth: Text("This month")
        case .lastMonth: Text("Last month")
        case .thisYear: Text("This year")
        case .allTime: Text("All time")
        case .custom: Text("Custom")
        }
    }

    private func dateField(_ label: LocalizedStringKey, chip: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.s4) {
            Text(label).font(.footnote).foregroundStyle(Color.inkSecondary)
            chip()
        }
    }

    /// What the file will hold; amounts follow the eye, as on every screen.
    private var summary: some View {
        let spent = rows.filter { $0.kind == .expense }.reduce(Decimal(0)) { $0 + $1.amount }
        let income = rows.filter { $0.kind == .income }.reduce(Decimal(0)) { $0 + $1.amount }
        return VStack(alignment: .leading, spacing: Space.s4) {
            Text("\(rows.count) entries").font(.headline).foregroundStyle(Color.ink)
            Text("Spent: \(Money.format(spent, code: code))")
            if income > 0 { Text("Income: \(Money.format(income, code: code))") }
        }
        .font(.subheadline)
        .foregroundStyle(Color.inkSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }

    @ViewBuilder private var footer: some View {
        if rows.isEmpty {
            Text("Nothing to export in this period.")
                .font(.subheadline)
                .foregroundStyle(Color.inkSecondary)
                .frame(maxWidth: .infinity, minHeight: 54)
        } else {
            // The Share button opens the share sheet, as the HIG asks.
            let (start, end) = bounds
            let name = CSVExport.fileName(app: AppInfo.name, from: start, to: end, ext: asPDF ? "pdf" : "csv")
            Group {
                if asPDF {
                    let doc = StatementPDF(rows: rows, code: code, from: start, to: end, direction: direction)
                    ShareLink(item: PDFFile(name: name, doc: doc), preview: SharePreview(name)) { exportLabel }
                } else {
                    ShareLink(item: CSVFile(name: name, rows: rows), preview: SharePreview(name)) { exportLabel }
                }
            }
            .buttonStyle(.primary)
        }
    }

    private var exportLabel: some View { Label("Export", systemImage: "square.and.arrow.up") }

    /// From the period's first day (All time: the first entry's) to its last, never past today.
    private var bounds: (Date, Date) {
        let start = range?.lowerBound ?? rows.first?.date ?? .now
        return (start, min(range.map { $0.upperBound.addingTimeInterval(-1) } ?? .now, .now))
    }

    private func refresh() {
        var expenses = FetchDescriptor<Expense>()
        var income = FetchDescriptor<Income>()
        if let range {
            let (start, end) = (range.lowerBound, range.upperBound)
            expenses.predicate = #Predicate { $0.date >= start && $0.date < end }
            income.predicate = #Predicate { $0.date >= start && $0.date < end }
        }
        let code = code
        let spent = ((try? ctx.fetch(expenses)) ?? []).map { e in
            CSVExport.Row(date: e.date, kind: .expense, amount: e.amount, currency: code, merchant: e.merchant,
                          category: e.category?.name ?? "", method: e.payment.rawValue,
                          card: e.payment == .card ? e.card?.name ?? "" : "")
        }
        let earned = ((try? ctx.fetch(income)) ?? []).map { i in
            CSVExport.Row(date: i.date, kind: .income, amount: i.amount, currency: code, merchant: i.note,
                          category: String(localized: i.source.name))
        }
        rows = (spent + earned).sorted { $0.date < $1.date }
    }
}

/// The file the share sheet receives, written when an activity asks for it.
private struct CSVFile: Transferable {
    let name: String
    let rows: [CSVExport.Row]

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { file in
            let url = FileManager.default.temporaryDirectory.appending(path: file.name)
            try Data(CSVExport.file(file.rows).utf8).write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}

/// The statement the share sheet receives, drawn when an activity asks for it.
private struct PDFFile: Transferable {
    let name: String
    let doc: StatementPDF

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { file in
            let url = FileManager.default.temporaryDirectory.appending(path: file.name)
            try await MainActor.run { try file.doc.write(to: url) }
            return SentTransferredFile(url)
        }
    }
}
