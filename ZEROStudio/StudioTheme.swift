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
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func error() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

struct StudioTapScaleStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.86 : 1.0)
            .animation(.spring(response: 0.16, dampingFraction: 0.78), value: configuration.isPressed)
    }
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
        case .flat:    return "Phẳng"
        case .glass:   return "Kính Mờ"
        case .sunken:  return "Chìm Sâu"
        case .outline: return "Chỉ Viền"
        case .shadow:  return "Đổ Bóng"
        }
    }
}

// MARK: - 7 Theme Groups · 100 Synchronized Famous-App Theme Packs

enum StudioThemeGroup: String, CaseIterable, Identifiable {
    case service = "service"
    case social  = "social"
    case finance = "finance"
    case admin   = "admin"
    case luxury  = "luxury"
    case game    = "game"
    case light   = "light"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .service: return "Dịch Vụ"
        case .social:  return "MXH"
        case .finance: return "Crypto"
        case .admin:   return "Admin"
        case .luxury:  return "Sang"
        case .game:    return "Game"
        case .light:   return "Sáng"
        }
    }
}

struct StudioThemePack: Identifiable, Equatable {
    let id: String
    let group: StudioThemeGroup
    let name: String
    let badge: String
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

    var headerTopColor: Color {
        switch id {
        case "momo_pink":     return Color(studioHex: "#A50064")
        case "service_pro":   return Color(studioHex: "#1D4ED8")
        case "super_green":   return Color(studioHex: "#00A047")
        case "ecom_orange":   return Color(studioHex: "#DF3B1C")
        case "lazada_blue":   return Color(studioHex: "#0B0F5C")
        case "tiki_sky":      return Color(studioHex: "#0B74E5")
        case "zalopay_blue":  return Color(studioHex: "#005CE6")
        case "vnpay_qr":      return Color(studioHex: "#0068D6")
        case "bank_vip":      return Color(studioHex: "#0D1E3A")
        case "techcombank":   return Color(studioHex: "#C80410")
        case "mb_royal":      return Color(studioHex: "#141FA8")
        case "tpbank_purple": return Color(studioHex: "#4C1D95")
        case "vcb_emerald":   return Color(studioHex: "#065F46")
        case "stripe_clean":  return Color(studioHex: "#4F46E5")
        case "be_yellow":     return Color(studioHex: "#18181C")
        case "zero_admin":    return Color(studioHex: "#0E131D")
        case "github_dark":   return Color(studioHex: "#161B22")
        case "vercel_black":  return Color(studioHex: "#000000")
        case "vscode_dark":   return Color(studioHex: "#252526")
        case "supabase_db":   return Color(studioHex: "#161616")
        case "linear":        return Color(studioHex: "#111322")
        case "crimson":       return Color(studioHex: "#230F14")
        case "hacker":        return Color(studioHex: "#0A1A13")
        case "dracula":       return Color(studioHex: "#21222C")
        case "minimal":       return Color(studioHex: "#12151E")
        case "amoled":        return Color(studioHex: "#000000")
        case "titanium":      return Color(studioHex: "#191A1F")
        case "monochrome":    return Color(studioHex: "#111111")
        case "nord":          return Color(studioHex: "#1A202C")
        case "tiktok_live":   return Color(studioHex: "#09090B")
        case "telegram_night": return Color(studioHex: "#17212B")
        case "discord_dark":  return Color(studioHex: "#1E1F22")
        case "spotify_dark":  return Color(studioHex: "#121212")
        case "netflix_cine":  return Color(studioHex: "#0A0A0A")
        case "youtube_dark":  return Color(studioHex: "#0F0F0F")
        case "binance_gold":  return Color(studioHex: "#0B0E11")
        case "bybit_amber":   return Color(studioHex: "#101014")
        case "okx_black":     return Color(studioHex: "#000000")
        case "tradingview":   return Color(studioHex: "#131722")
        case "bloomberg_pro": return Color(studioHex: "#070707")
        case "metamask_fox":  return Color(studioHex: "#121316")
        case "trust_wallet":  return Color(studioHex: "#0B0F1A")
        case "phantom_sol":   return Color(studioHex: "#14121B")
        case "tonkeeper":     return Color(studioHex: "#10161F")
        case "coinbase_blue": return Color(studioHex: "#0A0B0D")
        case "robinhood_neo": return Color(studioHex: "#000000")
        case "instagram_rose": return Color(studioHex: "#E1306C")
        case "facebook_blue":  return Color(studioHex: "#1877F2")
        case "threads_x":      return Color(studioHex: "#000000")
        case "zalo_clean":     return Color(studioHex: "#0068FF")
        case "whatsapp_dark":  return Color(studioHex: "#111B21")
        case "pinterest_red":  return Color(studioHex: "#E60023")
        case "reddit_orange":  return Color(studioHex: "#0B1416")
        case "apple_music":    return Color(studioHex: "#0D0D0F")
        case "twitch_purple":  return Color(studioHex: "#0E0E10")
        case "cashapp_neon":   return Color(studioHex: "#00D632")
        case "wise_lime":      return Color(studioHex: "#0E1C0E")
        case "black_card":     return Color(studioHex: "#08080A")
        case "playstation":    return Color(studioHex: "#080E1E")
        case "xbox_green":     return Color(studioHex: "#0E120E")
        case "nintendo_red":   return Color(studioHex: "#E60012")
        case "esports_rgb", "razer_toxic", "rog_crimson": return Color(studioHex: "#0B0D14")
        case "duolingo_fun":   return Color(studioHex: "#58CC02")
        case "notion_paper":   return Color(studioHex: "#FFFFFF")
        case "health_med":     return Color(studioHex: "#0EA5A4")
        case "kindle_sepia":   return Color(studioHex: "#F4ECD8")
        case "apple_light":    return Color(studioHex: "#F2F2F7")
        case "liquid_glass", "glass", "gold", "cyber", "royal", "emerald_vip", "deep_ocean", "platinum_lux", "ruby_velvet", "sapphire_night", "rose_gold", "aurora_borealis", "obsidian_violet":
            return Color(studioHex: "#0B101D")
        case "espresso":      return Color(studioHex: "#1C120E")
        case "forest_dark":   return Color(studioHex: "#0B1912")
        case "sunset":        return Color(studioHex: "#241118")
        case "tet_lunar":     return Color(studioHex: "#B91C1C")
        case "neumorph_soft": return Color(studioHex: "#E0E5EC")
        case "clay_3d":       return Color(studioHex: "#EDE7F6")
        case "blueprint_cad": return Color(studioHex: "#0A2444")
        case "brutal":        return Color(studioHex: "#FDE047")
        default:              return accent
        }
    }

