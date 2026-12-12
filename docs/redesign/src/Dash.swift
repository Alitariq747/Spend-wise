import SwiftUI

let newUser = UserDefaults.standard.bool(forKey: "new")

/// The dial as a gauge. Outside: the month, a tick a day, bills as dots on their day. Inside: the budget used.
/// Both run on the same scale, so the white arc passing the green tick means spending is ahead of the month.
struct MonthGauge: View {
    var sweep = 100.0, R: CGFloat = 148
    var today = 11, days = 31, used = 75714.0 / 120000
    var bills: [Int] = [13, 15]
    var body: some View {
        Canvas { c, z in
            let o = CGPoint(x: z.width / 2, y: R + 30)
            func ang(_ f: Double) -> Double { (-sweep + 2 * sweep * f) * .pi / 180 }
            func pt(_ a: Double, _ r: CGFloat) -> CGPoint { CGPoint(x: o.x + sin(a) * r, y: o.y - cos(a) * r) }
            func arc(_ f0: Double, _ f1: Double, _ r: CGFloat) -> Path {
                Path { $0.addArc(center: o, radius: r, startAngle: .radians(ang(f0) - .pi/2), endAngle: .radians(ang(f1) - .pi/2), clockwise: false) }
            }
            // budget
            c.stroke(arc(0, 1, R - 20), with: .color(.white.opacity(0.13)), style: StrokeStyle(lineWidth: 13, lineCap: .round))
            c.stroke(arc(0, used, R - 20), with: .color(.white), style: StrokeStyle(lineWidth: 13, lineCap: .round))
            // month
            for d in 1...days {
                let a = ang((Double(d) - 0.5) / Double(days)), now = d == today
                var p = Path(); p.move(to: pt(a, now ? R - 30 : R)); p.addLine(to: pt(a, now ? R + 12 : R + 8))
                c.stroke(p, with: .color(now ? Dial.needle : d < today ? .white : .white.opacity(0.28)), style: StrokeStyle(lineWidth: now ? 4 : 2.5, lineCap: .round))
                if bills.contains(d) { let q = pt(a, R + 18); c.fill(Path(ellipseIn: CGRect(x: q.x - 4, y: q.y - 4, width: 8, height: 8)), with: .color(.white)) }
            }
            func num(_ s: String, _ p: CGPoint, _ col: Color, _ w: Font.Weight) { c.draw(Text(s).font(.system(size: 13, weight: w)).foregroundStyle(col), at: p) }
            num("\(today)", pt(ang((Double(today) - 0.5) / Double(days)), R + 24), Dial.needle, .bold)
            if sweep < 60 { num("1", pt(ang(-0.035), R + 3), .white.opacity(0.65), .medium)
            num("\(days)", pt(ang(1.035), R + 3), .white.opacity(0.65), .medium) }
        }
    }
}

struct Sag: Shape {
    var d: CGFloat = 26
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: .zero); p.addLine(to: CGPoint(x: r.maxX, y: 0)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - d))
            p.addQuadCurve(to: CGPoint(x: 0, y: r.maxY - d), control: CGPoint(x: r.midX, y: r.maxY + d)); p.closeSubpath()
        }
    }
}

struct Figure: View {
    let label: String, value: String; var tint: Color = .white
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.system(size: 13)).foregroundStyle(.white.opacity(0.66))
            Text(value).font(.system(size: 18, weight: .semibold)).monospacedDigit().foregroundStyle(tint).lineLimit(1).minimumScaleFactor(0.8)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CardMini: View { var body: some View { RoundedRectangle(cornerRadius: 3.5).fill(LinearGradient(colors: [Color(0x5B6477), Color(0x1A1D25)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 24, height: 16) } }

struct DueRow: View {
    let day: String, weekday: String, name: String, when: String, amount: String; var card = false, soon = false, line = true
    var body: some View {
        HStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(day).font(.system(size: 20, weight: .semibold)).monospacedDigit()
                Text(weekday).font(.system(size: 14)).foregroundStyle(Dial.soft)
            }.frame(width: 72, alignment: .leading)
            HStack(spacing: 8) {
                if card { CardMini() }
                Text(name).font(.system(size: 17, weight: .medium))
                Text(when).font(.system(size: 14)).foregroundStyle(soon ? Color.dyn(0x9A5B00, 0xF0B45A) : Dial.soft)
            }
            Spacer(minLength: 8)
            Text(amount).font(.system(size: 17, weight: .medium)).monospacedDigit()
        }
        .foregroundStyle(Dial.ink).frame(height: 45)
        .overlay(alignment: .bottom) { if line { Dial.line.frame(height: 1).padding(.leading, 72) } }
    }
}

