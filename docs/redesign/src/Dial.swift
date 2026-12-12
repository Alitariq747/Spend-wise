import SwiftUI

enum Dial {
    static let body = Color.dyn(0xF0F1F3, 0x08090A)
    static let ink = Color.dyn(0x0E0F11, 0xF3F4F5)
    static let soft = Color.dyn(0x63676E, 0x9A9EA6)
    static let faint = Color.dyn(0x9297A0, 0x6E737B)
    static let line = Color.dyn(0xD9DCE1, 0x24262A)
    static let discTop = Color.dyn(0x26282B, 0x1F2124)
    static let discBottom = Color.dyn(0x0C0D0E, 0x121315)
    static let needle = Color(0x4ED3AE)
    static let tabTint = Color(0x4ED3AE)
    static let R: CGFloat = 310
    static let step: CGFloat = 38
}

/// The wheel of days. A real horizontal scroll view, so it has Apple's own physics; each day is bent onto the rim as it draws.
let startDay = { let d = UserDefaults.standard.integer(forKey: "day"); return d == 0 ? 11 : d }()
let demo = UserDefaults.standard.bool(forKey: "demo")

struct DayWheel: View {
    func play() {
        let stops: [(Double, Int)] = [(2.0, 12), (2.3, 13), (3.6, 14), (3.9, 15), (6.0, 14), (6.2, 13), (6.4, 12), (6.6, 11), (6.85, 10), (8.6, 11)]
        for (t, d) in stops { DispatchQueue.main.asyncAfter(deadline: .now() + t) { withAnimation(.smooth(duration: 0.3)) { day = d } } }
    }
    @Binding var day: Int?
    let rim: CGFloat
    var body: some View {
        GeometryReader { geo in
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(1...31, id: \.self) { d in
                        tick(d).frame(width: Dial.step, height: 130, alignment: .top)
                            .visualEffect { c, p in
                                let x = p.frame(in: .scrollView).midX - (p.bounds(of: .scrollView)?.width ?? 0) / 2
                                let a = x / rim
                                return c
                                    .rotationEffect(.radians(a), anchor: .top)
                                    .offset(x: sin(a) * rim - x, y: rim * (1 - cos(a)))
                                    .opacity(abs(a) > 1.1 ? 0 : 1)
                            }
                    }
                }.scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .contentMargins(.horizontal, (geo.size.width - Dial.step) / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $day, anchor: .center)
            .onAppear { day = nil; DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { day = startDay; if demo { play() } } }
            .sensoryFeedback(.selection, trigger: day)
        }
    }
    func tick(_ d: Int) -> some View {
        let sel = d == day, past = d <= 11
        let amt = past ? S.spend[d-1] : 0
        let h: CGFloat = past ? 10 + 44 * CGFloat(amt) / 14850 : 5
        return VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Color.clear.frame(height: 60)
                Capsule().fill(sel ? Dial.needle : past ? .white : .white.opacity(0.35)).frame(width: past ? 6 : 5, height: h)
                if d == 13 || d == 15 {
                    HStack(spacing: 3) {
                        Circle().fill(.white).frame(width: 9, height: 9)
                        if d == 15 { RoundedRectangle(cornerRadius: 2.5).fill(LinearGradient(colors: [Color(0x8E97AC), Color(0x4A5163)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 17, height: 11) }
                    }.fixedSize().offset(y: -14)
                }
            }
            Text("\(d)").font(.system(size: 15, weight: sel ? .bold : .medium)).monospacedDigit()
                .foregroundStyle(sel ? Dial.needle : past ? .white : .white.opacity(0.6)).padding(.top, 8)
        }.padding(.top, 14)
    }
}

struct DomeFill: View {
    let r: CGFloat
    var shadow = true
    var body: some View {
        Color.clear.overlay(alignment: .top) {
            Circle().fill(LinearGradient(colors: [Dial.discTop, Dial.discBottom], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.45)))
                .overlay(Circle().strokeBorder(LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0)], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.3)), lineWidth: 1.2))
                .shadow(color: .black.opacity(shadow ? 0.16 : 0), radius: 14, y: -1)
                .frame(width: 2*r, height: 2*r)
        }
    }
}

