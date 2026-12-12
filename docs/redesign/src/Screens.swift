import SwiftUI

// The other tabs, drawn around the dial. One number a screen, plain rows, black only for the instrument.

let accent = Color.dyn(0x1F6F62, 0x4ED3AE)
let warn = Color.dyn(0x9A5B00, 0xF0B45A)
let scrolled = UserDefaults.standard.bool(forKey: "end")

struct ScreenBar<T: View>: View {
    let title: String; var chevron = false
    @ViewBuilder var icons: T
    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(.system(size: 20, weight: .semibold))
            if chevron { Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Dial.faint) }
            Spacer()
            icons
        }.font(.system(size: 19, weight: .medium)).foregroundStyle(Dial.ink).frame(height: 44)
    }
}

struct BigNumber: View {
    let number: String, under: String
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text("Rs").font(.system(size: 26, weight: .semibold)).foregroundStyle(Dial.faint)
                Text(number).font(.system(size: 64, weight: .semibold)).tracking(-2).monospacedDigit().foregroundStyle(Dial.ink)
            }
            Text(under).font(.system(size: 17)).foregroundStyle(Dial.soft).padding(.top, -4)
        }
    }
}

struct Page<C: View>: View {
    @ViewBuilder let content: C
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) { content; Color.clear.frame(height: 24) }.padding(.horizontal, 20)
        }
        .defaultScrollAnchor(scrolled ? .bottom : .top)
        .background(Dial.body.ignoresSafeArea())
        .overlay(alignment: .top) { // nothing runs through the clock
            GeometryReader { g in
                LinearGradient(stops: [.init(color: Dial.body, location: 0.55), .init(color: Dial.body.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: g.safeAreaInsets.top + 18).offset(y: -g.safeAreaInsets.top)
            }.allowsHitTesting(false)
        }
    }
}

struct AppTabs: View {
    @State private var tab = UserDefaults.standard.integer(forKey: "tab")
    let ins = UserDefaults.standard.string(forKey: "ins") ?? "a"
    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { RoadHome().toolbar(.hidden, for: .navigationBar) }.tabItem { Label("Home", systemImage: "house.fill") }.tag(0)
            HistoryScreen().tabItem { Label("History", systemImage: "clock.arrow.circlepath") }.tag(1)
            CardsScreen().tabItem { Label("Bills & Cards", systemImage: "creditcard.fill") }.tag(2)
            Group { if ins == "free" { InsightsFree() } else if ins == "dial" { InsightsDial() } else { InsightsScreen() } }
                .tabItem { Label("Insights", systemImage: "chart.bar.fill") }.tag(3)
        }.tint(Color.dyn(0x0E0F11, 0x4ED3AE))
    }
}

// MARK: - History

struct HistoryScreen: View {
    let symbols = ["Groceries": "cart", "Transport": "car", "Dine out": "fork.knife", "Bills": "doc.text", "Utilities": "lightbulb", "Shopping": "bag", "Entertainment": "film", "Health": "cross.case", "Income": "laptopcomputer"]
    @State private var adding = false
    func day(_ d: Int) -> String { d == 11 ? "Today" : d == 10 ? "Yesterday" : ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"][(d + 1) % 7] + " \(d)" }
    var body: some View {
        Page {
            ScreenBar(title: "December", chevron: true) { Image(systemName: "magnifyingglass").frame(width: 44, height: 44); Button { adding = true } label: { Image(systemName: "plus").font(.system(size: 21, weight: .medium)).frame(width: 44, height: 44) }.padding(.trailing, -11) }
            ForEach((1...11).reversed(), id: \.self) { d in
                let items = Month.items[d] ?? [], spent = items.filter { !$0.income }
                HStack(alignment: .firstTextBaseline) {
                    Text(day(d)).font(.system(size: 17, weight: .bold)).foregroundStyle(Dial.ink); Spacer()
                    if spent.count > 1 { Text(n(spent.reduce(0) { $0 + $1.amount })).font(.system(size: 14)).monospacedDigit().foregroundStyle(Dial.soft) }
                }.padding(.top, d == 11 ? 12 : 22).padding(.bottom, 2)
                ForEach(Array(items.enumerated()), id: \.element.id) { i, e in
                    HStack(spacing: 0) {
                        Image(systemName: symbols[e.sub] ?? "tag").font(.system(size: 17, weight: .medium)).foregroundStyle(e.income ? accent : Dial.ink).frame(width: 24).padding(.trailing, 14)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(e.name).font(.system(size: 17, weight: .medium)).foregroundStyle(Dial.ink)
                            Text(e.income ? "Income" : e.sub + (d % 3 == 0 ? " · HBL Platinum" : " · Cash")).font(.system(size: 14)).foregroundStyle(Dial.soft)
                        }
                        Spacer(minLength: 8)
                        Text((e.income ? "+" : "") + n(e.amount)).font(.system(size: 17, weight: .medium)).monospacedDigit().foregroundStyle(e.income ? accent : Dial.ink)
                    }.frame(height: 56)
                    .overlay(alignment: .bottom) { if i < items.count - 1 { Dial.line.frame(height: 1).padding(.leading, 38) } }
                }
            }
        }
        .sheet(isPresented: $adding) { DialAdd() }
    }
}

