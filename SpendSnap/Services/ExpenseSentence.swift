//  ExpenseSentence.swift: "1500 at McDonald's on HBL" read as an amount, a merchant
//  and a payment (8.1), and a category it names (8.2), for Siri. Foundation only;
//  cards and categories come in as plain values.
//  English, Arabic and German keywords all at once: Siri's language needn't be the phone's.

import Foundation

struct ExpenseSentence: Equatable {
    struct Card { let id: UUID; let name: String; let last4: String }
    struct Category { let id: UUID; let name: String }
    enum Payment: Equatable { case cash, card(UUID) }

    var amount: Decimal?
    var merchant: String?
    /// `nil` when the sentence names none, so the caller uses the default payment.
    var payment: Payment?
    /// A category the sentence names (D47); `nil` leaves it to history, then to asking.
    var category: UUID?

    /// Payment first, so a card's last 4 is never read as the amount; then
    /// the first number; then the merchant after its cue, so "at Food Lion"
    /// stays a merchant; then a category name among the words left; then the
    /// merchant from whatever remains.
    /// "on X" (and `على`) is the card when X is a card or cash, else the merchant.
    static func parse(_ text: String, cards: [Card], categories: [Category] = [],
                      locale: Locale = .current) -> ExpenseSentence {
        var reader = Reader(text: text, cards: cards)
        reader.readPayment()
        let amount = reader.readAmount(locale: locale)
        let place = reader.readPlace()
        let category = reader.readCategory(categories, place: place)
        let merchant = (place ?? reader.leftovers()).map { $0.map { reader.words[$0] }.joined(separator: " ") }
        return ExpenseSentence(amount: amount, merchant: merchant, payment: reader.payment, category: category)
    }

    /// A merchant as history compares it: "Mc Donald's" and "MCDONALDS" are one.
    static func merchantKey(_ merchant: String) -> String {
        String(Words.fold(merchant).filter { $0.isLetter || $0.isNumber })
    }
}

private enum Words {
    /// Case and width folded, Arabic vowel marks dropped ("نقداً" is "نقدا").
    /// Latin accents stay: folded, "Uber" would be the German cue "über".
    static func fold(_ s: String) -> String {
        var out = s.folding(options: [.caseInsensitive, .widthInsensitive], locale: nil)
        out.unicodeScalars.removeAll { (0x64B...0x652).contains($0.value) }
        return out
    }
    private static func set(_ words: [String]) -> Set<String> { Set(words.map(fold)) }

    /// Before a merchant. Strong ones win over weak ones: "500 for lunch at KFC" is KFC.
    static let strongPlace = set(["at", "from", "in", "bei", "beim", "im", "في", "عند", "من", "لدى"])
    static let weakPlace = set(["for", "on", "für", "على", "لـ"])
    static let cardCue = set(["on", "with", "using", "via", "by", "mit", "per", "über", "على", "بـ", "ب", "بواسطة"])
    static let cash = set(["cash", "bar", "bargeld", "كاش", "الكاش", "نقدا", "نقدي", "نقد", "النقد"])
    /// May sit between a card cue and the card: "with my card ending in 4321".
    static let cardFiller = set(["my", "the", "card", "credit", "debit", "ending", "in", "meiner", "meine", "meinem",
                                 "der", "die", "dem", "karte", "kreditkarte", "endend", "auf",
                                 "بطاقة", "البطاقة", "بطاقتي", "الائتمان", "المنتهية"])
    /// May follow the card's name: "on my HBL card".
    static let cardTrail = set(["card", "credit", "debit", "karte", "kreditkarte", "بطاقة", "البطاقة"])
    static let articles = set(["the", "a", "an", "der", "die", "das", "dem", "den", "einer", "eine", "einem"])
    /// End a merchant, and are dropped when there is no cue word.
    static let verbs = set(["spent", "paid", "bought", "ausgegeben", "bezahlt", "gezahlt", "gekauft",
                            "دفعت", "صرفت", "اشتريت"])
    static let filler = set(["log", "i", "expense", "ich", "habe", "hab", "my", "the", "a", "an"])
    /// Written on the number itself: "Rs.850", "$12.99", "15€". Longest first.
    static let symbols = ["rs.", "pkr", "inr", "usd", "eur", "gbp", "aed", "sar", "rs", "₹", "₨", "$", "€", "£", "ر.س", "د.إ"]
    static let currency = Set(symbols).union(set([
        "euro", "euros", "rupee", "rupees", "rupien", "dollar", "dollars", "pound", "pounds", "riyal", "riyals",
        "dirham", "dirhams", "dhs", "dh", "ريال", "درهم", "روبية", "دولار", "يورو", "جنيه", "روپے"]))