struct DialHome: View {
    @State private var day: Int? = startDay
    @State private var adding = false
    var title: String {
        switch day ?? 11 { case 11: "Today"; case 10: "Yesterday"; case let d: ["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"][(d + 1) % 7] + " \(d)" }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text("December").font(.system(size: 20, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Dial.faint)
                    Spacer()
                    Image(systemName: "eye").frame(width: 44, height: 44)
                    Image(systemName: "gearshape").frame(width: 44, height: 44).padding(.trailing, -11)
                }.font(.system(size: 19, weight: .medium)).foregroundStyle(Dial.ink)
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("Rs").font(.system(size: 34, weight: .semibold)).foregroundStyle(Dial.faint)
                    Text("44,286").font(.system(size: 92, weight: .semibold)).tracking(-3.2).monospacedDigit().foregroundStyle(Dial.ink)
                }.padding(.top, 34)
                Text("left, about Rs2,108 a day").font(.system(size: 19)).foregroundStyle(Dial.soft).padding(.top, -4)
                Text(title).font(.system(size: 22, weight: .bold)).foregroundStyle(Dial.ink).padding(.top, 48)
                VStack(spacing: 0) {
                    ForEach(S.entries(day ?? 11)) { e in
                        HStack(alignment: .firstTextBaseline) {
                            Text(e.name).font(.system(size: 19, weight: .medium)).foregroundStyle(Dial.ink)
                            Text(e.sub).font(.system(size: 16)).foregroundStyle(Dial.soft)
                            Spacer()
                            Text(n(e.amount)).font(.system(size: 19, weight: .medium)).monospacedDigit().foregroundStyle(Dial.ink)
                        }.frame(height: 54)
                        Dial.line.frame(height: 1)
                    }
                    if S.entries(day ?? 11).isEmpty { Text("Nothing yet").font(.system(size: 19)).foregroundStyle(Dial.soft).frame(maxWidth: .infinity, minHeight: 54, alignment: .leading) }
                }.padding(.top, 6)
                if day == 11 { Text("Next, Netflix on Sunday").font(.system(size: 17)).foregroundStyle(Dial.soft).padding(.top, 18) }
                Color.clear.frame(height: 240)
            }.padding(.horizontal, 20).transaction { $0.animation = nil }
        }
        .background(Dial.body.ignoresSafeArea())
        .overlay(alignment: .bottom) { console }
    }
    var console: some View {
        ZStack(alignment: .top) {
            DomeFill(r: Dial.R).frame(height: 300).ignoresSafeArea()
            DayWheel(day: $day, rim: Dial.R).frame(height: 130)
            // the needle
            Capsule().fill(Dial.needle).frame(width: 3, height: 22).offset(y: -11)
            Button { adding = true } label: {
                Image(systemName: "plus").font(.system(size: 28, weight: .semibold)).foregroundStyle(Color(0x0E0F11))
                    .frame(width: 64, height: 64).background(.white, in: Circle())
            }.buttonStyle(PressKey()).offset(y: 122)
        }
        .frame(height: 200, alignment: .top)
        .sheet(isPresented: $adding) { DialAdd() }
    }
}

