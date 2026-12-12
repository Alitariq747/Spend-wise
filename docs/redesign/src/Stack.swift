import SwiftUI

/// The whole screen is the budget. White is money you still have; each band is as tall as what it cost.
enum Stack {
    static let paper = Color.dyn(0xFFFFFF, 0x000000)
    static let ink = Color.dyn(0x101114, 0xFFFFFF)
    static let soft = Color.dyn(0x6A6C72, 0x9B9DA3)
    static let tabTint = Color.white
    static let variant = UserDefaults.standard.string(forKey: "pal") ?? "d"
    static var ramp: [(Color, Color)] {
        switch variant {
        case "b": // one blue, seven depths
            [(Color(0x14213D), .white), (Color(0x1F3A6E), .white), (Color(0x2C57A0), .white), (Color(0x4B7BC8), .white), (Color(0x82A6E0), .black), (Color(0xB4CBF0), .black), (Color(0xDCE7F9), .black)]
        case "c": // heat: hottest is where most went
            [(Color(0xF0412B), .white), (Color(0xF96A2E), .black), (Color(0xFF9138), .black), (Color(0xFFB34D), .black), (Color(0xFFCE73), .black), (Color(0xFFE3A6), .black), (Color(0xFFF1D3), .black)]
        case "d": // bold mix
            [(Color(0x0B4F45), .white), (Color(0xF2B632), .black), (Color(0xE0532F), .black), (Color(0x23408F), .white), (Color(0xF0A9BC), .black), (Color(0x86C5B4), .black), (Color(0xDAD7CE), .black)]
        default: // juniper depths
            [(Color(0x0E3B34), .white), (Color(0x175549), .white), (Color(0x247363), .white), (Color(0x3F917F), .white), (Color(0x79B7A8), .black), (Color(0xADD4C9), .black), (Color(0xD7EAE4), .black)]
        }
    }
    static let rows: [(String, Int, String?)] = [("Dine out", 16200, "Rs1,800 left"), ("Groceries", 15625, nil), ("Shopping", 12850, "Rs2,150 left"), ("Utilities", 12650, nil), ("Transport", 8360, nil), ("Bills", 4999, nil), ("2 more", 5030, nil)]
}

struct StackHome: View {
    var body: some View {
        GeometryReader { geo in
            let k: CGFloat = 0.0054
            ScrollView {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 6) {
                            Text("December").font(.system(size: 20, weight: .semibold))
                            Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Stack.soft)
                            Spacer()
                            Image(systemName: "eye").frame(width: 44, height: 44)
                            Image(systemName: "gearshape").frame(width: 44, height: 44).padding(.trailing, -11)
                        }.font(.system(size: 19, weight: .medium))
                        Spacer(minLength: 0)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("Rs").font(.system(size: 36, weight: .heavy).width(.condensed)).foregroundStyle(Stack.soft).fixedSize()
                            Text("44,286").font(.system(size: 112, weight: .heavy).width(.condensed)).tracking(-2).monospacedDigit().fixedSize()
                        }.frame(height: 100).padding(.bottom, 12)
                        Text("left, about Rs2,108 a day").font(.system(size: 18, weight: .medium)).foregroundStyle(Stack.soft).padding(.bottom, 14)
                    }
                    .foregroundStyle(Stack.ink).padding(.horizontal, 20)
                    .frame(height: 222)
                    ForEach(Stack.rows.indices, id: \.self) { i in
                        let r = Stack.rows[i]
                        HStack(alignment: .firstTextBaseline) {
                            Text(r.0).font(.system(size: 21, weight: .semibold))
                            if let w = r.2 { Text(w).font(.system(size: 16, weight: .medium)) }
                            Spacer()
                            Text(n(r.1)).font(.system(size: 25, weight: .heavy).width(.condensed)).monospacedDigit()
                        }
                        .foregroundStyle(Stack.ramp[i].1)
                        .padding(.horizontal, 20).padding(.top, 9)
                        .frame(height: max(46, CGFloat(r.1) * k), alignment: .top)
                        .frame(maxWidth: .infinity)
                        .background(Stack.ramp[i].0)
                    }
                }
            }
            .background(Stack.paper.ignoresSafeArea())
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 8) { Image(systemName: "plus").font(.system(size: 20, weight: .bold)); Text("Add expense").font(.system(size: 21, weight: .semibold)); Spacer() }
                .foregroundStyle(.white).padding(.horizontal, 20).frame(height: 62).background(Color(0x101114).ignoresSafeArea())
        }
    }
}

struct StackAdd: View {
    let names: [(String, Int)] = [("Groceries", 1), ("Transport", 4), ("Shopping", 2), ("Bills", 6)]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44)
                Spacer()
                Text("Expense").font(.system(size: 17, weight: .semibold)); Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(Stack.soft)
                Spacer(); Color.clear.frame(width: 44, height: 44)
            }.padding(.horizontal, 12).padding(.top, 12)
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text("Rs").font(.system(size: 42, weight: .heavy).width(.condensed)).foregroundStyle(Stack.soft).fixedSize()
                    Text("2,450").font(.system(size: 132, weight: .heavy).width(.condensed)).tracking(-2).monospacedDigit().fixedSize()
                }.frame(height: 130)
                Text("Xander's").font(.system(size: 21, weight: .semibold)).padding(.top, 14)
                Text("Today, on HBL Platinum").font(.system(size: 17)).foregroundStyle(Stack.soft)
            }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20)
            Spacer(minLength: 0)
            ScrollView(.horizontal) {
                HStack(spacing: 20) { ForEach(names, id: \.0) { c in HStack(spacing: 7) { Rectangle().fill(Stack.ramp[c.1].0).frame(width: 14, height: 14); Text(c.0).font(.system(size: 18, weight: .medium)) } } }.padding(.horizontal, 20)
            }.scrollIndicators(.hidden).frame(height: 52)
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Dine out").font(.system(size: 21, weight: .semibold))
                    Spacer()
                    Text("Rs650 over its budget").font(.system(size: 16, weight: .medium))
                }.padding(.horizontal, 20).padding(.top, 14)
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    ForEach([["1","2","3"],["4","5","6"],["7","8","9"],[".","0","<"]], id: \.self) { r in
                        GridRow { ForEach(r, id: \.self) { k in
                            Button {} label: { Group { if k == "<" { Image(systemName: "delete.backward") } else { Text(k) } }.font(.system(size: 34, weight: .bold).width(.condensed)).frame(maxWidth: .infinity).frame(height: 67) }.buttonStyle(PressKey())
                        } }
                    }
                }.padding(.top, 6)
                Color.clear.frame(height: 10)
            }
            .foregroundStyle(Stack.ramp[0].1)
            .background(Stack.ramp[0].0)
            HStack { Text("Add to Dine out").font(.system(size: 21, weight: .semibold)); Spacer(); Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)) }
                .foregroundStyle(.white).padding(.horizontal, 20).frame(height: 70).background(Color(0x101114).ignoresSafeArea())
        }
        .background(Stack.paper.ignoresSafeArea())
    }
}
