//
//  Expenses.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import Foundation
import SwiftData



@Model
final class Expense {
        var id: UUID = UUID()
        var amount: Decimal = 0
        var date: Date = Date()
        var merchant: String = ""
     
        var method: PaymentMethod = PaymentMethod.cash
        var monthKey: String = ""
        /// Rule id plus occurrence date for expenses a recurring rule made; `""` otherwise.
        var recurrenceKey: String = ""
        /// When this row was made, and when the user last saved an edit to it
        /// (5.9). They decide which copy of a duplicated recurring entry is
        /// kept. `nil` on rows from 2.3, which never set them.
        var createdAt: Date? = nil
        var editedAt: Date? = nil

        var category: CategoryEntity?
        var card: CreditCard?
   
    
        init(amount: Decimal,
             date: Date = .now,
             merchant: String = "",
             category: CategoryEntity? = nil ,
             method: PaymentMethod = .cash,
           )
        {
            self.id = UUID()
            self.createdAt = Date()
            self.amount = amount
            self.date = date
            self.merchant = merchant
            self.category = category
            self.method = method
          

            self.monthKey = MonthUtil.monthKey(date)
        }
    
 
}
