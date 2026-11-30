//
//  HistoryView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    
    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }
    
    @State private var selectedMonth = Date()
    
    @State private var monthExpenses: [Expense] = []
    @State private var selectedExpense: Expense? = nil
    @State private var showExpenseDetailSheet: Bool = false
    
    var body: some View {
            
        ZStack {
            VStack {
                
                
                MonthPicker(month: $selectedMonth, limitToCurrentMonth: true)
                // List of expenses
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading) {
                        ForEach(monthExpenses, id: \.id) { exp in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(exp.date, style: .date)
                                        .font(.system(size: 14, weight: .light))
                                    Spacer()
                                    Button {
                                        selectedExpense = exp
                                        
                                    } label: {
                                        Image(systemName: "ellipsis")
                                            .font(.system(size: 12, weight: .light))
                                            .tint(Color(.systemGray4))
                                    }
                                    .accessibilityLabel("Expense details")
                                    .buttonStyle(.plain)
                                    
                                }
                                HStack {
                                    Circle().fill(exp.category?.color ?? Color(.systemGray5))
                                        .frame(width: 12, height: 12)
                                    Text(exp.merchant)
                                        .font(.system(size: 16, weight: .regular))
                                    Spacer()
                                    MoneyText(exp.amount, code: currencyCode)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                    }
                    
                }
                .padding(.horizontal)
                .clearsFloatingAddButton()
            }
        }
        .overlay(alignment: .bottomTrailing) { FloatingAddButton(month: selectedMonth) }
            .sheet(item: $selectedExpense, content: { expense in
                ExpenseDetailSheet(expense: expense, onDeleteExpense: { fetchExpenses() })
            })

        
        .onChange(of: selectedMonth, {
            fetchExpenses()
        })
        .onAppear(perform: {
            fetchExpenses()
        })
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            selectedExpense = nil
            showExpenseDetailSheet = false
        }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)) { _ in
            fetchExpenses()
        }
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
    }
    private func fetchExpenses() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
    }
}

#Preview {
    HistoryView()
        .environmentObject(StoreKitManager())
}