// MARK: - Bills & Cards

struct RealCard: View {
    let top: UInt32, bottom: UInt32; var w: CGFloat = 64
    var body: some View {
        let r = w * 0.1
        RoundedRectangle(cornerRadius: r, style: .continuous)
            .fill(LinearGradient(colors: [Color(top), Color(bottom)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay { LinearGradient(stops: [.init(color: .clear, location: 0.25), .init(color: .white.opacity(0.2), location: 0.42), .init(color: .clear, location: 0.58)], startPoint: .topLeading, endPoint: .bottomTrailing).clipShape(RoundedRectangle(cornerRadius: r, style: .continuous)) }
            .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 2).fill(LinearGradient(colors: [Color(0xF1DFAE), Color(0xC39A4D)], startPoint: .top, endPoint: .bottom)).frame(width: w * 0.16, height: w * 0.125).padding(.leading, w * 0.13) }
            .overlay { RoundedRectangle(cornerRadius: r, style: .continuous).strokeBorder(LinearGradient(colors: [.white.opacity(0.5), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom), lineWidth: 0.7) }
            .frame(width: w, height: w / 1.586)
            .shadow(color: .black.opacity(0.18), radius: 3, y: 2)
    }
}

struct CardsScreen: View {
    var body: some View {
        Page {
            ScreenBar(title: "Bills & Cards") { EmptyView() }
            BigNumber(number: "102,198", under: "to pay by 31 December").padding(.top, 4)
            Head(t: "Cards", action: "Add card").padding(.top, 26).padding(.bottom, 2)
            card("HBL Platinum", "Due in 4 days", Dial.soft, "55,449", 0x5B6477, 0x1A1D25)
            card("SadaPay", "Closes on Sun 27", Dial.soft, "8,360", 0x5E8BD8, 0x1C3472)
            card("Meezan Visa", "Paid", accent, "23,180", 0xA3465E, 0x451626, line: false, done: true)
            Head(t: "Bills and income", action: "Add").padding(.top, 22)
            DueRow(day: "13", weekday: "Sun", name: "Netflix", when: "in 2 days", amount: "1,100", soon: true)
            DueRow(day: "15", weekday: "Tue", name: "House rent", when: "in 4 days", amount: "45,000")
            DueRow(day: "20", weekday: "Sun", name: "Spotify", when: "", amount: "349")
            DueRow(day: "28", weekday: "Mon", name: "iCloud+", when: "", amount: "300")
            HStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 5) { Text("1").font(.system(size: 20, weight: .semibold)); Text("Jan").font(.system(size: 14)).foregroundStyle(Dial.soft) }.frame(width: 72, alignment: .leading)
                Text("Salary").font(.system(size: 17, weight: .medium)); Spacer()
                Text("+185,000").font(.system(size: 17, weight: .medium)).monospacedDigit().foregroundStyle(accent)
            }.foregroundStyle(Dial.ink).frame(height: 45)
            HStack { Text("Subscriptions").font(.system(size: 17, weight: .medium)).foregroundStyle(Dial.ink); Text("3 for Rs1,749 a month").font(.system(size: 14)).foregroundStyle(Dial.soft); Spacer(); Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Dial.faint) }
                .frame(height: 46).overlay(alignment: .top) { Dial.line.frame(height: 1) }.padding(.top, 14)
        }
    }
    func card(_ name: String, _ status: String, _ tint: Color, _ amount: String, _ a: UInt32, _ b: UInt32, line: Bool = true, done: Bool = false) -> some View {
        HStack(spacing: 14) {
            RealCard(top: a, bottom: b)
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.system(size: 17, weight: .medium)).foregroundStyle(Dial.ink)
                HStack(spacing: 4) { if done { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }; Text(status).font(.system(size: 14, weight: done ? .medium : .regular)) }.foregroundStyle(tint)
            }
            Spacer(minLength: 8)
            Text(amount).font(.system(size: 17, weight: .medium)).monospacedDigit().foregroundStyle(done ? Dial.soft : Dial.ink)
        }.frame(height: 62).overlay(alignment: .bottom) { if line { Dial.line.frame(height: 1).padding(.leading, 78) } }
    }
}

