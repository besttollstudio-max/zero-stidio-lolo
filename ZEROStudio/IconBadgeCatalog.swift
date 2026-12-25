import SwiftUI

// MARK: - Semantic Status Colors (Matches ZERO DEPLOY Red/Green/Amber/Cyan + Active Theme!)

enum StudioSemanticTone: String, CaseIterable, Identifiable, Codable {
    case accent  = "accent"
    case second  = "second"
    case green   = "green"
    case amber   = "amber"
    case red     = "red"
    case cyan    = "cyan"
    case purple  = "purple"
    case neutral = "neutral"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .accent:  return "Theo bộ"
        case .second:  return "Phụ"
        case .green:   return "Xanh lá"
        case .amber:   return "Vàng"
        case .red:     return "Đỏ"
        case .cyan:    return "Cyan"
        case .purple:  return "Tím"
        case .neutral: return "Trung tính"
        }
    }

    func color(theme: StudioThemePack) -> Color {
        switch self {
        case .accent:  return theme.accent
        case .second:  return theme.second
        case .green:   return Color(studioHex: "#40E894")
        case .amber:   return Color(studioHex: "#F8C040")
        case .red:     return Color(studioHex: "#F8525E")
        case .cyan:    return Color(studioHex: "#56D6F8")
        case .purple:  return Color(studioHex: "#A855F7")
        case .neutral: return theme.primaryText
        }
    }

    func onSolidColor(theme: StudioThemePack) -> Color {
        switch self {
        case .accent:  return theme.accentText
        case .second:  return theme.secondText
        case .green, .amber, .cyan: return Color(studioHex: "#080A0E")
        case .red, .purple:         return Color.white
        case .neutral: return theme.bg
        }
    }
}

// MARK: - SEPARATE ICON CATALOG (144 iOS 16+ SF Symbols across 7 Groups + Smart Per-Theme Recommendations)

enum StudioIconGroup: String, CaseIterable, Identifiable {
    case recommended = "recommended"
    case status      = "status"
    case service     = "service"
    case social      = "social"
    case finance     = "finance"
    case admin       = "admin"
    case life        = "life"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .recommended: return "Gợi ý"
        case .status:      return "Trạng Thái"
        case .service:     return "Dịch Vụ"
        case .social:      return "MXH"
        case .finance:     return "Crypto"
        case .admin:       return "Admin"
        case .life:        return "Game & Đời"
        }
    }
}

struct StudioIconPreset: Identifiable, Equatable {
    let id: String
    let symbol: String
    let title: String
    let group: StudioIconGroup
    let tone: StudioSemanticTone

    init(_ symbol: String, _ title: String, _ group: StudioIconGroup, _ tone: StudioSemanticTone = .accent) {
        self.id = "\(group.rawValue)_\(symbol)_\(title)"
        self.symbol = symbol
        self.title = title
        self.group = group
        self.tone = tone
    }
}

enum StudioIconCatalog {
    // 1. TRẠNG THÁI & CẢNH BÁO (24) — Chuẩn ZERO DEPLOY (dấu × tròn đỏ, tích xanh, dừng vàng, xoay cyan...)
    static let statusIcons: [StudioIconPreset] = [
        StudioIconPreset("xmark.circle.fill", "Hủy / Lỗi", .status, .red),
        StudioIconPreset("checkmark.seal.fill", "Xác Nhận", .status, .green),
        StudioIconPreset("checkmark.circle.fill", "Thành Công", .status, .green),
        StudioIconPreset("stop.fill", "Dừng Lại", .status, .amber),
        StudioIconPreset("play.circle.fill", "Chạy Ngay", .status, .green),
        StudioIconPreset("pause.circle.fill", "Tạm Dừng", .status, .amber),
        StudioIconPreset("arrow.triangle.2.circlepath", "Đang Xử Lý", .status, .cyan),
        StudioIconPreset("circle.fill", "Chấm Online", .status, .green),
        StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo", .status, .amber),
        StudioIconPreset("exclamationmark.circle.fill", "Báo Đỏ", .status, .red),
        StudioIconPreset("info.circle.fill", "Thông Tin", .status, .cyan),
        StudioIconPreset("lock.fill", "Đã Khóa", .status, .cyan),
        StudioIconPreset("lock.open.fill", "Mở Khóa", .status, .green),
        StudioIconPreset("shield.fill", "Bảo Vệ", .status, .green),
        StudioIconPreset("shield.lefthalf.filled", "Tường Lửa", .status, .amber),
        StudioIconPreset("bolt.fill", "Siêu Tốc", .status, .amber),
        StudioIconPreset("wifi", "Kết Nối", .status, .green),
        StudioIconPreset("antenna.radiowaves.left.and.right", "Phát Sóng", .status, .cyan),
        StudioIconPreset("hourglass", "Đang Chờ", .status, .amber),
        StudioIconPreset("clock.fill", "Hẹn Giờ", .status, .neutral),
        StudioIconPreset("bell.badge.fill", "Có Thông Báo", .status, .red),
        StudioIconPreset("eye.fill", "Đang Hiện", .status, .neutral),
        StudioIconPreset("eye.slash.fill", "Đang Ẩn", .status, .neutral),
        StudioIconPreset("power", "Nguồn", .status, .red)
    ]

