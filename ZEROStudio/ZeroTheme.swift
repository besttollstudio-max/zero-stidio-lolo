import SwiftUI
import UIKit

enum ZeroTheme {
    static let bgOuter       = Color(red: 12/255,  green: 14/255,  blue: 18/255)   // #0C0E12
    static let bgInner       = Color(red: 20/255,  green: 23/255,  blue: 31/255)   // #14171F
    static let bgInput       = Color(red: 26/255,  green: 30/255,  blue: 40/255)   // #1A1E28
    static let bgInputActive = Color(red: 32/255,  green: 38/255,  blue: 52/255)   // #202634
    static let bgBtnMuted    = Color(red: 28/255,  green: 33/255,  blue: 44/255)   // #1C212C
    static let bgBtnPrimary  = Color(red: 22/255,  green: 56/255,  blue: 72/255)   // #163848

    static let badgeGreenBg  = Color(red: 18/255,  green: 48/255,  blue: 36/255)   // #123024
    static let badgeCyanBg   = Color(red: 18/255,  green: 44/255,  blue: 56/255)   // #122C38
    static let badgeAmberBg  = Color(red: 54/255,  green: 40/255,  blue: 16/255)   // #362810
    static let badgeRedBg    = Color(red: 58/255,  green: 20/255,  blue: 26/255)   // #3A141A
    static let badgePurpleBg = Color(red: 40/255,  green: 22/255,  blue: 58/255)   // #28163A

    static let borderOuter   = Color(red: 54/255,  green: 60/255,  blue: 74/255)   // #363C4A
    static let borderInner   = Color(red: 86/255,  green: 94/255,  blue: 112/255)  // #565E70
    static let hairline      = Color(red: 40/255,  green: 46/255,  blue: 60/255)   // #282E3C

    static let textMuted     = Color(red: 118/255, green: 128/255, blue: 148/255)  // #768094
    static let textPrimary   = Color(red: 214/255, green: 221/255, blue: 235/255)  // #D6DDEB
    static let textWhite     = Color(red: 248/255, green: 250/255, blue: 255/255)  // #F8FAFF

    static let cyan          = Color(red: 86/255,  green: 214/255, blue: 248/255)  // #56D6F8
    static let green         = Color(red: 64/255,  green: 232/255, blue: 148/255)  // #40E894
    static let amber         = Color(red: 248/255, green: 192/255, blue: 64/255)   // #F8C040
    static let gold          = Color(red: 234/255, green: 198/255, blue: 112/255)  // #EAC670
    static let red           = Color(red: 248/255, green: 82/255,  blue: 94/255)   // #F8525E
    static let purple        = Color(red: 168/255, green: 85/255,  blue: 247/255)  // #A855F7
    static let pink          = Color(red: 244/255, green: 114/255, blue: 182/255)  // #F472B6
    static let badgePinkBg   = Color(red: 58/255,  green: 22/255,  blue: 42/255)   // #3A162A
}

enum StudioColorMath {
    /// Convert Hue (0...360), base Saturation (0...1), and Lightness/Brightness slider (0...1) to RGB (0...1).
    /// 0.0 -> deep dark (tối), ~0.82 -> vivid neon/standard color, 1.0 -> bright pastel / pure white (sáng).
    static func rgbComponents(hue: Double, saturation: Double, brightness: Double) -> (r: Double, g: Double, b: Double) {
        let hNorm = ((hue.truncatingRemainder(dividingBy: 360.0)) + 360.0).truncatingRemainder(dividingBy: 360.0) / 360.0
        let v = max(0.0, min(1.0, brightness))
        let baseSat = max(0.0, min(1.0, saturation))

        let effSat: Double
        let effBri: Double
        if v <= 0.82 {
            effSat = baseSat
            effBri = 0.05 + (v / 0.82) * 0.95
        } else {
            let t = (v - 0.82) / 0.18
            effSat = baseSat * (1.0 - t)
            effBri = 1.0
        }

        let ui = UIColor(hue: CGFloat(hNorm), saturation: CGFloat(effSat), brightness: CGFloat(effBri), alpha: 1.0)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 1
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b))
    }

    static func color(hue: Double, saturation: Double, brightness: Double) -> Color {
        let c = rgbComponents(hue: hue, saturation: saturation, brightness: brightness)
        return Color(red: c.r, green: c.g, blue: c.b)
    }

    static func hexString(hue: Double, saturation: Double, brightness: Double) -> String {
        let c = rgbComponents(hue: hue, saturation: saturation, brightness: brightness)
        let ri = max(0, min(255, Int((c.r * 255.0).rounded())))
        let gi = max(0, min(255, Int((c.g * 255.0).rounded())))
        let bi = max(0, min(255, Int((c.b * 255.0).rounded())))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }

    static func onSolidText(hue: Double, saturation: Double, brightness: Double) -> Color {
        let c = rgbComponents(hue: hue, saturation: saturation, brightness: brightness)
        let lum = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
        return lum > 0.55 ? Color(red: 8/255, green: 10/255, blue: 14/255) : ZeroTheme.textWhite
    }

    static func softBg(hue: Double, saturation: Double, brightness: Double) -> Color {
        let c = rgbComponents(hue: hue, saturation: saturation, brightness: brightness)
        return Color(
            red: 0.08 + c.r * 0.22,
            green: 0.09 + c.g * 0.22,
            blue: 0.12 + c.b * 0.22
        )
    }
}

