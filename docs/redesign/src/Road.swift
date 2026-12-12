import SwiftUI

/// Home with the dial at the bottom. All 31 days are on the rim; slide a finger along it to land on any of them.
struct DayItem: Identifiable { let id = UUID(); let name, sub: String; let amount: Int; var income = false, card = false }

enum Month {
    static let today = 11, budget = 120000
    static let items: [Int: [DayItem]] = [
        1: [.init(name: "Salary", sub: "Income", amount: 185000, income: true), .init(name: "Imtiaz Super Market", sub: "Groceries", amount: 6840), .init(name: "PSO", sub: "Transport", amount: 3200)],
        2: [.init(name: "Kababjees", sub: "Dine out", amount: 1450)],
        3: [.init(name: "StormFiber", sub: "Bills", amount: 4999), .init(name: "Espresso", sub: "Dine out", amount: 890)],
        4: [.init(name: "K-Electric", sub: "Utilities", amount: 12650)],
        5: [.init(name: "Khaadi", sub: "Shopping", amount: 7250), .init(name: "Cinepax", sub: "Entertainment", amount: 2380)],
        6: [.init(name: "Freelance", sub: "Income", amount: 22000, income: true), .init(name: "Carrefour", sub: "Groceries", amount: 3475)],
        7: [.init(name: "Careem", sub: "Transport", amount: 1120)],
        8: [.init(name: "Outfitters", sub: "Shopping", amount: 5600), .init(name: "Dawaai", sub: "Health", amount: 2650)],
        9: [.init(name: "Xander's", sub: "Dine out", amount: 4180)],
        10: [.init(name: "Kolachi", sub: "Dine out", amount: 8900), .init(name: "Imtiaz Super Market", sub: "Groceries", amount: 5310), .init(name: "Careem", sub: "Transport", amount: 640)],
        11: [.init(name: "Shell", sub: "Transport", amount: 3400), .init(name: "Espresso", sub: "Dine out", amount: 780)],
        13: [.init(name: "Netflix", sub: "in 2 days", amount: 1100)],
        15: [.init(name: "HBL Platinum", sub: "in 4 days", amount: 55449, card: true), .init(name: "House rent", sub: "in 4 days", amount: 45000)]]
    static func income(by d: Int) -> Int { d < 6 ? 185000 : 207000 }
    static func spent(by d: Int) -> Int { S.spend.prefix(min(d, today)).reduce(0, +) }
    static func title(_ d: Int) -> String { d == today ? "Today" : ["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"][(d + 1) % 7] + " \(d)" }
}

struct ArcLine: Shape {
    var to: Double; let sweep: Double, R: CGFloat
    var animatableData: Double { get { to } set { to = newValue } }
    func path(in r: CGRect) -> Path {
        Path { $0.addArc(center: CGPoint(x: r.midX, y: R + 30), radius: R - 20, startAngle: .degrees(-sweep - 90), endAngle: .degrees(-sweep + 2 * sweep * to - 90), clockwise: false) }
    }
}

struct SlideGauge: View {
    @Binding var day: Int
    let sweep: Double, R: CGFloat
    func angle(_ d: Int) -> Double { -sweep + 2 * sweep * (Double(d) - 0.5) / 31 }
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .top) {
                ArcLine(to: 1, sweep: sweep, R: R).stroke(.white.opacity(0.13), style: StrokeStyle(lineWidth: 13, lineCap: .round))
                ArcLine(to: Double(Month.spent(by: day)) / Double(Month.budget), sweep: sweep, R: R).stroke(.white, style: StrokeStyle(lineWidth: 13, lineCap: .round))
                ForEach(1...31, id: \.self) { d in
                    let past = d <= Month.today
                    ZStack(alignment: .top) {
                        Capsule().fill(past ? Color.white : .white.opacity(0.28)).frame(width: 2.5, height: 9).offset(y: 22)
                        if d == 13 || d == 15 { Circle().fill(.white).frame(width: 8, height: 8).offset(y: 8) }
                        if d == Month.today && day != d { Circle().fill(Dial.needle).frame(width: 6, height: 6).offset(y: 9) }
                    }
                    .frame(width: 10, height: 60, alignment: .top)
                    .rotationEffect(.degrees(angle(d)), anchor: UnitPoint(x: 0.5, y: (R + 30) / 60))
                    .position(x: w / 2, y: 30)
                }
                // the needle
                VStack(spacing: 3) {
                    Text("\(day)").font(.system(size: 14, weight: .bold)).monospacedDigit()
                    Capsule().frame(width: 4, height: 42)
                }
                .foregroundStyle(Dial.needle).frame(width: 30, height: 64, alignment: .top)
                .rotationEffect(.degrees(angle(day)), anchor: UnitPoint(x: 0.5, y: (R + 30) / 64))
                .position(x: w / 2, y: 32)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { g in
                let a = atan2(g.location.x - w / 2, R + 30 - g.location.y) * 180 / .pi
                let d = min(31, max(1, Int(((a + sweep) / (2 * sweep)) * 31) + 1))
                if d != day { withAnimation(.snappy(duration: 0.22)) { day = d } }
            })
        }
        .sensoryFeedback(.selection, trigger: day)
    }
}