    static func isCue(_ w: String) -> Bool { strongPlace.contains(w) || weakPlace.contains(w) || cardCue.contains(w) }

    /// Any script's digits as ASCII ("٤٣٢١" is "4321"), to compare a last 4.
    static func digits(_ s: String) -> String { s.compactMap(\.wholeNumberValue).map(String.init).joined() }

    /// Words split on spaces, with surrounding punctuation trimmed. A leading
    /// "." stays, for amounts like ".50".
    static func split(_ text: String) -> [String] {
        let leading = CharacterSet(charactersIn: "\"'(“‘«")
        let trailing = CharacterSet(charactersIn: ".,!?;:؟،\"')”’»")
        return text.split(whereSeparator: \.isWhitespace).compactMap { raw in
            var w = String(raw)
            while let c = w.unicodeScalars.first, leading.contains(c) { w.unicodeScalars.removeFirst() }
            while let c = w.unicodeScalars.last, trailing.contains(c) { w.unicodeScalars.removeLast() }
            return w.isEmpty ? nil : w
        }
    }
}

private struct Reader {
    let words: [String], folded: [String]
    let cards: [(card: ExpenseSentence.Card, name: [String])]
    var used: [Bool]
    var payment: ExpenseSentence.Payment?

    init(text: String, cards: [ExpenseSentence.Card]) {
        self.cards = cards.map { ($0, Words.split($0.name).map(Words.fold)) }
            .filter { !$0.name.isEmpty || !$0.card.last4.isEmpty }
            .sorted { $0.name.count > $1.name.count }
        let firstNames = Set(self.cards.compactMap(\.name.first))
        // Arabic joins "with" to the next word: "بالكاش", "بـHBL", "ببطاقة".
        var words: [String] = []
        for var w in Words.split(text) {
            if w.hasPrefix("بـ") || w.hasPrefix("لـ"), w.count > 2 {
                words.append(String(w.prefix(2))); w.removeFirst(2)
            } else if w.hasPrefix("ب"), w.count > 2 {
                let rest = Words.fold(String(w.dropFirst()))
                if Words.cash.contains(rest) || Words.cardFiller.contains(rest) || firstNames.contains(rest) {
                    words.append("ب"); w.removeFirst()
                }
            }
            words.append(w)
        }
        self.words = words
        folded = words.map(Words.fold)
        used = Array(repeating: false, count: words.count)
    }

    mutating func readPayment() {
        for i in words.indices where payment == nil && !used[i] {
            let w = folded[i]
            let afterArticle = i > 0 && Words.articles.contains(folded[i - 1])   // "in der Bar" is a place
            if Words.cash.contains(w), !(w == Words.fold("bar") && afterArticle) {
                payment = .cash
                used[i] = true
                if i > 0, Words.isCue(folded[i - 1]) { used[i - 1] = true }      // "in cash", "mit bar", "بالكاش"
            } else if Words.cardCue.contains(w), let (card, end) = card(after: i) {
                payment = .card(card.id)
                for k in i..<end { used[k] = true }
            }
        }
    }

    /// The card named after the cue at `i`, and the index just past it.
    private func card(after i: Int) -> (ExpenseSentence.Card, Int)? {
        var j = i + 1
        while j < words.count, j <= i + 4 {
            if let (card, length) = card(at: j) {
                var end = j + length
                while end < words.count,
                      Words.cardTrail.contains(folded[end]) || (!card.last4.isEmpty && Words.digits(folded[end]) == card.last4) {
                    end += 1
                }
                return (card, end)
            }
            guard Words.cardFiller.contains(folded[j]) else { return nil }
            j += 1
        }
        return nil
    }

