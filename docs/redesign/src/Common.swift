import SwiftUI

extension Color {
    init(_ hex: UInt32) { self.init(.sRGB, red: Double(hex >> 16 & 255)/255, green: Double(hex >> 8 & 255)/255, blue: Double(hex & 255)/255) }
    static func dyn(_ l: UInt32, _ d: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(d)) : UIColor(Color(l)) })
    }
}

func n(_ v: Int) -> String { v.formatted(.number.locale(Locale(identifier: "en_US"))) }
func rs(_ v: Int) -> String { "Rs" + n(v) }

struct Entry: Identifiable { let id = UUID(); let name: String; let sub: String; let amount: Int }
struct Cat: Identifiable { let id = UUID(); let name: String; let symbol: String; let spent: Int; let budget: Int? }

enum S {
    static let spend: [Int] = [10040, 1450, 5889, 12650, 9630, 3475, 1120, 8250, 4180, 14850, 4180]
    static let cats: [Cat] = [
        Cat(name: "Dine out", symbol: "fork.knife", spent: 16200, budget: 18000),
        Cat(name: "Groceries", symbol: "cart", spent: 15625, budget: 30000),
        Cat(name: "Shopping", symbol: "bag", spent: 12850, budget: 15000),
        Cat(name: "Utilities", symbol: "lightbulb", spent: 12650, budget: nil),
        Cat(name: "Transport", symbol: "car", spent: 8360, budget: 16000),
        Cat(name: "Bills", symbol: "doc.text", spent: 4999, budget: 25000)]
    static func entries(_ d: Int) -> [Entry] {
        switch d {
        case 8: [Entry(name: "Outfitters", sub: "Shopping", amount: 5600), Entry(name: "Dawaai", sub: "Health", amount: 2650)]
        case 9: [Entry(name: "Xander's", sub: "Dine out", amount: 4180)]
        case 10: [Entry(name: "Kolachi", sub: "Dine out", amount: 8900), Entry(name: "Imtiaz Super Market", sub: "Groceries", amount: 5310), Entry(name: "Careem", sub: "Transport", amount: 640)]
        case 11: [Entry(name: "Shell", sub: "Transport", amount: 3400), Entry(name: "Espresso", sub: "Dine out", amount: 780)]
        case 13: [Entry(name: "Netflix", sub: "Due", amount: 1100)]
        case 15: [Entry(name: "HBL Platinum", sub: "Card due", amount: 55449), Entry(name: "House rent", sub: "Due", amount: 45000)]
        default: d <= 11 ? [Entry(name: "Spent", sub: "", amount: spend[d-1])] : []
        }
    }
}

let arg = UserDefaults.standard.string(forKey: "screen") ?? "app"
let isDark = UserDefaults.standard.bool(forKey: "dark")

@main struct DraftApp: App {
    var body: some Scene { WindowGroup { Root().preferredColorScheme(isDark ? .dark : .light) } }
}

struct Root: View {
    var body: some View {
        switch arg {
        case "app": AppTabs()
        case "settings": SettingsPush()
        case "dial": Tabs(tint: Color.dyn(0x0E0F11, 0x4ED3AE)) { DialHome() }
        case "dialAdd": Sheeted(base: Dial.body) { DialAdd() }
        case "stack": Tabs(tint: Color(0x101114)) { StackHome() }
        case "stackAdd": Sheeted(base: Stack.paper) { StackAdd() }
        case "wallet": Tabs(tint: Color(0x10322B)) { WalletHome() }
        case "walletAdd": Sheeted(base: Wallet.bg) { WalletAdd() }
        case "dash": Tabs(tint: Color.dyn(0x0E0F11, 0x4ED3AE), add: true) { DashHome() }
        case "road": Tabs(tint: Color.dyn(0x0E0F11, 0x4ED3AE)) { RoadHome() }
        case "blocks": Tabs(tint: .white) { BlocksHome() }
        case "cats": Tabs(tint: Color.dyn(0x0E0F11, 0x4ED3AE), add: true) { CatsScreen() }
        case "small": SmallCheck()
        case "icons": IconBoard()
        default: Text(arg)
        }
    }
}

struct Tabs<C: View>: View {
    let tint: Color
    var dark = false
    var add = false
    @ViewBuilder let home: C
    var body: some View {
        TabView {
            home.tabItem { Label("Home", systemImage: "house.fill") }
            Text("").tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
            Text("").tabItem { Label("Bills & Cards", systemImage: "creditcard.fill") }
            Text("").tabItem { Label("Insights", systemImage: "chart.bar.fill") }
        }.tint(tint)
        .modifier(AddPill(on: add))
        .onAppear { if dark { DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { darkBar() } } }
    }
    func darkBar() {
        func walk(_ v: UIView) { if let b = v as? UITabBar { b.overrideUserInterfaceStyle = .dark; b.tintColor = UIColor(tint) }; v.subviews.forEach(walk) }
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).forEach(walk)
    }
}

struct Sheeted<C: View>: View {
    let base: Color
    @ViewBuilder let content: C
    @State private var on = false
    var body: some View {
        base.ignoresSafeArea()
            .onAppear { on = true }
            .sheet(isPresented: $on) { content.presentationDragIndicator(.hidden) }
    }
}

struct PressKey: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.94 : 1).animation(.spring(duration: 0.15), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .medium), trigger: configuration.isPressed) { _, new in new }
    }
}

struct AddPill: ViewModifier { // iOS 26's own slot above the tab bar
    let on: Bool
    @State private var adding = false
    func body(content: Content) -> some View {
        if on, #available(iOS 26, *) {
            content.tabViewBottomAccessory { Button { adding = true } label: { HStack(spacing: 8) { Image(systemName: "plus").font(.system(size: 17, weight: .bold)); Text("Add expense").font(.system(size: 17, weight: .semibold)) }.frame(maxWidth: .infinity).contentShape(Rectangle()) }.buttonStyle(.plain) }
                .sheet(isPresented: $adding) { DialAdd() }
        } else { content }
    }
}