// MARK: - Insights

enum Ins {
    static let this: [Double] = S.spend.reduce(into: []) { $0.append(($0.last ?? 0) + Double($1)) }
    static let usual: [Double] = [8000, 10200, 15500, 27500, 33000, 38800, 42500, 49000, 54200, 61800, 66500, 69000, 71500, 76000, 80500, 83000, 85800, 88600, 91000, 94000, 96800, 99000, 101200, 103800, 106000, 108300, 110600, 113000, 115200, 117800, 120083]
    static let cats: [(String, Int, Int)] = [("Dine out", 16200, 10900), ("Groceries", 15625, 14800), ("Shopping", 12850, 8200), ("Utilities", 12650, 11900), ("Transport", 8360, 10900)]
    static let months: [(String, Int, Int)] = [("Jul", 185, 142), ("Aug", 185, 201), ("Sep", 198, 132), ("Oct", 185, 119), ("Nov", 205, 110), ("Dec", 207, 76)]
}

struct UsualChart: View {
    var body: some View {
        Canvas { c, z in
            let top: CGFloat = 8, base = z.height - 24, w = z.width - 2
            func p(_ d: Int, _ v: Double) -> CGPoint { CGPoint(x: 1 + CGFloat(d - 1) / 30 * w, y: base - CGFloat(v / 122000) * (base - top)) }
            func line(_ a: [Double]) -> Path { Path { q in for (i, v) in a.enumerated() { i == 0 ? q.move(to: p(1, v)) : q.addLine(to: p(i + 1, v)) } } }
            var rule = Path(); rule.move(to: CGPoint(x: 0, y: base)); rule.addLine(to: CGPoint(x: z.width, y: base)); c.stroke(rule, with: .color(Dial.line), lineWidth: 1)
            var gap = line(Ins.this); for d in (1...11).reversed() { gap.addLine(to: p(d, Ins.usual[d - 1])) }; gap.closeSubpath()
            c.fill(gap, with: .color(Dial.ink.opacity(0.09)))
            c.stroke(line(Ins.usual), with: .color(Dial.faint), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            c.stroke(line(Ins.this), with: .color(Dial.ink), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            let e = p(11, Ins.this[10])
            c.fill(Path(ellipseIn: CGRect(x: e.x - 9, y: e.y - 9, width: 18, height: 18)), with: .color(Dial.body))
            c.fill(Path(ellipseIn: CGRect(x: e.x - 6, y: e.y - 6, width: 12, height: 12)), with: .color(accent))
            c.draw(Text("75,714").font(.system(size: 15, weight: .semibold)).foregroundStyle(Dial.ink), at: CGPoint(x: e.x - 12, y: e.y - 18), anchor: .trailing)
            let u = p(31, Ins.usual[30])
            c.draw(Text("a usual month").font(.system(size: 14)).foregroundStyle(Dial.soft), at: CGPoint(x: u.x, y: u.y + 46), anchor: .trailing)
            for (d, s) in [(1, "1"), (11, "11"), (31, "31")] {
                c.draw(Text(s).font(.system(size: 13, weight: d == 11 ? .bold : .regular)).foregroundStyle(d == 11 ? accent : Dial.soft), at: CGPoint(x: p(d, 0).x, y: base + 14), anchor: d == 1 ? .leading : d == 31 ? .trailing : .center)
            }
        }
    }
}

struct CatBars: View {
    var pro = true
    let most = 17500.0
    func note(_ spent: Int, _ usual: Int) -> String {
        let gap = spent - usual
        return abs(gap) * 10 < usual ? "about usual" : gap > 0 ? "\(n(gap)) more" : "\(n(-gap)) less"
    }
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Ins.cats, id: \.0) { c in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(c.0).font(.system(size: 17, weight: .medium))
                        if pro { Text(note(c.1, c.2)).font(.system(size: 14)).foregroundStyle(Dial.soft) }
                        Spacer(minLength: 8)
                        Text(n(c.1)).font(.system(size: 17, weight: .medium)).monospacedDigit()
                    }
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Dial.line).frame(height: 8)
                            Capsule().fill(Dial.ink).frame(width: g.size.width * Double(c.1) / most, height: 8)
                            if pro { Capsule().fill(Dial.body).frame(width: 9, height: 22).overlay { Capsule().fill(accent).frame(width: 4, height: 18) }.offset(x: g.size.width * Double(c.2) / most - 4.5) }
                        }.frame(maxHeight: .infinity)
                    }.frame(height: 8)
                }.foregroundStyle(Dial.ink).frame(height: 54)
            }
        }
    }
}

