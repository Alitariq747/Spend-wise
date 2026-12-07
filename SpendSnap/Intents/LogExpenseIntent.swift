//
//  LogExpenseIntent.swift
//  SpendSnap
//
//  Log Expense for Siri and Shortcuts (8.4), without opening the app: reads
//  a sentence (8.1), takes the category it names or the merchant's last one
//  (8.2), else asks with the user's categories (8.3), and pays with the card
//  it names or the default payment (6.7). Structured parameters win over the
//  sentence, so one-sentence Siri can fill them in directly.
//

import AppIntents
import SwiftData

struct LogExpenseIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Expense"
    static let description = IntentDescription("Logs an expense from a sentence such as “1500 at McDonald’s on HBL”.")
    static let openAppWhenRun = false

    @Parameter(title: "Expense", requestValueDialog: "What did you spend?")
    var text: String?

    @Parameter(title: "Amount")
    var amount: Double?

    @Parameter(title: "Merchant")
    var merchant: String?

    @Parameter(title: "Card")
    var card: CardAppEntity?

    @Parameter(title: "Category")
    var category: CategoryAppEntity?

    @Parameter(title: "Payment")
    var method: PaymentMethodAppEnum?

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$text)") {
            \.$amount
            \.$merchant
            \.$category
            \.$method
            \.$card
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let ctx = SharedStore.container?.mainContext,
              let settings = try ctx.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first,
              settings.onboardingComplete else { throw LogExpenseError.notSetUp }
        let cards = try ctx.fetch(FetchDescriptor<CreditCard>())
        let categories = try ctx.fetch(FetchDescriptor<CategoryEntity>())
        guard !categories.isEmpty else { throw LogExpenseError.notSetUp }

        if text == nil && amount == nil { throw $text.needsValueError("What did you spend?") }
        var sentence = ExpenseSentence.parse(text ?? "", cards: cards.compactMap(ExpenseSentence.Card.init),
                                             categories: categories.compactMap(ExpenseSentence.Category.init))
        if let merchant { sentence.merchant = merchant }

        let code = settings.currencyCode
        guard let value = Self.rounded(amount.map { Decimal($0) } ?? sentence.amount, code: code) else {
            throw $amount.needsValueError("How much did you spend?")
        }
        let (method, payCard) = try payment(sentence.payment, cards: cards, settings: settings)
        let chosen = try await pickCategory(sentence, categories: categories, in: ctx)

        let name = (sentence.merchant ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let expense = Expense(amount: value, merchant: name, category: chosen, method: method)
        expense.card = method == .card ? payCard : nil
        ctx.insert(expense)
        do { try ctx.save() } catch {
            ctx.rollback()
            throw LogExpenseError.notSaved
        }
        WidgetRefresh.reloadAll()
        return .result(dialog: Self.reply(expense, code: code))
    }

    /// Whole and fractional digits as the keypad allows (3.5), rounded to the
    /// currency's places; `nil` when missing, zero or too large, so Siri asks.
    static func rounded(_ amount: Decimal?, code: String) -> Decimal? {
        guard let amount, amount > 0 else { return nil }
        var source = amount, result = Decimal()
        NSDecimalRound(&result, &source, AmountEntry.maxDecimals(code: code), .plain)
        let limit = pow(Decimal(10), AmountEntry.maxWholeDigits)
        return result > 0 && result < limit ? result : nil
    }

    /// The Card parameter, then the Payment one, then the sentence's card or
    /// cash, then the default payment (6.7). Card with no card named asks which.
    @MainActor
    private func payment(_ said: ExpenseSentence.Payment?, cards: [CreditCard],
                         settings: Settings) throws -> (PaymentMethod, CreditCard?) {
        if let id = card?.id, let found = cards.first(where: { $0.stableID == id }) { return (.card, found) }
        switch method {
        case .cash: return (.cash, nil)
        case .card:
            let fallback = settings.defaultPayment(from: cards)
            if fallback.method == .card { return fallback }
            if cards.isEmpty { return (.cash, nil) }
            throw $card.needsValueError("Which card?")
        case nil: break
        }
        switch said {
        case .cash: return (.cash, nil)
        case .card(let id):
            if let found = cards.first(where: { $0.stableID == id }) { return (.card, found) }
        case nil: break
        }
        return settings.defaultPayment(from: cards)
    }

    /// The Category parameter, then 8.2, then Siri asks with the 8.3 list,
    /// Other last. The answer is saved with the merchant, so history knows it next time.
    @MainActor
    private func pickCategory(_ sentence: ExpenseSentence, categories: [CategoryEntity],
                              in ctx: ModelContext) async throws -> CategoryEntity {
        if let id = category?.id, let found = categories.first(where: { $0.stableID == id }) { return found }
        if let known = MerchantMemory.resolve(sentence, categories: categories, in: ctx) { return known }
        let options = try await CategoryAppQuery().suggestedEntities()
        guard !options.isEmpty else { throw LogExpenseError.notSetUp }
        let answer = try await $category.requestDisambiguation(among: options, dialog: "Which category?")
        guard let found = categories.first(where: { $0.stableID == answer.id }) else { throw LogExpenseError.notSaved }
        return found
    }

    /// "Logged Rs 1,500 · McDonald's · Dining · HBL card". The amount always
    /// shows: Siri isn't covered by Hide amounts (7.2a).
    @MainActor
    static func reply(_ expense: Expense, code: String) -> IntentDialog {
        let amount = Money.format(expense.amount, code: code, hideable: false)
        let category = expense.category?.name ?? ""
        let payment = expense.card.map { String(localized: "\($0.name) card") } ?? String(localized: "Cash")
        if expense.merchant.isEmpty { return IntentDialog("Logged \(amount) · \(category) · \(payment)") }
        return IntentDialog("Logged \(amount) · \(expense.merchant) · \(category) · \(payment)")
    }
}

enum PaymentMethodAppEnum: String, AppEnum {
    case cash, card

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Payment"
    static let caseDisplayRepresentations: [PaymentMethodAppEnum: DisplayRepresentation] = [
        .cash: DisplayRepresentation(title: "Cash", image: .init(systemName: "banknote")),
        .card: DisplayRepresentation(title: "Card", image: .init(systemName: "creditcard")),
    ]
}

enum LogExpenseError: Error, CustomLocalizedStringResourceConvertible {
    case notSetUp, notSaved

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .notSetUp: "Open \(AppInfo.name) to finish setting up first."
        case .notSaved: "The expense wasn’t saved. Make sure your iPhone has free storage, then try again."
        }
    }
}

extension ExpenseSentence.Card {
    /// A card as the parser sees it; `nil` until `IdentityBackfill` gives it a `stableID`.
    init?(_ card: CreditCard) {
        guard let id = card.stableID else { return nil }
        self.init(id: id, name: card.name, last4: card.last4)
    }
}