    // 2. DỊCH VỤ, VÍ & THƯƠNG MẠI (24)
    static let serviceIcons: [StudioIconPreset] = [
        StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
        StudioIconPreset("qrcode", "Mã QR", .service, .neutral),
        StudioIconPreset("creditcard.fill", "Thẻ / Nạp", .service, .accent),
        StudioIconPreset("banknote.fill", "Tiền Mặt", .service, .green),
        StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .accent),
        StudioIconPreset("bag.fill", "Mua Ngay", .service, .accent),
        StudioIconPreset("shippingbox.fill", "Đơn Hàng", .service, .amber),
        StudioIconPreset("tag.fill", "Mã Giảm", .service, .red),
        StudioIconPreset("percent", "Khuyến Mãi", .service, .red),
        StudioIconPreset("gift.fill", "Quà & VIP", .service, .amber),
        StudioIconPreset("car.fill", "Gọi Xe", .service, .green),
        StudioIconPreset("bicycle", "Giao Nhanh", .service, .green),
        StudioIconPreset("mappin.and.ellipse", "Vị Trí", .service, .red),
        StudioIconPreset("phone.fill", "Tổng Đài", .service, .green),
        StudioIconPreset("headphones", "Hỗ Trợ", .service, .accent),
        StudioIconPreset("storefront.fill", "Cửa Hàng", .service, .accent),
        StudioIconPreset("ticket.fill", "Voucher", .service, .amber),
        StudioIconPreset("doc.text.fill", "Hóa Đơn", .service, .neutral),
        StudioIconPreset("arrow.left.arrow.right", "Chuyển Khoản", .service, .accent),
        StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .green),
        StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .amber),
        StudioIconPreset("checkmark.shield.fill", "Uy Tín", .service, .green),
        StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
        StudioIconPreset("sparkles", "Dịch Vụ VIP", .service, .accent)
    ]

    // 3. MẠNG XÃ HỘI & MEDIA — TIKTOK, IG, TELE, SPOTIFY, NETFLIX (24)
    static let socialIcons: [StudioIconPreset] = [
        StudioIconPreset("heart.fill", "Thả Tim", .social, .red),
        StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
        StudioIconPreset("bubble.right.fill", "Tin Nhắn", .social, .accent),
        StudioIconPreset("paperplane.fill", "Gửi / DM", .social, .accent),
        StudioIconPreset("bookmark.fill", "Lưu Lại", .social, .amber),
        StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
        StudioIconPreset("music.note", "Âm Nhạc", .social, .accent),
        StudioIconPreset("music.note.list", "Playlist", .social, .accent),
        StudioIconPreset("video.fill", "Video / Live", .social, .red),
        StudioIconPreset("camera.fill", "Chụp Ảnh", .social, .neutral),
        StudioIconPreset("mic.fill", "Micro / Voice", .social, .accent),
        StudioIconPreset("play.fill", "Phát", .social, .neutral),
        StudioIconPreset("pause.fill", "Tạm Dừng", .social, .neutral),
        StudioIconPreset("forward.fill", "Bài Sau", .social, .neutral),
        StudioIconPreset("backward.fill", "Bài Trước", .social, .neutral),
        StudioIconPreset("speaker.wave.2.fill", "Âm Lượng", .social, .neutral),
        StudioIconPreset("plus.app.fill", "Đăng Bài", .social, .accent),
        StudioIconPreset("plus.circle.fill", "Thêm Mới", .social, .accent),
        StudioIconPreset("house.fill", "Trang Chủ", .social, .neutral),
        StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
        StudioIconPreset("person.fill", "Hồ Sơ", .social, .neutral),
        StudioIconPreset("person.2.fill", "Bạn Bè", .social, .accent),
        StudioIconPreset("flame.fill", "Xu Hướng", .social, .red),
        StudioIconPreset("tv.fill", "Phát Live", .social, .red)
    ]

    // 4. CRYPTO, SÀN & TÀI CHÍNH (20)
    static let financeIcons: [StudioIconPreset] = [
        StudioIconPreset("chart.line.uptrend.xyaxis", "Tăng Trưởng", .finance, .green),
        StudioIconPreset("chart.bar.fill", "Biểu Đồ Cột", .finance, .accent),
        StudioIconPreset("chart.pie.fill", "Tỷ Trọng", .finance, .amber),
        StudioIconPreset("bitcoinsign.circle.fill", "Bitcoin", .finance, .amber),
        StudioIconPreset("dollarsign.circle.fill", "USD / Coin", .finance, .green),
        StudioIconPreset("arrow.up.right", "Mua / Long", .finance, .green),
        StudioIconPreset("arrow.down.right", "Bán / Short", .finance, .red),
        StudioIconPreset("arrow.2.squarepath", "Swap Coin", .finance, .accent),
        StudioIconPreset("building.columns.fill", "Ngân Hàng", .finance, .accent),
        StudioIconPreset("key.fill", "Private Key", .finance, .amber),
        StudioIconPreset("globe", "Mạng Web3", .finance, .cyan),
        StudioIconPreset("cpu.fill", "Mining / Node", .finance, .accent),
        StudioIconPreset("cube.transparent.fill", "Blockchain", .finance, .purple),
        StudioIconPreset("link", "On-Chain", .finance, .cyan),
        StudioIconPreset("wallet.pass.fill", "Ví Crypto", .finance, .accent),
        StudioIconPreset("slider.horizontal.3", "Lọc Lệnh", .finance, .neutral),
        StudioIconPreset("waveform.path.ecg", "Biến Động", .finance, .green),
        StudioIconPreset("gauge.medium", "Đòn Bẩy", .finance, .amber),
        StudioIconPreset("briefcase.fill", "Danh Mục", .finance, .accent),
        StudioIconPreset("signature", "Ký Giao Dịch", .finance, .neutral)
    ]

    // 5. ADMIN & DEVOPS — CHUẨN ZERO DEPLOY (24)
    static let adminIcons: [StudioIconPreset] = [
        StudioIconPreset("hammer.fill", "Đúc IPA", .admin, .cyan),
        StudioIconPreset("server.rack", "Server", .admin, .neutral),
        StudioIconPreset("cloud.fill", "Cloud / Render", .admin, .cyan),
        StudioIconPreset("icloud.and.arrow.up.fill", "Đẩy Lên Cloud", .admin, .accent),
        StudioIconPreset("cylinder.split.1x2.fill", "Neon DB", .admin, .green),
        StudioIconPreset("folder.fill", "Kho Tệp", .admin, .neutral),
        StudioIconPreset("terminal.fill", "Terminal", .admin, .green),
        StudioIconPreset("chevron.left.forwardslash.chevron.right", "Mã Nguồn", .admin, .accent),
        StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
        StudioIconPreset("wrench.and.screwdriver.fill", "Công Cụ", .admin, .amber),
        StudioIconPreset("arrow.clockwise", "Làm Mới", .admin, .cyan),
        StudioIconPreset("arrow.down.doc.fill", "Tải Log", .admin, .amber),
        StudioIconPreset("clock.arrow.circlepath", "Lịch Sử Phiên", .admin, .neutral),
        StudioIconPreset("person.3.fill", "Tài Khoản", .admin, .cyan),
        StudioIconPreset("tray.full.fill", "Hàng Đợi", .admin, .neutral),
        StudioIconPreset("externaldrive.fill", "Ổ Lưu Trữ", .admin, .neutral),
        StudioIconPreset("memorychip.fill", "CPU / RAM", .admin, .accent),
        StudioIconPreset("network", "Mạng / API", .admin, .cyan),
        StudioIconPreset("command", "Lệnh Nhanh", .admin, .neutral),
        StudioIconPreset("trash.fill", "Xóa Sạch", .admin, .red),
        StudioIconPreset("square.and.arrow.up", "Xuất File", .admin, .accent),
        StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
        StudioIconPreset("list.bullet.rectangle.fill", "Nhật Ký", .admin, .neutral),
        StudioIconPreset("slider.vertical.3", "Cấu Hình", .admin, .accent)
    ]

    // 6. GAME, SANG TRỌNG & ĐỜI SỐNG (24)
    static let lifeIcons: [StudioIconPreset] = [
        StudioIconPreset("crown.fill", "Vương Miện VIP", .life, .amber),
        StudioIconPreset("diamond.fill", "Kim Cương", .life, .cyan),
        StudioIconPreset("gamecontroller.fill", "Tay Cầm Game", .life, .accent),
        StudioIconPreset("trophy.fill", "Cúp Hạng", .life, .amber),
        StudioIconPreset("rosette", "Huy Chương", .life, .amber),
        StudioIconPreset("bolt.shield.fill", "Giáp / Buff", .life, .purple),
        StudioIconPreset("medal.fill", "Thành Tích", .life, .amber),
        StudioIconPreset("book.fill", "Sách / Học", .life, .accent),
        StudioIconPreset("heart.text.square.fill", "Sức Khỏe", .life, .red),
        StudioIconPreset("figure.run", "Thể Thao", .life, .green),
        StudioIconPreset("cup.and.saucer.fill", "Cà Phê", .life, .amber),
        StudioIconPreset("leaf.fill", "Xanh / Eco", .life, .green),
        StudioIconPreset("sun.max.fill", "Ban Ngày", .life, .amber),
        StudioIconPreset("moon.stars.fill", "Ban Đêm", .life, .purple),
        StudioIconPreset("paintbrush.fill", "Thiết Kế", .life, .accent),
        StudioIconPreset("wand.and.stars", "Phép Màu AI", .life, .purple),
        StudioIconPreset("calendar", "Lịch Trình", .life, .accent),
        StudioIconPreset("checklist", "Công Việc", .life, .green),
        StudioIconPreset("note.text", "Ghi Chú", .life, .neutral),
        StudioIconPreset("envelope.fill", "Hộp Thư", .life, .accent),
        StudioIconPreset("pin.fill", "Đã Ghim", .life, .red),
        StudioIconPreset("flag.fill", "Đánh Dấu", .life, .amber),
        StudioIconPreset("hand.thumbsup.fill", "Thích", .life, .accent),
        StudioIconPreset("hand.raised.fill", "Chặn / Dừng", .life, .red)
    ]

    static func icons(in group: StudioIconGroup, for theme: StudioThemePack) -> [StudioIconPreset] {
        switch group {
        case .recommended: return recommendedIcons(for: theme)
        case .status:      return statusIcons
        case .service:     return serviceIcons
        case .social:      return socialIcons
        case .finance:     return financeIcons
        case .admin:       return adminIcons
        case .life:        return lifeIcons
        }
    }

    // Tailored Recommendations Matching ANY of the 100 Famous App Styles!
    static func recommendedIcons(for theme: StudioThemePack) -> [StudioIconPreset] {
        switch theme.id {
        case "tiktok_live":
            return [
                StudioIconPreset("heart.fill", "Tim TikTok", .social, .red),
                StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
                StudioIconPreset("bookmark.fill", "Yêu Thích", .social, .amber),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("music.note", "Đĩa Nhạc", .social, .cyan),
                StudioIconPreset("plus.app.fill", "Nút Đăng +", .social, .accent),
                StudioIconPreset("tv.fill", "LIVE", .social, .red),
                StudioIconPreset("checkmark.seal.fill", "Tích Xanh", .status, .cyan),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .neutral),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("person.2.fill", "Bạn Bè", .social, .neutral),
                StudioIconPreset("person.fill", "Hồ Sơ", .social, .neutral),
                StudioIconPreset("flame.fill", "Lên Xu Hướng", .social, .red),
                StudioIconPreset("gift.fill", "Tặng Quà", .service, .amber),
                StudioIconPreset("video.fill", "Quay Video", .social, .accent),
                StudioIconPreset("mic.fill", "Âm Thanh", .social, .cyan)
            ]
        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db", "hacker", "crimson":
            return [
                StudioIconPreset("hammer.fill", "Đúc IPA", .admin, .cyan),
                StudioIconPreset("server.rack", "Server", .admin, .neutral),
                StudioIconPreset("cloud.fill", "Render", .admin, .cyan),
                StudioIconPreset("cylinder.split.1x2.fill", "Neon DB", .admin, .green),
                StudioIconPreset("folder.fill", "Kho Tệp", .admin, .neutral),
                StudioIconPreset("xmark.circle.fill", "Hủy Cloud", .status, .red),
                StudioIconPreset("checkmark.seal.fill", "Gói Sẵn Sàng", .status, .green),
                StudioIconPreset("stop.fill", "Dừng Theo Dõi", .status, .amber),
                StudioIconPreset("arrow.triangle.2.circlepath", "Đang Build", .status, .cyan),
                StudioIconPreset("circle.fill", "Online", .status, .green),
                StudioIconPreset("lock.fill", "Kho Riêng Tư", .status, .cyan),
                StudioIconPreset("arrow.clockwise", "Làm Mới", .admin, .cyan),
                StudioIconPreset("arrow.down.doc.fill", "Tải Log", .admin, .amber),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử", .admin, .neutral),
                StudioIconPreset("person.3.fill", "Tài Khoản", .admin, .cyan),
                StudioIconPreset("terminal.fill", "Console", .admin, .green)
            ]
        case "spotify_dark", "apple_music":
            return [
                StudioIconPreset("play.circle.fill", "Phát Nhạc", .status, .accent),
                StudioIconPreset("pause.circle.fill", "Tạm Dừng", .status, .accent),
                StudioIconPreset("music.note", "Bài Hát", .social, .accent),
                StudioIconPreset("music.note.list", "Playlist", .social, .neutral),
                StudioIconPreset("heart.fill", "Đã Thích", .social, .accent),
                StudioIconPreset("forward.fill", "Tiếp Theo", .social, .neutral),
                StudioIconPreset("backward.fill", "Quay Lại", .social, .neutral),
                StudioIconPreset("speaker.wave.2.fill", "Loa", .social, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .neutral),
                StudioIconPreset("magnifyingglass", "Tìm Nhạc", .social, .neutral),
                StudioIconPreset("mic.fill", "Podcast", .social, .accent),
                StudioIconPreset("arrow.down.circle.fill", "Tải Offline", .service, .green)
            ]
        default:
            switch theme.group {
            case .service: return Array(serviceIcons.prefix(12)) + Array(statusIcons.prefix(4))
            case .social:  return Array(socialIcons.prefix(12)) + Array(statusIcons.prefix(4))
            case .finance: return Array(financeIcons.prefix(12)) + Array(statusIcons.prefix(4))
            case .admin:   return Array(adminIcons.prefix(12)) + Array(statusIcons.prefix(4))
            case .luxury:  return Array(lifeIcons.prefix(8)) + Array(serviceIcons.prefix(4)) + Array(statusIcons.prefix(4))
            case .game:    return Array(lifeIcons.prefix(10)) + Array(statusIcons.prefix(6))
            case .light:   return Array(lifeIcons.suffix(10)) + Array(serviceIcons.prefix(4)) + Array(statusIcons.prefix(2))
            }
        }
    }
}

