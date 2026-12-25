import SwiftUI

extension Color {
    init(zeroHex hex: String, fallback: Color = .cyan) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard cleaned.count == 6 else {
            self = fallback
            return
        }
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

enum ZeroBadgePalette {
    static let swatches: [(name: String, hex: String)] = [
        ("Vàng 24K", "#FFD700"),
        ("Cam Lửa", "#FF6B00"),
        ("Đỏ Neon", "#FF3D54"),
        ("Hồng MoMo", "#EC4899"),
        ("Tím Cyber", "#A855F7"),
        ("Xanh Dương", "#3B82F6"),
        ("Cyan Sáng", "#56D6F8"),
        ("Ngọc Bích", "#00E5CC"),
        ("Lục Neon", "#40E894"),
        ("Chanh Tươi", "#A3E635"),
        ("Trắng Tinh", "#FFFFFF"),
        ("Bạc Titan", "#CBD5E1"),
        ("Vàng Kem", "#FFF3B0"),
        ("Hồng Pastel", "#FF85B3"),
        ("Tím Sáng", "#D8B4FE"),
        ("Xanh Băng", "#7EE8FA"),
        ("Đỏ Thẫm", "#DC2626"),
        ("Đen Bóng", "#18181B")
    ]

    static let quickIcons: [(symbol: String, title: String)] = [
        ("", "Không"),
        ("crown.fill", "VIP"),
        ("sparkles", "Sao Loé"),
        ("checkmark.seal.fill", "Tích V"),
        ("flame.fill", "Lửa Hot"),
        ("bolt.fill", "Tia Sét"),
        ("star.fill", "Ngôi Sao"),
        ("trophy.fill", "Cúp Top"),
        ("diamond.fill", "Kim Cương"),
        ("rosette", "Huy Chương"),
        ("bolt.shield.fill", "Giáp VIP"),
        ("checkmark.shield.fill", "Bảo Mật"),
        ("shield.fill", "Khiên"),
        ("heart.fill", "Tim Đỏ"),
        ("tag.fill", "Sale"),
        ("gift.fill", "Quà"),
        ("percent", "Giảm %"),
        ("ticket.fill", "Voucher"),
        ("bell.badge.fill", "Thông Báo"),
        ("dot.radiowaves.left.and.right", "Live"),
        ("waveform.path.ecg", "Online"),
        ("server.rack", "Server"),
        ("terminal.fill", "Terminal"),
        ("cpu.fill", "CPU"),
        ("lock.fill", "Khóa"),
        ("key.fill", "Key"),
        ("qrcode.viewfinder", "QR"),
        ("wallet.pass.fill", "Ví"),
        ("creditcard.fill", "Thẻ"),
        ("gamecontroller.fill", "Game"),
        ("medal.fill", "Hạng"),
        ("wand.and.stars", "AI Pro"),
        ("paperplane.fill", "Gửi"),
        ("person.2.fill", "User"),
        ("exclamationmark.triangle.fill", "Cảnh Báo"),
        ("xmark.circle.fill", "Lỗi"),
        ("hourglass", "Đang Chờ"),
        ("arrow.triangle.2.circlepath", "Đang Tải"),
        ("globe", "Global"),
        ("cart.fill", "Giỏ"),
        ("car.fill", "Xe"),
        ("film.fill", "Phim")
    ]
}

enum ZeroBadgeCategory: String, CaseIterable, Identifiable, Codable {
    case newTag   = "NEW"
    case verified = "Tích V"
    case hot      = "HOT"
    case vip      = "VIP Cổ Điển"
    case speed    = "Tốc Độ"
    case appSetup = "Setup App"
    case uiAction = "Nút & UI"
    case sale     = "Sale"
    case status   = "Trạng Thái"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .newTag:   return "sparkles"
        case .verified: return "checkmark.seal.fill"
        case .hot:      return "flame.fill"
        case .vip:      return "crown.fill"
        case .speed:    return "bolt.fill"
        case .appSetup: return "gearshape.2.fill"
        case .uiAction: return "hand.tap.fill"
        case .sale:     return "tag.fill"
        case .status:   return "dot.radiowaves.left.and.right"
        }
    }
}

struct ZeroVIPSeriesInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let icon: String
    let subtitle: String
}

enum ZeroBadgeAnim: String, CaseIterable, Identifiable, Codable {
    case starFlare   // Ngôi sao 4 cánh loé sáng xoay nhẹ + ánh kim lướt ngang (đỉnh cho VIP & BXH!)
    case burst       // Bùng nổ tia sáng xoay + nảy nhẹ (đỉnh cho NEW)
    case shimmer     // Vệt ánh kim lướt 45° liên tục
    case flame       // Nhịp lửa bập bùng + glow nóng
    case neonBorder  // Viền neon chạy vòng quanh khung
    case pulseGlow   // Nhịp thở phát sáng dịu sang
    case radar       // Vòng sóng radar lan tỏa (LIVE / ONLINE)
    case sparkle     // Ngôi sao lấp lánh ở góc (Tích V / VIP)
    case rainbow     // Dải màu cầu vồng RGB chạy mượt
    case bounce      // Nhún nảy sticker web
    case glitch      // Nháy Cyber sắc nét
    case staticClean // Sắc nét tối giản

    var id: String { rawValue }

    var title: String {
        switch self {
        case .starFlare:   return "Sao Loé"
        case .burst:       return "Bùng Nổ"
        case .shimmer:     return "Ánh Kim"
        case .flame:       return "Lửa Cháy"
        case .neonBorder:  return "Viền Neon"
        case .pulseGlow:   return "Thở Sáng"
        case .radar:       return "Radar"
        case .sparkle:     return "Lấp Lánh"
        case .rainbow:     return "Cầu Vồng"
        case .bounce:      return "Nhún Nảy"
        case .glitch:      return "Glitch"
        case .staticClean: return "Tĩnh Sắc"
        }
    }
}

enum ZeroBadgeShape: String, CaseIterable, Identifiable, Codable {
    case techCut
    case pill
    case outline
    case gradient
    case glowText
    case iconOnly
    case ribbon

    var id: String { rawValue }

    var title: String {
        switch self {
        case .techCut:  return "Tech"
        case .pill:     return "Viên Thuốc"
        case .outline:  return "Chỉ Viền"
        case .gradient: return "Gradient"
        case .glowText: return "Phát Sáng"
        case .iconOnly: return "Chỉ Icon"
        case .ribbon:   return "Ruy Băng"
        }
    }
}

struct ZeroBadgeSpec: Identifiable, Equatable, Codable {
    var id: String
    var name: String
    var category: ZeroBadgeCategory
    var text: String
    var icon: String
    var primaryHex: String
    var secondaryHex: String
    var anim: ZeroBadgeAnim
    var shape: ZeroBadgeShape
    var seriesId: String
    var tierLevel: Int

    init(
        id: String,
        name: String,
        category: ZeroBadgeCategory,
        text: String,
        icon: String,
        primaryHex: String,
        secondaryHex: String,
        anim: ZeroBadgeAnim,
        shape: ZeroBadgeShape,
        seriesId: String = "",
        tierLevel: Int = 0
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.text = text
        self.icon = icon
        self.primaryHex = primaryHex
        self.secondaryHex = secondaryHex
        self.anim = anim
        self.shape = shape
        self.seriesId = seriesId
        self.tierLevel = tierLevel
    }

    var primaryColor: Color { Color(zeroHex: primaryHex, fallback: Color.cyan) }
    var secondaryColor: Color { Color(zeroHex: secondaryHex, fallback: Color.white) }
}

enum ZeroBadgeCatalog {
    // 10 BỘ NHÃN VIP & BXH x 10 CẤP BẬC = 100 NHÃN VIP SAO LOÉ!
    static let vipSeriesList: [ZeroVIPSeriesInfo] = [
        ZeroVIPSeriesInfo(id: "vip_gold", name: "Hoàng Kim 24K", icon: "crown.fill", subtitle: "10 bậc VIP 1 → VIP 10 ngôi sao loé vàng"),
        ZeroVIPSeriesInfo(id: "vip_blackcard", name: "Thẻ Đen Đại Gia", icon: "creditcard.fill", subtitle: "10 bậc từ Member đến Trùm Cuối"),
        ZeroVIPSeriesInfo(id: "vip_bxh", name: "Đua Top BXH", icon: "trophy.fill", subtitle: "10 hạng Bảng Xếp Hạng đại gia"),
        ZeroVIPSeriesInfo(id: "vip_rankgame", name: "Chiến Thần Game", icon: "gamecontroller.fill", subtitle: "10 bậc Rank game thủ từ Đồng → Chiến Thần"),
        ZeroVIPSeriesInfo(id: "vip_starflare", name: "Tinh Tú Sao Loé", icon: "sparkles", subtitle: "10 màu Ngôi Sao 4 Cánh Loé Sáng rực rỡ"),
        ZeroVIPSeriesInfo(id: "vip_royal", name: "Hoàng Gia Vương Miện", icon: "rosette", subtitle: "10 tước vị Quý Tộc → Đế Vương"),
        ZeroVIPSeriesInfo(id: "vip_cyber", name: "Cyber Tương Lai", icon: "bolt.fill", subtitle: "10 bậc Cyber Neon viền chạy 2026"),
        ZeroVIPSeriesInfo(id: "vip_dragon", name: "Thần Thú Nguyên Tố", icon: "flame.fill", subtitle: "10 danh hiệu Long · Phượng · Kỳ Lân"),
        ZeroVIPSeriesInfo(id: "vip_power", name: "Quyền Lực SVIP", icon: "bolt.shield.fill", subtitle: "10 bậc quyền lực VIP → FOUNDER"),
        ZeroVIPSeriesInfo(id: "vip_startick", name: "Tích Sao & Biểu Tượng Loé", icon: "checkmark.seal.fill", subtitle: "10 kiểu Icon Tích V / Ngôi Sao Loé cực gọn")
    ]