    var headerBottomColor: Color {
        switch id {
        case "bank_vip":      return Color(studioHex: "#1B365D")
        case "be_yellow":     return Color(studioHex: "#26262E")
        case "vcb_emerald":   return Color(studioHex: "#0D8A5E")
        case "mb_royal":      return Color(studioHex: "#2563EB")
        case "tpbank_purple": return Color(studioHex: "#7C3AED")
        case "vnpay_qr":      return Color(studioHex: "#1B8AF5")
        case "zalopay_blue":  return Color(studioHex: "#1884FF")
        case "zero_admin":    return Color(studioHex: "#172033")
        case "github_dark":   return Color(studioHex: "#0D1117")
        case "vercel_black":  return Color(studioHex: "#0E0E0E")
        case "vscode_dark":   return Color(studioHex: "#1E1E1E")
        case "supabase_db":   return Color(studioHex: "#1F2924")
        case "linear":        return Color(studioHex: "#1A1E36")
        case "crimson":       return Color(studioHex: "#38151D")
        case "hacker":        return Color(studioHex: "#102C20")
        case "dracula":       return Color(studioHex: "#2B2D42")
        case "minimal":       return Color(studioHex: "#1A1F2E")
        case "amoled":        return Color(studioHex: "#0D1017")
        case "titanium":      return Color(studioHex: "#24262D")
        case "monochrome":    return Color(studioHex: "#1D1D1D")
        case "nord":          return Color(studioHex: "#252D3D")
        case "tiktok_live":   return Color(studioHex: "#16161C")
        case "telegram_night": return Color(studioHex: "#1F2C3A")
        case "discord_dark":  return Color(studioHex: "#2B2D31")
        case "spotify_dark":  return Color(studioHex: "#193323")
        case "netflix_cine":  return Color(studioHex: "#1E0B0D")
        case "youtube_dark":  return Color(studioHex: "#1B1B1B")
        case "binance_gold":  return Color(studioHex: "#181A20")
        case "bybit_amber":   return Color(studioHex: "#1A1B20")
        case "okx_black":     return Color(studioHex: "#121212")
        case "tradingview":   return Color(studioHex: "#1E222D")
        case "bloomberg_pro": return Color(studioHex: "#141414")
        case "metamask_fox":  return Color(studioHex: "#1C1E23")
        case "trust_wallet":  return Color(studioHex: "#141B2D")
        case "phantom_sol":   return Color(studioHex: "#211E2D")
        case "tonkeeper":     return Color(studioHex: "#1D2633")
        case "coinbase_blue": return Color(studioHex: "#141519")
        case "robinhood_neo": return Color(studioHex: "#111413")
        case "instagram_rose": return Color(studioHex: "#F77737")
        case "facebook_blue":  return Color(studioHex: "#1565D8")
        case "threads_x":      return Color(studioHex: "#101010")
        case "zalo_clean":     return Color(studioHex: "#0088FF")
        case "whatsapp_dark":  return Color(studioHex: "#16242C")
        case "pinterest_red":  return Color(studioHex: "#BD081C")
        case "reddit_orange":  return Color(studioHex: "#131F23")
        case "apple_music":    return Color(studioHex: "#261016")
        case "twitch_purple":  return Color(studioHex: "#211538")
        case "cashapp_neon":   return Color(studioHex: "#00B82B")
        case "wise_lime":      return Color(studioHex: "#162B16")
        case "black_card":     return Color(studioHex: "#1B1B22")
        case "playstation":    return Color(studioHex: "#102350")
        case "xbox_green":     return Color(studioHex: "#163016")
        case "nintendo_red":   return Color(studioHex: "#C70010")
        case "esports_rgb", "razer_toxic", "rog_crimson": return Color(studioHex: "#1A1E2E")
        case "duolingo_fun":   return Color(studioHex: "#46A302")
        case "notion_paper":   return Color(studioHex: "#FBFBFA")
        case "health_med":     return Color(studioHex: "#0D9488")
        case "kindle_sepia":   return Color(studioHex: "#E8DEC5")
        case "apple_light":    return Color(studioHex: "#E5E5EA")
        case "liquid_glass", "glass", "gold", "cyber", "royal", "emerald_vip", "deep_ocean", "platinum_lux", "ruby_velvet", "sapphire_night", "rose_gold", "aurora_borealis", "obsidian_violet":
            return Color(studioHex: "#172038")
        case "espresso":      return Color(studioHex: "#2E1E16")
        case "forest_dark":   return Color(studioHex: "#142D20")
        case "sunset":        return Color(studioHex: "#3D1B26")
        case "tet_lunar":     return Color(studioHex: "#991B1B")
        case "neumorph_soft": return Color(studioHex: "#D1D9E6")
        case "clay_3d":       return Color(studioHex: "#DDD4F0")
        case "blueprint_cad": return Color(studioHex: "#123A6B")
        case "brutal":        return Color(studioHex: "#FACC15")
        default:              return accent
        }
    }
}

enum StudioThemeCatalog {
    private static let servicePacks: [StudioThemePack] = [
        StudioThemePack(
            id: "service_pro", group: .service, name: "Dịch Vụ Pro", badge: "SMM",
            subtitle: "App đặt đơn dịch vụ · Xanh điện tử tràn viền 1-1", isLight: false,
            bgHex: "#0B1120", cardHex: "#131C31", sunkenHex: "#0E1629", elevatedHex: "#1A2742",
            accentHex: "#3B82F6", secondHex: "#22C55E", borderHex: "#1F2D4A",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8FA3C4", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "momo_pink", group: .service, name: "Ví MoMo", badge: "MOMO",
            subtitle: "Ví điện tử · Hồng MoMo tràn viền chuẩn 1-1", isLight: true,
            bgHex: "#F2F4F8", cardHex: "#FFFFFF", sunkenHex: "#F3F4F8", elevatedHex: "#FFFFFF",
            accentHex: "#D82D8B", secondHex: "#A50064", borderHex: "#E8EBF0",
            primaryTextHex: "#18191D", mutedTextHex: "#767B88", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "super_green", group: .service, name: "Grab Xanh", badge: "GRAB",
            subtitle: "Siêu app gọi xe & giao nhanh · Tràn viền chuẩn 1-1", isLight: true,
            bgHex: "#F5F7F9", cardHex: "#FFFFFF", sunkenHex: "#EDF3F0", elevatedHex: "#FFFFFF",
            accentHex: "#00B14F", secondHex: "#0EA5E9", borderHex: "#E4EAE7",
            primaryTextHex: "#1A1D1F", mutedTextHex: "#6B7280", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "ecom_orange", group: .service, name: "Shopee Cam", badge: "SHOP",
            subtitle: "Sàn TMĐT & đặt đơn · Cam Shopee tràn viền 1-1", isLight: true,
            bgHex: "#F5F5F5", cardHex: "#FFFFFF", sunkenHex: "#F6F6F6", elevatedHex: "#FFFFFF",
            accentHex: "#EE4D2D", secondHex: "#F59E0B", borderHex: "#EAEAEA",
            primaryTextHex: "#222222", mutedTextHex: "#757575", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "lazada_blue", group: .service, name: "Lazada Sàn", badge: "LAZ",
            subtitle: "Thương mại điện tử · Xanh Navy tràn viền 1-1", isLight: true,
            bgHex: "#F4F5F9", cardHex: "#FFFFFF", sunkenHex: "#EFEFF6", elevatedHex: "#FFFFFF",
            accentHex: "#0F146D", secondHex: "#F57224", borderHex: "#E5E7F0",
            primaryTextHex: "#14162E", mutedTextHex: "#6C708B", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "tiki_sky", group: .service, name: "Tiki Xanh", badge: "TIKI",
            subtitle: "Mua sắm & Giao 2H · Xanh Tiki tràn viền 1-1", isLight: true,
            bgHex: "#F5F5FA", cardHex: "#FFFFFF", sunkenHex: "#EDF4FD", elevatedHex: "#FFFFFF",
            accentHex: "#1A94FF", secondHex: "#00AB56", borderHex: "#E3EAF4",
            primaryTextHex: "#182032", mutedTextHex: "#6B768B", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "zalopay_blue", group: .service, name: "ZaloPay", badge: "ZPAY",
            subtitle: "Ví thanh toán nhanh · Xanh Zalo tràn viền 1-1", isLight: true,
            bgHex: "#FFFFFF", cardHex: "#FFFFFF", sunkenHex: "#F0F6FD", elevatedHex: "#FFFFFF",
            accentHex: "#0068FF", secondHex: "#00C853", borderHex: "#E6EEF8",
            primaryTextHex: "#111D32", mutedTextHex: "#64748B", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "vnpay_qr", group: .service, name: "VNPay QR", badge: "VNPAY",
            subtitle: "Ví VNPAY · Xanh tươi & nền trắng chuẩn 1-1", isLight: true,
            bgHex: "#FFFFFF", cardHex: "#FFFFFF", sunkenHex: "#EFF5FC", elevatedHex: "#FFFFFF",
            accentHex: "#0068D6", secondHex: "#ED1C24", borderHex: "#E8EEF5",
            primaryTextHex: "#102033", mutedTextHex: "#64748B", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "bank_vip", group: .service, name: "Ngân Hàng VIP", badge: "BANK",
            subtitle: "Private Banking · Navy + Vàng 24K tràn viền 1-1", isLight: false,
            bgHex: "#081426", cardHex: "#0F213B", sunkenHex: "#0B192E", elevatedHex: "#162E52",
            accentHex: "#EAB308", secondHex: "#38BDF8", borderHex: "#1F3B63",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#89A3C7", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "techcombank", group: .service, name: "Ngân Hàng Đỏ", badge: "TCB",
            subtitle: "Techcombank Mobile · Trắng Đỏ tràn viền 1-1", isLight: true,
            bgHex: "#F5F5F7", cardHex: "#FFFFFF", sunkenHex: "#F2EFEF", elevatedHex: "#FFFFFF",
            accentHex: "#E30613", secondHex: "#18181B", borderHex: "#E6E1E1",
            primaryTextHex: "#141416", mutedTextHex: "#71717A", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "mb_royal", group: .service, name: "MB Bank", badge: "MB",
            subtitle: "App MBBank · Xanh hoàng gia tràn viền 1-1", isLight: false,
            bgHex: "#0B1026", cardHex: "#141C3D", sunkenHex: "#0E142E", elevatedHex: "#1C2754",
            accentHex: "#3B82F6", secondHex: "#F43F5E", borderHex: "#243266",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8FA0D4", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "tpbank_purple", group: .service, name: "TPBank Tím", badge: "TPB",
            subtitle: "TPBank ChatPay & LiveBank · Tím tràn viền 1-1", isLight: false,
            bgHex: "#140A24", cardHex: "#21123B", sunkenHex: "#190D2E", elevatedHex: "#2C184F",
            accentHex: "#A855F7", secondHex: "#FB923C", borderHex: "#3C2169",
            primaryTextHex: "#FAF5FF", mutedTextHex: "#AA92CC", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "vcb_emerald", group: .service, name: "VCB Xanh Lá", badge: "VCB",
            subtitle: "VCB Digibank · Lục bảo tràn viền 1-1", isLight: false,
            bgHex: "#061710", cardHex: "#0C261B", sunkenHex: "#081E15", elevatedHex: "#123627",
            accentHex: "#22C55E", secondHex: "#84CC16", borderHex: "#1A4533",
            primaryTextHex: "#ECFDF5", mutedTextHex: "#81B39C", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "stripe_clean", group: .service, name: "Stripe Billing", badge: "STRIPE",
            subtitle: "Stripe SaaS Dashboard · Tràn viền chuẩn 1-1", isLight: true,
            bgHex: "#F6F9FC", cardHex: "#FFFFFF", sunkenHex: "#EDF2F8", elevatedHex: "#FFFFFF",
            accentHex: "#635BFF", secondHex: "#00D4B6", borderHex: "#DCE4EF",
            primaryTextHex: "#0A2540", mutedTextHex: "#5F728B", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "be_yellow", group: .service, name: "Be Vàng Đen", badge: "BE",
            subtitle: "Siêu app Be & Ví Cake · Vàng Đen tràn viền 1-1", isLight: false,
            bgHex: "#0E0E10", cardHex: "#18181C", sunkenHex: "#121215", elevatedHex: "#222228",
            accentHex: "#FACC15", secondHex: "#38BDF8", borderHex: "#2C2C34",
            primaryTextHex: "#FAFAFA", mutedTextHex: "#9A9AA6", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        )
    ]

