//
//  FormChips.swift
//  SpendSnap
//
//  The expense form's date and payment chips (3.6), shared with the bill form
//  (5.6). Both are capped at the largest standard text size, with the large
//  content viewer, so the tiles still fit above the keypad.
//

import SwiftUI

/// A date as a chip that opens a calendar.
struct DateChip: View {
    @Binding var date: Date
    let range: ClosedRange<Date>
    /// How the date reads on the chip.
    var label: (Date) -> Text = { date in
        Calendar.current.isDateInToday(date) ? Text("Today") : Text(date.formatted(date: .abbreviated, time: .omitted))
    }
    @State private var showCalendar = false

    var body: some View {
        Button { showCalendar = true } label: {
            Label { label(date) } icon: { Image(systemName: "calendar") }
        }
        .buttonStyle(.chip)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // before .popover, so the calendar keeps the user's size
        .accessibilityShowsLargeContentViewer()
        .popover(isPresented: $showCalendar) {
            DatePicker("Date", selection: $date, in: range, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(.juniper)
                .padding()
                .presentationDetents([.medium])
                .onChange(of: date) { showCalendar = false }
        }
    }
}

/// Cash or one of the cards, as a chip that opens a menu.
struct PaymentChip: View {
    @Binding var method: PaymentMethod
    @Binding var card: CreditCard?
    let cards: [CreditCard]

    var body: some View {
        Menu {
            Toggle(isOn: paying(nil)) { Label("Cash", systemImage: "banknote") }
            ForEach(cards) { c in
                Toggle(isOn: paying(c)) { Label(c.name, systemImage: "creditcard") }
            }
            if cards.isEmpty { Text("Add cards in Bills & Cards.") }
        } label: {
            // "Choose a card" when the saved card was deleted.
            Label { method == .cash ? Text("Cash") : card.map { Text($0.name) } ?? Text("Choose a card") }
                icon: { Image(systemName: method == .cash ? "banknote" : "creditcard") }
        }
        .buttonStyle(.chip)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityShowsLargeContentViewer()
    }

    /// A toggle's binding, so tapping the ticked choice still sets it.
    private func paying(_ choice: CreditCard?) -> Binding<Bool> {
        Binding(
            get: { choice == nil ? method == .cash : method == .card && card?.persistentModelID == choice?.persistentModelID },
            set: { _ in method = choice == nil ? .cash : .card; card = choice }
        )
    }
}