struct GoalBit: View {
    let name: String, pct: Int, of: String
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .firstTextBaseline) { Text(name).font(.system(size: 16, weight: .medium)); Spacer(); Text("\(pct)%").font(.system(size: 16, weight: .semibold)).monospacedDigit() }
            GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(Dial.line); Capsule().fill(Color.dyn(0x1F6F62, 0x4ED3AE)).frame(width: g.size.width * CGFloat(pct) / 100) } }.frame(height: 7)
            Text(of).font(.system(size: 14)).foregroundStyle(Dial.soft)
        }.foregroundStyle(Dial.ink)
    }
}

struct Head: View {
    let t: String; var action: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(t).font(.system(size: 20, weight: .bold)).foregroundStyle(Dial.ink); Spacer()
            if let action { Text(action).font(.system(size: 15, weight: .medium)).foregroundStyle(Color.dyn(0x1F6F62, 0x4ED3AE)) }
        }
    }
}

struct Topics: View { // the plain rows under the gauge
    let amber = Color.dyn(0x9A5B00, 0xF0B45A), link = Color.dyn(0x1F6F62, 0x4ED3AE)
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if newUser {
                Head(t: "Latest", action: "See all")
                latest("Shell", "Transport", "3,400"); latest("Espresso", "Dine out", "780"); latest("Kolachi", "Dine out", "8,900", line: false)
                Head(t: "Add to Home").padding(.top, 18)
                start("Bills and cards", "See what's due next"); start("Income", "See what you keep"); start("A goal", "Save toward something", line: false)
            } else {
                Head(t: "Coming up", action: "See all")
                DueRow(day: "13", weekday: "Sun", name: "Netflix", when: "in 2 days", amount: "1,100", soon: true)
                DueRow(day: "15", weekday: "Tue", name: "HBL Platinum", when: "in 4 days", amount: "55,449", card: true)
                DueRow(day: "15", weekday: "Tue", name: "House rent", when: "in 4 days", amount: "45,000", line: false)
                Head(t: "Goals", action: "New goal").padding(.top, 16)
                HStack(alignment: .top, spacing: 24) { GoalBit(name: "Umrah", pct: 39, of: "Rs235,000 saved"); GoalBit(name: "Emergency fund", pct: 63, of: "Rs190,000 saved") }.padding(.top, 10)
                HStack { Text("Categories").font(.system(size: 17, weight: .medium)).foregroundStyle(Dial.ink); Text("2 nearly used up").font(.system(size: 14)).foregroundStyle(amber); Spacer(); Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Dial.faint) }
                    .frame(height: 46).overlay(alignment: .top) { Dial.line.frame(height: 1) }.padding(.top, 16)
            }
        }
    }
    func latest(_ a: String, _ b: String, _ c: String, line: Bool = true) -> some View {
        HStack(alignment: .firstTextBaseline) { Text(a).font(.system(size: 17, weight: .medium)); Text(b).font(.system(size: 14)).foregroundStyle(Dial.soft); Spacer(); Text(c).font(.system(size: 17, weight: .medium)).monospacedDigit() }
            .foregroundStyle(Dial.ink).frame(height: 45).overlay(alignment: .bottom) { if line { Dial.line.frame(height: 1) } }
    }
    func start(_ t: String, _ d: String, line: Bool = true) -> some View {
        HStack(alignment: .firstTextBaseline) { Text(t).font(.system(size: 17, weight: .medium)).foregroundStyle(link); Spacer(); Text(d).font(.system(size: 14)).foregroundStyle(Dial.soft) }
            .frame(height: 45).overlay(alignment: .bottom) { if line { Dial.line.frame(height: 1) } }
    }
}