    private static let socialPacks: [StudioThemePack] = [
        StudioThemePack(
            id: "tiktok_live", group: .social, name: "TikTok Live", badge: "TIKTOK",
            subtitle: "TikTok 1-1 · Video dọc, Phòng LIVE, Quà, Bình luận", isLight: false,
            bgHex: "#09090B", cardHex: "#141418", sunkenHex: "#0E0E12", elevatedHex: "#1E1E24",
            accentHex: "#FE2C55", secondHex: "#25F4EE", borderHex: "#27272E",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8E8E9B", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "telegram_night", group: .social, name: "Telegram Đêm", badge: "TELE",
            subtitle: "Telegram 1-1 · Stories, Thư mục, Phòng Chat, Kênh", isLight: false,
            bgHex: "#0E1621", cardHex: "#17212B", sunkenHex: "#121B24", elevatedHex: "#1F2C3A",
            accentHex: "#5EB5F7", secondHex: "#4CD964", borderHex: "#263647",
            primaryTextHex: "#F5F9FC", mutedTextHex: "#7E93A8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "discord_dark", group: .social, name: "Discord", badge: "DISC",
            subtitle: "Discord 1-1 · Cột Server, Kênh #, Phòng Voice, Nitro", isLight: false,
            bgHex: "#1E1F22", cardHex: "#2B2D31", sunkenHex: "#232428", elevatedHex: "#35373C",
            accentHex: "#5865F2", secondHex: "#23A55A", borderHex: "#3F4147",
            primaryTextHex: "#F2F3F5", mutedTextHex: "#949BA4", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "spotify_dark", group: .social, name: "Spotify Nhạc", badge: "SPOT",
            subtitle: "Spotify 1-1 · Lưới 2×4 Mix, Mini Player, Lyrics", isLight: false,
            bgHex: "#121212", cardHex: "#1C1C1C", sunkenHex: "#161616", elevatedHex: "#262626",
            accentHex: "#1DB954", secondHex: "#E2E8F0", borderHex: "#2E2E2E",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#A7A7A7", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "netflix_cine", group: .social, name: "Netflix Phim", badge: "NFLX",
            subtitle: "Netflix 1-1 · Hero Poster, Top 10, Tập phim, Phụ đề", isLight: false,
            bgHex: "#0A0A0A", cardHex: "#171717", sunkenHex: "#111111", elevatedHex: "#222222",
            accentHex: "#E50914", secondHex: "#F59E0B", borderHex: "#2E2E2E",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#9E9E9E", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 8, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "youtube_dark", group: .social, name: "YouTube Dark", badge: "YT",
            subtitle: "YouTube 1-1 · Feed 16:9, Watch, Shorts, Kênh ĐK", isLight: false,
            bgHex: "#0F0F0F", cardHex: "#1B1B1B", sunkenHex: "#141414", elevatedHex: "#262626",
            accentHex: "#FF0033", secondHex: "#3EA6FF", borderHex: "#303030",
            primaryTextHex: "#F1F1F1", mutedTextHex: "#AAAAAA", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "instagram_rose", group: .social, name: "Instagram", badge: "IG",
            subtitle: "Instagram 1-1 · Stories, Bài Ảnh Vuông, Reels, DM", isLight: true,
            bgHex: "#FAFAFA", cardHex: "#FFFFFF", sunkenHex: "#F3F3F5", elevatedHex: "#FFFFFF",
            accentHex: "#E1306C", secondHex: "#F77737", borderHex: "#E4E4E7",
            primaryTextHex: "#111111", mutedTextHex: "#71717A", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "threads_x", group: .social, name: "Threads / X", badge: "X",
            subtitle: "Threads / X 1-1 · Dòng Thread dọc, Repost, Xu hướng", isLight: false,
            bgHex: "#000000", cardHex: "#101010", sunkenHex: "#080808", elevatedHex: "#1A1A1A",
            accentHex: "#FFFFFF", secondHex: "#1D9BF0", borderHex: "#262626",
            primaryTextHex: "#F5F5F5", mutedTextHex: "#777777", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "facebook_blue", group: .social, name: "Facebook", badge: "FB",
            subtitle: "Facebook 1-1 · Đăng bài, Story dọc, Newsfeed, Watch", isLight: true,
            bgHex: "#F0F2F5", cardHex: "#FFFFFF", sunkenHex: "#E4E6EB", elevatedHex: "#FFFFFF",
            accentHex: "#1877F2", secondHex: "#42B72A", borderHex: "#D8DADF",
            primaryTextHex: "#050505", mutedTextHex: "#65676B", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "zalo_clean", group: .social, name: "Zalo Sáng", badge: "ZALO",
            subtitle: "Zalo 1-1 · Thanh xanh, Cloud, Nhật ký, Mini App", isLight: true,
            bgHex: "#F2F5F9", cardHex: "#FFFFFF", sunkenHex: "#E7EEF8", elevatedHex: "#FFFFFF",
            accentHex: "#0068FF", secondHex: "#00B8D9", borderHex: "#D2DFEE",
            primaryTextHex: "#0D1A2B", mutedTextHex: "#62748A", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "twitch_purple", group: .social, name: "Twitch Stream", badge: "TWITCH",
            subtitle: "Twitch 1-1 · Live 16:9, Chat Emote, Sub & Bits", isLight: false,
            bgHex: "#0E0E10", cardHex: "#18181B", sunkenHex: "#121215", elevatedHex: "#242429",
            accentHex: "#9146FF", secondHex: "#00F5D4", borderHex: "#32323A",
            primaryTextHex: "#EFEFF1", mutedTextHex: "#9999A8", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "apple_music", group: .social, name: "Apple Music", badge: "MUSIC",
            subtitle: "Apple Music 1-1 · Top Picks, Spatial Audio, Lyrics", isLight: false,
            bgHex: "#0D0D0F", cardHex: "#1A1A1E", sunkenHex: "#131316", elevatedHex: "#24242A",
            accentHex: "#FA2D48", secondHex: "#FF6B81", borderHex: "#2F2F37",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8E8E98", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "pinterest_red", group: .social, name: "Pinterest", badge: "PIN",
            subtitle: "Pinterest 1-1 · Lưới Masonry so le, Lưu Ghim đỏ", isLight: true,
            bgHex: "#FFFFFF", cardHex: "#F8F8F9", sunkenHex: "#EFEFF1", elevatedHex: "#FFFFFF",
            accentHex: "#E60023", secondHex: "#111111", borderHex: "#E2E2E6",
            primaryTextHex: "#111111", mutedTextHex: "#767676", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 22, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "reddit_orange", group: .social, name: "Reddit Đêm", badge: "REDDIT",
            subtitle: "Reddit 1-1 · Subreddit r/, Upvote/Downvote, Thread", isLight: false,
            bgHex: "#0B1416", cardHex: "#131F23", sunkenHex: "#0E181B", elevatedHex: "#1B2B30",
            accentHex: "#FF4500", secondHex: "#46D160", borderHex: "#273B42",
            primaryTextHex: "#F2F4F5", mutedTextHex: "#8BA2AD", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "whatsapp_dark", group: .social, name: "WhatsApp", badge: "WA",
            subtitle: "WhatsApp 1-1 · Chat mã hóa ✓✓, Status, Communities", isLight: false,
            bgHex: "#0B141A", cardHex: "#111B21", sunkenHex: "#0E171D", elevatedHex: "#1B2A33",
            accentHex: "#00A884", secondHex: "#53BDEB", borderHex: "#233540",
            primaryTextHex: "#E9EDEF", mutedTextHex: "#8696A0", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        )
    ]

