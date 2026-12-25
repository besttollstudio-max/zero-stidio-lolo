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

// MARK: - 4 Theme Style Groups · 15 Synchronized Theme Packs

enum StudioThemeGroup: String, CaseIterable, Identifiable {
    case adminMinimal = "admin_minimal"
    case techOps      = "tech_ops"
    case luxuryNeon   = "luxury_neon"
    case lightBold    = "light_bold"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .adminMinimal: return "ADMIN & TỐI GIẢN (DARK MODE)"
        case .techOps:      return "KỸ THUẬT & CÔNG NGHỆ (OPS)"
        case .luxuryNeon:   return "NỔI BẬT, KÍNH MỜ & NEON"
        case .lightBold:    return "SÁNG APPLE & PHÁ CÁCH (LIGHT)"
        }
    }
}

struct StudioThemePack: Identifiable, Equatable {
    let id: String
    let group: StudioThemeGroup
    let badge: String
    let name: String
    let subtitle: String
    let isLight: Bool
    let bgHex: String
    let cardHex: String
    let sunkenHex: String
    let elevatedHex: String
    let accentHex: String
    let secondHex: String
    let borderHex: String
    let primaryTextHex: String
    let mutedTextHex: String
    let accentTextHex: String
    let secondTextHex: String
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
    var primaryText: Color { Color(studioHex: primaryTextHex) }
    var mutedText: Color { Color(studioHex: mutedTextHex) }
    var accentText: Color { Color(studioHex: accentTextHex) }
    var secondText: Color { Color(studioHex: secondTextHex) }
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
        case .flat:    return "Phẳng Chuẩn"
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
        // ===== 1. ADMIN & TỐI GIẢN (4) =====
        StudioThemePack(
            id: "zero_admin", group: .adminMinimal, badge: "ADMIN",
            name: "Admin Dark",
            subtitle: "Obsidian Dark Mode · Chuẩn ZERO DEPLOY & App Admin",
            isLight: false,
            bgHex: "#0C0E12", cardHex: "#14171F", sunkenHex: "#1A1E28", elevatedHex: "#1E2433",
            accentHex: "#56D6F8", secondHex: "#40E894", borderHex: "#2B3447",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8792A8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "minimal", group: .adminMinimal, badge: "APPLE",
            name: "Tối Giản",
            subtitle: "Minimalist Dark · Bo mềm thoáng mắt",
            isLight: false,
            bgHex: "#0A0C10", cardHex: "#141720", sunkenHex: "#0E1118", elevatedHex: "#1C212E",
            accentHex: "#56D6F8", secondHex: "#40E894", borderHex: "#272F40",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8792A8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "amoled", group: .adminMinimal, badge: "OLED",
            name: "AMOLED Đen",
            subtitle: "True Black #000000 · Siêu tương phản, tiết kiệm pin",
            isLight: false,
            bgHex: "#000000", cardHex: "#0B0D11", sunkenHex: "#06070A", elevatedHex: "#151821",
            accentHex: "#F1F5F9", secondHex: "#38BDF8", borderHex: "#222633",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#7D8596", accentTextHex: "#050608", secondTextHex: "#050608",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "titanium", group: .adminMinimal, badge: "PRO",
            name: "Titan Xám",
            subtitle: "Graphite Titanium · Xám kim loại & Hổ phách",
            isLight: false,
            bgHex: "#111214", cardHex: "#1B1C20", sunkenHex: "#141518", elevatedHex: "#25272D",
            accentHex: "#E4E4E7", secondHex: "#F59E0B", borderHex: "#32343D",
            primaryTextHex: "#FAFAFA", mutedTextHex: "#9A9DA8", accentTextHex: "#101114", secondTextHex: "#101114",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),

        // ===== 2. KỸ THUẬT & CÔNG NGHỆ (4) =====
        StudioThemePack(
            id: "hacker", group: .techOps, badge: "MATRIX",
            name: "Hacker",
            subtitle: "Matrix Terminal · Lục Bảo sắc cạnh",
            isLight: false,
            bgHex: "#060D0A", cardHex: "#0C1813", sunkenHex: "#08120E", elevatedHex: "#12241C",
            accentHex: "#40E894", secondHex: "#2DD4BF", borderHex: "#1B3F30",
            primaryTextHex: "#E8FFF3", mutedTextHex: "#6FA68D", accentTextHex: "#04100A", secondTextHex: "#04100A",
            defaultRadius: 6, defaultBorder: .thin, defaultSurface: .sunken
        ),
        StudioThemePack(
            id: "linear", group: .techOps, badge: "SAAS",
            name: "Linear Tím",
            subtitle: "Midnight Indigo · Chuẩn Dashboard SaaS cao cấp",
            isLight: false,
            bgHex: "#0B0C14", cardHex: "#141626", sunkenHex: "#0E101C", elevatedHex: "#1D2038",
            accentHex: "#818CF8", secondHex: "#38BDF8", borderHex: "#2C3052",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8C92B8", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "crimson", group: .techOps, badge: "7 BOT",
            name: "Đỏ An Ninh",
            subtitle: "Crimson Red Ops · Cảnh báo, tường lửa & kiểm soát",
            isLight: false,
            bgHex: "#11090B", cardHex: "#1C1014", sunkenHex: "#140B0E", elevatedHex: "#29161C",
            accentHex: "#F8525E", secondHex: "#FBBF24", borderHex: "#4A2029",
            primaryTextHex: "#FFF1F2", mutedTextHex: "#B3848E", accentTextHex: "#FFFFFF", secondTextHex: "#12090B",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "nord", group: .techOps, badge: "SLATE",
            name: "Bắc Âu Nord",
            subtitle: "Nord Frost · Xanh xám dịu mắt làm việc cả ngày",
            isLight: false,
            bgHex: "#12161E", cardHex: "#1C222E", sunkenHex: "#161B24", elevatedHex: "#252D3D",
            accentHex: "#88C0D0", secondHex: "#A3BE8C", borderHex: "#313C4F",
            primaryTextHex: "#ECEFF4", mutedTextHex: "#8D99AE", accentTextHex: "#0E1218", secondTextHex: "#0E1218",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),