enum StudioSemanticTone: String, CaseIterable, Identifiable, Codable {
    case cyan    = "cyan"
    case green   = "green"
    case amber   = "amber"
    case gold    = "gold"
    case red     = "red"
    case purple  = "purple"
    case pink    = "pink"
    case neutral = "neutral"
    case muted   = "muted"
    case onColor = "on_color"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cyan:    return "Cyan"
        case .green:   return "Xanh lá"
        case .amber:   return "Vàng"
        case .gold:    return "Vàng kim"
        case .red:     return "Đỏ"
        case .purple:  return "Tím"
        case .pink:    return "Hồng"
        case .neutral: return "Trắng"
        case .muted:   return "Xám mờ"
        case .onColor: return "Sáng"
        }
    }

    var color: Color {
        switch self {
        case .cyan:    return ZeroTheme.cyan
        case .green:   return ZeroTheme.green
        case .amber:   return ZeroTheme.amber
        case .gold:    return ZeroTheme.gold
        case .red:     return ZeroTheme.red
        case .purple:  return ZeroTheme.purple
        case .pink:    return ZeroTheme.pink
        case .neutral: return ZeroTheme.textPrimary
        case .muted:   return ZeroTheme.textMuted
        case .onColor: return ZeroTheme.textWhite
        }
    }

    var softBg: Color {
        switch self {
        case .cyan:    return ZeroTheme.badgeCyanBg
        case .green:   return ZeroTheme.badgeGreenBg
        case .amber:   return ZeroTheme.badgeAmberBg
        case .gold:    return ZeroTheme.badgeAmberBg
        case .red:     return ZeroTheme.badgeRedBg
        case .purple:  return ZeroTheme.badgePurpleBg
        case .pink:    return ZeroTheme.badgePinkBg
        case .neutral: return ZeroTheme.bgBtnMuted
        case .muted:   return ZeroTheme.bgInput
        case .onColor: return ZeroTheme.bgBtnPrimary
        }
    }

    var onSolidText: Color {
        switch self {
        case .cyan, .green, .amber, .gold, .pink, .neutral, .onColor:
            return Color(red: 8/255, green: 10/255, blue: 14/255)
        case .red, .purple, .muted:
            return ZeroTheme.textWhite
        }
    }

    /// Default (Hue 0...360, Saturation 0...1, Brightness 0...1) synced with StudioColorMath
    var defaultHSB: (hue: Double, sat: Double, bri: Double) {
        switch self {
        case .cyan:    return (193, 0.72, 0.80)
        case .green:   return (148, 0.74, 0.78)
        case .amber:   return (42,  0.76, 0.80)
        case .gold:    return (44,  0.54, 0.76)
        case .red:     return (356, 0.72, 0.80)
        case .purple:  return (271, 0.68, 0.80)
        case .pink:    return (328, 0.64, 0.80)
        case .neutral: return (220, 0.06, 0.74)
        case .muted:   return (220, 0.14, 0.48)
        case .onColor: return (220, 0.0,  0.98)
        }
    }
}

