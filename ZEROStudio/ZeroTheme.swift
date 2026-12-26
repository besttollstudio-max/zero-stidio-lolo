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
}

enum StudioSemanticTone: String, CaseIterable, Identifiable, Codable {
    case cyan    = "cyan"
    case green   = "green"
    case amber   = "amber"
    case gold    = "gold"
    case red     = "red"
    case purple  = "purple"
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
        case .neutral: return ZeroTheme.bgBtnMuted
        case .muted:   return ZeroTheme.bgInput
        case .onColor: return ZeroTheme.bgBtnPrimary
        }
    }

    var onSolidText: Color {
        switch self {
        case .cyan, .green, .amber, .gold, .neutral, .onColor:
            return Color(red: 8/255, green: 10/255, blue: 14/255)
        case .red, .purple, .muted:
            return ZeroTheme.textWhite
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