    private static let financePacks: [StudioThemePack] = [
        StudioThemePack(
            id: "binance_gold", group: .finance, name: "Binance Sàn", badge: "BNB",
            subtitle: "Binance Pro 1-1 · Spot, Nến OHLC, Sổ Lệnh, Futures", isLight: false,
            bgHex: "#0B0E11", cardHex: "#181A20", sunkenHex: "#111418", elevatedHex: "#22262F",
            accentHex: "#F0B90B", secondHex: "#0ECB81", borderHex: "#2B3139",
            primaryTextHex: "#EAECEF", mutedTextHex: "#848E9C", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "okx_black", group: .finance, name: "OKX Web3", badge: "OKX",
            subtitle: "OKX 1-1 · Sàn | Web3 Switch, DEX Swap, Copy Trade", isLight: false,
            bgHex: "#000000", cardHex: "#121212", sunkenHex: "#0A0A0A", elevatedHex: "#1C1C1C",
            accentHex: "#BCFF2F", secondHex: "#FFFFFF", borderHex: "#262626",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8A8A8A", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "bybit_amber", group: .finance, name: "Bybit Trade", badge: "BYBIT",
            subtitle: "Sàn phái sinh · Đen nhám + Hổ phách sắc nét", isLight: false,
            bgHex: "#101014", cardHex: "#1A1B20", sunkenHex: "#141519", elevatedHex: "#24262E",
            accentHex: "#F7A600", secondHex: "#20B26C", borderHex: "#2E303A",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8D92A1", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "coinbase_blue", group: .finance, name: "Coinbase", badge: "COIN",
            subtitle: "Coinbase 1-1 · Portfolio Sparkline, Keypad Mua/Bán", isLight: false,
            bgHex: "#0A0B0D", cardHex: "#141519", sunkenHex: "#0E1014", elevatedHex: "#1D2026",
            accentHex: "#0052FF", secondHex: "#05B169", borderHex: "#282B33",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8A919E", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "metamask_fox", group: .finance, name: "MetaMask", badge: "FOX",
            subtitle: "MetaMask 1-1 · Multi-Chain, Swap, dApp Browser, Gas", isLight: false,
            bgHex: "#121316", cardHex: "#1C1E23", sunkenHex: "#16181C", elevatedHex: "#262930",
            accentHex: "#F6851B", secondHex: "#3B99FC", borderHex: "#313540",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#969CA8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "phantom_sol", group: .finance, name: "Phantom Ví", badge: "SOL",
            subtitle: "Phantom 1-1 · Solana Wallet, NFTs, Jupiter Swap, Stake", isLight: false,
            bgHex: "#14121B", cardHex: "#211E2D", sunkenHex: "#191724", elevatedHex: "#2C283D",
            accentHex: "#AB9FF2", secondHex: "#2EE59D", borderHex: "#3A3552",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#9E97B8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "tradingview", group: .finance, name: "TradingView", badge: "CHART",
            subtitle: "TradingView 1-1 · Watchlist, Superchart, Cảnh Báo Giá", isLight: false,
            bgHex: "#131722", cardHex: "#1E222D", sunkenHex: "#181C27", elevatedHex: "#2A2E39",
            accentHex: "#2962FF", secondHex: "#089981", borderHex: "#363A45",
            primaryTextHex: "#D1D4DC", mutedTextHex: "#787B86", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 8, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "bloomberg_pro", group: .finance, name: "Bloomberg", badge: "TERM",
            subtitle: "Thiết bị đầu cuối tài chính · Đen + Cam hổ phách", isLight: false,
            bgHex: "#070707", cardHex: "#121212", sunkenHex: "#0B0B0B", elevatedHex: "#1D1D1D",
            accentHex: "#FF8C00", secondHex: "#00D084", borderHex: "#2C2C2C",
            primaryTextHex: "#F5F5F5", mutedTextHex: "#8F8F8F", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 4, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "robinhood_neo", group: .finance, name: "Robinhood", badge: "STOCK",
            subtitle: "Đầu tư hiện đại · Đen tuyền + Xanh dạ quang", isLight: false,
            bgHex: "#000000", cardHex: "#111413", sunkenHex: "#090B0A", elevatedHex: "#1B211E",
            accentHex: "#00C805", secondHex: "#FF5000", borderHex: "#25302A",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8A9991", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "black_card", group: .finance, name: "Thẻ Đen VIP", badge: "BLACK",
            subtitle: "Black Card 1-1 · Thẻ kim loại, Concierge VIP, Lounge", isLight: false,
            bgHex: "#08080A", cardHex: "#131317", sunkenHex: "#0C0C0F", elevatedHex: "#1E1E24",
            accentHex: "#D4D4D8", secondHex: "#F8C040", borderHex: "#2E2E38",
            primaryTextHex: "#FAFAFA", mutedTextHex: "#868694", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "trust_wallet", group: .finance, name: "Trust Wallet", badge: "TRUST",
            subtitle: "Ví đa chuỗi · Xanh đen sâu + Xanh lam tươi", isLight: false,
            bgHex: "#0B0F1A", cardHex: "#141B2D", sunkenHex: "#0F1524", elevatedHex: "#1D2640",
            accentHex: "#3375BB", secondHex: "#0500FF", borderHex: "#273454",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8B9BB8", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "tonkeeper", group: .finance, name: "Tonkeeper", badge: "TON",
            subtitle: "Ví hệ TON · Xanh đêm sâu + Xanh băng sáng", isLight: false,
            bgHex: "#10161F", cardHex: "#1D2633", sunkenHex: "#151D28", elevatedHex: "#273345",
            accentHex: "#45AEF5", secondHex: "#39CC83", borderHex: "#2D3B4F",
            primaryTextHex: "#F5F9FC", mutedTextHex: "#899BB0", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "wise_lime", group: .finance, name: "Wise Fintech", badge: "WISE",
            subtitle: "Wise 1-1 · Ví đa ngoại tệ USD/EUR/VND, Tỷ giá thực", isLight: false,
            bgHex: "#0E1C0E", cardHex: "#162B16", sunkenHex: "#112211", elevatedHex: "#1E3B1E",
            accentHex: "#9FE870", secondHex: "#FFFFFF", borderHex: "#2C4F2C",
            primaryTextHex: "#F2FBF0", mutedTextHex: "#8CB089", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "cashapp_neon", group: .finance, name: "Cash App", badge: "CASH",
            subtitle: "Cash App 1-1 · Bàn phím $ trực tiếp, Cash Card, BTC", isLight: true,
            bgHex: "#F5F7F5", cardHex: "#FFFFFF", sunkenHex: "#EBF2EC", elevatedHex: "#FFFFFF",
            accentHex: "#00D632", secondHex: "#111111", borderHex: "#D4E3D7",
            primaryTextHex: "#0A140C", mutedTextHex: "#5E7363", accentTextHex: "#080A0E", secondTextHex: "#FFFFFF",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        )
    ]