enum StudioHaptics {
    static func light()     { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium()    { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func soft()      { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func selection() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success()   { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func error()     { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

struct ZeroScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct LivePulseDot: View {
    let color: Color
    var size: CGFloat = 8.0
    var active: Bool = true
    @State private var pulse = false

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .shadow(color: color.opacity(active && pulse ? 0.88 : 0.25), radius: active && pulse ? 5 : 1.5)
            .scaleEffect(active && pulse ? 1.14 : 0.92)
            .animation(
                active ? .easeInOut(duration: 1.15).repeatForever(autoreverses: true) : .default,
                value: pulse
            )
            .onAppear { if active { pulse = true } }
            .onChange(of: active) { on in pulse = on }
    }
}


struct StudioCornerRoundedShape: InsettableShape {
    var radius: CGFloat = 20
    var corners: UIRectCorner = .allCorners
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let safeW = max(0, insetRect.width)
        let safeH = max(0, insetRect.height)
        let safeRect = CGRect(x: insetRect.minX, y: insetRect.minY, width: safeW, height: safeH)
        let maxR = min(safeW, safeH) / 2.0
        let effR = min(max(0, radius - insetAmount), maxR)
        if corners == .allCorners {
            return RoundedRectangle(cornerRadius: effR, style: .continuous).path(in: safeRect)
        }
        if corners.isEmpty || effR <= 0 {
            return Path(safeRect)
        }
        let p = UIBezierPath(
            roundedRect: safeRect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: effR, height: effR)
        )
        return Path(p.cgPath)
    }
}


struct StudioInsetRoundedShape: InsettableShape {
    var topInset: CGFloat = 0
    var bottomInset: CGFloat = 0
    var radius: CGFloat = 20
    var corners: UIRectCorner = .allCorners
    var insetAmount: CGFloat = 0

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topInset, bottomInset) }
        set {
            topInset = newValue.first
            bottomInset = newValue.second
        }
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let cTop = max(0, topInset)
        let cBot = max(0, bottomInset)
        let rawH = max(4, rect.height - cTop - cBot)
        let cropped = CGRect(x: rect.minX, y: rect.minY + cTop, width: rect.width, height: rawH)
        let insetRect = cropped.insetBy(dx: insetAmount, dy: insetAmount)
        let safeW = max(0, insetRect.width)
        let safeH = max(0, insetRect.height)
        let safeRect = CGRect(x: insetRect.minX, y: insetRect.minY, width: safeW, height: safeH)
        let maxR = min(safeW, safeH) / 2.0
        let effR = min(max(0, radius - insetAmount), maxR)
        if corners == .allCorners {
            return RoundedRectangle(cornerRadius: effR, style: .continuous).path(in: safeRect)
        }
        if corners.isEmpty || effR <= 0 {
            return Path(safeRect)
        }
        let p = UIBezierPath(
            roundedRect: safeRect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: effR, height: effR)
        )
        return Path(p.cgPath)
    }
}

struct StudioShakeEffect: GeometryEffect {
    var amount: CGFloat = 9
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(
                translationX: amount * sin(animatableData * .pi * shakesPerUnit),
                y: 0
            )
        )
    }
}


// MARK: - Live Tap Feedback Engine (10 Pure SwiftUI iOS 16+ Effects)

struct StudioTapFeedbackTransformModifier: ViewModifier {
    let feedback: StudioTapFeedback
    let triggerCount: Int
    let isToggled: Bool
    let accent: Color

    @State private var scaleX: CGFloat = 1.0
    @State private var scaleY: CGFloat = 1.0
    @State private var pressOffsetY: CGFloat = 0.0
    @State private var spinDeg: Double = 0.0

    func body(content: Content) -> some View {
        let toggleGlow = (feedback == .toggleState && isToggled)
        content
            .scaleEffect(x: scaleX, y: scaleY)
            .offset(y: pressOffsetY)
            .rotationEffect(.degrees(spinDeg))
            .shadow(color: toggleGlow ? accent.opacity(0.65) : .clear, radius: toggleGlow ? 9 : 0)
            .brightness(toggleGlow ? 0.14 : 0.0)
            .onChange(of: triggerCount) { _ in
                runAnimation()
            }
    }

    private func runAnimation() {
        switch feedback {
        case .jelly:
            withAnimation(.spring(response: 0.16, dampingFraction: 0.42)) {
                scaleX = 1.18
                scaleY = 0.84
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.46)) {
                    scaleX = 1.0
                    scaleY = 1.0
                }
            }