struct UsualKey: View {
    var body: some View { HStack(spacing: 6) { Capsule().fill(accent).frame(width: 4, height: 15); Text("your usual").font(.system(size: 14)).foregroundStyle(Dial.soft) } }
}

struct KeptChart: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 14) {
            ForEach(Ins.months, id: \.0) { m in
                let h = 118.0 / 207, now = m.0 == "Dec", kept = m.1 - m.2
                VStack(spacing: 6) {
                    Text("\(Int((Double(kept) / Double(m.1) * 100).rounded()))%".replacingOccurrences(of: "-", with: "−")).font(.system(size: 14, weight: now ? .bold : .medium)).monospacedDigit().foregroundStyle(now ? Dial.ink : Dial.soft)
                    VStack(spacing: 2) {
                        if kept > 0 { accent.frame(height: Double(kept) * h) }
                        Dial.ink.frame(height: Double(m.2) * h)
                    }.clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    Text(m.0).font(.system(size: 14, weight: now ? .bold : .regular)).foregroundStyle(now ? Dial.ink : Dial.soft)
                }.frame(maxWidth: .infinity)
            }
        }
    }
}

struct InsightsTail: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Head(t: "What you keep").padding(.top, 24)
            Text("63% of December's income so far").font(.system(size: 17)).foregroundStyle(Dial.soft).padding(.top, 2)
            KeptChart().padding(.top, 14)
            HStack(spacing: 16) { key(accent, "kept"); key(Dial.ink, "spent") }.padding(.top, 12)
            Head(t: "Where you spend most").padding(.top, 26)
            place("K-Electric", "1 payment", "12,650"); place("Imtiaz Super Market", "2 payments", "12,150"); place("Kolachi", "1 payment", "8,900", line: false)
        }
    }
    func key(_ c: Color, _ t: String) -> some View { HStack(spacing: 6) { RoundedRectangle(cornerRadius: 3).fill(c).frame(width: 12, height: 12); Text(t).font(.system(size: 14)).foregroundStyle(Dial.soft) } }
    func place(_ a: String, _ b: String, _ v: String, line: Bool = true) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) { Text(a).font(.system(size: 17, weight: .medium)); Text(b).font(.system(size: 14)).foregroundStyle(Dial.soft); Spacer(); Text(v).font(.system(size: 17, weight: .medium)).monospacedDigit() }
            .foregroundStyle(Dial.ink).frame(height: 48).overlay(alignment: .bottom) { if line { Dial.line.frame(height: 1) } }
    }
}