    static let vipSeriesBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "vip_gold_01", name: "VIP 1 · Đồng Vàng", category: .vip, text: "VIP 1", icon: "star.fill", primaryHex: "#E6C27A", secondaryHex: "#B4843C", anim: .starFlare, shape: .techCut, seriesId: "vip_gold", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_gold_02", name: "VIP 2 · Ánh Vàng", category: .vip, text: "VIP 2", icon: "star.fill", primaryHex: "#ECC870", secondaryHex: "#C59238", anim: .starFlare, shape: .techCut, seriesId: "vip_gold", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_gold_03", name: "VIP 3 · Kim Sa", category: .vip, text: "VIP 3", icon: "crown.fill", primaryHex: "#F0CE62", secondaryHex: "#D49B2F", anim: .starFlare, shape: .techCut, seriesId: "vip_gold", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_gold_04", name: "VIP 4 · Vàng 18K", category: .vip, text: "VIP 4", icon: "crown.fill", primaryHex: "#F5D252", secondaryHex: "#DF9F24", anim: .starFlare, shape: .outline, seriesId: "vip_gold", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_gold_05", name: "VIP 5 · Vàng 24K", category: .vip, text: "VIP 5", icon: "crown.fill", primaryHex: "#F8C040", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_gold", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_gold_06", name: "VIP 6 · Hoàng Kim", category: .vip, text: "VIP 6", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_gold", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_gold_07", name: "VIP 7 · Kim Cương", category: .vip, text: "VIP 7", icon: "sparkles", primaryHex: "#FDE047", secondaryHex: "#F97316", anim: .starFlare, shape: .gradient, seriesId: "vip_gold", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_gold_08", name: "VIP 8 · Tối Thượng", category: .vip, text: "VIP 8", icon: "crown.fill", primaryHex: "#FFE066", secondaryHex: "#FF8C00", anim: .starFlare, shape: .pill, seriesId: "vip_gold", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_gold_09", name: "VIP 9 · Chí Tôn", category: .vip, text: "VIP 9", icon: "crown.fill", primaryHex: "#FFF099", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_gold", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_gold_10", name: "VIP 10 · Đế Vương", category: .vip, text: "VIP 10", icon: "crown.fill", primaryHex: "#FFE57F", secondaryHex: "#FF6B00", anim: .starFlare, shape: .gradient, seriesId: "vip_gold", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_bc_01", name: "Bậc 1 · MEMBER", category: .vip, text: "MEMBER", icon: "person.fill", primaryHex: "#94A3B8", secondaryHex: "#64748B", anim: .staticClean, shape: .outline, seriesId: "vip_blackcard", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_bc_02", name: "Bậc 2 · SILVER", category: .vip, text: "SILVER", icon: "shield.fill", primaryHex: "#CBD5E1", secondaryHex: "#94A3B8", anim: .shimmer, shape: .techCut, seriesId: "vip_blackcard", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_bc_03", name: "Bậc 3 · GOLD", category: .vip, text: "GOLD", icon: "star.fill", primaryHex: "#F8C040", secondaryHex: "#D97706", anim: .starFlare, shape: .techCut, seriesId: "vip_blackcard", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_bc_04", name: "Bậc 4 · PLATINUM", category: .vip, text: "PLATINUM", icon: "sparkles", primaryHex: "#F1F5F9", secondaryHex: "#94A3B8", anim: .starFlare, shape: .outline, seriesId: "vip_blackcard", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_bc_05", name: "Bậc 5 · DIAMOND", category: .vip, text: "DIAMOND", icon: "diamond.fill", primaryHex: "#7EE8FA", secondaryHex: "#38BDF8", anim: .starFlare, shape: .gradient, seriesId: "vip_blackcard", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_bc_06", name: "Bậc 6 · BLACK VIP", category: .vip, text: "BLACK VIP", icon: "creditcard.fill", primaryHex: "#FACC15", secondaryHex: "#78350F", anim: .starFlare, shape: .outline, seriesId: "vip_blackcard", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_bc_07", name: "Bậc 7 · ĐẠI GIA", category: .vip, text: "ĐẠI GIA", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_blackcard", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_bc_08", name: "Bậc 8 · TỶ PHÚ", category: .vip, text: "TỶ PHÚ", icon: "banknote.fill", primaryHex: "#40E894", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_blackcard", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_bc_09", name: "Bậc 9 · CHỦ TỊCH", category: .vip, text: "CHỦ TỊCH", icon: "crown.fill", primaryHex: "#FFE082", secondaryHex: "#FF6B35", anim: .starFlare, shape: .gradient, seriesId: "vip_blackcard", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_bc_10", name: "Bậc 10 · TRÙM CUỐI", category: .vip, text: "TRÙM CUỐI", icon: "flame.fill", primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .starFlare, shape: .gradient, seriesId: "vip_blackcard", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_bxh_01", name: "Hạng 1 · TOP 1 Sao Loé", category: .vip, text: "TOP 1", icon: "trophy.fill", primaryHex: "#FFD166", secondaryHex: "#FF8A00", anim: .starFlare, shape: .gradient, seriesId: "vip_bxh", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_bxh_02", name: "Hạng 2 · TOP 2 Bạch Kim", category: .vip, text: "TOP 2", icon: "trophy.fill", primaryHex: "#F1F5F9", secondaryHex: "#94A3B8", anim: .starFlare, shape: .gradient, seriesId: "vip_bxh", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_bxh_03", name: "Hạng 3 · TOP 3 Rực Lửa", category: .vip, text: "TOP 3", icon: "trophy.fill", primaryHex: "#FB923C", secondaryHex: "#B45309", anim: .starFlare, shape: .gradient, seriesId: "vip_bxh", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_bxh_04", name: "Hạng 4 · TOP 4 Cyan", category: .vip, text: "TOP 4", icon: "medal.fill", primaryHex: "#56D6F8", secondaryHex: "#2563EB", anim: .shimmer, shape: .techCut, seriesId: "vip_bxh", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_bxh_05", name: "Hạng 5 · TOP 5 Tím", category: .vip, text: "TOP 5", icon: "medal.fill", primaryHex: "#C084FC", secondaryHex: "#7C3AED", anim: .shimmer, shape: .techCut, seriesId: "vip_bxh", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_bxh_06", name: "TOP 10 Toàn Server", category: .vip, text: "TOP 10", icon: "star.fill", primaryHex: "#40E894", secondaryHex: "#06B6D4", anim: .starFlare, shape: .techCut, seriesId: "vip_bxh", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_bxh_07", name: "TOP 20 Ưu Tú", category: .vip, text: "TOP 20", icon: "star.fill", primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .neonBorder, shape: .outline, seriesId: "vip_bxh", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_bxh_08", name: "TOP 50 Nổi Bật", category: .vip, text: "TOP 50", icon: "sparkles", primaryHex: "#F472B6", secondaryHex: "#A855F7", anim: .pulseGlow, shape: .outline, seriesId: "vip_bxh", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_bxh_09", name: "TOP 100 BXH", category: .vip, text: "TOP 100", icon: "chart.bar.fill", primaryHex: "#94A3B8", secondaryHex: "#CBD5E1", anim: .staticClean, shape: .techCut, seriesId: "vip_bxh", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_bxh_10", name: "MVP Tuyệt Đỉnh", category: .vip, text: "MVP", icon: "crown.fill", primaryHex: "#FFE066", secondaryHex: "#FF4D6D", anim: .starFlare, shape: .gradient, seriesId: "vip_bxh", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_rg_01", name: "Rank 1 · ĐỒNG", category: .vip, text: "ĐỒNG", icon: "shield.fill", primaryHex: "#CD7F32", secondaryHex: "#92400E", anim: .staticClean, shape: .techCut, seriesId: "vip_rankgame", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_rg_02", name: "Rank 2 · BẠC", category: .vip, text: "BẠC", icon: "shield.fill", primaryHex: "#CBD5E1", secondaryHex: "#64748B", anim: .shimmer, shape: .techCut, seriesId: "vip_rankgame", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_rg_03", name: "Rank 3 · VÀNG", category: .vip, text: "VÀNG", icon: "shield.fill", primaryHex: "#FACC15", secondaryHex: "#D97706", anim: .starFlare, shape: .techCut, seriesId: "vip_rankgame", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_rg_04", name: "Rank 4 · BẠCH KIM", category: .vip, text: "BẠCH KIM", icon: "suit.diamond.fill", primaryHex: "#2DD4BF", secondaryHex: "#0EA5E9", anim: .starFlare, shape: .techCut, seriesId: "vip_rankgame", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_rg_05", name: "Rank 5 · KIM CƯƠNG", category: .vip, text: "KIM CƯƠNG", icon: "diamond.fill", primaryHex: "#60A5FA", secondaryHex: "#6366F1", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_rg_06", name: "Rank 6 · TINH ANH", category: .vip, text: "TINH ANH", icon: "sparkles", primaryHex: "#C084FC", secondaryHex: "#EC4899", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_rg_07", name: "Rank 7 · CAO THỦ", category: .vip, text: "CAO THỦ", icon: "flame.fill", primaryHex: "#FB7185", secondaryHex: "#E11D48", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_rg_08", name: "Rank 8 · CHIẾN TƯỚNG", category: .vip, text: "CHIẾN TƯỚNG", icon: "bolt.shield.fill", primaryHex: "#F97316", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_rg_09", name: "Rank 9 · THÁCH ĐẤU", category: .vip, text: "THÁCH ĐẤU", icon: "crown.fill", primaryHex: "#38BDF8", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_rg_10", name: "Rank 10 · CHIẾN THẦN", category: .vip, text: "CHIẾN THẦN", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#FF2E63", anim: .starFlare, shape: .gradient, seriesId: "vip_rankgame", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_sf_01", name: "Sao Loé Vàng 24K", category: .vip, text: "STAR VIP", icon: "sparkles", primaryHex: "#FFD166", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_sf_02", name: "Sao Loé Băng Tuyết", category: .vip, text: "STAR ICE", icon: "sparkles", primaryHex: "#7EE8FA", secondaryHex: "#38BDF8", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_sf_03", name: "Sao Loé Hồng Sakura", category: .vip, text: "STAR ROSE", icon: "sparkles", primaryHex: "#FF7AB6", secondaryHex: "#F43F5E", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_sf_04", name: "Sao Loé Tím Vũ Trụ", category: .vip, text: "STAR GAL", icon: "sparkles", primaryHex: "#C084FC", secondaryHex: "#6366F1", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_sf_05", name: "Sao Loé Ngọc Lục", category: .vip, text: "STAR GEM", icon: "sparkles", primaryHex: "#40E894", secondaryHex: "#06B6D4", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_sf_06", name: "Sao Loé Đỏ Ruby", category: .vip, text: "STAR RED", icon: "sparkles", primaryHex: "#FF4D6D", secondaryHex: "#F97316", anim: .starFlare, shape: .gradient, seriesId: "vip_starflare", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_sf_07", name: "Sao Loé Cyan ZERO", category: .vip, text: "STAR PRO", icon: "sparkles", primaryHex: "#56D6F8", secondaryHex: "#3B82F6", anim: .starFlare, shape: .outline, seriesId: "vip_starflare", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_sf_08", name: "Sao Loé Bạch Kim", category: .vip, text: "STAR LUX", icon: "sparkles", primaryHex: "#F8FAFC", secondaryHex: "#94A3B8", anim: .starFlare, shape: .outline, seriesId: "vip_starflare", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_sf_09", name: "Sao Loé Cam Lửa", category: .vip, text: "STAR FIRE", icon: "sparkles", primaryHex: "#FB923C", secondaryHex: "#FACC15", anim: .starFlare, shape: .techCut, seriesId: "vip_starflare", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_sf_10", name: "Sao Loé RGB 7 Màu", category: .vip, text: "STAR RGB", icon: "sparkles", primaryHex: "#56D6F8", secondaryHex: "#FF6AD5", anim: .rainbow, shape: .gradient, seriesId: "vip_starflare", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_ry_01", name: "Bậc 1 · QUÝ TỘC", category: .vip, text: "QUÝ TỘC", icon: "rosette", primaryHex: "#93C5FD", secondaryHex: "#6366F1", anim: .shimmer, shape: .outline, seriesId: "vip_royal", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_ry_02", name: "Bậc 2 · NAM TƯỚC", category: .vip, text: "NAM TƯỚC", icon: "rosette", primaryHex: "#34D399", secondaryHex: "#059669", anim: .shimmer, shape: .techCut, seriesId: "vip_royal", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_ry_03", name: "Bậc 3 · BÁ TƯỚC", category: .vip, text: "BÁ TƯỚC", icon: "rosette", primaryHex: "#A78BFA", secondaryHex: "#7C3AED", anim: .starFlare, shape: .techCut, seriesId: "vip_royal", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_ry_04", name: "Bậc 4 · HẦU TƯỚC", category: .vip, text: "HẦU TƯỚC", icon: "crown.fill", primaryHex: "#F472B6", secondaryHex: "#DB2777", anim: .starFlare, shape: .techCut, seriesId: "vip_royal", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_ry_05", name: "Bậc 5 · CÔNG TƯỚC", category: .vip, text: "CÔNG TƯỚC", icon: "crown.fill", primaryHex: "#38BDF8", secondaryHex: "#FACC15", anim: .starFlare, shape: .outline, seriesId: "vip_royal", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_ry_06", name: "Bậc 6 · HOÀNG TỬ", category: .vip, text: "HOÀNG TỬ", icon: "crown.fill", primaryHex: "#FBBF24", secondaryHex: "#F59E0B", anim: .starFlare, shape: .gradient, seriesId: "vip_royal", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_ry_07", name: "Bậc 7 · QUỐC VƯƠNG", category: .vip, text: "QUỐC VƯƠNG", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#EA580C", anim: .starFlare, shape: .gradient, seriesId: "vip_royal", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_ry_08", name: "Bậc 8 · HOÀNG ĐẾ", category: .vip, text: "HOÀNG ĐẾ", icon: "crown.fill", primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .starFlare, shape: .gradient, seriesId: "vip_royal", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_ry_09", name: "Bậc 9 · CHÍ TÔN", category: .vip, text: "CHÍ TÔN", icon: "crown.fill", primaryHex: "#C084FC", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_royal", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_ry_10", name: "Bậc 10 · ĐẾ VƯƠNG", category: .vip, text: "ĐẾ VƯƠNG", icon: "crown.fill", primaryHex: "#FFF099", secondaryHex: "#FF5E3A", anim: .starFlare, shape: .gradient, seriesId: "vip_royal", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_cy_01", name: "CYBER 1 · Xanh Băng", category: .vip, text: "CYBER 1", icon: "bolt.fill", primaryHex: "#56D6F8", secondaryHex: "#3B82F6", anim: .neonBorder, shape: .techCut, seriesId: "vip_cyber", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_cy_02", name: "CYBER 2 · Lục Matrix", category: .vip, text: "CYBER 2", icon: "cpu.fill", primaryHex: "#40E894", secondaryHex: "#10B981", anim: .neonBorder, shape: .techCut, seriesId: "vip_cyber", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_cy_03", name: "CYBER 3 · Tím Neon", category: .vip, text: "CYBER 3", icon: "bolt.fill", primaryHex: "#C084FC", secondaryHex: "#8B5CF6", anim: .neonBorder, shape: .techCut, seriesId: "vip_cyber", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_cy_04", name: "CYBER 4 · Hồng Synth", category: .vip, text: "CYBER 4", icon: "sparkles", primaryHex: "#FF4DCA", secondaryHex: "#38BDF8", anim: .neonBorder, shape: .pill, seriesId: "vip_cyber", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_cy_05", name: "CYBER 5 · Glitch Đỏ", category: .vip, text: "CYBER 5", icon: "bolt.horizontal.fill", primaryHex: "#22D3EE", secondaryHex: "#FF4D6D", anim: .glitch, shape: .techCut, seriesId: "vip_cyber", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_cy_06", name: "CYBER 6 · Volt Vàng", category: .vip, text: "CYBER 6", icon: "bolt.fill", primaryHex: "#FACC15", secondaryHex: "#22D3EE", anim: .starFlare, shape: .outline, seriesId: "vip_cyber", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_cy_07", name: "CYBER 7 · AI Core", category: .vip, text: "CYBER 7", icon: "cpu.fill", primaryHex: "#A855F7", secondaryHex: "#F472B6", anim: .starFlare, shape: .techCut, seriesId: "vip_cyber", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_cy_08", name: "CYBER 8 · Quantum", category: .vip, text: "CYBER 8", icon: "sparkles", primaryHex: "#38BDF8", secondaryHex: "#C084FC", anim: .starFlare, shape: .gradient, seriesId: "vip_cyber", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_cy_09", name: "CYBER 9 · Overlord", category: .vip, text: "CYBER 9", icon: "crown.fill", primaryHex: "#FF5E7E", secondaryHex: "#56D6F8", anim: .starFlare, shape: .gradient, seriesId: "vip_cyber", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_cy_10", name: "CYBER X · RGB Max", category: .vip, text: "CYBER X", icon: "crown.fill", primaryHex: "#56D6F8", secondaryHex: "#FF6AD5", anim: .rainbow, shape: .gradient, seriesId: "vip_cyber", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_dr_01", name: "HỎA LONG Rực Cháy", category: .vip, text: "HỎA LONG", icon: "flame.fill", primaryHex: "#FF453A", secondaryHex: "#FF9F0A", anim: .flame, shape: .gradient, seriesId: "vip_dragon", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_dr_02", name: "BĂNG LONG Tuyết Trắng", category: .vip, text: "BĂNG LONG", icon: "snowflake", primaryHex: "#7EE8FA", secondaryHex: "#0EA5E9", anim: .starFlare, shape: .gradient, seriesId: "vip_dragon", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_dr_03", name: "LÔI LONG Chớp Sét", category: .vip, text: "LÔI LONG", icon: "bolt.fill", primaryHex: "#FACC15", secondaryHex: "#38BDF8", anim: .glitch, shape: .techCut, seriesId: "vip_dragon", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_dr_04", name: "KIM LONG Vàng 24K", category: .vip, text: "KIM LONG", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#D97706", anim: .starFlare, shape: .gradient, seriesId: "vip_dragon", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_dr_05", name: "HẮC LONG Thẻ Đen", category: .vip, text: "HẮC LONG", icon: "shield.fill", primaryHex: "#E2E8F0", secondaryHex: "#475569", anim: .starFlare, shape: .outline, seriesId: "vip_dragon", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_dr_06", name: "PHƯỢNG HOÀNG Lửa", category: .vip, text: "PHƯỢNG HOÀNG", icon: "flame.fill", primaryHex: "#FF3D54", secondaryHex: "#FDE047", anim: .starFlare, shape: .gradient, seriesId: "vip_dragon", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_dr_07", name: "KỲ LÂN Ngọc Bích", category: .vip, text: "KỲ LÂN", icon: "sparkles", primaryHex: "#2DD4BF", secondaryHex: "#38BDF8", anim: .starFlare, shape: .gradient, seriesId: "vip_dragon", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_dr_08", name: "BẠCH HỔ Bạch Kim", category: .vip, text: "BẠCH HỔ", icon: "bolt.fill", primaryHex: "#F8FAFC", secondaryHex: "#93C5FD", anim: .starFlare, shape: .techCut, seriesId: "vip_dragon", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_dr_09", name: "HUYỀN VŨ Tím Đêm", category: .vip, text: "HUYỀN VŨ", icon: "shield.checkered", primaryHex: "#A78BFA", secondaryHex: "#6366F1", anim: .neonBorder, shape: .techCut, seriesId: "vip_dragon", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_dr_10", name: "CHÂN LONG Chí Tôn", category: .vip, text: "CHÂN LONG", icon: "crown.fill", primaryHex: "#FFE066", secondaryHex: "#FF2E63", anim: .starFlare, shape: .gradient, seriesId: "vip_dragon", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_pw_01", name: "VIP Tiêu Chuẩn", category: .vip, text: "VIP", icon: "star.fill", primaryHex: "#F8C040", secondaryHex: "#F59E0B", anim: .starFlare, shape: .techCut, seriesId: "vip_power", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_pw_02", name: "SVIP Nâng Cao", category: .vip, text: "SVIP", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#F97316", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_pw_03", name: "VVIP Cao Cấp", category: .vip, text: "VVIP", icon: "crown.fill", primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_pw_04", name: "SSVIP Tối Thượng", category: .vip, text: "SSVIP", icon: "crown.fill", primaryHex: "#C084FC", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_pw_05", name: "PRO MAX Xanh", category: .vip, text: "PRO MAX", icon: "bolt.shield.fill", primaryHex: "#56D6F8", secondaryHex: "#6366F1", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_pw_06", name: "ULTRA VIP Hồng", category: .vip, text: "ULTRA VIP", icon: "sparkles", primaryHex: "#FF4DCA", secondaryHex: "#FACC15", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_pw_07", name: "GOD VIP Thần Thánh", category: .vip, text: "GOD VIP", icon: "crown.fill", primaryHex: "#FFF099", secondaryHex: "#FF5E3A", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_pw_08", name: "BOSS Quyền Lực", category: .vip, text: "BOSS", icon: "star.circle.fill", primaryHex: "#F8C040", secondaryHex: "#EF4444", anim: .starFlare, shape: .outline, seriesId: "vip_power", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_pw_09", name: "ADMIN Hệ Thống", category: .vip, text: "ADMIN", icon: "shield.lefthalf.filled", primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .neonBorder, shape: .techCut, seriesId: "vip_power", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_pw_10", name: "FOUNDER Sáng Lập", category: .vip, text: "FOUNDER", icon: "crown.fill", primaryHex: "#F8FAFC", secondaryHex: "#F8C040", anim: .starFlare, shape: .gradient, seriesId: "vip_power", tierLevel: 10),
        ZeroBadgeSpec(id: "vip_st_01", name: "Tích Sao Vàng Loé", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#FFD166", secondaryHex: "#F59E0B", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 1),
        ZeroBadgeSpec(id: "vip_st_02", name: "Tích Sao Băng Kim Cương", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#7EE8FA", secondaryHex: "#38BDF8", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 2),
        ZeroBadgeSpec(id: "vip_st_03", name: "Tích Sao Đỏ Hoàng Gia", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#FF4D6D", secondaryHex: "#FB7185", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 3),
        ZeroBadgeSpec(id: "vip_st_04", name: "Tích Sao Tím Vũ Trụ", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#C084FC", secondaryHex: "#8B5CF6", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 4),
        ZeroBadgeSpec(id: "vip_st_05", name: "Tích Sao Lục Bảo", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#40E894", secondaryHex: "#10B981", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 5),
        ZeroBadgeSpec(id: "vip_st_06", name: "Tích Sao Cầu Vồng RGB", category: .vip, text: "", icon: "checkmark.seal.fill", primaryHex: "#56D6F8", secondaryHex: "#FF6AD5", anim: .rainbow, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 6),
        ZeroBadgeSpec(id: "vip_st_07", name: "Ngôi Sao 4 Cánh Vàng", category: .vip, text: "", icon: "sparkle", primaryHex: "#FFE066", secondaryHex: "#F59E0B", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 7),
        ZeroBadgeSpec(id: "vip_st_08", name: "Ngôi Sao 4 Cánh Kim Cương", category: .vip, text: "", icon: "sparkle", primaryHex: "#E0F2FE", secondaryHex: "#38BDF8", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 8),
        ZeroBadgeSpec(id: "vip_st_09", name: "Vương Miện Sao Loé Vàng", category: .vip, text: "", icon: "crown.fill", primaryHex: "#FFD166", secondaryHex: "#FF8A00", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 9),
        ZeroBadgeSpec(id: "vip_st_10", name: "Khiên Sao Hoàng Gia", category: .vip, text: "", icon: "checkmark.shield.fill", primaryHex: "#FFD166", secondaryHex: "#F43F5E", anim: .starFlare, shape: .iconOnly, seriesId: "vip_startick", tierLevel: 10)
    ]

    static func vipBadges(in seriesId: String) -> [ZeroBadgeSpec] {
        vipSeriesBadges.filter { $0.seriesId == seriesId }.sorted { $0.tierLevel < $1.tierLevel }
    }

    // 128 NHÃN DỊCH VỤ (NEW 28, Tích V 20, HOT 18, VIP Cổ Điển 16, Tốc Độ 16, Sale 16, Trạng Thái 14)
    static let newBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "new_burst_01",   name: "NEW Tia Vàng Nổ",       category: .newTag, text: "NEW",      icon: "sparkles",                primaryHex: "#FFD166", secondaryHex: "#FF8A3D", anim: .burst,      shape: .gradient),
        ZeroBadgeSpec(id: "new_burst_02",   name: "NEW Sao Băng Cyan",     category: .newTag, text: "NEW",      icon: "sparkle",                 primaryHex: "#56D6F8", secondaryHex: "#3B82F6", anim: .burst,      shape: .gradient),
        ZeroBadgeSpec(id: "new_burst_03",   name: "NEW Tia Đỏ Rực",        category: .newTag, text: "NEW",      icon: "burst.fill",              primaryHex: "#FF4D6D", secondaryHex: "#FF9E00", anim: .burst,      shape: .techCut),
        ZeroBadgeSpec(id: "new_burst_04",   name: "NEW Pháo Hoa Tím",      category: .newTag, text: "NEW",      icon: "sparkles",                primaryHex: "#C084FC", secondaryHex: "#F472B6", anim: .burst,      shape: .pill),
        ZeroBadgeSpec(id: "new_burst_05",   name: "NEW Lục Bảo Nổ",        category: .newTag, text: "NEW",      icon: "star.fill",               primaryHex: "#40E894", secondaryHex: "#06B6D4", anim: .burst,      shape: .techCut),
        ZeroBadgeSpec(id: "new_neon_06",    name: "NEW Viền Neon Cyan",    category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#56D6F8", secondaryHex: "#A855F7", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "new_neon_07",    name: "NEW Viền Neon Hồng",    category: .newTag, text: "NEW",      icon: "sparkle",                 primaryHex: "#FF6AD5", secondaryHex: "#FFD166", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "new_neon_08",    name: "NEW Viền Vàng 24K",     category: .newTag, text: "NEW",      icon: "star.fill",               primaryHex: "#F8C040", secondaryHex: "#FFF3B0", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "new_neon_09",    name: "NEW Viền RGB 7 Màu",    category: .newTag, text: "NEW",      icon: "sparkles",                primaryHex: "#56D6F8", secondaryHex: "#FF6AD5", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "new_neon_10",    name: "NEW Viền Rỗng Xanh",    category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .neonBorder, shape: .outline),
        ZeroBadgeSpec(id: "new_shimmer_11", name: "NEW Bạch Kim Lướt",     category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#E2E8F0", secondaryHex: "#94A3B8", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "new_shimmer_12", name: "NEW Vàng Ròng Lướt",    category: .newTag, text: "NEW",      icon: "crown.fill",              primaryHex: "#F59E0B", secondaryHex: "#FDE68A", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "new_shimmer_13", name: "NEW Hồng Ngọc Lướt",    category: .newTag, text: "NEW",      icon: "suit.diamond.fill",       primaryHex: "#FB7185", secondaryHex: "#F43F5E", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "new_shimmer_14", name: "NEW Biển Sâu Lướt",     category: .newTag, text: "NEW",      icon: "bolt.fill",               primaryHex: "#38BDF8", secondaryHex: "#6366F1", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "new_shimmer_15", name: "NEW Ngọc Bích Lướt",    category: .newTag, text: "NEW",      icon: "leaf.fill",               primaryHex: "#2DD4BF", secondaryHex: "#34D399", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "new_sparkle_16", name: "NEW Lấp Lánh Cyan",     category: .newTag, text: "NEW",      icon: "sparkles",                primaryHex: "#67E8F9", secondaryHex: "#FFFFFF", anim: .sparkle,    shape: .outline),
        ZeroBadgeSpec(id: "new_sparkle_17", name: "NEW Lấp Lánh Vàng",     category: .newTag, text: "NEW",      icon: "star.fill",               primaryHex: "#FACC15", secondaryHex: "#FFFBEB", anim: .sparkle,    shape: .outline),
        ZeroBadgeSpec(id: "new_sparkle_18", name: "NEW Kim Cương Trắng",   category: .newTag, text: "NEW",      icon: "diamond.fill",            primaryHex: "#F8FAFC", secondaryHex: "#93C5FD", anim: .sparkle,    shape: .techCut),
        ZeroBadgeSpec(id: "new_bounce_19",  name: "MỚI! Nhún Cam Cháy",    category: .newTag, text: "MỚI!",     icon: "flame.fill",              primaryHex: "#FF7A00", secondaryHex: "#FF3D54", anim: .bounce,     shape: .gradient),
        ZeroBadgeSpec(id: "new_bounce_20",  name: "MỚI Nhún Lục Tươi",     category: .newTag, text: "MỚI",      icon: "sparkles",                primaryHex: "#4ADE80", secondaryHex: "#22D3EE", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "new_bounce_21",  name: "NEW 2026 Tím",          category: .newTag, text: "NEW 26",   icon: "star.fill",               primaryHex: "#A855F7", secondaryHex: "#EC4899", anim: .bounce,     shape: .techCut),
        ZeroBadgeSpec(id: "new_glitch_22",  name: "NEW Cyber Glitch",      category: .newTag, text: "NEW",      icon: "bolt.horizontal.fill",    primaryHex: "#22D3EE", secondaryHex: "#F43F5E", anim: .glitch,     shape: .techCut),
        ZeroBadgeSpec(id: "new_glitch_23",  name: "NEW Matrix Xanh",       category: .newTag, text: "NEW",      icon: "terminal.fill",           primaryHex: "#40E894", secondaryHex: "#10B981", anim: .glitch,     shape: .outline),
        ZeroBadgeSpec(id: "new_text_24",    name: "Chữ NEW Cyan Tối Giản", category: .newTag, text: "NEW",      icon: "sparkle",                 primaryHex: "#56D6F8", secondaryHex: "#FFFFFF", anim: .pulseGlow,  shape: .glowText),
        ZeroBadgeSpec(id: "new_text_25",    name: "Chữ NEW Vàng Tối Giản", category: .newTag, text: "NEW",      icon: "star.fill",               primaryHex: "#FFD166", secondaryHex: "#FFF3B0", anim: .sparkle,    shape: .glowText),
        ZeroBadgeSpec(id: "new_ribbon_26",  name: "Tem NEW Đỏ Nhật",       category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#EF4444", secondaryHex: "#F97316", anim: .shimmer,    shape: .ribbon),
        ZeroBadgeSpec(id: "new_ribbon_27",  name: "Tem NEW Xanh Biển",     category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#0EA5E9", secondaryHex: "#6366F1", anim: .shimmer,    shape: .ribbon),
        ZeroBadgeSpec(id: "new_radar_28",   name: "NEW Sóng Radar",        category: .newTag, text: "NEW",      icon: "",                        primaryHex: "#34D399", secondaryHex: "#56D6F8", anim: .radar,      shape: .techCut)
    ]

    static let verifiedBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "tick_v_blue",    name: "Tích Xanh Facebook",    category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#38BDF8", secondaryHex: "#2563EB", anim: .sparkle,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_gold",    name: "Tích Vàng VIP",         category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#F8C040", secondaryHex: "#F59E0B", anim: .sparkle,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_cyan",    name: "Tích Cyan ZERO",        category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#56D6F8", secondaryHex: "#22D3EE", anim: .pulseGlow,  shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_green",   name: "Tích Lục Bảo",          category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#40E894", secondaryHex: "#10B981", anim: .sparkle,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_red",     name: "Tích Đỏ Hoàng Gia",     category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#FB7185", secondaryHex: "#E11D48", anim: .pulseGlow,  shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_purple",  name: "Tích Tím Pro",          category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#C084FC", secondaryHex: "#7C3AED", anim: .sparkle,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_white",   name: "Tích Bạch Kim",         category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#F8FAFC", secondaryHex: "#94A3B8", anim: .shimmer,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_v_rgb",     name: "Tích V Cầu Vồng RGB",   category: .verified, text: "",          icon: "checkmark.seal.fill",     primaryHex: "#56D6F8", secondaryHex: "#FF6AD5", anim: .rainbow,    shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_circle_b",  name: "Tích Tròn Xanh",        category: .verified, text: "",          icon: "checkmark.circle.fill",   primaryHex: "#38BDF8", secondaryHex: "#60A5FA", anim: .pulseGlow,  shape: .iconOnly),
        ZeroBadgeSpec(id: "tick_circle_g",  name: "Tích Tròn Vàng",        category: .verified, text: "",          icon: "checkmark.circle.fill",   primaryHex: "#FACC15", secondaryHex: "#F59E0B", anim: .sparkle,    shape: .iconOnly),
        ZeroBadgeSpec(id: "ver_uytin",      name: "Khiên UY TÍN",          category: .verified, text: "UY TÍN",    icon: "checkmark.shield.fill",   primaryHex: "#38BDF8", secondaryHex: "#0284C7", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "ver_baohanh",    name: "Khiên BẢO HÀNH",        category: .verified, text: "BẢO HÀNH",  icon: "shield.checkered",        primaryHex: "#40E894", secondaryHex: "#059669", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "ver_chinhhang",  name: "CHÍNH HÃNG",            category: .verified, text: "CHUẨN",     icon: "checkmark.seal.fill",     primaryHex: "#60A5FA", secondaryHex: "#3B82F6", anim: .shimmer,    shape: .outline),
        ZeroBadgeSpec(id: "ver_verified",   name: "Nhãn VERIFIED",         category: .verified, text: "VERIFIED",  icon: "checkmark.seal.fill",     primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "ver_real100",    name: "100% NGƯỜI THẬT",       category: .verified, text: "THẬT",      icon: "person.badge.shield.checkmark.fill", primaryHex: "#34D399", secondaryHex: "#22D3EE", anim: .shimmer, shape: .techCut),
        ZeroBadgeSpec(id: "ver_notdrop",    name: "KHÔNG TỤT",             category: .verified, text: "NO DROP",   icon: "lock.shield.fill",        primaryHex: "#A78BFA", secondaryHex: "#6366F1", anim: .pulseGlow,  shape: .outline),
        ZeroBadgeSpec(id: "ver_stable",     name: "ỔN ĐỊNH",               category: .verified, text: "ỔN ĐỊNH",   icon: "checkmark.circle.fill",   primaryHex: "#2DD4BF", secondaryHex: "#0D9488", anim: .staticClean, shape: .techCut),
        ZeroBadgeSpec(id: "ver_safe",       name: "AN TOÀN",               category: .verified, text: "AN TOÀN",   icon: "shield.fill",             primaryHex: "#4ADE80", secondaryHex: "#16A34A", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ver_official",   name: "OFFICIAL",              category: .verified, text: "OFFICIAL",  icon: "rosette",                 primaryHex: "#F8C040", secondaryHex: "#F59E0B", anim: .shimmer,    shape: .outline),
        ZeroBadgeSpec(id: "ver_trust",      name: "TOP TRUST",             category: .verified, text: "TOP TRUST", icon: "hand.thumbsup.fill",      primaryHex: "#56D6F8", secondaryHex: "#34D399", anim: .neonBorder, shape: .techCut)
    ]

    static let hotBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "hot_icon_01",    name: "Ngọn Lửa Tối Giản",     category: .hot, text: "",          icon: "flame.fill",              primaryHex: "#FF6B35", secondaryHex: "#FFD166", anim: .flame,      shape: .iconOnly),
        ZeroBadgeSpec(id: "hot_flame_02",   name: "HOT Lửa Neon Gọn",      category: .hot, text: "HOT",       icon: "flame.fill",              primaryHex: "#FF5E3A", secondaryHex: "#FFB703", anim: .flame,      shape: .glowText),
        ZeroBadgeSpec(id: "hot_tech_03",    name: "HOT Viền Vuông Cam",    category: .hot, text: "HOT",       icon: "flame.fill",              primaryHex: "#FF6B35", secondaryHex: "#FF3B30", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "hot_grad_04",    name: "HOT Gradient Rực",      category: .hot, text: "HOT",       icon: "flame.fill",              primaryHex: "#FF3D54", secondaryHex: "#FF9E00", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "hot_burst_05",   name: "HOT Bùng Nổ Tia",       category: .hot, text: "HOT",       icon: "sparkles",                primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .burst,      shape: .techCut),
        ZeroBadgeSpec(id: "hot_rgb_06",     name: "HOT Cầu Vồng RGB",      category: .hot, text: "HOT",       icon: "flame.fill",              primaryHex: "#FF6B6B", secondaryHex: "#56D6F8", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "hot_ribbon_07",  name: "Tem HOT Đỏ Nổi",        category: .hot, text: "HOT",       icon: "",                        primaryHex: "#F43F5E", secondaryHex: "#FB923C", anim: .shimmer,    shape: .ribbon),
        ZeroBadgeSpec(id: "hot_trend_08",   name: "TREND Đỏ Hồng",         category: .hot, text: "TREND",     icon: "chart.line.uptrend.xyaxis", primaryHex: "#FB7185", secondaryHex: "#F43F5E", anim: .pulseGlow, shape: .outline),
        ZeroBadgeSpec(id: "hot_top1_09",    name: "TOP 1 Vàng Đỏ",         category: .hot, text: "TOP 1",     icon: "trophy.fill",             primaryHex: "#F8C040", secondaryHex: "#FF6B35", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "hot_best_10",    name: "BEST SELLER",           category: .hot, text: "BEST",      icon: "star.fill",               primaryHex: "#FBBF24", secondaryHex: "#F97316", anim: .sparkle,    shape: .techCut),
        ZeroBadgeSpec(id: "hot_viral_11",   name: "VIRAL Tím Hồng",        category: .hot, text: "VIRAL",     icon: "flame.fill",              primaryHex: "#EC4899", secondaryHex: "#8B5CF6", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "hot_hit_12",     name: "HIT Sét Cam",           category: .hot, text: "HIT",       icon: "bolt.fill",               primaryHex: "#FF8C38", secondaryHex: "#EF4444", anim: .bounce,     shape: .techCut),
        ZeroBadgeSpec(id: "hot_super_13",   name: "SIÊU HOT",              category: .hot, text: "SIÊU HOT",  icon: "flame.fill",              primaryHex: "#FF4252", secondaryHex: "#FACC15", anim: .flame,      shape: .gradient),
        ZeroBadgeSpec(id: "hot_rec_14",     name: "ĐỀ XUẤT",               category: .hot, text: "ĐỀ XUẤT",   icon: "hand.thumbsup.fill",      primaryHex: "#56D6F8", secondaryHex: "#38BDF8", anim: .pulseGlow,  shape: .outline),
        ZeroBadgeSpec(id: "hot_peak_15",    name: "ĐỈNH CAO",              category: .hot, text: "ĐỈNH",      icon: "crown.fill",              primaryHex: "#FFD166", secondaryHex: "#FF6B35", anim: .sparkle,    shape: .glowText),
        ZeroBadgeSpec(id: "hot_boom_16",    name: "BOM TẤN",               category: .hot, text: "BOOM",      icon: "burst.fill",              primaryHex: "#EF4444", secondaryHex: "#FACC15", anim: .burst,      shape: .pill),
        ZeroBadgeSpec(id: "hot_sold_17",    name: "BÁN CHẠY",              category: .hot, text: "BÁN CHẠY",  icon: "flame.fill",              primaryHex: "#FB923C", secondaryHex: "#F43F5E", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "hot_bluefire",   name: "Lửa Xanh Cyber",        category: .hot, text: "HOT",       icon: "flame.fill",              primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .flame,      shape: .glowText)
    ]

    static let vipBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "vip_gold_crown", name: "VIP Vương Miện 24K",    category: .vip, text: "VIP",       icon: "crown.fill",              primaryHex: "#FFD166", secondaryHex: "#F59E0B", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "vip_svip_rgb",   name: "SVIP Viền RGB",         category: .vip, text: "SVIP",      icon: "crown.fill",              primaryHex: "#F8C040", secondaryHex: "#C084FC", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "vip_pro_cyber",  name: "PRO Tím Cyber",         category: .vip, text: "PRO",       icon: "bolt.shield.fill",        primaryHex: "#C084FC", secondaryHex: "#6366F1", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "vip_vvip_red",   name: "VVIP Đỏ Hoàng Gia",     category: .vip, text: "VVIP",      icon: "crown.fill",              primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "vip_king",       name: "KING Ánh Kim",          category: .vip, text: "KING",      icon: "crown.fill",              primaryHex: "#FACC15", secondaryHex: "#FB923C", anim: .sparkle,    shape: .outline),
        ZeroBadgeSpec(id: "vip_boss",       name: "BOSS Đen Vàng",         category: .vip, text: "BOSS",      icon: "star.fill",               primaryHex: "#F8C040", secondaryHex: "#D97706", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "vip_admin",      name: "ADMIN Cyan",            category: .vip, text: "ADMIN",     icon: "shield.lefthalf.filled",  primaryHex: "#56D6F8", secondaryHex: "#38BDF8", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "vip_founder",    name: "FOUNDER Lấp Lánh",      category: .vip, text: "FOUNDER",   icon: "sparkles",                primaryHex: "#E2E8F0", secondaryHex: "#38BDF8", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "vip_diamond",    name: "DIAMOND Kim Cương",     category: .vip, text: "DIAMOND",   icon: "diamond.fill",            primaryHex: "#7EE8FA", secondaryHex: "#60A5FA", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "vip_platinum",   name: "PLATINUM Bạch Kim",     category: .vip, text: "PLATINUM",  icon: "star.circle.fill",        primaryHex: "#F1F5F9", secondaryHex: "#94A3B8", anim: .shimmer,    shape: .outline),
        ZeroBadgeSpec(id: "vip_gold_text",  name: "Chữ VIP Vàng Gọn",      category: .vip, text: "VIP",       icon: "crown.fill",              primaryHex: "#FFD166", secondaryHex: "#FFF3B0", anim: .sparkle,    shape: .glowText),
        ZeroBadgeSpec(id: "vip_exclusive",  name: "ĐỘC QUYỀN",             category: .vip, text: "ĐỘC QUYỀN", icon: "key.fill",                primaryHex: "#F472B6", secondaryHex: "#A855F7", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "vip_agency",     name: "ĐẠI LÝ",                category: .vip, text: "ĐẠI LÝ",    icon: "briefcase.fill",          primaryHex: "#38BDF8", secondaryHex: "#2DD4BF", anim: .staticClean, shape: .techCut),
        ZeroBadgeSpec(id: "vip_ctv",        name: "CTV Xanh Ngọc",         category: .vip, text: "CTV",       icon: "person.2.fill",           primaryHex: "#2DD4BF", secondaryHex: "#34D399", anim: .staticClean, shape: .outline),
        ZeroBadgeSpec(id: "vip_elite",      name: "ELITE Tím Vàng",        category: .vip, text: "ELITE",     icon: "rosette",                 primaryHex: "#A78BFA", secondaryHex: "#FACC15", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "vip_legend",     name: "LEGEND Bùng Nổ",        category: .vip, text: "LEGEND",    icon: "crown.fill",              primaryHex: "#FF9E00", secondaryHex: "#FF4D6D", anim: .burst,      shape: .gradient)
    ]

    static let speedBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "spd_sieutoc",    name: "SIÊU TỐC Sét Vàng",     category: .speed, text: "SIÊU TỐC",  icon: "bolt.fill",               primaryHex: "#FACC15", secondaryHex: "#FB923C", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "spd_tucthi",     name: "TỨC THÌ Cyan",          category: .speed, text: "TỨC THÌ",   icon: "bolt.horizontal.fill",    primaryHex: "#56D6F8", secondaryHex: "#22D3EE", anim: .glitch,     shape: .outline),
        ZeroBadgeSpec(id: "spd_nhanh",      name: "NHANH Lục Tươi",        category: .speed, text: "NHANH",     icon: "hare.fill",               primaryHex: "#40E894", secondaryHex: "#2DD4BF", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "spd_max",        name: "MAX SPEED",             category: .speed, text: "MAX",       icon: "gauge.with.needle.fill",  primaryHex: "#FB7185", secondaryHex: "#F97316", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "spd_turbo",      name: "TURBO Cam",             category: .speed, text: "TURBO",     icon: "bolt.fill",               primaryHex: "#FF8C38", secondaryHex: "#FACC15", anim: .bounce,     shape: .gradient),
        ZeroBadgeSpec(id: "spd_auto",       name: "TỰ ĐỘNG",               category: .speed, text: "AUTO",      icon: "gearshape.2.fill",        primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "spd_247",        name: "AUTO 24/7",             category: .speed, text: "24/7",      icon: "clock.fill",              primaryHex: "#34D399", secondaryHex: "#10B981", anim: .radar,      shape: .outline),
        ZeroBadgeSpec(id: "spd_aibot",      name: "AI BOT",                category: .speed, text: "AI BOT",    icon: "cpu.fill",                primaryHex: "#C084FC", secondaryHex: "#38BDF8", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "spd_cloud",      name: "CLOUD",                 category: .speed, text: "CLOUD",     icon: "icloud.fill",             primaryHex: "#67E8F9", secondaryHex: "#3B82F6", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "spd_5g",         name: "5G Siêu Nhanh",         category: .speed, text: "5G",        icon: "antenna.radiowaves.left.and.right", primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .radar, shape: .glowText),
        ZeroBadgeSpec(id: "spd_ultra",      name: "ULTRA Neon",            category: .speed, text: "ULTRA",     icon: "bolt.circle.fill",        primaryHex: "#A855F7", secondaryHex: "#EC4899", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "spd_fast",       name: "FAST Sét Gọn",          category: .speed, text: "FAST",      icon: "bolt.fill",               primaryHex: "#FDE047", secondaryHex: "#F59E0B", anim: .pulseGlow,  shape: .glowText),
        ZeroBadgeSpec(id: "spd_vipspeed",   name: "VIP SPEED",             category: .speed, text: "VIP SPD",   icon: "bolt.fill",               primaryHex: "#F8C040", secondaryHex: "#FF6B35", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "spd_opt",        name: "TỐI ƯU",                category: .speed, text: "TỐI ƯU",    icon: "slider.horizontal.3",     primaryHex: "#2DD4BF", secondaryHex: "#38BDF8", anim: .staticClean, shape: .techCut),
        ZeroBadgeSpec(id: "spd_smooth",     name: "60FPS MƯỢT",            category: .speed, text: "MƯỢT",      icon: "wind",                    primaryHex: "#7EE8FA", secondaryHex: "#A5B4FC", anim: .shimmer,    shape: .outline),
        ZeroBadgeSpec(id: "spd_instant",    name: "INSTANT",               category: .speed, text: "INSTANT",   icon: "bolt.fill",               primaryHex: "#4ADE80", secondaryHex: "#FACC15", anim: .glitch,     shape: .techCut)
    ]

