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