// MARK: - SEPARATE BADGE / LABEL CATALOG (Nhãn Riêng Hoàn Toàn — 6 Styles + 60+ Presets + Editable Text!)

enum StudioBadgeStyle: String, CaseIterable, Identifiable, Codable {
    case softPill    = "soft_pill"     // Like "28s" amber pill in ZERO DEPLOY!
    case dotPill     = "dot_pill"      // Like "● ONLINE", "● LIVE"
    case solidPill   = "solid_pill"    // Like solid "LIVE", "MALL", "VIP"
    case iconPill    = "icon_pill"     // Like "× Hủy Cloud", "✓ Sẵn sàng"
    case outlinePill = "outline_pill"  // Like "49%", "main", "ARM64"
    case plainText   = "plain_text"    // Pure crisp label (no outer box, e.g., "128K", "@studio", "Đang Follow")

    var id: String { rawValue }

    var title: String {
        switch self {
        case .softPill:    return "Nền Mờ"
        case .dotPill:     return "Chấm Màu"
        case .solidPill:   return "Nền Đậm"
        case .iconPill:    return "Kèm Icon"
        case .outlinePill: return "Chỉ Viền"
        case .plainText:   return "Chữ Trần"
        }
    }
}

enum StudioBadgeGroup: String, CaseIterable, Identifiable {
    case recommended = "recommended"
    case status      = "status"
    case service     = "service"
    case social      = "social"
    case finance     = "finance"
    case admin       = "admin"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .recommended: return "Gợi ý"
        case .status:      return "Trạng Thái"
        case .service:     return "Dịch Vụ"
        case .social:      return "MXH"
        case .finance:     return "Crypto"
        case .admin:       return "Admin"
        }
    }
}