    private static let adminPacks: [StudioThemePack] = [
        StudioThemePack(
            id: "zero_admin", group: .admin, name: "Admin Dark", badge: "ADMIN",
            subtitle: "ZERO ADMIN v5.4 1-1 · Full View, 9 Mục, 7 Bot, Tách Rời", isLight: false,
            bgHex: "#0C0E12", cardHex: "#14171F", sunkenHex: "#1A1E28", elevatedHex: "#1E2433",
            accentHex: "#56D6F8", secondHex: "#40E894", borderHex: "#2B3447",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8792A8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "minimal", group: .admin, name: "Tối Giản", badge: "APPLE",
            subtitle: "Apple Minimal Admin · Sparkline, Tài Khoản, 120 Bảo Mật", isLight: false,
            bgHex: "#0A0C10", cardHex: "#141720", sunkenHex: "#0E1118", elevatedHex: "#1C212E",
            accentHex: "#56D6F8", secondHex: "#40E894", borderHex: "#272F40",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8792A8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "amoled", group: .admin, name: "AMOLED Đen", badge: "OLED",
            subtitle: "AMOLED Telemetry · 3 Vòng Gauge, Uptime, 120 Bảo Mật", isLight: false,
            bgHex: "#000000", cardHex: "#0B0D11", sunkenHex: "#06070A", elevatedHex: "#151821",
            accentHex: "#F1F5F9", secondHex: "#38BDF8", borderHex: "#222633",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#7D8596", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "titanium", group: .admin, name: "Titan Xám", badge: "PRO",
            subtitle: "Titanium Pro Admin · Bento Lệch, FAB, Thiết Bị, 120 Bảo Mật", isLight: false,
            bgHex: "#111214", cardHex: "#1B1C20", sunkenHex: "#141518", elevatedHex: "#25272D",
            accentHex: "#E4E4E7", secondHex: "#F59E0B", borderHex: "#32343D",
            primaryTextHex: "#FAFAFA", mutedTextHex: "#9A9DA8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "monochrome", group: .admin, name: "Đen Trắng", badge: "MONO",
            subtitle: "Swiss Mono Admin · Bảng Số Lớn, Thiết Bị, 120 Bảo Mật", isLight: false,
            bgHex: "#0A0A0A", cardHex: "#141414", sunkenHex: "#0E0E0E", elevatedHex: "#1F1F1F",
            accentHex: "#FFFFFF", secondHex: "#A1A1AA", borderHex: "#2E2E2E",
            primaryTextHex: "#FFFFFF", mutedTextHex: "#8C8C8C", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "hacker", group: .admin, name: "Hacker", badge: "MATRIX",
            subtitle: "Hacker CLI Admin · Terminal Lệnh, HWID Block, 120 Bảo Mật", isLight: false,
            bgHex: "#060D0A", cardHex: "#0C1813", sunkenHex: "#08120E", elevatedHex: "#12241C",
            accentHex: "#40E894", secondHex: "#2DD4BF", borderHex: "#1B3F30",
            primaryTextHex: "#E8FFF3", mutedTextHex: "#6FA68D", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 6, defaultBorder: .thin, defaultSurface: .sunken
        ),
        StudioThemePack(
            id: "linear", group: .admin, name: "Linear Tím", badge: "LINEAR",
            subtitle: "Linear Server Ops · Luồng Live, Khách, Dịch Vụ, 120 Bảo Mật", isLight: false,
            bgHex: "#0B0C14", cardHex: "#141626", sunkenHex: "#0E101C", elevatedHex: "#1D2038",
            accentHex: "#818CF8", secondHex: "#38BDF8", borderHex: "#2C3052",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#8C92B8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "crimson", group: .admin, name: "Đỏ An Ninh", badge: "OPS",
            subtitle: "Red SOC Firewall · DEFCON, Block Thiết Bị, 120 Bảo Mật", isLight: false,
            bgHex: "#11090B", cardHex: "#1C1014", sunkenHex: "#140B0E", elevatedHex: "#29161C",
            accentHex: "#F8525E", secondHex: "#FBBF24", borderHex: "#4A2029",
            primaryTextHex: "#FFF1F2", mutedTextHex: "#B3848E", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "nord", group: .admin, name: "Bắc Âu Nord", badge: "NORD",
            subtitle: "Nord Cloud Admin · Lưới 3×2, Sparkline, 120 Bảo Mật", isLight: false,
            bgHex: "#12161E", cardHex: "#1C222E", sunkenHex: "#161B24", elevatedHex: "#252D3D",
            accentHex: "#88C0D0", secondHex: "#A3BE8C", borderHex: "#313C4F",
            primaryTextHex: "#ECEFF4", mutedTextHex: "#8D99AE", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "dracula", group: .admin, name: "Dracula Dev", badge: "CODE",
            subtitle: "Dracula Dev Admin · Split API, Dịch Vụ Inline, 120 Bảo Mật", isLight: false,
            bgHex: "#191A24", cardHex: "#242636", sunkenHex: "#1E202D", elevatedHex: "#2E3146",
            accentHex: "#BD93F9", secondHex: "#50FA7B", borderHex: "#44475A",
            primaryTextHex: "#F8F8F2", mutedTextHex: "#9EA4C7", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "github_dark", group: .admin, name: "GitHub Dark", badge: "GH",
            subtitle: "GitHub Ops Admin · Danh Mục 6 Mục, Server, 120 Bảo Mật", isLight: false,
            bgHex: "#0D1117", cardHex: "#161B22", sunkenHex: "#11161D", elevatedHex: "#21262D",
            accentHex: "#58A6FF", secondHex: "#3FB950", borderHex: "#30363D",
            primaryTextHex: "#E6EDF3", mutedTextHex: "#8B949E", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "vercel_black", group: .admin, name: "Vercel Đen", badge: "VERCEL",
            subtitle: "Vercel Edge Admin · Thẻ Production, Uptime, 120 Bảo Mật", isLight: false,
            bgHex: "#000000", cardHex: "#0A0A0A", sunkenHex: "#050505", elevatedHex: "#141414",
            accentHex: "#FFFFFF", secondHex: "#0070F3", borderHex: "#262626",
            primaryTextHex: "#EDEDED", mutedTextHex: "#888888", accentTextHex: "#080A0E", secondTextHex: "#FFFFFF",
            defaultRadius: 8, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "vscode_dark", group: .admin, name: "VS Code", badge: "VSC",
            subtitle: "VS Code Admin IDE · Sidebar Trái, Server Env, 120 Bảo Mật", isLight: false,
            bgHex: "#1E1E1E", cardHex: "#252526", sunkenHex: "#1A1A1A", elevatedHex: "#2D2D30",
            accentHex: "#007ACC", secondHex: "#4EC9B0", borderHex: "#3E3E42",
            primaryTextHex: "#D4D4D4", mutedTextHex: "#858585", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 6, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "supabase_db", group: .admin, name: "Supabase DB", badge: "DB",
            subtitle: "Supabase Admin · 3 Vòng DB, Bento 2×2, 120 Bảo Mật", isLight: false,
            bgHex: "#121212", cardHex: "#1C1C1C", sunkenHex: "#161616", elevatedHex: "#262626",
            accentHex: "#3ECF8E", secondHex: "#38BDF8", borderHex: "#2E2E2E",
            primaryTextHex: "#EDEDED", mutedTextHex: "#8F8F8F", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        )
    ]

