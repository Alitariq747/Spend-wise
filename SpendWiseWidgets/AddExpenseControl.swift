//
//  AddExpenseControl.swift
//  SpendWiseWidgets
//
//  "Add Expense" for Control Center, the Lock Screen and the Action Button
//  (8.7, iOS 18+). Free (D44): the extension can't see Pro, and logging
//  needs none. Its intent opens the app on the expense form.
//

import AppIntents
import SwiftUI
import WidgetKit

@available(iOS 18.0, *)
struct AddExpenseControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "SpendWise.AddExpenseControl") {
            ControlWidgetButton(action: OpenAddExpenseIntent()) {
                Label("Add Expense", systemImage: "plus.circle")
            }
        }
        .displayName("Add Expense")
        .description("Opens a new expense.")
    }
}