struct StudioBadgePreset: Identifiable, Equatable {
    let id: String
    let text: String
    let style: StudioBadgeStyle
    let tone: StudioSemanticTone
    let symbol: String
    let group: StudioBadgeGroup

    init(_ text: String, _ style: StudioBadgeStyle, _ tone: StudioSemanticTone, _ symbol: String = "", _ group: StudioBadgeGroup = .status) {
        self.id = "\(group.rawValue)_\(style.rawValue)_\(text)"
        self.text = text
        self.style = style
        self.tone = tone
        self.symbol = symbol
        self.group = group
    }
}

enum StudioBadgeCatalog {
    static let statusBadges: [StudioBadgePreset] = [
        StudioBadgePreset("ONLINE", .dotPill, .green, "", .status),
        StudioBadgePreset("OFFLINE", .dotPill, .red, "", .status),
        StudioBadgePreset("Đang chạy", .iconPill, .cyan, "arrow.triangle.2.circlepath", .status),
        StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
        StudioBadgePreset("Hủy Cloud", .iconPill, .red, "xmark.circle.fill", .status),
        StudioBadgePreset("Dừng Theo Dõi", .iconPill, .amber, "stop.fill", .status),
        StudioBadgePreset("Cảnh báo", .iconPill, .amber, "exclamationmark.triangle.fill", .status),
        StudioBadgePreset("LỖI 502", .solidPill, .red, "", .status),
        StudioBadgePreset("28s", .softPill, .amber, "", .status),
        StudioBadgePreset("49%", .outlinePill, .cyan, "", .status),
        StudioBadgePreset("Bảo trì", .dotPill, .amber, "", .status),
        StudioBadgePreset("Đã khóa", .iconPill, .cyan, "lock.fill", .status)
    ]