    /// Its whole name, then its last 4, then its first name word when only one card has it.
    private func card(at j: Int) -> (ExpenseSentence.Card, Int)? {
        if let c = cards.first(where: { !$0.name.isEmpty && Array(folded[j...].prefix($0.name.count)) == $0.name }) {
            return (c.card, c.name.count)
        }
        let digits = Words.digits(folded[j])
        if digits.count == folded[j].count, let c = cards.first(where: { !$0.card.last4.isEmpty && Words.digits($0.card.last4) == digits }) {
            return (c.card, 1)
        }
        let byFirst = cards.filter { $0.name.first == folded[j] }
        return byFirst.count == 1 ? (byFirst[0].card, 1) : nil
    }

    mutating func readAmount(locale: Locale) -> Decimal? {
        for i in words.indices where !used[i] {
            guard let number = Self.number(in: folded[i]), let value = AmountParser.parse(number, locale: locale) else { continue }
            used[i] = true
            for k in [i - 1, i + 1] where words.indices.contains(k) && Words.currency.contains(folded[k]) { used[k] = true }
            return value
        }
        return nil
    }

    /// The word as a number, without a currency symbol written on it; `nil` if it isn't one.
    private static func number(in word: String) -> String? {
        var s = word
        for m in Words.symbols {
            if s.hasPrefix(m) { s.removeFirst(m.count) }
            if s.hasSuffix(m) { s.removeLast(m.count) }
        }
        guard s.contains(where: \.isNumber), s.allSatisfy({ $0.isNumber || ".,٫٬'".contains($0) }) else { return nil }
        return s
    }

    /// The words after the strongest place cue ("at", "bei", "في"…), marked used.
    mutating func readPlace() -> [Int]? {
        for cues in [Words.strongPlace, Words.weakPlace] {
            for i in words.indices where !used[i] && cues.contains(folded[i]) {
                var j = i + 1
                while j < words.count, Words.articles.contains(folded[j]) { j += 1 }
                var picked: [Int] = []
                while j < words.count, !used[j], !Words.isCue(folded[j]), !Words.verbs.contains(folded[j]) {
                    picked.append(j); j += 1
                }
                if !picked.isEmpty {
                    picked.forEach { used[$0] = true }
                    return picked
                }
            }
        }
        return nil
    }

    /// A category named among the words left, longest name first ("Dine out"),
    /// else the place itself when it is a category's name ("500 on groceries").
    mutating func readCategory(_ categories: [ExpenseSentence.Category], place: [Int]?) -> UUID? {
        let named = categories.map { ($0.id, Words.split($0.name).map(Self.bare)) }
            .filter { !$0.1.isEmpty }
            .sorted { $0.1.count > $1.1.count }
        let bare = folded.map(Self.bare)
        for i in words.indices where !used[i] {
            for (id, name) in named where i + name.count <= words.count
                && (i..<i + name.count).allSatisfy({ !used[$0] }) && Array(bare[i..<i + name.count]) == name {
                for k in i..<i + name.count { used[k] = true }
                return id
            }
        }
        guard let place else { return nil }
        return named.first { $0.1 == place.map { bare[$0] } }?.0
    }

    /// Folded, without the Arabic article: "الطعام" finds a category named "طعام".
    private static func bare(_ word: String) -> String {
        let f = Words.fold(word)
        return f.hasPrefix("ال") && f.count > 3 ? String(f.dropFirst(2)) : f
    }

    /// The merchant when no cue word names one: the words nothing else took.
    func leftovers() -> [Int]? {
        let rest = words.indices.filter {
            !used[$0] && !Words.isCue(folded[$0]) && !Words.verbs.contains(folded[$0])
                && !Words.filler.contains(folded[$0]) && !Words.currency.contains(folded[$0])
        }
        return rest.isEmpty ? nil : rest
    }
}