    static let saleBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "sale_burst",     name: "SALE Đỏ Bùng Nổ",       category: .sale, text: "SALE",      icon: "tag.fill",                primaryHex: "#FF3D54", secondaryHex: "#FF9E00", anim: .burst,      shape: .gradient),
        ZeroBadgeSpec(id: "sale_flash",     name: "FLASH SALE",            category: .sale, text: "FLASH",     icon: "bolt.fill",               primaryHex: "#FACC15", secondaryHex: "#EF4444", anim: .glitch,     shape: .gradient),
        ZeroBadgeSpec(id: "sale_cheap",     name: "GIÁ RẺ Xanh",           category: .sale, text: "GIÁ RẺ",    icon: "dollarsign.circle.fill",  primaryHex: "#40E894", secondaryHex: "#10B981", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "sale_supercheap",name: "SIÊU RẺ",               category: .sale, text: "SIÊU RẺ",   icon: "arrow.down.circle.fill",  primaryHex: "#34D399", secondaryHex: "#22D3EE", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "sale_10",        name: "Giảm -10%",             category: .sale, text: "-10%",      icon: "",                        primaryHex: "#FB923C", secondaryHex: "#F97316", anim: .pulseGlow,  shape: .ribbon),
        ZeroBadgeSpec(id: "sale_20",        name: "Giảm -20%",             category: .sale, text: "-20%",      icon: "",                        primaryHex: "#F43F5E", secondaryHex: "#FB7185", anim: .bounce,     shape: .ribbon),
        ZeroBadgeSpec(id: "sale_30",        name: "Giảm -30%",             category: .sale, text: "-30%",      icon: "flame.fill",              primaryHex: "#EF4444", secondaryHex: "#F59E0B", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "sale_50",        name: "Giảm -50% Sốc",         category: .sale, text: "-50%",      icon: "sparkles",                primaryHex: "#FF2E63", secondaryHex: "#FFD166", anim: .burst,      shape: .gradient),
        ZeroBadgeSpec(id: "sale_uudai",     name: "ƯU ĐÃI",                category: .sale, text: "ƯU ĐÃI",    icon: "gift.fill",               primaryHex: "#F472B6", secondaryHex: "#A855F7", anim: .sparkle,    shape: .techCut),
        ZeroBadgeSpec(id: "sale_combo",     name: "COMBO Tiết Kiệm",       category: .sale, text: "COMBO",     icon: "square.stack.3d.up.fill", primaryHex: "#38BDF8", secondaryHex: "#6366F1", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "sale_freetest",  name: "FREE TEST",             category: .sale, text: "FREE",      icon: "gift.fill",               primaryHex: "#4ADE80", secondaryHex: "#38BDF8", anim: .bounce,     shape: .outline),
        ZeroBadgeSpec(id: "sale_gift",      name: "QUÀ TẶNG",              category: .sale, text: "QUÀ",       icon: "gift.fill",               primaryHex: "#FB7185", secondaryHex: "#FACC15", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "sale_bonus10",   name: "TẶNG +10%",             category: .sale, text: "+10%",      icon: "plus.circle.fill",        primaryHex: "#F8C040", secondaryHex: "#40E894", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "sale_shock",     name: "DEAL SỐC",              category: .sale, text: "DEAL",      icon: "percent",                 primaryHex: "#EF4444", secondaryHex: "#EC4899", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "sale_clear",     name: "XẢ KHO",                category: .sale, text: "XẢ KHO",    icon: "flame.fill",              primaryHex: "#F97316", secondaryHex: "#EF4444", anim: .flame,      shape: .techCut),
        ZeroBadgeSpec(id: "sale_origin",    name: "GIÁ GỐC",               category: .sale, text: "GIÁ GỐC",   icon: "checkmark.circle.fill",   primaryHex: "#2DD4BF", secondaryHex: "#0EA5E9", anim: .staticClean, shape: .outline)
    ]

    static let statusBadges: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "st_live",        name: "LIVE Radar Đỏ",         category: .status, text: "LIVE",      icon: "",                        primaryHex: "#FF4252", secondaryHex: "#FB7185", anim: .radar,      shape: .techCut),
        ZeroBadgeSpec(id: "st_online",      name: "ONLINE Radar Xanh",     category: .status, text: "ONLINE",    icon: "",                        primaryHex: "#40E894", secondaryHex: "#34D399", anim: .radar,      shape: .outline),
        ZeroBadgeSpec(id: "st_running",     name: "ĐANG CHẠY",             category: .status, text: "CHẠY",      icon: "play.fill",               primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "st_ready",       name: "SẴN SÀNG",              category: .status, text: "READY",     icon: "checkmark.circle.fill",   primaryHex: "#4ADE80", secondaryHex: "#22C55E", anim: .staticClean, shape: .outline),
        ZeroBadgeSpec(id: "st_open",        name: "MỞ BÁN",                category: .status, text: "OPEN",      icon: "lock.open.fill",          primaryHex: "#56D6F8", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "st_limited",     name: "GIỚI HẠN",              category: .status, text: "LIMITED",   icon: "hourglass",               primaryHex: "#F8C040", secondaryHex: "#F97316", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "st_low",         name: "SẮP HẾT",               category: .status, text: "SẮP HẾT",   icon: "exclamationmark.triangle.fill", primaryHex: "#FB923C", secondaryHex: "#EF4444", anim: .pulseGlow, shape: .outline),
        ZeroBadgeSpec(id: "st_busy",        name: "QUÁ TẢI",               category: .status, text: "QUÁ TẢI",   icon: "flame.fill",              primaryHex: "#F8525E", secondaryHex: "#FB923C", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "st_slow",        name: "CHẬM",                  category: .status, text: "CHẬM",      icon: "tortoise.fill",           primaryHex: "#FBBF24", secondaryHex: "#D97706", anim: .staticClean, shape: .outline),
        ZeroBadgeSpec(id: "st_maint",       name: "BẢO TRÌ",               category: .status, text: "BẢO TRÌ",   icon: "wrench.and.screwdriver.fill", primaryHex: "#F8C040", secondaryHex: "#F59E0B", anim: .pulseGlow, shape: .techCut),
        ZeroBadgeSpec(id: "st_test",        name: "TEST",                  category: .status, text: "TEST",      icon: "flask.fill",              primaryHex: "#A78BFA", secondaryHex: "#818CF8", anim: .staticClean, shape: .outline),
        ZeroBadgeSpec(id: "st_beta",        name: "BETA Neon",             category: .status, text: "BETA",      icon: "sparkle",                 primaryHex: "#818CF8", secondaryHex: "#38BDF8", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "st_soon",        name: "SẮP RA MẮT",            category: .status, text: "SOON",      icon: "clock.badge.exclamationmark", primaryHex: "#94A3B8", secondaryHex: "#CBD5E1", anim: .pulseGlow, shape: .outline),
        ZeroBadgeSpec(id: "st_special",     name: "ĐẶC BIỆT",              category: .status, text: "ĐẶC BIỆT",  icon: "sparkles",                primaryHex: "#F472B6", secondaryHex: "#FACC15", anim: .rainbow,    shape: .pill)
    ]


    private static let extraBadgesPart1: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "role_founder",  name: "FOUNDER Vàng 24K",    category: .vip,      text: "FOUNDER",    icon: "crown.fill",                  primaryHex: "#F8C040", secondaryHex: "#FFE082", anim: .starFlare,  shape: .techCut),
        ZeroBadgeSpec(id: "role_ceo",      name: "CEO Black Card",      category: .vip,      text: "CEO",        icon: "star.circle.fill",            primaryHex: "#EAB308", secondaryHex: "#F8FAFC", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "role_admin",    name: "ADMIN Quyền Lực",     category: .verified, text: "ADMIN",      icon: "shield.lefthalf.filled",      primaryHex: "#F8525E", secondaryHex: "#F8C040", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "role_dev",      name: "DEVELOPER Cyber",     category: .verified, text: "DEV PRO",    icon: "chevron.left.forwardslash.chevron.right", primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .glitch, shape: .techCut),
        ZeroBadgeSpec(id: "role_mod",      name: "MODERATOR Xanh",      category: .verified, text: "MOD",        icon: "checkmark.shield.fill",       primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "role_ctv",      name: "CTV Chính Thức",      category: .verified, text: "CTV",        icon: "person.2.fill",               primaryHex: "#C084FC", secondaryHex: "#56D6F8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "role_agency",   name: "ĐẠI LÝ Cấp 1",        category: .vip,      text: "ĐẠI LÝ",     icon: "building.2.fill",             primaryHex: "#F59E0B", secondaryHex: "#40E894", anim: .starFlare,  shape: .gradient),
        ZeroBadgeSpec(id: "role_owner",    name: "CHÍNH CHỦ Tích Xanh", category: .verified, text: "CHÍNH CHỦ",  icon: "checkmark.seal.fill",         primaryHex: "#3B82F6", secondaryHex: "#67E8F9", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "role_partner",  name: "ĐỐI TÁC Chiến Lược",  category: .verified, text: "PARTNER",    icon: "handshake.fill",              primaryHex: "#2DD4BF", secondaryHex: "#40E894", anim: .shimmer,    shape: .outline),
        ZeroBadgeSpec(id: "role_support",  name: "HỖ TRỢ 24/7",         category: .speed,    text: "SUPPORT",    icon: "headphones",                  primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "role_creator",  name: "CREATOR RGB",         category: .vip,      text: "CREATOR",    icon: "sparkles",                    primaryHex: "#FF4DCA", secondaryHex: "#56D6F8", anim: .rainbow,    shape: .pill),
        ZeroBadgeSpec(id: "role_kol",      name: "KOL / KOC Hot",       category: .hot,      text: "KOL",        icon: "star.fill",                   primaryHex: "#F472B6", secondaryHex: "#FACC15", anim: .burst,      shape: .pill),
        ZeroBadgeSpec(id: "role_mentor",   name: "MENTOR Chuyên Gia",   category: .verified, text: "MENTOR",     icon: "graduationcap.fill",          primaryHex: "#A78BFA", secondaryHex: "#6EE7B7", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "role_vip0",     name: "TÂN THỦ Mới",         category: .newTag,   text: "TÂN THỦ",    icon: "leaf.fill",                   primaryHex: "#4ADE80", secondaryHex: "#38BDF8", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "role_whale",    name: "ĐẠI GIA Top Nạp",     category: .vip,      text: "ĐẠI GIA",    icon: "crown.fill",                  primaryHex: "#FFD700", secondaryHex: "#FF5E3A", anim: .starFlare,  shape: .gradient),
        ZeroBadgeSpec(id: "role_king",     name: "KING Tối Thượng",     category: .vip,      text: "KING",       icon: "crown.fill",                  primaryHex: "#FACC15", secondaryHex: "#F43F5E", anim: .starFlare,  shape: .techCut),
        ZeroBadgeSpec(id: "gm_ssr",        name: "SSR Huyền Thoại",     category: .vip,      text: "SSR",        icon: "sparkles",                    primaryHex: "#FFD700", secondaryHex: "#FF4DCA", anim: .starFlare,  shape: .gradient),
        ZeroBadgeSpec(id: "gm_ur",         name: "UR Tối Thượng RGB",   category: .vip,      text: "UR",         icon: "flame.fill",                  primaryHex: "#FF4DCA", secondaryHex: "#22D3EE", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "gm_sr",         name: "SR Hiếm Tím",         category: .hot,      text: "SR",         icon: "star.fill",                   primaryHex: "#C084FC", secondaryHex: "#818CF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "gm_mvp",        name: "MVP Trận Đấu",        category: .vip,      text: "MVP",        icon: "trophy.fill",                 primaryHex: "#F59E0B", secondaryHex: "#FFE082", anim: .starFlare,  shape: .ribbon)
    ]

    private static let extraBadgesPart2: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "gm_top1",       name: "TOP 1 Server",        category: .vip,      text: "TOP 1",      icon: "trophy.fill",                 primaryHex: "#FFD700", secondaryHex: "#FF5E3A", anim: .starFlare,  shape: .techCut),
        ZeroBadgeSpec(id: "gm_top2",       name: "TOP 2 Bạch Kim",      category: .vip,      text: "TOP 2",      icon: "medal.fill",                  primaryHex: "#E2E8F0", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "gm_top3",       name: "TOP 3 Đồng Lửa",      category: .vip,      text: "TOP 3",      icon: "medal.fill",                  primaryHex: "#FB923C", secondaryHex: "#F8C040", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "gm_iron",       name: "Rank Sắt",            category: .status,   text: "SẮT",        icon: "shield.fill",                 primaryHex: "#94A3B8", secondaryHex: "#64748B", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "gm_bronze",     name: "Rank Đồng",           category: .status,   text: "ĐỒNG",       icon: "shield.fill",                 primaryHex: "#D97706", secondaryHex: "#92400E", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "gm_silver",     name: "Rank Bạc",            category: .status,   text: "BẠC",        icon: "shield.fill",                 primaryHex: "#CBD5E1", secondaryHex: "#94A3B8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "gm_gold",       name: "Rank Vàng",           category: .vip,      text: "VÀNG",       icon: "shield.fill",                 primaryHex: "#FACC15", secondaryHex: "#F59E0B", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "gm_plat",       name: "Rank Bạch Kim",       category: .vip,      text: "BẠCH KIM",   icon: "diamond.fill",                primaryHex: "#2DD4BF", secondaryHex: "#38BDF8", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "gm_diamond",    name: "Rank Kim Cương",      category: .vip,      text: "KIM CƯƠNG",  icon: "diamond.fill",                primaryHex: "#38BDF8", secondaryHex: "#C084FC", anim: .starFlare,  shape: .techCut),
        ZeroBadgeSpec(id: "gm_master",     name: "Rank Cao Thủ",        category: .vip,      text: "CAO THỦ",    icon: "flame.fill",                  primaryHex: "#A855F7", secondaryHex: "#EC4899", anim: .flame,      shape: .techCut),
        ZeroBadgeSpec(id: "gm_chall",      name: "Rank Thách Đấu",      category: .vip,      text: "THÁCH ĐẤU",  icon: "bolt.fill",                   primaryHex: "#F8C040", secondaryHex: "#38BDF8", anim: .starFlare,  shape: .gradient),
        ZeroBadgeSpec(id: "gm_god",        name: "CHIẾN THẦN RGB",      category: .vip,      text: "CHIẾN THẦN", icon: "crown.fill",                  primaryHex: "#FF4D6D", secondaryHex: "#FFD166", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "gm_clan",       name: "CLAN PRO",            category: .hot,      text: "CLAN",       icon: "flag.fill",                   primaryHex: "#22D3EE", secondaryHex: "#FACC15", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "gm_60fps",      name: "60FPS Mượt",          category: .speed,    text: "60FPS",      icon: "gauge.with.dots.needle.67percent", primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .pulseGlow, shape: .pill),
        ZeroBadgeSpec(id: "mk_flash",      name: "FLASH SALE Lửa",      category: .sale,     text: "FLASH SALE", icon: "bolt.fill",                   primaryHex: "#FF4D6D", secondaryHex: "#FACC15", anim: .flame,      shape: .gradient),
        ZeroBadgeSpec(id: "mk_bestseller", name: "BÁN CHẠY Nhất",       category: .hot,      text: "BÁN CHẠY",   icon: "flame.fill",                  primaryHex: "#F97316", secondaryHex: "#FACC15", anim: .burst,      shape: .ribbon),
        ZeroBadgeSpec(id: "mk_freeship",   name: "FREESHIP 0đ",         category: .sale,     text: "FREESHIP",   icon: "shippingbox.fill",            primaryHex: "#10B981", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "mk_x2",         name: "NẠP ĐẦU X2",          category: .sale,     text: "NẠP X2",     icon: "gift.fill",                   primaryHex: "#F8C040", secondaryHex: "#FF5E3A", anim: .burst,      shape: .gradient),
        ZeroBadgeSpec(id: "mk_off10",      name: "GIẢM 10%",            category: .sale,     text: "-10%",       icon: "tag.fill",                    primaryHex: "#38BDF8", secondaryHex: "#67E8F9", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "mk_off20",      name: "GIẢM 20%",            category: .sale,     text: "-20%",       icon: "tag.fill",                    primaryHex: "#40E894", secondaryHex: "#38BDF8", anim: .pulseGlow,  shape: .pill)
    ]

    private static let extraBadgesPart3: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "mk_off30",      name: "GIẢM 30%",            category: .sale,     text: "-30%",       icon: "tag.fill",                    primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "mk_off50",      name: "GIẢM 50% Sốc",        category: .sale,     text: "-50%",       icon: "flame.fill",                  primaryHex: "#FF4D6D", secondaryHex: "#F8C040", anim: .flame,      shape: .gradient),
        ZeroBadgeSpec(id: "mk_off70",      name: "GIẢM 70% Cực Sốc",    category: .sale,     text: "-70%",       icon: "bolt.fill",                   primaryHex: "#EF4444", secondaryHex: "#FACC15", anim: .burst,      shape: .techCut),
        ZeroBadgeSpec(id: "mk_off90",      name: "GIẢM 90% Xả Kho",     category: .sale,     text: "-90%",       icon: "sparkles",                    primaryHex: "#EC4899", secondaryHex: "#FACC15", anim: .rainbow,    shape: .techCut),
        ZeroBadgeSpec(id: "mk_limited",    name: "GIỚI HẠN",            category: .hot,      text: "LIMITED",    icon: "hourglass",                   primaryHex: "#A855F7", secondaryHex: "#F472B6", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "mk_soldout",    name: "HẾT HÀNG",            category: .status,   text: "HẾT HÀNG",   icon: "xmark.circle.fill",           primaryHex: "#64748B", secondaryHex: "#94A3B8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "mk_preorder",   name: "ĐẶT TRƯỚC",           category: .newTag,   text: "PRE-ORDER",  icon: "calendar.badge.clock",        primaryHex: "#60A5FA", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "mk_gift",       name: "QUÀ TẶNG Kèm",        category: .sale,     text: "QUÀ TẶNG",   icon: "gift.fill",                   primaryHex: "#F43F5E", secondaryHex: "#FB923C", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "mk_voucher",    name: "VOUCHER Hot",         category: .sale,     text: "VOUCHER",    icon: "ticket.fill",                 primaryHex: "#F59E0B", secondaryHex: "#FDE047", anim: .shimmer,    shape: .ribbon),
        ZeroBadgeSpec(id: "mk_free",       name: "MIỄN PHÍ 0đ",         category: .sale,     text: "MIỄN PHÍ",   icon: "checkmark.circle.fill",       primaryHex: "#40E894", secondaryHex: "#2DD4BF", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "mk_warranty",   name: "BẢO HÀNH 30N",        category: .verified, text: "BẢO HÀNH",   icon: "checkmark.shield.fill",       primaryHex: "#22C55E", secondaryHex: "#67E8F9", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "mk_authentic",  name: "CHÍNH HÃNG 100%",     category: .verified, text: "CHÍNH HÃNG", icon: "checkmark.seal.fill",         primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "mk_express",    name: "GIAO HỎA TỐC",        category: .speed,    text: "HỎA TỐC",    icon: "hare.fill",                   primaryHex: "#F97316", secondaryHex: "#FACC15", anim: .flame,      shape: .pill),
        ZeroBadgeSpec(id: "mk_vietqr",     name: "VIETQR 24/7",         category: .speed,    text: "VIETQR",     icon: "qrcode",                      primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "tk_shield30",   name: "BẢO MẬT 30 LỚP",      category: .verified, text: "30 LỚP",     icon: "checkmark.shield.fill",       primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "tk_ssl",        name: "HTTPS · SSL",         category: .verified, text: "SSL OK",     icon: "lock.fill",                   primaryHex: "#34D399", secondaryHex: "#38BDF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "tk_arm64",      name: "ARM64 Native",        category: .speed,    text: "ARM64",      icon: "cpu.fill",                    primaryHex: "#56D6F8", secondaryHex: "#A855F7", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "tk_ios16",      name: "iOS 16+ SwiftUI",     category: .speed,    text: "iOS 16+",    icon: "iphone",                      primaryHex: "#E2E8F0", secondaryHex: "#56D6F8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "tk_sse",        name: "SSE LIVE <1s",        category: .status,   text: "SSE LIVE",   icon: "antenna.radiowaves.left.and.right", primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .radar, shape: .pill),
        ZeroBadgeSpec(id: "tk_keychain",   name: "KEYCHAIN Vault",      category: .verified, text: "KEYCHAIN",   icon: "key.fill",                    primaryHex: "#F8C040", secondaryHex: "#40E894", anim: .sparkle,    shape: .pill)
    ]

    private static let extraBadgesPart4: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "tk_hwid",       name: "HWID LOCKED",         category: .verified, text: "HWID LOCK",  icon: "faceid",                      primaryHex: "#56D6F8", secondaryHex: "#F8C040", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "tk_7bot",       name: "7 BOT ACTIVE",        category: .status,   text: "7 BOT",      icon: "shield.checkered",            primaryHex: "#F8525E", secondaryHex: "#F8C040", anim: .radar,      shape: .techCut),
        ZeroBadgeSpec(id: "tk_api",        name: "REST API JSON",       category: .speed,    text: "API LIVE",   icon: "network",                     primaryHex: "#A855F7", secondaryHex: "#56D6F8", anim: .glitch,     shape: .techCut),
        ZeroBadgeSpec(id: "tk_ai",         name: "AI POWERED",          category: .newTag,   text: "AI PRO",     icon: "sparkles",                    primaryHex: "#67E8F9", secondaryHex: "#C084FC", anim: .rainbow,    shape: .pill),
        ZeroBadgeSpec(id: "tk_cloud",      name: "CLOUD SYNC",          category: .speed,    text: "CLOUD",      icon: "icloud.fill",                 primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "tk_offline",    name: "OFFLINE 100%",        category: .status,   text: "OFFLINE",    icon: "bolt.horizontal.fill",        primaryHex: "#94A3B8", secondaryHex: "#CBD5E1", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "tk_render",     name: "RENDER LIVE",         category: .status,   text: "RENDER",     icon: "server.rack",                 primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "tk_neon",       name: "NEON DB SSL",         category: .status,   text: "NEON DB",    icon: "cylinder.split.1x2.fill",     primaryHex: "#34D399", secondaryHex: "#F8C040", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "tk_github",     name: "GITHUB ACTIONS",      category: .speed,    text: "CI / CD",    icon: "hammer.fill",                 primaryHex: "#E2E8F0", secondaryHex: "#56D6F8", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "tk_urgent",     name: "KHẨN CẤP Đỏ",         category: .status,   text: "KHẨN CẤP",   icon: "exclamationmark.triangle.fill", primaryHex: "#F8525E", secondaryHex: "#FB923C", anim: .flame,   shape: .techCut),
        ZeroBadgeSpec(id: "tk_pending",    name: "CHỜ DUYỆT",           category: .status,   text: "CHỜ DUYỆT",  icon: "clock.fill",                  primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "tk_done",       name: "HOÀN THÀNH",          category: .status,   text: "HOÀN THÀNH", icon: "checkmark.circle.fill",       primaryHex: "#40E894", secondaryHex: "#34D399", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "tk_refund",     name: "ĐÃ HOÀN TIỀN",        category: .status,   text: "HOÀN TIỀN",  icon: "arrow.uturn.backward.circle.fill", primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .staticClean, shape: .pill),
        ZeroBadgeSpec(id: "tk_locked",     name: "ĐÃ KHÓA",             category: .status,   text: "ĐÃ KHÓA",    icon: "lock.shield.fill",            primaryHex: "#F8525E", secondaryHex: "#DC2626", anim: .pulseGlow,  shape: .outline),
        ZeroBadgeSpec(id: "tk_pro",        name: "PRO EDITION",         category: .vip,      text: "PRO",        icon: "star.fill",                   primaryHex: "#56D6F8", secondaryHex: "#F8C040", anim: .starFlare,  shape: .gradient),
        ZeroBadgeSpec(id: "tk_ultra",      name: "ULTRA MAX",           category: .vip,      text: "ULTRA",      icon: "sparkles",                    primaryHex: "#F8C040", secondaryHex: "#FF4DCA", anim: .rainbow,    shape: .techCut)
    ]

    static let extraUniversalBadges: [ZeroBadgeSpec] = {
        var out: [ZeroBadgeSpec] = []
        out.append(contentsOf: extraBadgesPart1)
        out.append(contentsOf: extraBadgesPart2)
        out.append(contentsOf: extraBadgesPart3)
        out.append(contentsOf: extraBadgesPart4)
        return out
    }()


    // 100 App Setup, Config, DevOps, Commerce & UI Action Badges (5 chunks x 20 = 100!)
    private static let setupBadgesPart1: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "su_settings",    name: "CÀI ĐẶT Hệ Thống",     category: .appSetup, text: "CÀI ĐẶT",    icon: "gearshape.fill",               primaryHex: "#56D6F8", secondaryHex: "#38BDF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "su_config",      name: "CONFIG Cấu Hình",      category: .appSetup, text: "CONFIG",     icon: "slider.horizontal.3",          primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "su_setup",       name: "SETUP Nhanh",          category: .appSetup, text: "SETUP",      icon: "wrench.and.screwdriver.fill",  primaryHex: "#F8C040", secondaryHex: "#40E894", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "su_security",    name: "BẢO MẬT Cao",          category: .appSetup, text: "BẢO MẬT",    icon: "checkmark.shield.fill",        primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "su_privacy",     name: "RIÊNG TƯ Ẩn",          category: .appSetup, text: "RIÊNG TƯ",   icon: "eye.slash.fill",               primaryHex: "#A855F7", secondaryHex: "#56D6F8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "su_account",     name: "TÀI KHOẢN",            category: .appSetup, text: "TÀI KHOẢN",  icon: "person.crop.circle.fill",      primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "su_profile",     name: "HỒ SƠ Cá Nhân",        category: .appSetup, text: "HỒ SƠ",      icon: "person.text.rectangle.fill",   primaryHex: "#60A5FA", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "su_changepass",  name: "ĐỔI MẬT KHẨU",         category: .appSetup, text: "ĐỔI MK",     icon: "key.fill",                     primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .pulseGlow,  shape: .outline),
        ZeroBadgeSpec(id: "su_faceid",      name: "FACE ID Bảo Vệ",       category: .appSetup, text: "FACE ID",    icon: "faceid",                       primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .neonBorder, shape: .pill),
        ZeroBadgeSpec(id: "su_pincode",     name: "MÃ PIN Khóa",          category: .appSetup, text: "MÃ PIN",     icon: "lock.fill",                    primaryHex: "#F8C040", secondaryHex: "#FACC15", anim: .shimmer,    shape: .techCut),
        ZeroBadgeSpec(id: "su_dellock",     name: "KHÓA XÓA An Toàn",     category: .appSetup, text: "KHÓA XÓA",   icon: "lock.shield.fill",             primaryHex: "#F8525E", secondaryHex: "#F8C040", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "su_backup",      name: "SAO LƯU Dữ Liệu",      category: .appSetup, text: "SAO LƯU",    icon: "icloud.and.arrow.up.fill",     primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "su_restore",     name: "KHÔI PHỤC Nhanh",      category: .appSetup, text: "KHÔI PHỤC",  icon: "icloud.and.arrow.down.fill",   primaryHex: "#40E894", secondaryHex: "#2DD4BF", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "su_sync",        name: "ĐỒNG BỘ Cloud",        category: .appSetup, text: "ĐỒNG BỘ",    icon: "arrow.triangle.2.circlepath",  primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "su_refresh",     name: "LÀM MỚI Dữ Liệu",      category: .appSetup, text: "LÀM MỚI",    icon: "arrow.clockwise",              primaryHex: "#67E8F9", secondaryHex: "#56D6F8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "su_logout",      name: "ĐĂNG XUẤT",            category: .appSetup, text: "ĐĂNG XUẤT",  icon: "rectangle.portrait.and.arrow.right", primaryHex: "#F8525E", secondaryHex: "#FB923C", anim: .staticClean, shape: .outline),
        ZeroBadgeSpec(id: "su_clearcache",  name: "XÓA BỘ NHỚ ĐỆM",       category: .appSetup, text: "XÓA CACHE",  icon: "trash.fill",                   primaryHex: "#FB923C", secondaryHex: "#F8525E", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "su_language",    name: "NGÔN NGỮ Đa Ngữ",      category: .appSetup, text: "NGÔN NGỮ",   icon: "globe",                        primaryHex: "#60A5FA", secondaryHex: "#A78BFA", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "su_theme",       name: "GIAO DIỆN Theme",      category: .appSetup, text: "GIAO DIỆN",  icon: "paintbrush.fill",              primaryHex: "#F472B6", secondaryHex: "#F8C040", anim: .rainbow,    shape: .pill),
        ZeroBadgeSpec(id: "su_darkmode",    name: "DARK MODE Tối",        category: .appSetup, text: "DARK MODE",  icon: "moon.stars.fill",              primaryHex: "#818CF8", secondaryHex: "#38BDF8", anim: .sparkle,    shape: .pill)
    ]

    private static let setupBadgesPart2: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "su_ipabuild",    name: "IPA BUILD ARM64",      category: .appSetup, text: "IPA BUILD",  icon: "hammer.fill",                  primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "su_github",      name: "GITHUB Repo",          category: .appSetup, text: "GITHUB",     icon: "chevron.left.forwardslash.chevron.right", primaryHex: "#E2E8F0", secondaryHex: "#56D6F8", anim: .shimmer, shape: .techCut),
        ZeroBadgeSpec(id: "su_render",      name: "RENDER Cloud",         category: .appSetup, text: "RENDER",     icon: "bolt.circle.fill",             primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "su_neondb",      name: "NEON DB SQL",          category: .appSetup, text: "NEON DB",    icon: "cylinder.split.1x2.fill",      primaryHex: "#34D399", secondaryHex: "#F8C040", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "su_server",      name: "SERVER Core",          category: .appSetup, text: "SERVER",     icon: "server.rack",                  primaryHex: "#56D6F8", secondaryHex: "#A855F7", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "su_repo",        name: "KHO CODE Zip",         category: .appSetup, text: "KHO CODE",   icon: "folder.fill",                  primaryHex: "#F8C040", secondaryHex: "#56D6F8", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "su_branch",      name: "NHÁNH MAIN",           category: .appSetup, text: "MAIN",       icon: "arrow.triangle.branch",        primaryHex: "#40E894", secondaryHex: "#38BDF8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "su_webhook",     name: "WEBHOOK Tự Động",      category: .appSetup, text: "WEBHOOK",    icon: "link",                         primaryHex: "#C084FC", secondaryHex: "#56D6F8", anim: .glitch,     shape: .techCut),
        ZeroBadgeSpec(id: "su_apikey",      name: "API KEY Bảo Mật",      category: .appSetup, text: "API KEY",    icon: "key.icloud.fill",              primaryHex: "#F8C040", secondaryHex: "#FF5E3A", anim: .sparkle,    shape: .techCut),
        ZeroBadgeSpec(id: "su_token",       name: "TOKEN Phiên",          category: .appSetup, text: "TOKEN",      icon: "lock.doc.fill",                primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "su_console",     name: "CONSOLE Terminal",     category: .appSetup, text: "CONSOLE",    icon: "terminal.fill",                primaryHex: "#40E894", secondaryHex: "#22C55E", anim: .glitch,     shape: .techCut),
        ZeroBadgeSpec(id: "su_loglive",     name: "LOG LIVE Realtime",    category: .appSetup, text: "LOG LIVE",   icon: "doc.text.magnifyingglass",     primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "su_pingms",      name: "PING MS Tốc Độ",       category: .appSetup, text: "PING MS",    icon: "waveform.path.ecg",            primaryHex: "#40E894", secondaryHex: "#67E8F9", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "su_maint",       name: "BẢO TRÌ Hệ Thống",     category: .appSetup, text: "BẢO TRÌ",    icon: "wrench.fill",                  primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "su_countdown",   name: "ĐẾM NGƯỢC Giây",       category: .appSetup, text: "ĐẾM NGƯỢC",  icon: "timer",                        primaryHex: "#F8525E", secondaryHex: "#F8C040", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "su_envvar",      name: "BIẾN MÔI TRƯỜNG",      category: .appSetup, text: "ENV VARS",   icon: "list.bullet.rectangle",        primaryHex: "#94A3B8", secondaryHex: "#56D6F8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "su_anticrack",   name: "ANTI-CRACK Shield",    category: .appSetup, text: "ANTI-CRACK", icon: "exclamationmark.shield.fill",  primaryHex: "#F8525E", secondaryHex: "#F8C040", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "su_vpnblock",    name: "CHẶN VPN / PROXY",     category: .appSetup, text: "CHẶN VPN",   icon: "network.badge.shield.half.filled", primaryHex: "#FB923C", secondaryHex: "#F8525E", anim: .pulseGlow, shape: .techCut),
        ZeroBadgeSpec(id: "su_autorefund",  name: "HOÀN TIỀN Nguyên Tử",  category: .appSetup, text: "AUTO REFUND",icon: "arrow.uturn.backward.circle.fill", primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .shimmer, shape: .pill),
        ZeroBadgeSpec(id: "su_cleanpush",   name: "THAY SẠCH NHÁNH",      category: .appSetup, text: "CLEAN PUSH", icon: "sparkles",                     primaryHex: "#56D6F8", secondaryHex: "#F8C040", anim: .shimmer,    shape: .pill)
    ]

    private static let setupBadgesPart3: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "ui_home",        name: "TRANG CHỦ",            category: .uiAction, text: "TRANG CHỦ",  icon: "house.fill",                   primaryHex: "#56D6F8", secondaryHex: "#38BDF8", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_category",    name: "DANH MỤC",             category: .uiAction, text: "DANH MỤC",   icon: "square.grid.2x2.fill",         primaryHex: "#F8C040", secondaryHex: "#56D6F8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "ui_search",      name: "TÌM KIẾM",             category: .uiAction, text: "TÌM KIẾM",   icon: "magnifyingglass",              primaryHex: "#38BDF8", secondaryHex: "#67E8F9", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_filter",      name: "BỘ LỌC",               category: .uiAction, text: "BỘ LỌC",     icon: "line.3.horizontal.decrease.circle.fill", primaryHex: "#A855F7", secondaryHex: "#56D6F8", anim: .staticClean, shape: .pill),
        ZeroBadgeSpec(id: "ui_sort",        name: "SẮP XẾP",              category: .uiAction, text: "SẮP XẾP",    icon: "arrow.up.arrow.down",          primaryHex: "#94A3B8", secondaryHex: "#E2E8F0", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "ui_addnew",      name: "THÊM MỚI (+)",         category: .uiAction, text: "THÊM MỚI",   icon: "plus.circle.fill",             primaryHex: "#40E894", secondaryHex: "#2DD4BF", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ui_edit",        name: "CHỈNH SỬA",            category: .uiAction, text: "CHỈNH SỬA",  icon: "pencil",                       primaryHex: "#56D6F8", secondaryHex: "#60A5FA", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_save",        name: "LƯU LẠI",              category: .uiAction, text: "LƯU LẠI",    icon: "checkmark.circle.fill",        primaryHex: "#40E894", secondaryHex: "#34D399", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "ui_confirm",     name: "XÁC NHẬN",             category: .uiAction, text: "XÁC NHẬN",   icon: "checkmark.seal.fill",          primaryHex: "#22C55E", secondaryHex: "#40E894", anim: .pulseGlow,  shape: .gradient),
        ZeroBadgeSpec(id: "ui_cancel",      name: "HỦY BỎ",               category: .uiAction, text: "HỦY BỎ",     icon: "xmark.circle.fill",            primaryHex: "#F8525E", secondaryHex: "#DC2626", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "ui_more",        name: "XEM THÊM",             category: .uiAction, text: "XEM THÊM",   icon: "chevron.right.circle.fill",    primaryHex: "#56D6F8", secondaryHex: "#818CF8", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_detail",      name: "CHI TIẾT",             category: .uiAction, text: "CHI TIẾT",   icon: "info.circle.fill",             primaryHex: "#38BDF8", secondaryHex: "#67E8F9", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "ui_share",       name: "CHIA SẺ",              category: .uiAction, text: "CHIA SẺ",    icon: "square.and.arrow.up.fill",     primaryHex: "#60A5FA", secondaryHex: "#C084FC", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "ui_copy",        name: "SAO CHÉP",             category: .uiAction, text: "SAO CHÉP",   icon: "doc.on.doc.fill",              primaryHex: "#F8C040", secondaryHex: "#FACC15", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_download",    name: "TẢI XUỐNG",            category: .uiAction, text: "TẢI XUỐNG",  icon: "arrow.down.circle.fill",       primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "ui_upload",      name: "TẢI LÊN",              category: .uiAction, text: "TẢI LÊN",    icon: "arrow.up.circle.fill",         primaryHex: "#56D6F8", secondaryHex: "#A855F7", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "ui_scanqr",      name: "QUÉT MÃ QR",           category: .uiAction, text: "QUÉT QR",    icon: "qrcode.viewfinder",            primaryHex: "#40E894", secondaryHex: "#F8C040", anim: .neonBorder, shape: .techCut),
        ZeroBadgeSpec(id: "ui_send",        name: "GỬI NGAY",             category: .uiAction, text: "GỬI NGAY",   icon: "paperplane.fill",              primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "ui_approve",     name: "DUYỆT ĐƠN",            category: .uiAction, text: "DUYỆT",      icon: "hand.thumbsup.fill",           primaryHex: "#40E894", secondaryHex: "#22C55E", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "ui_undo",        name: "HOÀN TÁC",             category: .uiAction, text: "HOÀN TÁC",   icon: "arrow.uturn.backward",         primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .staticClean,shape: .outline)
    ]

    private static let setupBadgesPart4: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "ui_deposit",     name: "NẠP TIỀN Ví",          category: .uiAction, text: "NẠP TIỀN",   icon: "plus.circle.fill",             primaryHex: "#F8C040", secondaryHex: "#40E894", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "ui_withdraw",    name: "RÚT TIỀN Bank",        category: .uiAction, text: "RÚT TIỀN",   icon: "arrow.up.right.circle.fill",   primaryHex: "#38BDF8", secondaryHex: "#818CF8", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ui_wallet",      name: "VÍ TIỀN",              category: .uiAction, text: "VÍ TIỀN",    icon: "wallet.pass.fill",             primaryHex: "#40E894", secondaryHex: "#F8C040", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "ui_history",     name: "LỊCH SỬ Giao Dịch",    category: .uiAction, text: "LỊCH SỬ",    icon: "clock.arrow.circlepath",       primaryHex: "#94A3B8", secondaryHex: "#56D6F8", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_orders",      name: "ĐƠN HÀNG",             category: .uiAction, text: "ĐƠN HÀNG",   icon: "shippingbox.fill",             primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ui_cart",        name: "GIỎ HÀNG",             category: .uiAction, text: "GIỎ HÀNG",   icon: "cart.fill",                    primaryHex: "#F97316", secondaryHex: "#FACC15", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "ui_checkout",    name: "THANH TOÁN",           category: .uiAction, text: "THANH TOÁN", icon: "creditcard.fill",              primaryHex: "#40E894", secondaryHex: "#10B981", anim: .shimmer,    shape: .gradient),
        ZeroBadgeSpec(id: "ui_transfer",    name: "CHUYỂN KHOẢN",         category: .uiAction, text: "CHUYỂN KHOẢN",icon: "banknote.fill",               primaryHex: "#2DD4BF", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "ui_coupon",      name: "MÃ GIẢM GIÁ",          category: .uiAction, text: "MÃ GIẢM",    icon: "ticket.fill",                  primaryHex: "#F43F5E", secondaryHex: "#F8C040", anim: .burst,      shape: .ribbon),
        ZeroBadgeSpec(id: "ui_commission",  name: "HOA HỒNG CTV",         category: .uiAction, text: "HOA HỒNG",   icon: "dollarsign.circle.fill",       primaryHex: "#F8C040", secondaryHex: "#FFE082", anim: .starFlare,  shape: .pill),
        ZeroBadgeSpec(id: "ui_checkin",     name: "ĐIỂM DANH Ngày",       category: .uiAction, text: "ĐIỂM DANH",  icon: "calendar.badge.checkmark",     primaryHex: "#40E894", secondaryHex: "#FACC15", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "ui_mission",     name: "NHIỆM VỤ Thưởng",      category: .uiAction, text: "NHIỆM VỤ",   icon: "checklist",                    primaryHex: "#C084FC", secondaryHex: "#F472B6", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ui_ranking",     name: "XẾP HẠNG BXH",         category: .uiAction, text: "XẾP HẠNG",   icon: "trophy.fill",                  primaryHex: "#FFD700", secondaryHex: "#FB923C", anim: .starFlare,  shape: .techCut),
        ZeroBadgeSpec(id: "ui_help",        name: "HỖ TRỢ Khách",         category: .uiAction, text: "HỖ TRỢ",     icon: "headphones",                   primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "ui_contact",     name: "LIÊN HỆ Admin",        category: .uiAction, text: "LIÊN HỆ",    icon: "phone.fill",                   primaryHex: "#40E894", secondaryHex: "#22C55E", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "ui_guide",       name: "HƯỚNG DẪN",            category: .uiAction, text: "HƯỚNG DẪN",  icon: "book.fill",                    primaryHex: "#60A5FA", secondaryHex: "#818CF8", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "ui_terms",       name: "ĐIỀU KHOẢN",           category: .uiAction, text: "ĐIỀU KHOẢN", icon: "doc.text.fill",                primaryHex: "#94A3B8", secondaryHex: "#CBD5E1", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "ui_chat",        name: "NHẮN TIN Chat",        category: .uiAction, text: "NHẮN TIN",   icon: "bubble.left.and.bubble.right.fill", primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .pulseGlow, shape: .pill),
        ZeroBadgeSpec(id: "ui_notify",      name: "THÔNG BÁO Mới",        category: .uiAction, text: "THÔNG BÁO",  icon: "bell.badge.fill",              primaryHex: "#F8C040", secondaryHex: "#F8525E", anim: .bounce,     shape: .pill),
        ZeroBadgeSpec(id: "ui_pinned",      name: "ĐÃ GHIM Đầu",          category: .uiAction, text: "ĐÃ GHIM",    icon: "pin.fill",                     primaryHex: "#F8C040", secondaryHex: "#FFE082", anim: .sparkle,    shape: .pill)
    ]

    private static let setupBadgesPart5: [ZeroBadgeSpec] = [
        ZeroBadgeSpec(id: "st_success",     name: "THÀNH CÔNG",           category: .status,   text: "THÀNH CÔNG", icon: "checkmark.circle.fill",        primaryHex: "#40E894", secondaryHex: "#22C55E", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "st_failed",      name: "THẤT BẠI Đỏ",          category: .status,   text: "THẤT BẠI",   icon: "xmark.octagon.fill",           primaryHex: "#F8525E", secondaryHex: "#DC2626", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "st_live_run",    name: "ĐANG CHẠY Live",       category: .status,   text: "ĐANG CHẠY",  icon: "play.circle.fill",             primaryHex: "#56D6F8", secondaryHex: "#40E894", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "st_waiting",     name: "CHỜ XỬ LÝ",            category: .status,   text: "CHỜ XỬ LÝ",  icon: "hourglass",                    primaryHex: "#F8C040", secondaryHex: "#FB923C", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "st_approved",    name: "ĐÃ DUYỆT Xanh",        category: .status,   text: "ĐÃ DUYỆT",   icon: "checkmark.seal.fill",          primaryHex: "#40E894", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "st_canceled",    name: "ĐÃ HỦY",               category: .status,   text: "ĐÃ HỦY",     icon: "nosign",                       primaryHex: "#94A3B8", secondaryHex: "#F8525E", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "st_warning",     name: "CẢNH BÁO Vàng",        category: .status,   text: "CẢNH BÁO",   icon: "exclamationmark.triangle.fill",primaryHex: "#F8C040", secondaryHex: "#EF4444", anim: .pulseGlow,  shape: .techCut),
        ZeroBadgeSpec(id: "st_important",   name: "QUAN TRỌNG Đỏ",        category: .status,   text: "QUAN TRỌNG", icon: "exclamationmark.circle.fill",  primaryHex: "#F8525E", secondaryHex: "#FB923C", anim: .flame,      shape: .techCut),
        ZeroBadgeSpec(id: "st_latest",      name: "MỚI NHẤT",             category: .status,   text: "MỚI NHẤT",   icon: "sparkles",                     primaryHex: "#56D6F8", secondaryHex: "#F8C040", anim: .burst,      shape: .pill),
        ZeroBadgeSpec(id: "st_system",      name: "HỆ THỐNG Core",        category: .status,   text: "HỆ THỐNG",   icon: "cpu.fill",                     primaryHex: "#818CF8", secondaryHex: "#56D6F8", anim: .staticClean,shape: .techCut),
        ZeroBadgeSpec(id: "st_update",      name: "CẬP NHẬT Mới",         category: .status,   text: "CẬP NHẬT",   icon: "arrow.down.app.fill",          primaryHex: "#40E894", secondaryHex: "#38BDF8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "st_auto",        name: "TỰ ĐỘNG 24/7",         category: .status,   text: "TỰ ĐỘNG",    icon: "bolt.horizontal.fill",         primaryHex: "#40E894", secondaryHex: "#56D6F8", anim: .radar,      shape: .pill),
        ZeroBadgeSpec(id: "st_manual",      name: "THỦ CÔNG",             category: .status,   text: "THỦ CÔNG",   icon: "hand.raised.fill",             primaryHex: "#F8C040", secondaryHex: "#94A3B8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "st_switch_on",   name: "TRẠNG THÁI: BẬT",      category: .status,   text: "ĐANG BẬT",   icon: "power.circle.fill",            primaryHex: "#40E894", secondaryHex: "#22C55E", anim: .pulseGlow,  shape: .pill),
        ZeroBadgeSpec(id: "st_switch_off",  name: "TRẠNG THÁI: TẮT",      category: .status,   text: "ĐANG TẮT",   icon: "power.circle",                 primaryHex: "#94A3B8", secondaryHex: "#64748B", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "st_unlocked",    name: "MỞ KHÓA",              category: .status,   text: "MỞ KHÓA",    icon: "lock.open.fill",               primaryHex: "#40E894", secondaryHex: "#38BDF8", anim: .sparkle,    shape: .pill),
        ZeroBadgeSpec(id: "st_verified_ok", name: "ĐÃ XÁC MINH",          category: .status,   text: "ĐÃ XÁC MINH",icon: "checkmark.shield.fill",        primaryHex: "#3B82F6", secondaryHex: "#56D6F8", anim: .shimmer,    shape: .pill),
        ZeroBadgeSpec(id: "st_private",     name: "NỘI BỘ Private",       category: .status,   text: "NỘI BỘ",     icon: "eye.slash.fill",               primaryHex: "#C084FC", secondaryHex: "#818CF8", anim: .staticClean,shape: .outline),
        ZeroBadgeSpec(id: "st_public",      name: "CÔNG KHAI Public",     category: .status,   text: "CÔNG KHAI",  icon: "globe",                        primaryHex: "#38BDF8", secondaryHex: "#40E894", anim: .staticClean,shape: .pill),
        ZeroBadgeSpec(id: "st_recommended", name: "KHUYÊN DÙNG",          category: .status,   text: "KHUYÊN DÙNG",icon: "star.fill",                    primaryHex: "#F8C040", secondaryHex: "#FF5E3A", anim: .starFlare,  shape: .gradient)
    ]

    static let appSetupBadgesAll: [ZeroBadgeSpec] = {
        var out: [ZeroBadgeSpec] = []
        out.append(contentsOf: setupBadgesPart1)
        out.append(contentsOf: setupBadgesPart2)
        out.append(contentsOf: setupBadgesPart3)
        out.append(contentsOf: setupBadgesPart4)
        out.append(contentsOf: setupBadgesPart5)
        return out
    }()

    static let serviceBadgesAll: [ZeroBadgeSpec] = newBadges + verifiedBadges + hotBadges + vipBadges + speedBadges + saleBadges + statusBadges + extraUniversalBadges + appSetupBadgesAll

    static let all: [ZeroBadgeSpec] = vipSeriesBadges + serviceBadgesAll

    static let byId: [String: ZeroBadgeSpec] = {
        var map: [String: ZeroBadgeSpec] = [:]
        for item in all { map[item.id] = item }
        return map
    }()

    static func badges(in category: ZeroBadgeCategory) -> [ZeroBadgeSpec] {
        let extra = extraUniversalBadges.filter { $0.category == category }
        let setupExtra = appSetupBadgesAll.filter { $0.category == category }
        switch category {
        case .newTag:   return newBadges + extra + setupExtra
        case .verified: return verifiedBadges + extra + setupExtra
        case .hot:      return hotBadges + extra + setupExtra
        case .vip:      return vipBadges + extra + setupExtra
        case .speed:    return speedBadges + extra + setupExtra
        case .appSetup: return setupExtra + extra
        case .uiAction: return setupExtra + extra
        case .sale:     return saleBadges + extra + setupExtra
        case .status:   return statusBadges + extra + setupExtra
        }
    }

    static func lookup(_ id: String?) -> ZeroBadgeSpec? {
        guard let key = id?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else { return nil }
        if key.hasPrefix("custom:") {
            let parts = String(key.dropFirst(7)).split(separator: "|", omittingEmptySubsequences: false).map { String($0) }
            let txt = parts.count > 0 && !parts[0].isEmpty ? parts[0] : "CUSTOM"
            let ico = parts.count > 1 ? parts[1] : "sparkles"
            let h1  = parts.count > 2 && !parts[2].isEmpty ? parts[2] : "#56D6F8"
            let h2  = parts.count > 3 && !parts[3].isEmpty ? parts[3] : "#F8C040"
            let anRaw = parts.count > 4 ? parts[4] : "starFlare"
            let anim = ZeroBadgeAnim(rawValue: anRaw) ?? .starFlare
            let shRaw = parts.count > 5 ? parts[5] : "pill"
            let shape = ZeroBadgeShape(rawValue: shRaw) ?? .pill
            return ZeroBadgeSpec(id: key, name: txt, category: .vip, text: txt, icon: ico, primaryHex: h1, secondaryHex: h2, anim: anim, shape: shape)
        }
        return byId[key]
    }
}

// MARK: - Ngôi Sao 4 Cánh Loé Sáng (Star4PointShape)

struct Star4PointShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let outer = min(rect.width, rect.height) * 0.5
        let inner = outer * 0.22
        var path = Path()
        for i in 0..<8 {
            let angle = Double(i) * (Double.pi / 4.0)
            let r = (i % 2 == 0) ? outer : inner
            let pt = CGPoint(x: cx + CGFloat(cos(angle)) * r, y: cy + CGFloat(sin(angle)) * r)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Live Animated SwiftUI Badge View (60fps + StarFlare)

struct ZeroBadgeView: View {
    let spec: ZeroBadgeSpec
    var compact: Bool = true
    var animated: Bool = true
    var targetHeight: CGFloat? = nil

    @State private var phase: Bool = false
    @State private var spinDeg: Double = 0
    @State private var starFlash: Bool = false

    private var heightScale: CGFloat {
        guard let th = targetHeight else { return 1.0 }
        return max(0.72, min(3.0, th / 24.0))
    }

    private var fontSize: CGFloat {
        if targetHeight != nil { return 10.4 * heightScale }
        return compact ? 8.2 : 10.2
    }
    private var iconSize: CGFloat {
        if targetHeight != nil { return (spec.shape == .iconOnly ? 17.0 : 11.0) * heightScale }
        return compact ? (spec.shape == .iconOnly ? 13.5 : 8.8) : (spec.shape == .iconOnly ? 17.0 : 11.0)
    }
    private var padH: CGFloat {
        if targetHeight != nil { return 8.2 * heightScale }
        return compact ? 5.6 : 8.0
    }
    private var padV: CGFloat {
        if targetHeight != nil { return 3.6 * heightScale }
        return compact ? 2.6 : 3.8
    }
    private var cornerR: CGFloat {
        switch spec.shape {
        case .pill:     return 99
        case .ribbon:   return 3
        case .techCut:  return 4.5
        case .outline:  return 4.5
        case .gradient: return 5.5
        default:        return 4
        }
    }

    var body: some View {
        ZStack {
            if spec.anim == .burst && animated {
                burstRaysLayer
            }
            badgeBody
                .overlay(shimmerOverlay)
                .overlay(neonBorderOverlay)
                .overlay(sparkleCornerOverlay)
                .overlay(starFlareOverlay)
        }
        .scaleEffect(scaleAmount)
        .offset(y: bounceOffsetY)
        .offset(x: glitchOffsetX)
        .shadow(color: glowColor.opacity(glowOpacity), radius: glowRadius)
        .onAppear {
            guard animated else { return }
            startAnimations()
        }
    }

    @ViewBuilder
    private var badgeBody: some View {
        if spec.shape == .iconOnly {
            ZStack {
                if spec.anim == .radar && animated {
                    Circle()
                        .stroke(spec.primaryColor.opacity(phase ? 0.0 : 0.7), lineWidth: 1.2)
                        .frame(width: iconSize + 6, height: iconSize + 6)
                        .scaleEffect(phase ? 1.6 : 0.85)
                }
                Image(systemName: spec.icon.isEmpty ? "checkmark.seal.fill" : spec.icon)
                    .font(.system(size: iconSize, weight: .bold))
                    .foregroundStyle(iconGradient)
            }
        } else if spec.shape == .glowText {
            HStack(spacing: 2.2) {
                if !spec.icon.isEmpty {
                    Image(systemName: spec.icon)
                        .font(.system(size: iconSize, weight: .bold))
                }
                if !spec.text.isEmpty {
                    Text(spec.text)
                        .font(.system(size: fontSize, weight: .black, design: .monospaced))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .foregroundStyle(iconGradient)
            .padding(.horizontal, 2)
        } else {
            HStack(spacing: 2.5) {
                if spec.anim == .radar {
                    ZStack {
                        Circle()
                            .stroke(spec.primaryColor.opacity(phase ? 0.0 : 0.8), lineWidth: 1)
                            .frame(width: 5.5, height: 5.5)
                            .scaleEffect(phase ? 1.9 : 0.8)
                        Circle()
                            .fill(spec.primaryColor)
                            .frame(width: 4.5, height: 4.5)
                    }
                } else if !spec.icon.isEmpty {
                    Image(systemName: spec.icon)
                        .font(.system(size: iconSize, weight: .bold))
                        .foregroundColor(contentFgColor)
                }
                if !spec.text.isEmpty {
                    Text(spec.text)
                        .font(.system(size: fontSize, weight: .black, design: .monospaced))
                        .foregroundColor(contentFgColor)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.horizontal, padH)
            .padding(.vertical, padV)
            .background(backgroundFill)
            .clipShape(RoundedRectangle(cornerRadius: cornerR, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerR, style: .continuous)
                    .stroke(baseBorderColor, lineWidth: spec.shape == .outline ? 1.0 : 0.85)
            )
        }
    }

    private var iconGradient: LinearGradient {
        if spec.anim == .rainbow {
            return LinearGradient(
                colors: [Color(zeroHex: "#FF5E7E", fallback: .red), Color(zeroHex: "#FFD166", fallback: .yellow), Color(zeroHex: "#40E894", fallback: .green), Color(zeroHex: "#56D6F8", fallback: .cyan), Color(zeroHex: "#C084FC", fallback: .purple)],
                startPoint: phase ? .leading : .topLeading,
                endPoint: phase ? .trailing : .bottomTrailing
            )
        }
        return LinearGradient(
            colors: [spec.primaryColor, spec.secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var contentFgColor: Color {
        switch spec.shape {
        case .gradient, .ribbon:
            return Color(red: 10/255, green: 12/255, blue: 16/255)
        default:
            return spec.primaryColor
        }
    }

    @ViewBuilder
    private var backgroundFill: some View {
        switch spec.shape {
        case .gradient, .ribbon:
            if spec.anim == .rainbow {
                LinearGradient(
                    colors: [Color(zeroHex: "#FF6B6B", fallback: .red), Color(zeroHex: "#FFD166", fallback: .yellow), Color(zeroHex: "#40E894", fallback: .green), Color(zeroHex: "#56D6F8", fallback: .cyan)],
                    startPoint: phase ? .leading : .trailing,
                    endPoint: phase ? .trailing : .leading
                )
            } else {
                LinearGradient(
                    colors: [spec.primaryColor, spec.secondaryColor],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        case .outline:
            Color(red: 12/255, green: 14/255, blue: 18/255).opacity(0.9)
        default:
            spec.primaryColor.opacity(0.18)
        }
    }

    private var baseBorderColor: Color {
        switch spec.shape {
        case .gradient, .ribbon:
            return Color.white.opacity(0.32)
        case .outline:
            return spec.primaryColor.opacity(0.88)
        default:
            return spec.primaryColor.opacity(0.58)
        }
    }

    @ViewBuilder
    private var burstRaysLayer: some View {
        Circle()
            .stroke(spec.primaryColor.opacity(phase ? 0.0 : 0.72), style: StrokeStyle(lineWidth: 1.1, dash: [2, 3.5]))
            .frame(width: compact ? 22 : 30, height: compact ? 22 : 30)
            .scaleEffect(phase ? 1.55 : 0.75)
            .rotationEffect(.degrees(spinDeg))
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private var shimmerOverlay: some View {
        if animated && (spec.anim == .shimmer || spec.anim == .burst || spec.anim == .starFlare) && spec.shape != .iconOnly && spec.shape != .glowText {
            GeometryReader { geo in
                LinearGradient(
                    colors: [.clear, Color.white.opacity(0.36), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(width: max(12, geo.size.width * 0.45))
                .rotationEffect(.degrees(22))
                .offset(x: phase ? geo.size.width * 1.3 : -geo.size.width * 0.9)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerR, style: .continuous))
            .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var neonBorderOverlay: some View {
        if animated && (spec.anim == .neonBorder || spec.anim == .rainbow) && spec.shape != .iconOnly && spec.shape != .glowText {
            let colors: [Color] = spec.anim == .rainbow
                ? [.red, .yellow, .green, .cyan, .purple, .red]
                : [spec.primaryColor, spec.secondaryColor, .white.opacity(0.9), spec.primaryColor]
            RoundedRectangle(cornerRadius: cornerR, style: .continuous)
                .stroke(
                    AngularGradient(gradient: Gradient(colors: colors), center: .center, angle: .degrees(spinDeg)),
                    lineWidth: compact ? 1.15 : 1.5
                )
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var sparkleCornerOverlay: some View {
        if animated && spec.anim == .sparkle {
            Image(systemName: "sparkle")
                .font(.system(size: compact ? 5.5 : 7.2, weight: .black))
                .foregroundColor(.white)
                .opacity(phase ? 1.0 : 0.1)
                .scaleEffect(phase ? 1.15 : 0.5)
                .offset(x: compact ? 6 : 9, y: compact ? -4 : -6)
                .allowsHitTesting(false)
        }
    }

    /// Hiệu ứng NGÔI SAO 4 CÁNH LOÉ SÁNG đặt góc trên phải + góc dưới trái (cho 100 nhãn VIP!)
    @ViewBuilder
    private var starFlareOverlay: some View {
        if animated && spec.anim == .starFlare {
            ZStack {
                // Sao chính góc trên phải
                Star4PointShape()
                    .fill(Color.white)
                    .frame(width: compact ? 10 : 13.5, height: compact ? 10 : 13.5)
                    .shadow(color: spec.primaryColor, radius: compact ? 3 : 4.5)
                    .scaleEffect(starFlash ? 1.18 : 0.35)
                    .opacity(starFlash ? 1.0 : 0.2)
                    .rotationEffect(.degrees(starFlash ? 45 : 0))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .offset(x: compact ? 4 : 5.5, y: compact ? -4 : -5.5)

                // Sao phụ góc dưới trái loé lệch nhịp
                Star4PointShape()
                    .fill(spec.primaryColor.opacity(0.95))
                    .frame(width: compact ? 6.5 : 8.5, height: compact ? 6.5 : 8.5)
                    .shadow(color: .white, radius: 2)
                    .scaleEffect(starFlash ? 0.35 : 1.05)
                    .opacity(starFlash ? 0.15 : 0.92)
                    .rotationEffect(.degrees(starFlash ? 0 : -45))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .offset(x: compact ? -3 : -4, y: compact ? 3 : 4)
            }
            .allowsHitTesting(false)
        }
    }

    private var scaleAmount: CGFloat {
        guard animated else { return 1.0 }
        switch spec.anim {
        case .burst:     return phase ? 1.07 : 0.96
        case .flame:     return phase ? 1.06 : 0.95
        case .pulseGlow: return phase ? 1.03 : 0.98
        default:         return 1.0
        }
    }

    private var bounceOffsetY: CGFloat {
        guard animated && spec.anim == .bounce else { return 0 }
        return phase ? -1.6 : 0.8
    }

    private var glitchOffsetX: CGFloat {
        guard animated && spec.anim == .glitch else { return 0 }
        return phase ? 0.7 : -0.7
    }

    private var glowColor: Color { spec.primaryColor }

    private var glowOpacity: Double {
        guard animated else { return 0.25 }
        switch spec.anim {
        case .starFlare:
            return starFlash ? 0.85 : 0.38
        case .burst, .flame, .neonBorder, .rainbow:
            return phase ? 0.78 : 0.35
        case .pulseGlow, .sparkle:
            return phase ? 0.65 : 0.2
        default:
            return 0.28
        }
    }

    private var glowRadius: CGFloat {
        guard animated else { return 2 }
        switch spec.anim {
        case .starFlare, .burst, .flame, .neonBorder:
            return compact ? 4.8 : 6.5
        default:
            return compact ? 2.5 : 3.5
        }
    }

    private func startAnimations() {
        switch spec.anim {
        case .starFlare:
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: false)) { phase = true }
            withAnimation(.easeInOut(duration: 0.95).repeatForever(autoreverses: true)) { starFlash = true }
        case .burst:
            withAnimation(.easeInOut(duration: 0.95).repeatForever(autoreverses: true)) { phase = true }
            withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) { spinDeg = 360 }
        case .shimmer:
            withAnimation(.easeInOut(duration: 1.75).repeatForever(autoreverses: false)) { phase = true }
        case .flame:
            withAnimation(.easeInOut(duration: 0.62).repeatForever(autoreverses: true)) { phase = true }
        case .neonBorder, .rainbow:
            withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) { spinDeg = 360 }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { phase = true }
        case .pulseGlow:
            withAnimation(.easeInOut(duration: 1.25).repeatForever(autoreverses: true)) { phase = true }
        case .radar:
            withAnimation(.easeOut(duration: 1.35).repeatForever(autoreverses: false)) { phase = true }
        case .sparkle:
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) { phase = true }
        case .bounce:
            withAnimation(.easeInOut(duration: 0.72).repeatForever(autoreverses: true)) { phase = true }
        case .glitch:
            withAnimation(.easeInOut(duration: 0.16).repeatForever(autoreverses: true)) { phase = true }
        case .staticClean:
            break
        }
    }
}

// MARK: - Hiệu Ứng Tên @username Phát Sáng & Khung Hào Quang VIP

struct ZeroStyledUsernameView: View {
    let text: String
    let style: String       // none | gold | rainbow | fire | cyber | ice
    var fontSize: CGFloat = 13

    @State private var shift: Bool = false

    var body: some View {
        if style == "none" || style.isEmpty {
            Text(text)
                .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                .foregroundColor(Color(red: 248/255, green: 250/255, blue: 255/255))
                .lineLimit(1)
        } else {
            Text(text)
                .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                .lineLimit(1)
                .foregroundStyle(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: shift ? .leading : .trailing,
                        endPoint: shift ? .trailing : .leading
                    )
                )
                .shadow(color: glowColor.opacity(0.65), radius: 4)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                        shift = true
                    }
                }
        }
    }

    private var gradientColors: [Color] {
        switch style {
        case "gold":
            return [Color(zeroHex: "#FFF3B0", fallback: .yellow), Color(zeroHex: "#F8C040", fallback: .orange), Color(zeroHex: "#F59E0B", fallback: .orange)]
        case "rainbow":
            return [Color(zeroHex: "#FF5E7E", fallback: .red), Color(zeroHex: "#FFD166", fallback: .yellow), Color(zeroHex: "#40E894", fallback: .green), Color(zeroHex: "#56D6F8", fallback: .cyan), Color(zeroHex: "#C084FC", fallback: .purple)]
        case "fire":
            return [Color(zeroHex: "#FFE066", fallback: .yellow), Color(zeroHex: "#FF6B35", fallback: .orange), Color(zeroHex: "#FF3D54", fallback: .red)]
        case "cyber":
            return [Color(zeroHex: "#56D6F8", fallback: .cyan), Color(zeroHex: "#C084FC", fallback: .purple), Color(zeroHex: "#FF6AD5", fallback: .pink)]
        case "ice":
            return [Color(zeroHex: "#FFFFFF", fallback: .white), Color(zeroHex: "#7EE8FA", fallback: .cyan), Color(zeroHex: "#38BDF8", fallback: .blue)]
        default:
            return [.white, .white]
        }
    }

    private var glowColor: Color {
        switch style {
        case "gold":    return Color(zeroHex: "#F8C040", fallback: .yellow)
        case "rainbow": return Color(zeroHex: "#C084FC", fallback: .purple)
        case "fire":    return Color(zeroHex: "#FF5E3A", fallback: .red)
        case "cyber":   return Color(zeroHex: "#56D6F8", fallback: .cyan)
        case "ice":     return Color(zeroHex: "#7EE8FA", fallback: .cyan)
        default:        return .clear
        }
    }
}

struct ZeroVIPFrameBorder: View {
    let frameStyle: String  // none | gold | rainbow | fire | cyber | diamond
    let cornerRadius: CGFloat
    var lineWidth: CGFloat = 1.5
    var fallbackBorder: Color = Color(red: 54/255, green: 60/255, blue: 74/255)

    @State private var spin: Double = 0

    var body: some View {
        if frameStyle == "none" || frameStyle.isEmpty {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(fallbackBorder, lineWidth: 1)
        } else {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: frameColors),
                        center: .center,
                        angle: .degrees(spin)
                    ),
                    lineWidth: lineWidth
                )
                .shadow(color: (frameColors.first ?? .yellow).opacity(0.45), radius: 5)
                .onAppear {
                    withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) {
                        spin = 360
                    }
                }
        }
    }

    private var frameColors: [Color] {
        switch frameStyle {
        case "gold":
            return [Color(zeroHex: "#F8C040", fallback: .yellow), Color(zeroHex: "#FFF3B0", fallback: .white), Color(zeroHex: "#D97706", fallback: .orange), Color(zeroHex: "#F8C040", fallback: .yellow)]
        case "rainbow":
            return [.red, .yellow, .green, .cyan, .purple, .pink, .red]
        case "fire":
            return [Color(zeroHex: "#FF3D54", fallback: .red), Color(zeroHex: "#FF9E00", fallback: .orange), Color(zeroHex: "#FFE066", fallback: .yellow), Color(zeroHex: "#FF3D54", fallback: .red)]
        case "cyber":
            return [Color(zeroHex: "#56D6F8", fallback: .cyan), Color(zeroHex: "#C084FC", fallback: .purple), Color(zeroHex: "#FF4DCA", fallback: .pink), Color(zeroHex: "#56D6F8", fallback: .cyan)]
        case "diamond":
            return [Color(zeroHex: "#7EE8FA", fallback: .cyan), .white, Color(zeroHex: "#38BDF8", fallback: .blue), Color(zeroHex: "#7EE8FA", fallback: .cyan)]
        default:
            return [fallbackBorder]
        }
    }
}

enum ZeroBadgeDomain: String, CaseIterable, Identifiable {
    case serviceSale = "service_sale"
    case game        = "game"
    case vipRoyal    = "vip_royal"
    case socialTick  = "social_tick"
    case adminDev    = "admin_dev"
    case setupSec    = "setup_sec"
    case status      = "status"
    case hotUi       = "hot_ui"
    case creator     = "creator"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .serviceSale: return "Dịch Vụ"
        case .game:        return "Game · BXH"
        case .vipRoyal:    return "VIP · Hạng"
        case .socialTick:  return "Tích V · MXH"
        case .adminDev:    return "Admin · Dev"
        case .setupSec:    return "Setup · Bảo Mật"
        case .status:      return "Trạng Thái"
        case .hotUi:       return "NEW · HOT"
        case .creator:     return "+ Tự Tạo"
        }
    }

    var fullHeading: String {
        switch self {
        case .serviceSale: return "DỊCH VỤ · VÍ · SALE · TỐC ĐỘ"
        case .game:        return "GAME · RANK · THẦN THÚ · ĐUA TOP BXH"
        case .vipRoyal:    return "VIP HOÀNG KIM · THẺ ĐEN · HOÀNG GIA · CYBER"
        case .socialTick:  return "TÍCH XANH · TÍCH SAO LOÉ · MẠNG XÃ HỘI"
        case .adminDev:    return "ADMIN · SERVER · DEV · CI/CD · BẢO VỆ"
        case .setupSec:    return "CÀI ĐẶT APP · TÀI KHOẢN · FACE ID · BẢO MẬT"
        case .status:      return "TRẠNG THÁI LIVE · ONLINE · CẢNH BÁO · LỖI"
        case .hotUi:       return "NEW · HOT LỬA CHÁY · CỤM NÚT GIAO DIỆN"
        case .creator:     return "TRÌNH TỰ TẠO NHÃN ĐỘNG VÔ HẠN"
        }
    }

    var icon: String {
        switch self {
        case .serviceSale: return "bag.fill"
        case .game:        return "gamecontroller.fill"
        case .vipRoyal:    return "crown.fill"
        case .socialTick:  return "checkmark.seal.fill"
        case .adminDev:    return "server.rack"
        case .setupSec:    return "gearshape.fill"
        case .status:      return "dot.radiowaves.left.and.right"
        case .hotUi:       return "flame.fill"
        case .creator:     return "wand.and.stars"
        }
    }

    var subSeriesIds: [String] {
        switch self {
        case .game:
            return ["vip_rankgame", "vip_dragon", "vip_bxh"]
        case .vipRoyal:
            return ["vip_gold", "vip_blackcard", "vip_royal", "vip_starflare", "vip_power", "vip_cyber"]
        default:
            return []
        }
    }
}

extension ZeroBadgeCatalog {
    static func domain(of spec: ZeroBadgeSpec) -> ZeroBadgeDomain {
        let ser = spec.seriesId
        if ser == "vip_rankgame" || ser == "vip_dragon" || ser == "vip_bxh" {
            return .game
        }
        if ser == "vip_startick" {
            return .socialTick
        }
        if ser == "vip_gold" || ser == "vip_blackcard" || ser == "vip_starflare" || ser == "vip_royal" || ser == "vip_cyber" || ser == "vip_power" {
            return .vipRoyal
        }

        let txt = spec.text.uppercased()
        let name = spec.name.uppercased()

        let gameTexts: Set<String> = [
            "SSR", "UR", "SR", "MVP", "CLAN", "TÂN THỦ", "CAO THỦ", "THÁCH ĐẤU",
            "CHIẾN THẦN", "60FPS", "SẮT", "ĐỒNG", "BẠC", "VÀNG", "BẠCH KIM",
            "KIM CƯƠNG", "TOP 1", "TOP 2", "TOP 3", "XẾP HẠNG", "NHIỆM VỤ"
        ]
        if gameTexts.contains(txt) || name.contains("GAME") || name.contains("RANK") || name.contains("CHIẾN THẦN") {
            return .game
        }

        let adminTexts: Set<String> = [
            "ADMIN", "DEV PRO", "MOD", "FOUNDER", "CEO", "IPA BUILD", "GITHUB",
            "RENDER", "NEON DB", "SERVER", "KHO CODE", "MAIN", "WEBHOOK",
            "API KEY", "TOKEN", "CONSOLE", "LOG LIVE", "PING MS", "ENV VARS",
            "ANTI-CRACK", "CHẶN VPN", "AUTO REFUND", "CLEAN PUSH", "ARM64",
            "IOS 16+", "API LIVE", "CLOUD", "CI / CD", "SSE LIVE", "7 BOT",
            "SSL OK", "KEYCHAIN", "HWID LOCK", "30 LỚP", "AI BOT", "AI PRO", "TURBO"
        ]
        if adminTexts.contains(txt) {
            return .adminDev
        }

        let serviceTexts: Set<String> = [
            "NẠP TIỀN", "RÚT TIỀN", "VÍ TIỀN", "LỊCH SỬ", "ĐƠN HÀNG", "GIỎ HÀNG",
            "THANH TOÁN", "CHUYỂN KHOẢN", "MÃ GIẢM", "HOA HỒNG", "QUÉT QR", "VIETQR",
            "ĐẠI LÝ", "CTV", "BẢO HÀNH", "CHÍNH HÃNG", "BÁN CHẠY", "PRE-ORDER",
            "HỎA TỐC", "SIÊU TỐC", "TỨC THÌ", "NHANH", "MAX", "AUTO", "24/7",
            "5G", "ULTRA", "FAST", "VIP SPD", "TỐI ƯU", "MƯỢT", "INSTANT", "SUPPORT"
        ]
        if spec.category == .sale || serviceTexts.contains(txt) {
            return .serviceSale
        }

        let socialTexts: Set<String> = [
            "CHÍNH CHỦ", "OFFICIAL", "VERIFIED", "CREATOR", "KOL", "PARTNER",
            "MENTOR", "UY TÍN", "TOP TRUST", "CHUẨN", "THẬT", "NHẮN TIN",
            "THÔNG BÁO", "ĐÃ GHIM", "CHIA SẺ", "ĐIỂM DANH", "TREND", "VIRAL", "LIVE"
        ]
        if (spec.category == .verified && txt != "NO DROP" && txt != "ỔN ĐỊNH" && txt != "AN TOÀN") || socialTexts.contains(txt) {
            return .socialTick
        }

        let setupExtra: Set<String> = ["HỖ TRỢ", "LIÊN HỆ", "HƯỚNG DẪN", "ĐIỀU KHOẢN"]
        if spec.category == .appSetup || setupExtra.contains(txt) {
            return .setupSec
        }

        if spec.category == .status || txt == "NO DROP" || txt == "ỔN ĐỊNH" || txt == "AN TOÀN" {
            return .status
        }

        if spec.category == .vip {
            return .vipRoyal
        }

        return .hotUi
    }

    static func badges(in domain: ZeroBadgeDomain, subSeriesId: String = "") -> [ZeroBadgeSpec] {
        guard domain != .creator else { return [] }
        if !subSeriesId.isEmpty {
            if subSeriesId == "_other" {
                return all.filter { self.domain(of: $0) == domain && $0.seriesId.isEmpty }
            }
            return vipBadges(in: subSeriesId)
        }
        return all.filter { self.domain(of: $0) == domain }
    }

    static func seriesInfo(for id: String) -> ZeroVIPSeriesInfo? {
        vipSeriesList.first { $0.id == id }
    }
}