struct InsightsScreen: View {
    var body: some View {
        Page {
            ScreenBar(title: "December", chevron: true) { EmptyView() }
            BigNumber(number: "9,214", under: "more than usual by the 11th").padding(.top, 4)
            UsualChart().frame(height: 176).padding(.top, 14)
            HStack(alignment: .firstTextBaseline) { Head(t: "Where it went"); UsualKey() }.padding(.top, 22).padding(.bottom, 2)
            CatBars()
            MoreCats()
            InsightsTail()
        }
    }
}

struct MoreCats: View {
    var body: some View {
        HStack(spacing: 8) { Text("3 more").font(.system(size: 17, weight: .medium)); Spacer(); Text("10,029").font(.system(size: 17, weight: .medium)).monospacedDigit(); Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Dial.faint) }
            .foregroundStyle(Dial.ink).frame(height: 46).overlay(alignment: .top) { Dial.line.frame(height: 1) }.padding(.top, 6)
    }
}

struct InsightsFree: View {
    var body: some View {
        Page {
            ScreenBar(title: "December", chevron: true) { EmptyView() }
            BigNumber(number: "75,714", under: "spent so far").padding(.top, 4)
            Head(t: "Where it went").padding(.top, 26).padding(.bottom, 2)
            CatBars(pro: false)
            MoreCats()
            VStack(alignment: .leading, spacing: 8) {
                Text("Is that more than usual?").font(.system(size: 22, weight: .bold)).foregroundStyle(.white)
                Text("Pro compares each month with your last three, and shows what you keep of your income.").font(.system(size: 16)).foregroundStyle(.white.opacity(0.72)).fixedSize(horizontal: false, vertical: true)
                Text("Get Pro").font(.system(size: 17, weight: .semibold)).foregroundStyle(Color(0x0E0F11)).frame(maxWidth: .infinity).frame(height: 50).background(.white, in: Capsule()).padding(.top, 8)
            }.padding(20).background(LinearGradient(colors: [Dial.discTop, Dial.discBottom], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 28, style: .continuous)).padding(.top, 24)
        }
    }
}

/// The other idea: the dial again, with a year of months on its rim.
struct YearGauge: View {
    @Binding var m: Int
    let R: CGFloat = 296, sweep = 37.0
    static let names = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
    static let spent = [98, 112, 121, 104, 117, 126, 142, 201, 132, 119, 110, 76]
    func ang(_ i: Int) -> Double { -sweep + 2 * sweep * (Double(i) + 0.5) / 12 }
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .top) {
                ForEach(0..<12, id: \.self) { i in
                    VStack(spacing: 5) {
                        Text(i == m ? Self.names[i] : String(Self.names[i].prefix(1))).font(.system(size: i == m ? 14 : 12, weight: i == m ? .bold : .medium)).fixedSize().foregroundStyle(i == m ? Dial.needle : .white.opacity(0.6)).frame(height: 16)
                        Capsule().fill(i == m ? Dial.needle : .white.opacity(i < m ? 0.9 : 0.5)).frame(width: 12, height: 10 + 46 * CGFloat(Self.spent[i]) / 201)
                    }
                    .frame(width: 24, height: 84, alignment: .top)
                    .rotationEffect(.degrees(ang(i)), anchor: UnitPoint(x: 0.5, y: (R + 30) / 84))
                    .position(x: w / 2, y: 42)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { g in
                let a = atan2(g.location.x - w / 2, R + 30 - g.location.y) * 180 / .pi
                let i = min(11, max(0, Int((a + sweep) / (2 * sweep) * 12)))
                if i != m { withAnimation(.snappy(duration: 0.22)) { m = i } }
            })
        }.sensoryFeedback(.selection, trigger: m)
    }
}

