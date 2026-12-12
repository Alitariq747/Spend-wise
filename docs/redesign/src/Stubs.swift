import SwiftUI

struct DialIcon: View { // a knob you turn: the dial from Home, seen whole
    var body: some View {
        Canvas { c, z in
            let s = z.width, o = CGPoint(x: s/2, y: s*0.5), R = s*0.285
            c.fill(Path(CGRect(origin: .zero, size: z)), with: .linearGradient(Gradient(colors: [Color(0xFBFBFC), Color(0xE4E6EA)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: s)))
            func ray(_ a: Double, _ r0: CGFloat, _ r1: CGFloat, _ w: CGFloat, _ col: Color) {
                var p = Path()
                p.move(to: CGPoint(x: o.x + sin(a)*r0, y: o.y - cos(a)*r0)); p.addLine(to: CGPoint(x: o.x + sin(a)*r1, y: o.y - cos(a)*r1))
                c.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: w, lineCap: .round))
            }
            let at = 0.72   // where the pointer sits
            for i in 0..<16 {
                let a = Double(i) * .pi / 8
                if abs(a - at) < 0.3 { continue }
                ray(a, s*0.375, s*0.405, s*0.032, Color(0x14161A).opacity(a < at || a > 5.2 ? 0.9 : 0.9))
            }
            c.fill(Path(ellipseIn: CGRect(x: o.x - R, y: o.y - R, width: 2*R, height: 2*R)), with: .linearGradient(Gradient(colors: [Color(0x34373C), Color(0x0A0B0C)]), startPoint: CGPoint(x: 0, y: o.y - R), endPoint: CGPoint(x: 0, y: o.y + R)))
            ray(at, s*0.13, s*0.385, s*0.075, Color(0x2FC79C))
        }
    }
}
struct StackIcon: View {
    var body: some View {
        GeometryReader { g in let s = g.size.height
            VStack(spacing: 0) {
                Color.white.frame(height: s*0.37)
                Stack.ramp[0].0.frame(height: s*0.22); Stack.ramp[1].0.frame(height: s*0.17); Stack.ramp[2].0.frame(height: s*0.13); Stack.ramp[3].0
            }
        }
    }
}
struct ChipIcon: View {
    var body: some View {
        GeometryReader { g in
            LinearGradient(colors: [Color(0xF7E7BC), Color(0xC79E51)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay { ChipLines().stroke(Color(0x5E4413), lineWidth: g.size.width*0.035) }
        }
    }
}
struct Tile<I: View>: View {
    let i: I; let s: CGFloat
    var body: some View { i.frame(width: s, height: s).clipShape(RoundedRectangle(cornerRadius: s*0.225, style: .continuous)) }
}
struct IconBoard: View {
    let which = UserDefaults.standard.string(forKey: "icon") ?? "dial"
    var body: some View {
        ZStack {
            Color(0xE3E5E9).ignoresSafeArea()
            VStack(spacing: 44) {
                t(220).shadow(color: .black.opacity(0.18), radius: 16, y: 10)
                HStack(spacing: 34) { t(64); t(38); t(24) }
            }
        }
    }
    @ViewBuilder func t(_ s: CGFloat) -> some View {
        switch which { case "stack": Tile(i: StackIcon(), s: s); case "wallet": Tile(i: ChipIcon(), s: s); default: Tile(i: DialIcon(), s: s) }
    }
}
