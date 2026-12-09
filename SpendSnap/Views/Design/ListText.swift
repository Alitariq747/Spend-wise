//
//  ListText.swift
//  SpendSnap
//
//  Separators a translator can change (11.3). `spoken` joins the parts of one
//  VoiceOver label with the language's comma: ", " in English and German,
//  "، " in Arabic (Foundation's list format only has "and" and "or" lists).
//  `shown` joins short facts on screen with " · ", which Arabic may swap,
//  since "·" looks like the Arabic zero "٠" beside Arabic digits.
//

import SwiftUI

enum ListText {
    static var comma: String {
        String(localized: "spoken.separator", defaultValue: ", ",
               comment: "Joins the parts of a VoiceOver label, such as: Groceries, Rs1,500, Today. Arabic uses its own comma.")
    }

    static var dot: String {
        String(localized: "shown.separator", defaultValue: " · ",
               comment: "Joins short facts on screen, such as Groceries · Cash or Monthly · Next 5 Dec. In Arabic, · looks like the zero ٠, so use another mark.")
    }

    static func spoken(_ parts: [String]) -> String {
        parts.joined(separator: comma)
    }

    static func spoken(_ parts: [Text]) -> Text {
        guard let first = parts.first else { return Text(verbatim: "") }
        return parts.dropFirst().reduce(first) { $0 + Text(verbatim: comma) + $1 }
    }

    /// Starts with a right-to-left mark in right-to-left languages, so a line whose
    /// first part is Latin ("Groceries، نقدًا") still reads from the right (11.4c).
    static func shown(_ parts: [String]) -> String {
        let line = parts.joined(separator: dot)
        return Locale.current.language.characterDirection == .rightToLeft ? "\u{200F}" + line : line
    }
}
