import SwiftUI

/// Your cards as objects. Colour belongs to the cards and the holder; everything else is plain.
enum Wallet {
    static let bg = Color.dyn(0xF4F4F6, 0x0B0B0C)
    static let ink = Color.dyn(0x121316, 0xF4F4F5)
    static let soft = Color.dyn(0x66686E, 0x9D9FA5)
    static let leather = Color(0x1B4A41)
    static let leatherDark = Color(0x10322B)
}

struct CardFace: View {
    let name: String; let status: String; let top: UInt32; let bottom: UInt32; var light = false
    var amount: String? = nil; var note: String? = nil
    var body: some View {
        let fg: Color = light ? Color(0x1B1608) : .white
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(LinearGradient(colors: [Color(top), Color(bottom)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                // one soft sweep of light across the plastic
                LinearGradient(stops: [.init(color: .clear, location: 0.2), .init(color: .white.opacity(light ? 0.35 : 0.13), location: 0.42), .init(color: .clear, location: 0.62)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .overlay { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: 1) }
            .overlay(alignment: .topLeading) {
                HStack { Text(name).font(.system(size: 18, weight: .semibold).width(.expanded)); Spacer(); Text(status).font(.system(size: 16, weight: .medium)) }
                    .foregroundStyle(fg).padding(.horizontal, 18).padding(.top, 17)
            }
            .overlay(alignment: .bottomLeading) {
                if let amount {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) { Text("Rs").font(.system(size: 28, weight: .semibold)).opacity(0.7); Text(amount).font(.system(size: 64, weight: .semibold)).tracking(-2).monospacedDigit() }
                        if let note { Text(note).font(.system(size: 18, weight: .medium)).opacity(0.85) }
                    }.foregroundStyle(fg).padding(18)
                }
            }
            .overlay(alignment: .trailing) { if amount != nil { Chip().padding(.trailing, 20).offset(y: -24) } }
            .shadow(color: .black.opacity(amount == nil ? 0.16 : 0.2), radius: amount == nil ? 7 : 14, y: amount == nil ? -2 : 8)
    }
}

struct Chip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 7).fill(LinearGradient(colors: [Color(0xF1DFAE), Color(0xC39A4D)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 48, height: 37)
            .overlay { ChipLines().stroke(Color(0x7D5E22).opacity(0.75), lineWidth: 1).frame(width: 48, height: 37) }
    }
}
struct ChipLines: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path(); let x1 = r.width*0.34, x2 = r.width*0.66
        p.addRoundedRect(in: CGRect(x: x1, y: r.height*0.3, width: x2-x1, height: r.height*0.4), cornerSize: CGSize(width: 4, height: 4))
        for y in [0.33, 0.66] { p.move(to: CGPoint(x: 0, y: r.height*y)); p.addLine(to: CGPoint(x: x1, y: r.height*y)); p.move(to: CGPoint(x: x2, y: r.height*y)); p.addLine(to: CGPoint(x: r.width, y: r.height*y)) }
        p.move(to: CGPoint(x: r.midX, y: 0)); p.addLine(to: CGPoint(x: r.midX, y: r.height*0.3)); p.move(to: CGPoint(x: r.midX, y: r.height*0.7)); p.addLine(to: CGPoint(x: r.midX, y: r.height))
        return p
    }
}

/// The holder's front: a pocket with a thumb notch.
struct Pocket: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path(); let m = r.midX, w: CGFloat = 74, d: CGFloat = 42, c: CGFloat = 30
        p.move(to: CGPoint(x: 0, y: r.maxY)); p.addLine(to: CGPoint(x: 0, y: c))
        p.addQuadCurve(to: CGPoint(x: c, y: 0), control: .zero)
        p.addLine(to: CGPoint(x: m - w - 18, y: 0))
        p.addCurve(to: CGPoint(x: m, y: d), control1: CGPoint(x: m - w + 14, y: 0), control2: CGPoint(x: m - w + 18, y: d))
        p.addCurve(to: CGPoint(x: m + w + 18, y: 0), control1: CGPoint(x: m + w - 18, y: d), control2: CGPoint(x: m + w - 14, y: 0))
        p.addLine(to: CGPoint(x: r.maxX - c, y: 0))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: c), control: CGPoint(x: r.maxX, y: 0))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.closeSubpath()
        return p
    }
}

