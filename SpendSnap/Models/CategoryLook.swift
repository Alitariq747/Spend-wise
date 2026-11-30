//
//  CategoryLook.swift
//  SpendSnap
//
//  A category's or goal's SF Symbol and tone (D40). Foundation only: the
//  widget shares this file, and the tone's colours live in the app's tokens.
//

import Foundation

/// The eight category tones (D38). Stored in `toneRaw`; the raw values are permanent.
enum CategoryTone: String, CaseIterable {
    case sand, sage, cocoa, mist, lilac, butter, rose, stone

    /// The colour written beside a picked tone, for 2.3 devices. One of 2.3's
    /// picker colours, so `CategoryLook.tone(forHex:)` gives this tone back.
    var legacyHex: String {
        switch self {
        case .sand: "F59E0B"
        case .sage: "22C55E"
        case .cocoa: "F97316"
        case .mist: "3B82F6"
        case .lilac: "8B5CF6"
        case .butter: "FDE047"
        case .rose: "EF4444"
        case .stone: "9CA3AF"
        }
    }
}

/// What a row with no stored symbol or tone shows. Worked out when shown and
/// never saved, so rows synced from a 2.3 device get it too, and a pick wins.
enum CategoryLook {
    static let fallbackSymbol = "tag"

    /// The nearest symbol for an emoji from 2.3's picker or the `Category` defaults.
    static func symbol(forEmoji emoji: String) -> String? {
        symbolsByEmoji[stripped(emoji)]
    }

    /// The nearest tone for one of 2.3's 20 picker colours or the `Category` defaults.
    static func tone(forHex hex: String) -> CategoryTone? {
        let key = hex.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "#", with: "").uppercased()
        return tonesByHex[key]
    }

    /// The 2.3 "Other" row has no `systemKey`; seeded defaults (6.4) do.
    static func seeded(_ systemKey: String) -> (symbol: String, tone: CategoryTone)? {
        if systemKey == "other" { return ("square.grid.2x2", .stone) }
        guard let category = Category(rawValue: systemKey) else { return nil }
        return (category.symbolName, category.tone)
    }

    /// The emoji written beside a picked symbol, for 2.3 devices: the first one
    /// the table maps to it, so a 2.4 device reading it back shows that symbol.
    static func emoji(forSymbol symbol: String) -> String {
        symbolGroups.first { $0.0 == symbol }?.1.first.map(String.init) ?? "🏷️"
    }

    /// Emoji are compared without the variation selector, so "☕" and "☕️" match.
    private static func stripped(_ emoji: String) -> String {
        String(emoji.unicodeScalars.filter { $0.value != 0xFE0F })
    }

    // Every symbol here is in SF Symbols 5 (iOS 17).
    private static let symbolGroups: [(String, String)] = [
        ("fork.knife", "🍽️🍕🍔🌮🥗🍜🍣"), ("carrot", "🍎🥑🥦"), ("basket", "🍞"),
        ("cup.and.saucer", "☕️"), ("wineglass", "🍺"), ("cart", "🛒"),
        ("lightbulb", "💡"), ("drop", "💧"), ("flame", "🔥"), ("wifi", "📶"),
        ("doc.text", "🧾"), ("house", "🏠"), ("bolt", "🔌"), ("bed.double", "🛏️🏨"),
        ("bathtub", "🛁"), ("car", "🚗🚕"), ("fuelpump", "⛽️"), ("bus", "🚌"),
        ("tram", "🚆"), ("airplane", "✈️"), ("bicycle", "🚲🚴‍♂️"), ("scooter", "🛵"),
        ("bag", "🛍️👜"), ("tshirt", "👕👗"), ("shoe", "👟"), ("backpack", "🎒"),
        ("pills", "💊"), ("cross.case", "🏥"), ("figure.run", "🏃‍♂️"),
        ("figure.mind.and.body", "🧘‍♀️"), ("stethoscope", "🩺"), ("tv", "📺"),
        ("headphones", "🎧"), ("iphone", "📱"), ("laptopcomputer", "💻"),
        ("gamecontroller", "🎮"), ("film", "🎬"), ("banknote", "💰💵🪙"),
        ("creditcard", "💳"), ("building.columns", "🏦"),
        ("chart.line.uptrend.xyaxis", "📈"), ("suitcase", "🧳"),
        ("beach.umbrella", "🏖️"), ("map", "🗺️"), ("mountain.2", "🏔️"),
        ("ticket", "🎡"), ("gift", "🎁💐"), ("birthday.cake", "🎂"),
        ("party.popper", "🎉🥳"), ("stroller", "👶🍼"), ("teddybear", "🧸"),
        ("pawprint", "🐾"), ("dog", "🐶"), ("cat", "🐱"), ("book", "📚"),
        ("pencil", "📝"), ("briefcase", "💼"), ("folder", "🗂️📁"),
        ("graduationcap", "🎓"), ("heart", "🤝❤️"), ("sparkles", "✨"),
        ("pin", "📌"), ("bookmark", "🔖"), ("brain", "🧠"),
    ]

    private static let symbolsByEmoji: [String: String] = {
        var map: [String: String] = [:]
        for (symbol, emoji) in symbolGroups {
            for character in emoji { map[stripped(String(character))] = symbol }
        }
        return map
    }()

    private static let toneGroups: [(CategoryTone, [String])] = [
        (.rose, ["EF4444", "EC4899", "F43F5E"]),
        (.cocoa, ["F97316"]),
        (.sand, ["F59E0B"]),
        (.butter, ["FDE047", "EAB308"]),
        (.sage, ["84CC16", "22C55E", "10B981", "14B8A6", "2DD4BF"]),
        (.mist, ["06B6D4", "0EA5E9", "3B82F6"]),
        (.lilac, ["6366F1", "8B5CF6", "A855F7", "D946EF", "4F46E5"]),
        (.stone, ["9CA3AF", "6B7280", "CCCCCC"]),
    ]

    private static let tonesByHex: [String: CategoryTone] = {
        var map: [String: CategoryTone] = [:]
        for (tone, hexes) in toneGroups { hexes.forEach { map[$0] = tone } }
        return map
    }()
}

extension CategoryEntity {
    /// Stored symbol, then the seeded default's, then the one for its emoji, then `tag`.
    var displaySymbol: String {
        symbolName ?? CategoryLook.seeded(systemKey)?.symbol
            ?? CategoryLook.symbol(forEmoji: emoji) ?? CategoryLook.fallbackSymbol
    }

    /// Stored tone (Stone if from a newer version), then the seeded default's,
    /// then the one for its colour, then Stone.
    var displayTone: CategoryTone {
        if let toneRaw { return CategoryTone(rawValue: toneRaw) ?? .stone }
        return CategoryLook.seeded(systemKey)?.tone
            ?? CategoryLook.tone(forHex: colorHex) ?? .stone
    }
}