    static let serviceBadges: [StudioBadgePreset] = [
        StudioBadgePreset("MALL", .solidPill, .red, "", .service),
        StudioBadgePreset("Freeship", .softPill, .green, "", .service),
        StudioBadgePreset("-50%", .solidPill, .red, "", .service),
        StudioBadgePreset("HOT", .solidPill, .amber, "", .service),
        StudioBadgePreset("VIP 3", .softPill, .amber, "", .service),
        StudioBadgePreset("Auto 10s", .dotPill, .green, "", .service),
        StudioBadgePreset("Chốt đơn", .solidPill, .accent, "", .service),
        StudioBadgePreset("Đã duyệt", .iconPill, .green, "checkmark.circle.fill", .service),
        StudioBadgePreset("Đang giao", .iconPill, .cyan, "shippingbox.fill", .service),
        StudioBadgePreset("★ 5.0", .softPill, .amber, "", .service),
        StudioBadgePreset("Quét QR", .iconPill, .accent, "qrcode.viewfinder", .service),
        StudioBadgePreset("+500.000đ", .softPill, .green, "", .service)
    ]

    static let socialBadges: [StudioBadgePreset] = [
        StudioBadgePreset("LIVE", .solidPill, .red, "", .social),
        StudioBadgePreset("● LIVE", .dotPill, .red, "", .social),
        StudioBadgePreset("Đang Follow", .plainText, .neutral, "", .social),
        StudioBadgePreset("Dành cho bạn", .plainText, .neutral, "", .social),
        StudioBadgePreset("Follow", .solidPill, .red, "", .social),
        StudioBadgePreset("128K", .plainText, .neutral, "", .social),
        StudioBadgePreset("4.2K", .plainText, .neutral, "", .social),
        StudioBadgePreset("99+", .solidPill, .red, "", .social),
        StudioBadgePreset("Tích Xanh", .iconPill, .cyan, "checkmark.seal.fill", .social),
        StudioBadgePreset("@studio.live", .plainText, .neutral, "", .social),
        StudioBadgePreset("Âm thanh gốc", .iconPill, .neutral, "music.note", .social),
        StudioBadgePreset("HD 4K", .outlinePill, .accent, "", .social)
    ]