    private static let luxuryPacks: [StudioThemePack] = [
        StudioThemePack(
            id: "gold", group: .luxury, name: "Hoàng Kim", badge: "VIP 24K",
            subtitle: "Executive Gold · Vàng 24K sang trọng", isLight: false,
            bgHex: "#110E08", cardHex: "#1C170E", sunkenHex: "#141009", elevatedHex: "#282115",
            accentHex: "#F8C040", secondHex: "#FB923C", borderHex: "#4A3B1B",
            primaryTextHex: "#FFFBEB", mutedTextHex: "#ADA082", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "glass", group: .luxury, name: "Kính Mờ", badge: "GLASS",
            subtitle: "Arctic Glassmorphism · Bo tròn siêu mềm", isLight: false,
            bgHex: "#0B111D", cardHex: "#151F33", sunkenHex: "#0E1626", elevatedHex: "#1E2C47",
            accentHex: "#38BDF8", secondHex: "#94A3B8", borderHex: "#2C4166",
            primaryTextHex: "#F0F9FF", mutedTextHex: "#8BA2C4", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 24, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "liquid_glass", group: .luxury, name: "Kính Lỏng", badge: "iOS 26",
            subtitle: "iOS 26 Liquid Glass · Control Center, Smart Home", isLight: false,
            bgHex: "#0C1322", cardHex: "#1B2942", sunkenHex: "#121C30", elevatedHex: "#243759",
            accentHex: "#7DD3FC", secondHex: "#E0F2FE", borderHex: "#476999",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#9DB8DC", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 26, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "cyber", group: .luxury, name: "Cyber Neon", badge: "NEON",
            subtitle: "Đêm Tím · Hồng phát sáng viền Glow", isLight: false,
            bgHex: "#0C0914", cardHex: "#171126", sunkenHex: "#100B1C", elevatedHex: "#221938",
            accentHex: "#F472B6", secondHex: "#38BDF8", borderHex: "#4A2559",
            primaryTextHex: "#FDF4FF", mutedTextHex: "#A48CB8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .glow, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "royal", group: .luxury, name: "Tím Hoàng Gia", badge: "ROYAL",
            subtitle: "Royal Amethyst · Tím ngọc & ánh vàng", isLight: false,
            bgHex: "#0F0A1A", cardHex: "#1A122B", sunkenHex: "#130D20", elevatedHex: "#251A3D",
            accentHex: "#C084FC", secondHex: "#FACC15", borderHex: "#422E6B",
            primaryTextHex: "#FAF5FF", mutedTextHex: "#A391C4", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "emerald_vip", group: .luxury, name: "Lục Bảo VIP", badge: "GEM",
            subtitle: "Emerald Luxury · Ngọc lục bảo + Champagne", isLight: false,
            bgHex: "#061410", cardHex: "#0D241E", sunkenHex: "#091A15", elevatedHex: "#13332B",
            accentHex: "#34D399", secondHex: "#FDE68A", borderHex: "#1E4D40",
            primaryTextHex: "#ECFDF5", mutedTextHex: "#7FB3A2", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "deep_ocean", group: .luxury, name: "Biển Sâu", badge: "OCEAN",
            subtitle: "Deep Abyss · Xanh đại dương + Băng ngọc", isLight: false,
            bgHex: "#06131C", cardHex: "#0C2130", sunkenHex: "#081824", elevatedHex: "#122F45",
            accentHex: "#22D3EE", secondHex: "#60A5FA", borderHex: "#1B445E",
            primaryTextHex: "#ECFEFF", mutedTextHex: "#7FAAC2", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "platinum_lux", group: .luxury, name: "Bạch Kim", badge: "PLAT",
            subtitle: "Platinum Metallic · Bạc lạnh cao cấp", isLight: false,
            bgHex: "#0F1115", cardHex: "#191C24", sunkenHex: "#12151B", elevatedHex: "#232833",
            accentHex: "#CBD5E1", secondHex: "#60A5FA", borderHex: "#384152",
            primaryTextHex: "#F8FAFC", mutedTextHex: "#94A3B8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "ruby_velvet", group: .luxury, name: "Hồng Ngọc", badge: "RUBY",
            subtitle: "Ruby Velvet · Đỏ rượu vang sang trọng", isLight: false,
            bgHex: "#14070B", cardHex: "#240D15", sunkenHex: "#1A090F", elevatedHex: "#33131E",
            accentHex: "#FB7185", secondHex: "#FCD34D", borderHex: "#592234",
            primaryTextHex: "#FFF1F2", mutedTextHex: "#BD8A99", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "sapphire_night", group: .luxury, name: "Sapphire Đêm", badge: "SAPH",
            subtitle: "Sapphire Blue · Xanh đá quý sâu thẳm", isLight: false,
            bgHex: "#070D1F", cardHex: "#0F1B3D", sunkenHex: "#0A132B", elevatedHex: "#162757",
            accentHex: "#60A5FA", secondHex: "#FBBF24", borderHex: "#243D7A",
            primaryTextHex: "#EFF6FF", mutedTextHex: "#8BA4D6", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "rose_gold", group: .luxury, name: "Vàng Hồng", badge: "ROSE",
            subtitle: "Rose Gold · Tối ấm + Ánh đồng hồng tinh tế", isLight: false,
            bgHex: "#140D0E", cardHex: "#221719", sunkenHex: "#191112", elevatedHex: "#302023",
            accentHex: "#F4A5AE", secondHex: "#F7C59F", borderHex: "#54383D",
            primaryTextHex: "#FFF5F6", mutedTextHex: "#B89398", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "aurora_borealis", group: .luxury, name: "Cực Quang", badge: "AURORA",
            subtitle: "Northern Lights · Xanh đêm + Lục lam cực quang", isLight: false,
            bgHex: "#07121A", cardHex: "#0E212E", sunkenHex: "#0A1822", elevatedHex: "#153042",
            accentHex: "#2DD4BF", secondHex: "#A78BFA", borderHex: "#1F485E",
            primaryTextHex: "#F0FDFA", mutedTextHex: "#81B1C4", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 22, defaultBorder: .glow, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "obsidian_violet", group: .luxury, name: "Obsidian Tím", badge: "OBSID",
            subtitle: "Đá núi lửa · Đen ánh tím huyền bí", isLight: false,
            bgHex: "#09080F", cardHex: "#131121", sunkenHex: "#0D0B17", elevatedHex: "#1D1A33",
            accentHex: "#A78BFA", secondHex: "#F472B6", borderHex: "#312B54",
            primaryTextHex: "#F5F3FF", mutedTextHex: "#948CB5", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "pearl_white", group: .luxury, name: "Ngọc Trai", badge: "PEARL",
            subtitle: "Sáng ngọc trai · Kem ánh bạc thanh lịch", isLight: true,
            bgHex: "#F7F6F2", cardHex: "#FFFFFF", sunkenHex: "#EFECE6", elevatedHex: "#FFFFFF",
            accentHex: "#9F7A34", secondHex: "#1E293B", borderHex: "#E2DDD2",
            primaryTextHex: "#1C1917", mutedTextHex: "#78716C", accentTextHex: "#080A0E", secondTextHex: "#FFFFFF",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        )
    ]