struct WalletHome: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text("December").font(.system(size: 20, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Wallet.soft)
                    Spacer()
                    Image(systemName: "eye").frame(width: 44, height: 44)
                    Image(systemName: "gearshape").frame(width: 44, height: 44).padding(.trailing, -11)
                }.font(.system(size: 19, weight: .medium))
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("Rs").font(.system(size: 32, weight: .semibold)).foregroundStyle(Wallet.soft)
                    Text("44,286").font(.system(size: 82, weight: .semibold)).tracking(-3).monospacedDigit()
                }.padding(.top, 14)
                Text("left, about Rs2,108 a day").font(.system(size: 18)).foregroundStyle(Wallet.soft)
                VStack(spacing: 0) {
                    row("Netflix", "Sunday", "1,100"); Color.dyn(0xDDDEE2, 0x2A2B2E).frame(height: 1); row("House rent", "Tuesday", "45,000")
                }.padding(.top, 26)
            }.padding(.horizontal, 20).foregroundStyle(Wallet.ink)
        }
        .background(Wallet.bg.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            ZStack(alignment: .top) {
                CardFace(name: "Faysal Noor", status: "Closes 18 Dec", top: 0xFFE6A7, bottom: 0xD6A74F, light: true).frame(width: 354, height: 226)
                CardFace(name: "Meezan Visa", status: "Due 21 Dec", top: 0x7E66FF, bottom: 0x4B37C6).frame(width: 362, height: 230).offset(y: 58)
                CardFace(name: "HBL Platinum", status: "Rs55,449 in 4 days", top: 0x3A4050, bottom: 0x14171E).frame(width: 370, height: 234).offset(y: 116)
                Pocket().fill(LinearGradient(colors: [Wallet.leather, Wallet.leatherDark], startPoint: .top, endPoint: .bottom))
                    .overlay(alignment: .top) { Pocket().stroke(.white.opacity(0.18), lineWidth: 1) }
                    .overlay(alignment: .top) { Pocket().inset(9).stroke(Color(0x9FD3C4).opacity(0.5), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [6, 5])) }
                    .shadow(color: .black.opacity(0.35), radius: 10, y: -4)
                    .overlay(alignment: .top) {
                        HStack(spacing: 9) { Image(systemName: "plus").font(.system(size: 18, weight: .bold)); Text("Add expense").font(.system(size: 18, weight: .semibold)) }
                            .foregroundStyle(Wallet.leatherDark).frame(maxWidth: .infinity).frame(height: 54).background(.white, in: Capsule()).padding(.horizontal, 24).padding(.top, 58)
                    }
                    .frame(height: 300).offset(y: 236)
            }
            .frame(height: 375, alignment: .top)
        }
    }
    func row(_ a: String, _ b: String, _ c: String) -> some View {
        HStack(alignment: .firstTextBaseline) { Text(a).font(.system(size: 18, weight: .medium)); Text(b).font(.system(size: 16)).foregroundStyle(Wallet.soft); Spacer(); Text(c).font(.system(size: 18, weight: .medium)).monospacedDigit() }.frame(height: 48)
    }
}

extension Pocket { func inset(_ d: CGFloat) -> some Shape { self.transform(CGAffineTransform(translationX: 0, y: d)) } }

struct WalletAdd: View {
    let names = ["Dine out", "Groceries", "Transport", "Shopping", "Bills"]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44)
                Spacer()
                Text("Expense").font(.system(size: 17, weight: .semibold)); Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(Wallet.soft)
                Spacer(); Color.clear.frame(width: 44, height: 44)
            }.padding(.horizontal, 12).padding(.top, 12)
            HStack(spacing: 14) {
                CardFace(name: "Cash", status: "", top: 0xE9EBEF, bottom: 0xC9CDD5, light: true).frame(width: 336, height: 212)
                CardFace(name: "HBL Platinum", status: "", top: 0x3A4050, bottom: 0x14171E, amount: "2,450", note: "Xander's").frame(width: 336, height: 212)
                CardFace(name: "Meezan Visa", status: "", top: 0x7E66FF, bottom: 0x4B37C6).frame(width: 336, height: 212)
            }.frame(width: 402).padding(.top, 14)
            ScrollView(.horizontal) {
                HStack(spacing: 22) { ForEach(names, id: \.self) { c in
                    Text(c).font(.system(size: 20, weight: c == "Dine out" ? .bold : .regular)).foregroundStyle(c == "Dine out" ? Wallet.ink : Wallet.soft)
                        .frame(height: 44).overlay(alignment: .bottom) { if c == "Dine out" { Wallet.ink.frame(height: 3) } }
                } }.padding(.horizontal, 24)
            }.scrollIndicators(.hidden).frame(height: 46).padding(.top, 30)
            Spacer(minLength: 0)
            Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                ForEach([["1","2","3"],["4","5","6"],["7","8","9"],[".","0","<"]], id: \.self) { r in
                    GridRow { ForEach(r, id: \.self) { k in
                        Button {} label: { Group { if k == "<" { Image(systemName: "delete.backward").font(.system(size: 24, weight: .medium)) } else { Text(k) } }.font(.system(size: 32, weight: .medium)).frame(maxWidth: .infinity).frame(height: 70) }.buttonStyle(PressKey())
                    } }
                }
            }
            HStack(spacing: 10) {
                Text("Today").font(.system(size: 18, weight: .semibold)).frame(width: 104, height: 56).background(Color.dyn(0xE6E7EB, 0x232427), in: Capsule())
                Text("Add").font(.system(size: 19, weight: .bold)).foregroundStyle(.white).frame(maxWidth: .infinity).frame(height: 56).background(Wallet.leather, in: Capsule())
            }.padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 4)
        }
        .foregroundStyle(Wallet.ink)
        .background(Wallet.bg.ignoresSafeArea())
    }
}
