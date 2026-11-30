//
//  SymbolPicker.swift
//  SpendSnap
//

import SwiftUI

/// The eight tones, then a grid of symbols (D40), inline in a sheet the way
/// Reminders picks a list's colour and icon. Categories use it, and goals (7.3).
struct SymbolPicker: View {
    @Binding var symbol: String
    @Binding var tone: CategoryTone

    /// Grouped by theme: food, home and bills, transport, shopping, health,
    /// fun, money, travel, family, work, other. All in SF Symbols 5 (iOS 17).
    /// Each has its own spoken name: SF Symbols' labels read raw names
    /// ("cup.and.saucer") or the wrong thing ("Airplane Mode") for many.
    static let symbols: [(name: String, label: LocalizedStringResource)] = [
        ("fork.knife", "Fork and knife"), ("cart", "Shopping cart"), ("carrot", "Carrot"),
        ("cup.and.saucer", "Cup"), ("wineglass", "Wine glass"), ("birthday.cake", "Cake"), ("basket", "Basket"),
        ("house", "House"), ("lightbulb", "Light bulb"), ("bolt", "Lightning bolt"), ("drop", "Water drop"),
        ("flame", "Flame"), ("wifi", "Wi-Fi"), ("phone", "Telephone"), ("doc.text", "Document"),
        ("wrench.and.screwdriver", "Tools"), ("sofa", "Sofa"),
        ("car", "Car"), ("fuelpump", "Fuel pump"), ("bus", "Bus"), ("tram", "Train"),
        ("airplane", "Airplane"), ("bicycle", "Bicycle"), ("parkingsign", "Parking"), ("scooter", "Scooter"),
        ("bag", "Shopping bag"), ("tshirt", "T-shirt"), ("shoe", "Shoe"), ("gift", "Gift"),
        ("stethoscope", "Stethoscope"), ("pills", "Pills"), ("cross.case", "First aid kit"),
        ("heart", "Heart"), ("figure.run", "Runner"), ("dumbbell", "Dumbbell"),
        ("film", "Film"), ("tv", "TV"), ("gamecontroller", "Game controller"), ("headphones", "Headphones"),
        ("music.note", "Music"), ("ticket", "Ticket"), ("book", "Book"),
        ("banknote", "Banknote"), ("creditcard", "Credit card"), ("building.columns", "Bank"),
        ("chart.line.uptrend.xyaxis", "Rising chart"), ("chart.pie", "Pie chart"), ("percent", "Percent"),
        ("suitcase", "Suitcase"), ("beach.umbrella", "Beach umbrella"), ("map", "Map"),
        ("mountain.2", "Mountains"), ("bed.double", "Bed"),
        ("stroller", "Stroller"), ("teddybear", "Teddy bear"), ("pawprint", "Paw print"),
        ("graduationcap", "Graduation cap"), ("figure.2.and.child.holdinghands", "Family"),
        ("briefcase", "Briefcase"), ("laptopcomputer", "Laptop"), ("iphone", "Mobile phone"), ("pencil", "Pencil"),
        ("scissors", "Scissors"), ("tag", "Tag"), ("folder", "Folder"), ("square.grid.2x2", "Grid"),
        ("sparkles", "Sparkles"),
    ]

    private let columns = [GridItem(.adaptive(minimum: Space.touchTarget + Space.s8), spacing: Space.s8)]

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s20) {
            LazyVGrid(columns: columns, spacing: Space.s8) {
                ForEach(CategoryTone.allCases, id: \.self) { option in
                    Button { tone = option } label: {
                        Circle()
                            .fill(option.pair.ink)
                            .frame(width: 28, height: 28)
                            .padding(4)
                            .overlay(Circle().strokeBorder(option == tone ? option.pair.ink : .clear, lineWidth: 2))
                            .frame(width: Space.touchTarget, height: Space.touchTarget)
                            .contentShape(Circle())
                    }
                    .accessibilityLabel(option.name)
                    .accessibilityAddTraits(option == tone ? .isSelected : [])
                }
            }
            LazyVGrid(columns: columns, spacing: Space.s8) {
                ForEach(Self.symbols, id: \.name) { option in
                    let selected = option.name == symbol
                    Button { symbol = option.name } label: {
                        Image(systemName: option.name)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(selected ? Color.canvas : Color.inkSecondary)
                            .frame(width: Space.touchTarget + Space.s4, height: Space.touchTarget + Space.s4)
                            .background(selected ? tone.pair.ink : Color.sunken, in: .controlRect)
                    }
                    .accessibilityLabel(Text(option.label))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: symbol)
        .sensoryFeedback(.selection, trigger: tone)
    }
}

extension CategoryTone {
    /// Spoken name of the tone.
    var name: String {
        switch self {
        case .sand: String(localized: "Sand", comment: "Category colour tone")
        case .sage: String(localized: "Sage", comment: "Category colour tone")
        case .cocoa: String(localized: "Cocoa", comment: "Category colour tone")
        case .mist: String(localized: "Mist", comment: "Category colour tone")
        case .lilac: String(localized: "Lilac", comment: "Category colour tone")
        case .butter: String(localized: "Butter", comment: "Category colour tone")
        case .rose: String(localized: "Rose", comment: "Category colour tone")
        case .stone: String(localized: "Stone", comment: "Category colour tone")
        }
    }
}