struct TopBar: View {
    var body: some View {
        HStack(spacing: 6) {
            Text("December").font(.system(size: 20, weight: .semibold))
            Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Dial.faint)
            Spacer()
            Image(systemName: "eye").frame(width: 44, height: 44); NavigationLink { SettingsScreen() } label: { Image(systemName: "gearshape").frame(width: 44, height: 44) }.padding(.trailing, -11)
        }.font(.system(size: 19, weight: .medium)).foregroundStyle(Dial.ink)
    }
}

struct DashHome: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                TopBar().padding(.horizontal, 20)
                dome
                Topics().padding(.horizontal, 20).padding(.top, 16)
                Color.clear.frame(height: 40)
            }
        }
        .background(Dial.body.ignoresSafeArea())
    }
    var dome: some View {
        ZStack(alignment: .top) {
            DomeFill(r: 330, shadow: false).frame(height: 278)
            MonthGauge(sweep: 37, R: 296, bills: newUser ? [] : [13, 15]).frame(height: 160).padding(.top, 6)
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("Rs").font(.system(size: 27, weight: .semibold)).foregroundStyle(.white.opacity(0.55))
                    Text("44,286").font(.system(size: 68, weight: .semibold)).tracking(-2.2).monospacedDigit().foregroundStyle(.white)
                }
                Text("left of Rs120,000").font(.system(size: 17)).foregroundStyle(.white.opacity(0.72)).padding(.top, -4)
            }.padding(.top, 90)
            HStack(spacing: 0) {
                if !newUser { Figure(label: "Income", value: "+Rs207,000", tint: Dial.needle); rule }
                Figure(label: "Spent", value: "Rs75,714").padding(.leading, newUser ? 0 : 14)
                rule
                Figure(label: "Left a day", value: "Rs2,108").padding(.leading, 14)
            }.frame(height: 46).padding(.horizontal, 20).padding(.top, 214)
        }.frame(height: 278, alignment: .top).clipped(antialiased: true).padding(.top, 6)
    }
    var rule: some View { Color.white.opacity(0.18).frame(width: 1, height: 34) }
}

/// Where categories live now: one tap from Home, every one at a glance.
struct CatsScreen: View {
    let rows: [(String, Int, Int?)] = [("Dine out", 16200, 18000), ("Shopping", 12850, 15000), ("Groceries", 15625, 30000), ("Transport", 8360, 16000), ("Entertainment", 2380, 8000), ("Bills", 4999, 25000), ("Utilities", 12650, nil), ("Health", 2650, nil)]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(rows, id: \.0) { r in
                        let f = r.2.map { Double(r.1) / Double($0) }, close = (f ?? 0) >= 0.85
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(r.0).font(.system(size: 18, weight: .medium))
                                Spacer()
                                if let b = r.2 { Text("\(rs(b - r.1)) left").font(.system(size: 17, weight: .medium)).foregroundStyle(close ? Color.dyn(0x9A5B00, 0xF0B45A) : Dial.ink) }
                                else { Text("\(rs(r.1)) spent").font(.system(size: 17)).foregroundStyle(Dial.soft) }
                            }.monospacedDigit()
                            if let f { GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(Dial.line); Capsule().fill(close ? Color(0xE2A23B) : Dial.ink).frame(width: g.size.width * f) } }.frame(height: 7) }
                        }.foregroundStyle(Dial.ink).padding(.vertical, 15)
                        .overlay(alignment: .bottom) { Dial.line.frame(height: 1) }
                    }
                }.padding(.horizontal, 20)
            }
            .background(Dial.body.ignoresSafeArea())
            .navigationTitle("Categories").navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button {} label: { Image(systemName: "chevron.left") } }; ToolbarItem(placement: .topBarTrailing) { Button {} label: { Image(systemName: "plus") } } }
        }.tint(Dial.ink)
    }
}