    static let financeBadges: [StudioBadgePreset] = [
        StudioBadgePreset("+12.4%", .softPill, .green, "", .finance),
        StudioBadgePreset("-3.25%", .softPill, .red, "", .finance),
        StudioBadgePreset("LONG 20x", .solidPill, .green, "", .finance),
        StudioBadgePreset("SHORT", .solidPill, .red, "", .finance),
        StudioBadgePreset("BTC/USDT", .plainText, .neutral, "", .finance),
        StudioBadgePreset("SPOT", .outlinePill, .amber, "", .finance),
        StudioBadgePreset("WEB3", .softPill, .purple, "", .finance),
        StudioBadgePreset("15m", .softPill, .neutral, "", .finance),
        StudioBadgePreset("1H", .softPill, .accent, "", .finance),
        StudioBadgePreset("1D", .softPill, .neutral, "", .finance),
        StudioBadgePreset("Đã xác minh", .iconPill, .green, "checkmark.shield.fill", .finance),
        StudioBadgePreset("VIP PRO", .solidPill, .amber, "", .finance)
    ]

    static let adminBadges: [StudioBadgePreset] = [
        StudioBadgePreset("28s", .softPill, .amber, "", .admin),
        StudioBadgePreset("main", .outlinePill, .neutral, "", .admin),
        StudioBadgePreset("ARM64", .softPill, .cyan, "", .admin),
        StudioBadgePreset("v2.3.0", .outlinePill, .accent, "", .admin),
        StudioBadgePreset("IPA", .solidPill, .cyan, "", .admin),
        StudioBadgePreset("Tài khoản", .iconPill, .cyan, "person.3.fill", .admin),
        StudioBadgePreset("Làm mới", .iconPill, .cyan, "arrow.clockwise", .admin),
        StudioBadgePreset("Hủy Cloud", .iconPill, .red, "xmark.circle.fill", .admin),
        StudioBadgePreset("Dừng Theo Dõi", .iconPill, .amber, "stop.fill", .admin),
        StudioBadgePreset("Tải Log", .iconPill, .amber, "arrow.down.doc.fill", .admin),
        StudioBadgePreset("49%", .plainText, .cyan, "", .admin),
        StudioBadgePreset("7 kho", .plainText, .neutral, "", .admin)
    ]