        case .press3D:
            withAnimation(.easeOut(duration: 0.10)) {
                scaleX = 0.90
                scaleY = 0.90
                pressOffsetY = 3.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.62)) {
                    scaleX = 1.0
                    scaleY = 1.0
                    pressOffsetY = 0.0
                }
            }

        case .heartbeat:
            withAnimation(.easeOut(duration: 0.11)) {
                scaleX = 1.18
                scaleY = 1.18
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.11) {
                withAnimation(.easeInOut(duration: 0.10)) {
                    scaleX = 1.02
                    scaleY = 1.02
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.21) {
                withAnimation(.easeOut(duration: 0.11)) {
                    scaleX = 1.14
                    scaleY = 1.14
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.33) {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                    scaleX = 1.0
                    scaleY = 1.0
                }
            }

        case .spin360:
            withAnimation(.spring(response: 0.44, dampingFraction: 0.72)) {
                spinDeg += 360.0
            }

        case .toggleState:
            withAnimation(.spring(response: 0.24, dampingFraction: 0.68)) {
                scaleX = 1.08
                scaleY = 1.08
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.26, dampingFraction: 0.74)) {
                    scaleX = 1.0
                    scaleY = 1.0
                }
            }

        default:
            break
        }
    }
}

struct StudioTapFeedbackParticleLayer: View {
    let feedback: StudioTapFeedback
    let triggerCount: Int
    let accent: Color
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 14

    @State private var rippleProg: CGFloat = 0
    @State private var rippleVisible: Bool = false
    @State private var burstProg: CGFloat = 0
    @State private var burstVisible: Bool = false
    @State private var shineProg: CGFloat = -1.2
    @State private var shineVisible: Bool = false

    private static let starAngles: [Double] = [0, 45, 90, 135, 180, 225, 270, 315]
    private static let heartAngles: [Double] = [-145, -118, -95, -72, -48, -28]

    var body: some View {
        ZStack {
            if feedback == .ripple && rippleVisible {
                let maxSide = max(width, height)
                Circle()
                    .stroke(accent.opacity(Double(1.0 - rippleProg) * 0.85), lineWidth: max(1.0, 2.8 * (1.0 - rippleProg)))
                    .frame(width: maxSide * (0.28 + rippleProg * 1.15), height: maxSide * (0.28 + rippleProg * 1.15))
            }

            if feedback == .starBurst && burstVisible {
                let rad = max(24.0, min(width, height) * 0.72)
                ForEach(0..<Self.starAngles.count, id: \.self) { i in
                    let ang = Self.starAngles[i] * .pi / 180.0
                    let dist = rad * (0.30 + burstProg * 0.95)
                    Image(systemName: i % 2 == 0 ? "sparkle" : "star.fill")
                        .font(.system(size: i % 2 == 0 ? 11 : 8, weight: .bold))
                        .foregroundColor(i % 2 == 0 ? accent : ZeroTheme.amber)
                        .shadow(color: accent.opacity(0.65), radius: 3)
                        .scaleEffect(max(0.15, 1.15 - burstProg * 0.85))
                        .opacity(Double(1.0 - burstProg))
                        .offset(x: CGFloat(cos(ang)) * dist, y: CGFloat(sin(ang)) * dist)
                }
            }

            if feedback == .heartBurst && burstVisible {
                let rad = max(28.0, min(width, height) * 0.78)
                ForEach(0..<Self.heartAngles.count, id: \.self) { i in
                    let ang = Self.heartAngles[i] * .pi / 180.0
                    let dist = rad * (0.25 + burstProg * 1.15)
                    Image(systemName: "heart.fill")
                        .font(.system(size: i % 2 == 0 ? 11 : 8.5, weight: .bold))
                        .foregroundColor(i % 2 == 0 ? ZeroTheme.pink : ZeroTheme.red)
                        .shadow(color: ZeroTheme.pink.opacity(0.65), radius: 3)
                        .scaleEffect(max(0.2, 1.12 - burstProg * 0.72))
                        .opacity(Double(1.0 - burstProg))
                        .offset(x: CGFloat(cos(ang)) * dist, y: CGFloat(sin(ang)) * dist - burstProg * 8)
                }
            }

            if feedback == .shineSweep && shineVisible {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.white.opacity(0.55), accent.opacity(0.35), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(26, width * 0.42), height: height * 1.8)
                    .rotationEffect(.degrees(22))
                    .offset(x: shineProg * width)
                    .frame(width: width, height: height)
                    .clipShape(RoundedRectangle(cornerRadius: min(cornerRadius, height / 2.0), style: .continuous))
            }
        }
        .frame(width: width, height: height)
        .allowsHitTesting(false)
        .onChange(of: triggerCount) { _ in
            runParticles()
        }
    }

    private func runParticles() {
        switch feedback {
        case .ripple:
            rippleProg = 0
            rippleVisible = true
            withAnimation(.easeOut(duration: 0.46)) {
                rippleProg = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) {
                rippleVisible = false
            }

        case .starBurst, .heartBurst:
            burstProg = 0
            burstVisible = true
            withAnimation(.easeOut(duration: 0.56)) {
                burstProg = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
                burstVisible = false
            }

        case .shineSweep:
            shineProg = -1.1
            shineVisible = true
            withAnimation(.easeInOut(duration: 0.44)) {
                shineProg = 1.25
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.46) {
                shineVisible = false
            }

        default:
            break
        }
    }
}