struct InsightsDial: View {
    @State private var m = 11
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                ScreenBar(title: "December", chevron: true) { EmptyView() }
                HStack(alignment: .firstTextBaseline) { Head(t: "Where it went"); UsualKey() }.padding(.top, 8).padding(.bottom, 2)
                CatBars()
                InsightsTail()
                Color.clear.frame(height: 300)
            }.padding(.horizontal, 20)
        }
        .background(Dial.body.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            ZStack(alignment: .top) {
                DomeFill(r: 330).frame(height: 420).ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 3) { Text("Rs").font(.system(size: 26, weight: .semibold)).foregroundStyle(.white.opacity(0.55)); Text(m == 11 ? "75,714" : n(YearGauge.spent[m] * 1000 + 240)).font(.system(size: 64, weight: .semibold)).tracking(-2).monospacedDigit().foregroundStyle(.white) }
                    Text(m == 11 ? "9,214 more than usual" : "spent in \(YearGauge.names[m])").font(.system(size: 16)).foregroundStyle(.white.opacity(0.7)).padding(.top, -3)
                }.padding(.top, 106)
                HStack {
                    Figure(label: "Income", value: "+Rs207,000")
                    VStack(alignment: .trailing, spacing: 3) { Text("Kept").font(.system(size: 13)).foregroundStyle(.white.opacity(0.66)); Text("Rs131,286").font(.system(size: 18, weight: .semibold)).monospacedDigit().foregroundStyle(Dial.needle) }.frame(maxWidth: .infinity, alignment: .trailing)
                }.padding(.horizontal, 22).padding(.top, 214)
                YearGauge(m: $m).frame(height: 100).padding(.top, 6)
            }.frame(height: 285, alignment: .top)
        }
    }
}

// MARK: - Settings

struct SettingsScreen: View {
    @State private var lock = true
    @State private var alerts = true
    var body: some View {
        Page {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SpendWise Pro").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                    Text("Active").font(.system(size: 15)).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                Text("Manage").font(.system(size: 16, weight: .semibold)).foregroundStyle(Color(0x0E0F11)).padding(.horizontal, 18).frame(height: 40).background(.white, in: Capsule())
            }.padding(.horizontal, 20).frame(height: 88)
            .background(LinearGradient(colors: [Dial.discTop, Dial.discBottom], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 28, style: .continuous)).padding(.top, 8)
            group("Preferences")
            row("Currency", "PKR"); row("Default payment", "HBL Platinum"); row("Appearance", "System"); toggle("Require Face ID", $lock)
            group("Reminders")
            row("Log my spending", "Daily"); toggle("Card due dates", $alerts); row("Remind me", "3 days and 1 day before", last: true)
            group("Shortcuts")
            row("Widgets"); row("Back Tap & Action Button", last: true)
            group("Your data")
            row("iCloud sync", "On", chev: false); row("Export"); row("Delete all data", chev: false, tint: Color.dyn(0xB3261E, 0xFF7B6E), last: true)
            group("About")
            row("Contact us"); row("Rate SpendWise"); row("Privacy policy"); row("Terms of use", last: true)
        }
        .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
    }
    func group(_ t: String) -> some View { Head(t: t).padding(.top, 26).padding(.bottom, 2) }
    func row(_ t: String, _ v: String = "", chev: Bool = true, tint: Color = Dial.ink, last: Bool = false) -> some View {
        HStack(spacing: 8) {
            Text(t).font(.system(size: 17, weight: .medium)).foregroundStyle(tint); Spacer(minLength: 8)
            Text(v).font(.system(size: 17)).foregroundStyle(Dial.soft).lineLimit(1)
            if chev { Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Dial.faint) }
        }.frame(height: 50).overlay(alignment: .bottom) { if !last { Dial.line.frame(height: 1) } }
    }
    func toggle(_ t: String, _ b: Binding<Bool>) -> some View {
        Toggle(isOn: b) { Text(t).font(.system(size: 17, weight: .medium)).foregroundStyle(Dial.ink) }.tint(Color(0x1F8A75)).frame(height: 50).overlay(alignment: .bottom) { Dial.line.frame(height: 1) }
    }
}

struct SettingsPush: View { // opened the way Home's gear opens it
    @State private var path = [1]
    var body: some View {
        TabView { NavigationStack(path: $path) { Dial.body.navigationDestination(for: Int.self) { _ in SettingsScreen() } }.tabItem { Label("Home", systemImage: "house.fill") }
            Text("").tabItem { Label("History", systemImage: "clock.arrow.circlepath") }; Text("").tabItem { Label("Bills & Cards", systemImage: "creditcard.fill") }; Text("").tabItem { Label("Insights", systemImage: "chart.bar.fill") }
        }.tint(Color.dyn(0x0E0F11, 0x4ED3AE))
    }
}