    private static let gamePacks: [StudioThemePack] = [
        StudioThemePack(
            id: "esports_rgb", group: .game, name: "Esports RGB", badge: "GAME",
            subtitle: "Esports Hub 1-1 · FPS/GPU Gauge, Giải Đấu, RGB Gear", isLight: false,
            bgHex: "#0A0912", cardHex: "#131224", sunkenHex: "#0D0C19", elevatedHex: "#1D1B36",
            accentHex: "#A3E635", secondHex: "#A855F7", borderHex: "#362E66",
            primaryTextHex: "#F7FEE7", mutedTextHex: "#9691B8", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 8, defaultBorder: .glow, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "razer_toxic", group: .game, name: "Razer Xanh", badge: "RAZER",
            subtitle: "Gear Gaming · Đen tuyền + Xanh độc phát sáng", isLight: false,
            bgHex: "#050806", cardHex: "#0D140F", sunkenHex: "#080D0A", elevatedHex: "#142118",
            accentHex: "#44D62C", secondHex: "#22D3EE", borderHex: "#204F25",
            primaryTextHex: "#F0FFF0", mutedTextHex: "#76A87B", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 6, defaultBorder: .glow, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "rog_crimson", group: .game, name: "ROG Gaming", badge: "ROG",
            subtitle: "Republic of Gamers · Đen góc cạnh + Đỏ lửa", isLight: false,
            bgHex: "#0A0708", cardHex: "#170F12", sunkenHex: "#100A0C", elevatedHex: "#24171C",
            accentHex: "#FF1E42", secondHex: "#00E5FF", borderHex: "#541A26",
            primaryTextHex: "#FFF0F3", mutedTextHex: "#AD7E87", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 4, defaultBorder: .glow, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "playstation", group: .game, name: "PlayStation", badge: "PS5",
            subtitle: "PlayStation 1-1 · Cúp Platinum, PS5 Remote, Store", isLight: false,
            bgHex: "#080E1E", cardHex: "#101B38", sunkenHex: "#0B1328", elevatedHex: "#17274F",
            accentHex: "#0070D1", secondHex: "#38BDF8", borderHex: "#223A75",
            primaryTextHex: "#F0F6FF", mutedTextHex: "#859EC9", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 14, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "xbox_green", group: .game, name: "Xbox Live", badge: "XBOX",
            subtitle: "Xbox 1-1 · Game Pass Cloud, Gamerscore, Remote Play", isLight: false,
            bgHex: "#0E120E", cardHex: "#182018", sunkenHex: "#121812", elevatedHex: "#222E22",
            accentHex: "#107C10", secondHex: "#4ADE80", borderHex: "#2C422C",
            primaryTextHex: "#F2FBF2", mutedTextHex: "#88A388", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "nintendo_red", group: .game, name: "Nintendo", badge: "SWITCH",
            subtitle: "Nintendo 1-1 · eShop đỏ Switch, Deal Hot, Nhật ký chơi", isLight: true,
            bgHex: "#F7F7F9", cardHex: "#FFFFFF", sunkenHex: "#ECECF0", elevatedHex: "#FFFFFF",
            accentHex: "#E60012", secondHex: "#0AB9E6", borderHex: "#DFDFE6",
            primaryTextHex: "#141418", mutedTextHex: "#6B6B78", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "synthwave", group: .game, name: "Synthwave 80s", badge: "RETRO",
            subtitle: "Retro Wave · Tím đêm + Cam hồng hoàng hôn", isLight: false,
            bgHex: "#140821", cardHex: "#220F38", sunkenHex: "#1A0B2B", elevatedHex: "#30164F",
            accentHex: "#FF6AC1", secondHex: "#FFB86C", borderHex: "#5B278C",
            primaryTextHex: "#FFF0FA", mutedTextHex: "#B891D6", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 10, defaultBorder: .glow, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "sunset", group: .game, name: "Hoàng Hôn", badge: "WARM",
            subtitle: "Amber Coral · Cam san hô ấm áp hiện đại", isLight: false,
            bgHex: "#140D0C", cardHex: "#211514", sunkenHex: "#19100F", elevatedHex: "#2F1E1C",
            accentHex: "#FB923C", secondHex: "#F43F5E", borderHex: "#4F2D27",
            primaryTextHex: "#FFF7ED", mutedTextHex: "#B8938B", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .glass
        ),
        StudioThemePack(
            id: "forest_dark", group: .game, name: "Rừng Sâu", badge: "ECO",
            subtitle: "Forest Pine · Xanh rêu trầm dịu mắt", isLight: false,
            bgHex: "#0B120D", cardHex: "#141F17", sunkenHex: "#0E1711", elevatedHex: "#1D2E22",
            accentHex: "#84CC16", secondHex: "#34D399", borderHex: "#28402F",
            primaryTextHex: "#F0FDF4", mutedTextHex: "#87A690", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "espresso", group: .game, name: "Cà Phê Trầm", badge: "CAFE",
            subtitle: "Espresso Mocha · Nâu cà phê ấm + Kem caramel", isLight: false,
            bgHex: "#140F0C", cardHex: "#211914", sunkenHex: "#1A130F", elevatedHex: "#2E231C",
            accentHex: "#D99B66", secondHex: "#F59E0B", borderHex: "#47372C",
            primaryTextHex: "#FDF8F4", mutedTextHex: "#AD9687", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "neumorph_soft", group: .game, name: "Nổi Khối 3D", badge: "NEU",
            subtitle: "Neumorphism · Thẻ tiệp màu nền đổ bóng nổi", isLight: true,
            bgHex: "#E6EAF0", cardHex: "#EBF0F6", sunkenHex: "#DCE1EA", elevatedHex: "#F2F5FA",
            accentHex: "#3B82F6", secondHex: "#10B981", borderHex: "#CFD6E3",
            primaryTextHex: "#1E293B", mutedTextHex: "#64748B", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 22, defaultBorder: .none, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "clay_3d", group: .game, name: "Đất Sét 3D", badge: "CLAY",
            subtitle: "Claymorphism · Bo tròn mềm phồng dễ thương", isLight: true,
            bgHex: "#EEF2FF", cardHex: "#FFFFFF", sunkenHex: "#E0E7FF", elevatedHex: "#FFFFFF",
            accentHex: "#6366F1", secondHex: "#F472B6", borderHex: "#C7D2FE",
            primaryTextHex: "#1E1B4B", mutedTextHex: "#6366A1", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 28, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "blueprint_cad", group: .game, name: "Bản Vẽ CAD", badge: "CAD",
            subtitle: "Blueprint · Xanh mực kỹ thuật + Chỉ viền trắng", isLight: false,
            bgHex: "#0A2547", cardHex: "#0E315E", sunkenHex: "#081E3B", elevatedHex: "#143E75",
            accentHex: "#7DD3FC", secondHex: "#FDE047", borderHex: "#60A5FA",
            primaryTextHex: "#F0F9FF", mutedTextHex: "#93C5FD", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 4, defaultBorder: .dashed, defaultSurface: .outline
        ),
        StudioThemePack(
            id: "gameboy_8bit", group: .game, name: "GameBoy 8-Bit", badge: "8BIT",
            subtitle: "Retro cầm tay · Xanh rêu cổ điển góc vuông 0pt", isLight: true,
            bgHex: "#CADC9F", cardHex: "#D7E6B3", sunkenHex: "#B9CF88", elevatedHex: "#E2EDC4",
            accentHex: "#0F380F", secondHex: "#306230", borderHex: "#306230",
            primaryTextHex: "#0F380F", mutedTextHex: "#306230", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 0, defaultBorder: .bold, defaultSurface: .flat
        )
    ]