        // ===== 3. NỔI BẬT, KÍNH MỜ & NEON (5) =====
        StudioThemePack(
            id: "cyber", group: .luxuryNeon, badge: "NEON",
            name: "Cyber Neon",
            subtitle: "Đêm Tím · Hồng phát sáng tương lai",
            isLight: false,
            bgHex: "#0C0914", cardHex: "#171126", sunkenHex: "#100B1C", elevatedHex: "#221938",
            accentHex: "#F472B6", secondHex: "#38BDF8", borderHex: "#4A2559",
            primaryTextHex: "#FDF4FF", mutedTextHex: "#A48CB8", accentTextHex: "#0C0914", secondTextHex: "#0C0914",
            defaultRadius: 12, defaultBorder: .glow, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "gold", group: .luxuryNeon, badge: "VIP 24K",
            name: "Hoàng Kim",
            subtitle: "Executive Gold · Sang trọng ánh vàng đổ bóng",
            isLight: false,
            bgHex: "#110E08", cardHex: "#1C170E", sunkenHex: "#141009", elevatedHex: "#282115",
            accentHex: "#F8C040", secondHex: "#FB923C", borderHex: "#4A3B1B",
            primaryTextHex: "#FFFBEB", mutedTextHex: "#ADA082", accentTextHex: "#120F08", secondTextHex: "#120F08",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "glass", group: .luxuryNeon, badge: "GLASS",
            name: "Kính Mờ",
            subtitle: "Arctic Glassmorphism · Bo tròn siêu mềm",
            isLight: false,
            bgHex: "#0B111D", cardHex: "#151F33", sunkenHex: "#0E1626", elevatedHex: "#1E2C47",
            accentHex: "#38BDF8", secondHex: "#94A3B8", borderHex: "#2C4166",
            primaryTextHex: "#F0F9FF", mutedTextHex: "#8BA2C4", accentTextHex: "#09101C", secondTextHex: "#09101C",
            defaultRadius: 24, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "sunset", group: .luxuryNeon, badge: "WARM",
            name: "Hoàng Hôn",
            subtitle: "Amber Coral · Cam san hô ấm áp hiện đại",
            isLight: false,
            bgHex: "#140D0C", cardHex: "#211514", sunkenHex: "#19100F", elevatedHex: "#2F1E1C",
            accentHex: "#FB923C", secondHex: "#F43F5E", borderHex: "#4F2D27",
            primaryTextHex: "#FFF7ED", mutedTextHex: "#B8938B", accentTextHex: "#140D0C", secondTextHex: "#FFFFFF",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "royal", group: .luxuryNeon, badge: "ROYAL",
            name: "Tím Hoàng Gia",
            subtitle: "Royal Amethyst · Tím ngọc & ánh kim",
            isLight: false,
            bgHex: "#0F0A1A", cardHex: "#1A122B", sunkenHex: "#130D20", elevatedHex: "#251A3D",
            accentHex: "#C084FC", secondHex: "#FACC15", borderHex: "#422E6B",
            primaryTextHex: "#FAF5FF", mutedTextHex: "#A391C4", accentTextHex: "#0F0A1A", secondTextHex: "#0F0A1A",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),

        // ===== 4. SÁNG APPLE & PHÁ CÁCH (2) =====
        StudioThemePack(
            id: "apple_light", group: .lightBold, badge: "LIGHT",
            name: "Sáng Apple",
            subtitle: "Clean iOS Light · Trắng tinh gọn chuẩn App Store",
            isLight: true,
            bgHex: "#F2F4F8", cardHex: "#FFFFFF", sunkenHex: "#E8ECF3", elevatedHex: "#FFFFFF",
            accentHex: "#007AFF", secondHex: "#16A34A", borderHex: "#D6DCE8",
            primaryTextHex: "#0F172A", mutedTextHex: "#64748B", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "brutal", group: .lightBold, badge: "BRUTAL",
            name: "Brutalist",
            subtitle: "Neo-Brutalism · Viền đen đậm & vàng chanh cá tính",
            isLight: true,
            bgHex: "#FAF6EE", cardHex: "#FFFFFF", sunkenHex: "#F1EBDD", elevatedHex: "#FFFFFF",
            accentHex: "#FACC15", secondHex: "#F97316", borderHex: "#18181B",
            primaryTextHex: "#111111", mutedTextHex: "#57534E", accentTextHex: "#111111", secondTextHex: "#FFFFFF",
            defaultRadius: 4, defaultBorder: .bold, defaultSurface: .flat
        )
    ]

    static func pack(id: String) -> StudioThemePack {
        all.first(where: { $0.id == id }) ?? all[0]
    }

    static func packs(in group: StudioThemeGroup) -> [StudioThemePack] {
        all.filter { $0.group == group }
    }
}