// MARK: dial at the bottom

// MARK: colour blocks, one per topic

struct BlocksHome: View {
    let green = Color(0x0B4F45), gold = Color(0xF2B632), ink = Color(0x101114)
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text("December").font(.system(size: 20, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Stack.soft)
                    Spacer()
                    Image(systemName: "eye").frame(width: 44, height: 44); Image(systemName: "gearshape").frame(width: 44, height: 44).padding(.trailing, -11)
                }.font(.system(size: 19, weight: .medium))
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("Rs").font(.system(size: 36, weight: .heavy).width(.condensed)).foregroundStyle(Stack.soft).fixedSize()
                    Text("44,286").font(.system(size: 112, weight: .heavy).width(.condensed)).tracking(-2).monospacedDigit().fixedSize()
                }.frame(height: 104).padding(.top, 8)
                Text("left, about Rs2,108 a day").font(.system(size: 18, weight: .medium)).foregroundStyle(Stack.soft).padding(.top, 10).padding(.bottom, 14)
            }.padding(.horizontal, 20).foregroundStyle(Stack.ink).background(Stack.paper)
            HStack { big("Income", "207,000"); Spacer(); big("Spent", "75,714") }
                .foregroundStyle(.white).padding(.horizontal, 20).frame(height: 84).background(green)
            VStack(alignment: .leading, spacing: 0) {
                Text("Coming up").font(.system(size: 16, weight: .medium)).padding(.bottom, 4)
                due("13", "Netflix", "1,100"); due("15", "HBL Platinum", "55,449"); due("15", "House rent", "45,000")
            }.foregroundStyle(.black).padding(.horizontal, 20).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading).background(gold)
            VStack(alignment: .leading, spacing: 10) {
                Text("Goals").font(.system(size: 16, weight: .medium))
                goal("Umrah", 39); goal("Emergency fund", 63)
            }.foregroundStyle(.black).padding(.horizontal, 20).padding(.vertical, 12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(Color(0xF0A9BC))
            HStack(spacing: 8) { Image(systemName: "plus").font(.system(size: 20, weight: .bold)); Text("Add expense").font(.system(size: 21, weight: .semibold)); Spacer() }
                .foregroundStyle(.white).padding(.horizontal, 20).frame(height: 62).background(ink.ignoresSafeArea())
        }.background(Stack.paper.ignoresSafeArea())
    }
    func big(_ a: String, _ b: String) -> some View { VStack(alignment: .leading, spacing: 0) { Text(a).font(.system(size: 16, weight: .medium)); Text(b).font(.system(size: 34, weight: .heavy).width(.condensed)).monospacedDigit() } }
    func due(_ d: String, _ n: String, _ a: String) -> some View { HStack(alignment: .firstTextBaseline) { Text(d).font(.system(size: 25, weight: .heavy).width(.condensed)).frame(width: 40, alignment: .leading); Text(n).font(.system(size: 19, weight: .semibold)); Spacer(); Text(a).font(.system(size: 25, weight: .heavy).width(.condensed)).monospacedDigit() }.frame(height: 43) }
    func goal(_ n: String, _ p: Int) -> some View {
        ZStack(alignment: .leading) {
            GeometryReader { g in Rectangle().fill(.black.opacity(0.13)); Rectangle().fill(.black).frame(width: g.size.width * CGFloat(p) / 100, height: 6).frame(maxHeight: .infinity, alignment: .bottom) }
            HStack { Text(n).font(.system(size: 19, weight: .semibold)); Spacer(); Text("\(p)%").font(.system(size: 25, weight: .heavy).width(.condensed)) }.padding(.horizontal, 10)
        }.frame(height: 54)
    }
}