    private static let lightPacks: [StudioThemePack] = [
        StudioThemePack(
            id: "apple_light", group: .light, name: "Sáng Apple", badge: "iOS",
            subtitle: "App Store 1-1 · Today Story, Nút NHẬN, BXH, Arcade", isLight: true,
            bgHex: "#F2F4F8", cardHex: "#FFFFFF", sunkenHex: "#E8ECF3", elevatedHex: "#FFFFFF",
            accentHex: "#007AFF", secondHex: "#16A34A", borderHex: "#D6DCE8",
            primaryTextHex: "#0F172A", mutedTextHex: "#64748B", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "brutal", group: .light, name: "Brutalist", badge: "BRUTAL",
            subtitle: "Neo-Brutalism · Viền đen đậm & vàng chanh", isLight: true,
            bgHex: "#FAF6EE", cardHex: "#FFFFFF", sunkenHex: "#F1EBDD", elevatedHex: "#FFFFFF",
            accentHex: "#FACC15", secondHex: "#F97316", borderHex: "#18181B",
            primaryTextHex: "#111111", mutedTextHex: "#57534E", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 4, defaultBorder: .bold, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "notion_paper", group: .light, name: "Notion Giấy", badge: "NOTE",
            subtitle: "Notion 1-1 · Cây trang, Checklist, Bảng Kanban, /", isLight: true,
            bgHex: "#FFFFFF", cardHex: "#FBFBFA", sunkenHex: "#F1F1EF", elevatedHex: "#FFFFFF",
            accentHex: "#2383E2", secondHex: "#0F7B6C", borderHex: "#E3E2DF",
            primaryTextHex: "#1F1F1F", mutedTextHex: "#787774", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 8, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "duolingo_fun", group: .light, name: "Duolingo Học", badge: "DUO",
            subtitle: "Duolingo 1-1 · Lộ trình Zigzag, Quiz, Chuỗi Streak", isLight: true,
            bgHex: "#F7FBF4", cardHex: "#FFFFFF", sunkenHex: "#EBF7E3", elevatedHex: "#FFFFFF",
            accentHex: "#58CC02", secondHex: "#FFC800", borderHex: "#CBE8B7",
            primaryTextHex: "#1B2E10", mutedTextHex: "#647D55", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .bold, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "health_med", group: .light, name: "Y Tế Sức Khỏe", badge: "HEALTH",
            subtitle: "Sức Khỏe 1-1 · 3 Vòng vận động, Nhịp tim, Đặt khám", isLight: true,
            bgHex: "#F4F9F9", cardHex: "#FFFFFF", sunkenHex: "#E6F3F3", elevatedHex: "#FFFFFF",
            accentHex: "#0EA5A4", secondHex: "#EF4444", borderHex: "#CBE3E3",
            primaryTextHex: "#0F2929", mutedTextHex: "#5C7D7D", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "kindle_sepia", group: .light, name: "Đọc Sách", badge: "SEPIA",
            subtitle: "Kindle 1-1 · Đang đọc, Kệ sách, Trình đọc Sepia", isLight: true,
            bgHex: "#F4ECD8", cardHex: "#FBF6E9", sunkenHex: "#EAE0C8", elevatedHex: "#FFFDF7",
            accentHex: "#8B5E34", secondHex: "#2E7D32", borderHex: "#DCD0B4",
            primaryTextHex: "#332719", mutedTextHex: "#786650", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 12, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "pastel_peach", group: .light, name: "Pastel Đào", badge: "PEACH",
            subtitle: "Soft Peach · Kem đào dịu nhẹ nữ tính", isLight: true,
            bgHex: "#FFF5F0", cardHex: "#FFFFFF", sunkenHex: "#FDEAE0", elevatedHex: "#FFFFFF",
            accentHex: "#F47265", secondHex: "#F59E0B", borderHex: "#F5D3C4",
            primaryTextHex: "#2B1915", mutedTextHex: "#8C6B62", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 22, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "pastel_lavender", group: .light, name: "Oải Hương", badge: "LAVEN",
            subtitle: "Lavender Mist · Tím phấn nhẹ nhàng", isLight: true,
            bgHex: "#F5F3FF", cardHex: "#FFFFFF", sunkenHex: "#EDE9FE", elevatedHex: "#FFFFFF",
            accentHex: "#7C3AED", secondHex: "#EC4899", borderHex: "#DDD6FE",
            primaryTextHex: "#1E1636", mutedTextHex: "#6D628F", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 22, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "pastel_mint", group: .light, name: "Bạc Hà Mint", badge: "MINT",
            subtitle: "Fresh Mint · Xanh bạc hà mát lạnh tinh khiết", isLight: true,
            bgHex: "#EFFCF6", cardHex: "#FFFFFF", sunkenHex: "#DFF7EC", elevatedHex: "#FFFFFF",
            accentHex: "#10B981", secondHex: "#06B6D4", borderHex: "#C1EBDA",
            primaryTextHex: "#0D2920", mutedTextHex: "#548070", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 22, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "sky_breeze", group: .light, name: "Bầu Trời", badge: "SKY",
            subtitle: "Airy Sky · Xanh mây sáng thoáng mát", isLight: true,
            bgHex: "#F0F9FF", cardHex: "#FFFFFF", sunkenHex: "#E0F2FE", elevatedHex: "#FFFFFF",
            accentHex: "#0284C7", secondHex: "#38BDF8", borderHex: "#BAE6FD",
            primaryTextHex: "#0C273B", mutedTextHex: "#5A7D99", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 20, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "milk_cream", group: .light, name: "Kem Sữa", badge: "CREAM",
            subtitle: "Aesthetic Beige · Kem sữa + Nâu đất tối giản", isLight: true,
            bgHex: "#FAF7F2", cardHex: "#FFFFFF", sunkenHex: "#F2ECE1", elevatedHex: "#FFFFFF",
            accentHex: "#8C6239", secondHex: "#C58940", borderHex: "#E5DCCB",
            primaryTextHex: "#292018", mutedTextHex: "#807060", accentTextHex: "#FFFFFF", secondTextHex: "#080A0E",
            defaultRadius: 18, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "zen_paper", group: .light, name: "Giấy Nhật", badge: "ZEN",
            subtitle: "Washi Minimal · Giấy ngà ấm + Đỏ son tối giản", isLight: true,
            bgHex: "#F5F1E8", cardHex: "#FCFBF7", sunkenHex: "#ECE6D8", elevatedHex: "#FFFFFF",
            accentHex: "#C84B31", secondHex: "#2D6A4F", borderHex: "#DDD5C4",
            primaryTextHex: "#1F1D1A", mutedTextHex: "#756E61", accentTextHex: "#FFFFFF", secondTextHex: "#FFFFFF",
            defaultRadius: 10, defaultBorder: .thin, defaultSurface: .flat
        ),
        StudioThemePack(
            id: "tet_lunar", group: .light, name: "Tết Đỏ Vàng", badge: "TẾT",
            subtitle: "Lễ hội Việt Nam · Đỏ thẫm sang + Vàng đồng", isLight: false,
            bgHex: "#1C0708", cardHex: "#2E0C0E", sunkenHex: "#24090B", elevatedHex: "#3D1114",
            accentHex: "#FACC15", secondHex: "#FB7185", borderHex: "#6B1D21",
            primaryTextHex: "#FFF8E7", mutedTextHex: "#D49B9E", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 16, defaultBorder: .thin, defaultSurface: .shadow
        ),
        StudioThemePack(
            id: "sakura_bloom", group: .light, name: "Hoa Anh Đào", badge: "SAKURA",
            subtitle: "Nhật Bản mùa xuân · Hồng phấn tinh tế", isLight: true,
            bgHex: "#FFF5F7", cardHex: "#FFFFFF", sunkenHex: "#FFE8EE", elevatedHex: "#FFFFFF",
            accentHex: "#EC4899", secondHex: "#F43F5E", borderHex: "#FBCFE8",
            primaryTextHex: "#2E1220", mutedTextHex: "#8F6076", accentTextHex: "#080A0E", secondTextHex: "#080A0E",
            defaultRadius: 24, defaultBorder: .thin, defaultSurface: .shadow
        )
    ]

    static let all: [StudioThemePack] =
        servicePacks + socialPacks + financePacks + adminPacks + luxuryPacks + gamePacks + lightPacks

    static func pack(id: String) -> StudioThemePack {
        all.first(where: { $0.id == id }) ?? adminPacks[0]
    }

    static func packs(in group: StudioThemeGroup) -> [StudioThemePack] {
        switch group {
        case .service: return servicePacks
        case .social:  return socialPacks
        case .finance: return financePacks
        case .admin:   return adminPacks
        case .luxury:  return luxuryPacks
        case .game:    return gamePacks
        case .light:   return lightPacks
        }
    }
}