    static func badges(in group: StudioBadgeGroup, for theme: StudioThemePack) -> [StudioBadgePreset] {
        switch group {
        case .recommended: return recommendedBadges(for: theme)
        case .status:      return statusBadges
        case .service:     return serviceBadges
        case .social:      return socialBadges
        case .finance:     return financeBadges
        case .admin:       return adminBadges
        }
    }

    static func recommendedBadges(for theme: StudioThemePack) -> [StudioBadgePreset] {
        switch theme.id {
        case "tiktok_live":
            return socialBadges
        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db", "hacker", "crimson":
            return adminBadges
        default:
            switch theme.group {
            case .service: return serviceBadges
            case .social:  return socialBadges
            case .finance: return financeBadges
            case .admin:   return adminBadges
            case .luxury:  return Array(serviceBadges.prefix(6)) + Array(statusBadges.prefix(6))
            case .game:    return [
                StudioBadgePreset("ONLINE", .dotPill, .green, "", .status),
                StudioBadgePreset("LV. 99", .solidPill, .amber, "", .status),
                StudioBadgePreset("RANK S", .softPill, .purple, "", .status),
                StudioBadgePreset("18ms", .softPill, .green, "", .status),
                StudioBadgePreset("PLAY", .solidPill, .accent, "", .status),
                StudioBadgePreset("LIVE", .solidPill, .red, "", .social)
            ] + Array(statusBadges.prefix(6))
            case .light:   return Array(statusBadges.prefix(6)) + Array(serviceBadges.prefix(6))
            }
        }
    }
}