struct DialAdd: View {
    @State private var kind = "Expense"
    @Environment(\.dismiss) private var dismiss
    @State private var cat: Int? = 3
    let icons = ["bag", "lightbulb", "car", "fork.knife", "cart", "doc.text", "film", "cross.case", "ellipsis"]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: { Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44) }
                Spacer()
                Menu { Button("Expense") { kind = "Expense" }; Button("Income") { kind = "Income" } } label: {
                    HStack(spacing: 6) { Text(kind).font(.system(size: 17, weight: .semibold)); Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(Dial.faint) }.foregroundStyle(Dial.ink)
                }
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }.foregroundStyle(Dial.ink).padding(.horizontal, 12).padding(.top, 12)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text("Rs").font(.system(size: 34, weight: .semibold)).foregroundStyle(Dial.faint)
                Text("2,450").font(.system(size: 92, weight: .semibold)).tracking(-3.2).monospacedDigit().foregroundStyle(Dial.ink)
            }.padding(.top, 30)
            Text("Xander's").font(.system(size: 20)).foregroundStyle(Dial.soft).padding(.top, 2)
            Spacer(minLength: 0)
            Text("Dine out").font(.system(size: 20, weight: .bold)).foregroundStyle(Dial.ink).padding(.bottom, 20)
            ZStack(alignment: .top) {
                DomeFill(r: 400).frame(height: 480).ignoresSafeArea()
                GeometryReader { geo in
                    ScrollView(.horizontal) {
                        HStack(spacing: 0) {
                            ForEach(icons.indices, id: \.self) { i in
                                Image(systemName: icons[i]).font(.system(size: 22, weight: .medium))
                                    .foregroundStyle(i == cat ? Dial.needle : .white.opacity(0.75))
                                    .frame(width: 64, height: 60)
                                    .visualEffect { c, p in
                                        let x = p.frame(in: .scrollView).midX - (p.bounds(of: .scrollView)?.width ?? 0) / 2
                                        let a = x / 380
                                        return c.rotationEffect(.radians(a), anchor: .top).offset(x: sin(a) * 380 - x, y: 380 * (1 - cos(a)))
                                    }
                            }
                        }.scrollTargetLayout()
                    }
                    .scrollIndicators(.hidden).scrollClipDisabled()
                    .contentMargins(.horizontal, (geo.size.width - 64) / 2, for: .scrollContent)
                    .scrollTargetBehavior(.viewAligned).scrollPosition(id: $cat, anchor: .center)
                    .onAppear { cat = nil; DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { cat = 3 } }
                    .sensoryFeedback(.selection, trigger: cat)
                }.frame(height: 60).padding(.top, 8)
                Capsule().fill(Dial.needle).frame(width: 3, height: 18).offset(y: -9)
                keys.padding(.top, 98)
            }.frame(height: 470)
        }
        .background(Dial.body.ignoresSafeArea())
    }
    var keys: some View {
        Grid(horizontalSpacing: 13, verticalSpacing: 11) {
            GridRow { num("1"); num("2"); num("3"); fn { Image(systemName: "delete.backward").font(.system(size: 22, weight: .medium)) } }
            GridRow { num("4"); num("5"); num("6"); fn { VStack(spacing: -2) { Text("FRI").font(.system(size: 11, weight: .bold)).foregroundStyle(Dial.needle); Text("11").font(.system(size: 24, weight: .semibold)) } } }
            GridRow { num("7"); num("8"); num("9"); fn { VStack(spacing: 5) { RoundedRectangle(cornerRadius: 4).fill(LinearGradient(colors: [Color(0x5B6477), Color(0x2B2F3A)], startPoint: .topLeading, endPoint: .bottomTrailing)).overlay(RoundedRectangle(cornerRadius: 4).stroke(.white.opacity(0.4), lineWidth: 0.7)).frame(width: 36, height: 23); Text("HBL").font(.system(size: 11, weight: .bold)) } } }
            GridRow { num("."); num("0"); num("00"); Button {} label: { Image(systemName: "checkmark").font(.system(size: 28, weight: .bold)).foregroundStyle(Color(0x0B2A22)).frame(width: 80, height: 80).background(Dial.needle, in: Circle()) }.buttonStyle(PressKey()) }
        }
    }
    func num(_ t: String) -> some View {
        Button {} label: { Text(t).font(.system(size: 31, weight: .medium)).foregroundStyle(.white).frame(width: 80, height: 80)
            .background(Circle().fill(LinearGradient(colors: [Color(0x3A3C40), Color(0x2A2C2F)], startPoint: .top, endPoint: .bottom)))
            .overlay(Circle().stroke(LinearGradient(colors: [.white.opacity(0.22), .clear], startPoint: .top, endPoint: .bottom), lineWidth: 1)) }.buttonStyle(PressKey())
    }
    func fn<V: View>(@ViewBuilder _ v: () -> V) -> some View {
        let label = v()
        return Button {} label: { label.foregroundStyle(.white).frame(width: 80, height: 80).overlay(Circle().stroke(.white.opacity(0.2), lineWidth: 1)) }.buttonStyle(PressKey())
    }
}