// MARK: - Advanced Page Transition Modifiers (Blur Zoom · Card Stack · Circular Reveal)

struct StudioBlurZoomModifier: ViewModifier {
    let scale: CGFloat
    let blurRadius: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .blur(radius: blurRadius)
            .opacity(opacity)
    }
}

struct StudioCardStackModifier: ViewModifier {
    let offsetX: CGFloat
    let scale: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .offset(x: offsetX)
            .opacity(opacity)
    }
}

struct StudioExpandingCircleShape: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let diag = hypot(rect.width, rect.height)
        let r = max(1.0, diag * progress)
        let center = CGPoint(x: rect.midX, y: rect.maxY - min(60, rect.height * 0.14))
        return Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
    }
}

struct StudioCircularRevealModifier: ViewModifier {
    let progress: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .clipShape(StudioExpandingCircleShape(progress: progress))
            .opacity(opacity)
    }
}

// MARK: - Staggered Cascade Entrance / Exit Modifier ("Lướt nối đuôi bậc thang")

struct StudioStaggerItemModifier: ViewModifier {
    let effect: StudioPageEffect
    let orderIndex: Int
    let isVisible: Bool
    var totalCount: Int = 1

    private var initialOffset: CGSize {
        switch effect {
        case .staggerLeft:  return CGSize(width: -165, height: 0)
        case .staggerRight: return CGSize(width: 165, height: 0)
        case .staggerUp:    return CGSize(width: 0, height: 72)
        default:            return .zero
        }
    }

    private var delaySec: Double {
        guard effect.isStagger else { return 0 }
        let idx = isVisible ? min(orderIndex, 14) : max(0, min(totalCount - 1 - orderIndex, 14))
        return Double(idx) * (isVisible ? 0.055 : 0.036)
    }

    func body(content: Content) -> some View {
        if effect.isStagger {
            let off = isVisible ? CGSize.zero : initialOffset
            content
                .offset(x: off.width, y: off.height)
                .scaleEffect(isVisible ? 1.0 : 0.94)
                .opacity(isVisible ? 1.0 : 0.0)
                .animation(
                    .spring(response: isVisible ? 0.38 : 0.25, dampingFraction: isVisible ? 0.78 : 0.88)
                        .delay(delaySec),
                    value: isVisible
                )
        } else {
            content
        }
    }
}

struct StudioStaggerAppearWrapper<Content: View>: View {
    let effect: StudioPageEffect
    let orderIndex: Int
    let totalCount: Int
    let triggerKey: String
    @ViewBuilder let content: () -> Content

    @State private var shown: Bool = false

    var body: some View {
        content()
            .modifier(StudioStaggerItemModifier(
                effect: effect,
                orderIndex: orderIndex,
                isVisible: effect.isStagger ? shown : true,
                totalCount: totalCount
            ))
            .onAppear {
                guard effect.isStagger else {
                    shown = true
                    return
                }
                shown = false
                DispatchQueue.main.async {
                    shown = true
                }
            }
            .onChange(of: triggerKey) { _ in
                guard effect.isStagger else {
                    shown = true
                    return
                }
                shown = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                    shown = true
                }
            }
    }
}

