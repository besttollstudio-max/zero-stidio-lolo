import SwiftUI
import UIKit

extension Color {
    init(studioHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (20, 23, 31)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: 1)
    }
}

enum StudioHaptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func soft() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func selection() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

struct StudioTapScaleStyle: ButtonStyle {
    var scale: CGFloat = 0.965
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - 5 Synchronized Theme Packs (Minimalist, Hacker, Cyber Neon, Gold, Arctic Glass)

struct StudioThemePack: Identifiable, Equatable {
    let id: String
    let name: String
    let subtitle: String
    let bgHex: String
    let cardHex: String
    let sunkenHex: String
    let elevatedHex: String
    let accentHex: String
    let secondHex: String
    let borderHex: String
    let mutedTextHex: String
    let defaultRadius: Double
    let defaultBorder: StudioBorderStyle
    let defaultSurface: StudioSurfaceStyle

    var bg: Color { Color(studioHex: bgHex) }
    var card: Color { Color(studioHex: cardHex) }
    var sunken: Color { Color(studioHex: sunkenHex) }
    var elevated: Color { Color(studioHex: elevatedHex) }
    var accent: Color { Color(studioHex: accentHex) }
    var second: Color { Color(studioHex: secondHex) }
    var border: Color { Color(studioHex: borderHex) }
    var mutedText: Color { Color(studioHex: mutedTextHex) }
}

enum StudioBorderStyle: String, CaseIterable, Identifiable, Codable {
    case thin   = "thin"
    case bold   = "bold"
    case dashed = "dashed"
    case glow   = "glow"
    case none   = "none"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .thin:   return "Viền Mảnh"
        case .bold:   return "Viền Dày"
        case .dashed: return "Nét Đứt"
        case .glow:   return "Phát Sáng"
        case .none:   return "Không Viền"
        }
    }
}

enum StudioSurfaceStyle: String, CaseIterable, Identifiable, Codable {
    case flat    = "flat"
    case glass   = "glass"
    case sunken  = "sunken"
    case outline = "outline"
    case shadow  = "shadow"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .flat:    return "Phẳng Tối"
        case .glass:   return "Kính Mờ"
        case .sunken:  return "Chìm Sâu"
        case .outline: return "Chỉ Viền"
        case .shadow:  return "Đổ Bóng"
        }
    }
}

enum StudioGapStyle: String, CaseIterable, Identifiable, Codable {
    case tight   = "tight"
    case regular = "regular"
    case airy    = "airy"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .tight:   return "Khít"
        case .regular: return "Chuẩn"
        case .airy:    return "Thoáng"
        }
    }

    var spacing: CGFloat {
        switch self {
        case .tight:   return 8
        case .regular: return 13
        case .airy:    return 18
        }
    }
}

enum StudioHeightScale: String, CaseIterable, Identifiable, Codable {
    case compact = "compact"
    case normal  = "normal"
    case tall    = "tall"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .compact: return "Gọn"
        case .normal:  return "Chuẩn"
        case .tall:    return "Cao"
        }
    }

    var multiplier: CGFloat {
        switch self {
        case .compact: return 0.80
        case .normal:  return 1.00
        case .tall:    return 1.26
        }
    }
}

enum StudioThemeCatalog {
    static let all: [StudioThemePack] = [
        StudioThemePack(
            id: "minimal",
            name: "Tối Giản",
            subtitle: "Obsidian · Cyan chuẩn Apple",
            bgHex: "#0A0C10", cardHex: "#141720", sunkenHex: "#0E1118", elevatedHex: "#1C212E",
            accentHex: "#56D6F8", secondHex: "#40E894", borderHex: "#272F40", mutedTextHex: "#8792A8",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "hacker",
            name: "Hacker",
            subtitle: "Matrix · Lục Bảo sắc cạnh",
            bgHex: "#060D0A", cardHex: "#0C1813", sunkenHex: "#08120E", elevatedHex: "#12241C",
            accentHex: "#40E894", secondHex: "#2DD4BF", borderHex: "#1B3F30", mutedTextHex: "#6FA68D",
            defaultRadius: 6, defaultBorder: .thin, defaultSurface: .sunken
        ),
        StudioThemePack(
            id: "cyber",
            name: "Cyber Neon",
            subtitle: "Đêm Tím · Hồng phát sáng",
            bgHex: "#0C0914", cardHex: "#171126", sunkenHex: "#100B1C", elevatedHex: "#221938",
            accentHex: "#F472B6", secondHex: "#38BDF8", borderHex: "#4A2559", mutedTextHex: "#A48CB8",
            defaultRadius: 12, defaultBorder: .glow, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "gold",
            name: "Hoàng Kim",
            subtitle: "VIP 24K · Sang trọng bóng",
            bgHex: "#110E08", cardHex: "#1C170E", sunkenHex: "#141009", elevatedHex: "#282115",
            accentHex: "#F8C040", secondHex: "#FB923C", borderHex: "#4A3B1B", mutedTextHex: "#ADA082",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "glass",
            name: "Kính Mờ",
            subtitle: "Arctic · Bo tròn siêu mềm",
            bgHex: "#0B111D", cardHex: "#151F33", sunkenHex: "#0E1626", elevatedHex: "#1E2C47",
            accentHex: "#38BDF8", secondHex: "#94A3B8", borderHex: "#2C4166", mutedTextHex: "#8BA2C4",
            defaultRadius: 24, defaultBorder: .thin, defaultSurface: .glass
        )
    ]

    static func pack(id: String) -> StudioThemePack {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
