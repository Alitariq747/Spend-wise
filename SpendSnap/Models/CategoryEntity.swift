//
//  CategoryEntity.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 10/11/2025.
//

import Foundation
import SwiftUI
import SwiftData

@Model
final class CategoryEntity {
    var name: String = ""
    var emoji: String = "📁"
    var monthlyBudget: Decimal = 0
    var isSystemOther: Bool = false
    /// See `CreditCard.stableID`.
    var stableID: UUID? = nil
    /// `""` for the user's own categories; `food`, `other`… for seeded ones.
    var systemKey: String = ""

    var colorHex: String = "CCCCCC"
    /// SF Symbol name (D40). `nil` until picked; read through `displaySymbol`.
    /// `emoji` and `colorHex` are still written, because 2.3 devices read them.
    var symbolName: String? = nil
    /// A `CategoryTone` raw value. `nil` until picked; read through `displayTone`.
    var toneRaw: String? = nil

    init(name: String, emoji: String, monthlyBudget: Decimal = .zero, colorHex: String = "CCCCCC", isSystemOther: Bool = false) {
        self.stableID = UUID()
        self.name = name
        self.emoji = emoji
        self.monthlyBudget = monthlyBudget
        self.colorHex = colorHex
        self.isSystemOther = isSystemOther
    }
    
    var color: Color {
        Color(hex: colorHex)
    }
    
    @Relationship(deleteRule: .cascade, inverse: \CategoryMonthlyBudget.category)
    var monthlyBudgets: [CategoryMonthlyBudget]? = []
    
    /// Nullify, not cascade (6.6): the app moves expenses to Other before deleting
    /// (D28), and a device that receives the delete before those moves would
    /// otherwise delete the expenses and sync that everywhere. Not a CloudKit field.
    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense]? = []

    /// Deleting the category clears the link on its rules; the rules stay.
    @Relationship(deleteRule: .nullify, inverse: \RecurringRule.category)
    var recurringRules: [RecurringRule]? = []

}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
                          .replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8)  & 0xFF) / 255
        let b = Double( value        & 0xFF) / 255

        self = Color(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}