// MARK: - Edge Fade, Frost Blur & Depth Scroll Modifiers ("Hiệu ứng Mờ 2 Đầu — 120Hz iOS 16+")

struct StudioScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct StudioEdgeFadeMaskModifier: ViewModifier {
    let style: StudioEdgeFadeStyle
    let axis: StudioEdgeFadeAxis
    let fadeSize: CGFloat
    let viewportSize: CGSize
    var topInset: CGFloat = 0
    var bottomInset: CGFloat = 0

    private var activeFade: CGFloat {
        guard style != .none else { return 0 }
        let base = max(14, min(120, fadeSize))
        return style == .frostBlur ? base * 0.72 : base
    }

    private func verticalMask(height: CGFloat) -> some View {
        let cTop = max(0, topInset)
        let cBot = max(0, bottomInset)
        let visH = max(4, height - cTop - cBot)
        let f = min(0.32, Double(activeFade / visH))
        return VStack(spacing: 0) {
            if cTop > 0.5 {
                Color.clear.frame(height: cTop)
            }
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black, location: f),
                    .init(color: .black, location: max(f, 1.0 - f)),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            if cBot > 0.5 {
                Color.clear.frame(height: cBot)
            }
        }
    }

    private func horizontalMask(width: CGFloat) -> some View {
        let f = min(0.28, Double(activeFade / max(1, width)))
        return LinearGradient(
            stops: [
                .init(color: .clear, location: 0.0),
                .init(color: .black, location: f),
                .init(color: .black, location: max(f, 1.0 - f)),
                .init(color: .clear, location: 1.0)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    @ViewBuilder
    private func frostOverlay(width: CGFloat, height: CGFloat) -> some View {
        if style == .frostBlur {
            let vDepth = min(height * 0.30, max(18, fadeSize))
            let hDepth = min(width * 0.25, max(16, fadeSize * 0.85))
            ZStack {
                if axis == .vertical || axis == .both {
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(height: vDepth)
                            .mask(
                                LinearGradient(
                                    colors: [.black.opacity(0.92), .black.opacity(0.45), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(height: vDepth)
                            .mask(
                                LinearGradient(
                                    colors: [.clear, .black.opacity(0.45), .black.opacity(0.92)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                }
                if axis == .horizontal || axis == .both {
                    HStack(spacing: 0) {
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(width: hDepth)
                            .mask(
                                LinearGradient(
                                    colors: [.black.opacity(0.90), .black.opacity(0.40), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(width: hDepth)
                            .mask(
                                LinearGradient(
                                    colors: [.clear, .black.opacity(0.40), .black.opacity(0.90)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                }
            }
            .padding(.top, max(0, topInset))
            .padding(.bottom, max(0, bottomInset))
            .frame(width: width, height: height)
            .allowsHitTesting(false)
        }
    }

    func body(content: Content) -> some View {
        let w = max(1, viewportSize.width)
        let h = max(1, viewportSize.height)
        if style == .none {
            content
        } else if axis == .vertical {
            content
                .mask(verticalMask(height: h))
                .overlay(frostOverlay(width: w, height: h))
        } else if axis == .horizontal {
            content
                .mask(horizontalMask(width: w))
                .overlay(frostOverlay(width: w, height: h))
        } else {
            content
                .mask(verticalMask(height: h))
                .mask(horizontalMask(width: w))
                .overlay(frostOverlay(width: w, height: h))
        }
    }
}

struct StudioDepthScrollItemModifier: ViewModifier {
    let enabled: Bool
    let itemCenterY: CGFloat
    let itemHeight: CGFloat
    let scrollOffset: CGFloat
    let viewportHeight: CGFloat
    let fadeSize: CGFloat
    let isProtected: Bool

    func body(content: Content) -> some View {
        if !enabled || isProtected || viewportHeight <= 20 {
            content
        } else {
            let zone = max(36, fadeSize * 1.45)
            let visY = itemCenterY + scrollOffset
            let topDist = visY - itemHeight * 0.45
            let botDist = viewportHeight - (visY + itemHeight * 0.45)
            let minDist = min(topDist, botDist)
            let t = max(0.0, min(1.0, (zone - minDist) / zone))
            let scale = 1.0 - 0.075 * t
            let alpha = 1.0 - 0.28 * t
            content
                .scaleEffect(scale)
                .opacity(alpha)
        }
    }
}