struct RoadHome: View {
    @State private var day = { let d = UserDefaults.standard.integer(forKey: "day"); return d == 0 ? Month.today : d }()
    @State private var adding = false
    var left: Int { Month.budget - Month.spent(by: day) }
    var body: some View {
        GeometryReader { geo in
            let small = geo.size.height < 620
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TopBar()
                    Group { if day == Month.today { Topics() } else { dayList } }.padding(.top, 8)
                    Color.clear.frame(height: small ? 250 : 300)
                }.padding(.horizontal, 20)
            }
            .background(Dial.body.ignoresSafeArea())
            .overlay(alignment: .bottom) { dial(small, geo.size.width) }
        }
        .sheet(isPresented: $adding) { DialAdd() }
        .onAppear { if demo { play() } }
    }
    var dayList: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(Month.title(day)).font(.system(size: 20, weight: .bold)).foregroundStyle(Dial.ink); Spacer()
                Button("Back to today") { withAnimation(.snappy) { day = Month.today } }.font(.system(size: 15, weight: .medium)).tint(Color.dyn(0x1F6F62, 0x4ED3AE))
            }
            if let items = Month.items[day] {
                ForEach(items) { i in
                    HStack(spacing: 8) {
                        if i.card { CardMini() }
                        Text(i.name).font(.system(size: 17, weight: .medium)); Text(i.sub).font(.system(size: 14)).foregroundStyle(Dial.soft)
                        Spacer()
                        Text((i.income ? "+" : "") + n(i.amount)).font(.system(size: 17, weight: .medium)).monospacedDigit().foregroundStyle(i.income ? Color.dyn(0x1F6F62, 0x4ED3AE) : Dial.ink)
                    }.foregroundStyle(Dial.ink).frame(height: 48).overlay(alignment: .bottom) { Dial.line.frame(height: 1) }
                }
            } else {
                Text(day > Month.today ? "Nothing due" : "Nothing spent").font(.system(size: 17)).foregroundStyle(Dial.soft).frame(height: 48)
            }
        }.transaction { $0.animation = nil }
    }
    func dial(_ small: Bool, _ w: CGFloat) -> some View {
        let r: CGFloat = small ? 300 : 330
        return ZStack(alignment: .top) {
            DomeFill(r: r).frame(height: 420).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("Rs").font(.system(size: small ? 22 : 26, weight: .semibold)).foregroundStyle(.white.opacity(0.55))
                    Text(n(left)).font(.system(size: small ? 52 : 64, weight: .semibold)).tracking(-2).monospacedDigit().foregroundStyle(.white).contentTransition(.numericText(value: Double(left)))
                }
                Text(day < Month.today ? "was left on \(Month.title(day))" : "left of Rs120,000").font(.system(size: 16)).foregroundStyle(.white.opacity(0.7)).padding(.top, -3).transaction { $0.animation = nil }
            }.padding(.top, small ? 82 : 92)
            HStack {
                Figure(label: "Income", value: "+" + rs(Month.income(by: day)), tint: Dial.needle)
                Button { adding = true } label: { Image(systemName: "plus").font(.system(size: 26, weight: .semibold)).foregroundStyle(Color(0x0E0F11)).frame(width: 60, height: 60).background(.white, in: Circle()) }.buttonStyle(PressKey())
                VStack(alignment: .trailing, spacing: 3) { Text("Spent").font(.system(size: 13)).foregroundStyle(.white.opacity(0.66)); Text(rs(Month.spent(by: day))).font(.system(size: 18, weight: .semibold)).monospacedDigit().foregroundStyle(.white) }.frame(maxWidth: .infinity, alignment: .trailing)
            }.padding(.horizontal, 22).padding(.top, small ? 166 : 204)
            SlideGauge(day: $day, sweep: 37, R: r - 34).frame(height: 96).padding(.top, 6)
        }.frame(height: small ? 240 : 285, alignment: .top)
    }
    func play() {
        let stops: [(Double, Int)] = [(2.6, 10), (2.9, 9), (3.2, 8), (3.5, 7), (3.8, 6), (4.1, 5), (6.0, 6), (6.15, 7), (6.3, 8), (6.45, 9), (6.6, 10), (6.75, 11), (6.95, 12), (7.15, 13), (8.4, 14), (8.6, 15), (10.6, 11)]
        for (t, d) in stops { DispatchQueue.main.asyncAfter(deadline: .now() + t) { withAnimation(.snappy(duration: 0.28)) { day = d } } }
    }
}

/// Home at an iPhone SE's size (375 x 667), without starting another simulator.
struct SmallCheck: View {
    var body: some View {
        ZStack { Color(0xC9CBD0).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack { Spacer(); Text("9:41 AM").font(.system(size: 12, weight: .semibold)); Spacer() }.frame(height: 20)
                RoadHome()
                HStack(spacing: 0) { ForEach(["house.fill", "clock.arrow.circlepath", "creditcard.fill", "chart.bar.fill"], id: \.self) { Image(systemName: $0).font(.system(size: 20)).frame(maxWidth: .infinity) } }
                    .frame(height: 54).background(Color(0xC3C5C8), in: Capsule()).padding(.horizontal, 20).padding(.bottom, 12).padding(.top, 6).background(Color(0x0C0D0E))
            }
            .frame(width: 375, height: 667).background(Dial.body).clipShape(Rectangle())
        }
    }
}
