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
    case muted   = "muted"
    case onColor = "on_color"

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
        case .muted:   return "Xám mờ"
        case .onColor: return "Trắng"
        }
    }

    func color(theme: StudioThemePack) -> Color {
        switch self {
        case .accent:  return theme.accent
        case .second:  return theme.second
        case .green:   return Color(studioHex: theme.isLight ? "#15803D" : "#40E894")
        case .amber:   return Color(studioHex: theme.isLight ? "#D97706" : "#F8C040")
        case .red:     return Color(studioHex: theme.isLight ? "#E11D48" : "#F8525E")
        case .cyan:    return Color(studioHex: theme.isLight ? "#0284C7" : "#56D6F8")
        case .purple:  return Color(studioHex: theme.isLight ? "#7C3AED" : "#A855F7")
        case .neutral: return theme.primaryText
        case .muted:   return theme.mutedText
        case .onColor: return Color.white
        }
    }

    func onSolidColor(theme: StudioThemePack) -> Color {
        switch self {
        case .accent:  return theme.accentText
        case .second:  return theme.secondText
        case .green, .amber, .cyan: return theme.isLight ? Color.white : Color(studioHex: "#080A0E")
        case .red, .purple:         return Color.white
        case .neutral: return theme.bg
        case .muted:   return Color.white
        case .onColor:
            let a = theme.accentHex.uppercased()
            if a == "#FFFFFF" || a == "#F1F5F9" || a == "#FAFAFA" || a == "#E4E4E7" || a == "#D4D4D8" {
                return Color(studioHex: "#0B0D11")
            }
            return theme.accent
        }
    }
}

// MARK: - SEPARATE ICON CATALOG (220+ iOS 16+ SF Symbols across 9 Clean Groups)

enum StudioIconGroup: String, CaseIterable, Identifiable {
    case recommended = "recommended"
    case status      = "status"
    case nav         = "nav"
    case outline     = "outline"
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
        case .nav:         return "Điều Hướng"
        case .outline:     return "Viền Rỗng"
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
    let defaultMotion: StudioMotionEffect

    init(_ symbol: String, _ title: String, _ group: StudioIconGroup, _ tone: StudioSemanticTone = .accent, _ motion: StudioMotionEffect = .none) {
        self.id = "\(group.rawValue)_\(symbol)_\(title)"
        self.symbol = symbol
        self.title = title
        self.group = group
        self.tone = tone
        self.defaultMotion = motion
    }
}

enum StudioIconCatalog {
    // 1. TRẠNG THÁI & CẢNH BÁO (26)
    static let statusIcons: [StudioIconPreset] = [
        StudioIconPreset("xmark.circle.fill", "Hủy / Lỗi", .status, .red),
        StudioIconPreset("checkmark.seal.fill", "Xác Nhận", .status, .green),
        StudioIconPreset("checkmark.circle.fill", "Thành Công", .status, .green),
        StudioIconPreset("stop.fill", "Dừng Lại", .status, .amber),
        StudioIconPreset("play.circle.fill", "Chạy Ngay", .status, .green),
        StudioIconPreset("pause.circle.fill", "Tạm Dừng", .status, .amber),
        StudioIconPreset("arrow.triangle.2.circlepath", "Đang Xử Lý", .status, .cyan, .spin),
        StudioIconPreset("rays", "Vòng Tải", .status, .cyan, .spin),
        StudioIconPreset("circle.fill", "Chấm Online", .status, .green, .pulse),
        StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo", .status, .amber),
        StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
        StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
        StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
        StudioIconPreset("bell.and.waves.left.and.right.fill", "Thông Báo Đẩy", .status, .accent),
        StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
        StudioIconPreset("hourglass", "Đang Chờ", .status, .amber),
        StudioIconPreset("nosign", "Từ Chối", .status, .red),
        StudioIconPreset("lock.shield.fill", "Khóa Bảo Mật", .status, .red),
        StudioIconPreset("arrow.clockwise", "Thử Lại", .status, .accent),
        StudioIconPreset("exclamationmark.circle.fill", "Báo Đỏ", .status, .red),
        StudioIconPreset("info.circle.fill", "Thông Tin", .status, .cyan),
        StudioIconPreset("lock.fill", "Đã Khóa", .status, .cyan),
        StudioIconPreset("lock.open.fill", "Mở Khóa", .status, .green),
        StudioIconPreset("shield.fill", "Bảo Vệ", .status, .green),
        StudioIconPreset("checkmark.shield.fill", "An Toàn", .status, .green),
        StudioIconPreset("shield.lefthalf.filled", "Tường Lửa", .status, .amber),
        StudioIconPreset("bolt.fill", "Siêu Tốc", .status, .amber),
        StudioIconPreset("wifi", "Wi-Fi", .status, .green),
        StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
        StudioIconPreset("antenna.radiowaves.left.and.right", "Phát Sóng", .status, .cyan, .pulse),
        StudioIconPreset("hourglass", "Đang Chờ", .status, .amber),
        StudioIconPreset("clock.fill", "Lịch Sử / Giờ", .status, .neutral),
        StudioIconPreset("bell.fill", "Chuông Báo", .status, .amber),
        StudioIconPreset("bell.badge.fill", "Có Tin Mới", .status, .red),
        StudioIconPreset("eye.fill", "Hiện Số", .status, .neutral),
        StudioIconPreset("eye.slash.fill", "Đang Ẩn", .status, .neutral),
        StudioIconPreset("power", "Nguồn", .status, .red)
    ]

    // 2. ĐIỀU HƯỚNG iOS & HỆ THỐNG MÁY (34)
    static let navIcons: [StudioIconPreset] = [
        StudioIconPreset("chevron.left", "Quay Lại <", .nav, .neutral),
        StudioIconPreset("chevron.right", "Đi Tiếp >", .nav, .neutral),
        StudioIconPreset("chevron.down", "Mở Xuống ⌄", .nav, .neutral),
        StudioIconPreset("chevron.up", "Thu Lên ⌃", .nav, .neutral),
        StudioIconPreset("chevron.left.circle.fill", "Nút Lùi", .nav, .neutral),
        StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
        StudioIconPreset("plus", "Dấu Cộng +", .nav, .accent),
        StudioIconPreset("minus", "Dấu Trừ −", .nav, .neutral),
        StudioIconPreset("ellipsis", "Ba Chấm ⋯", .nav, .neutral),
        StudioIconPreset("ellipsis.circle.fill", "Xem Thêm", .nav, .neutral),
        StudioIconPreset("line.3.horizontal", "Menu ≡", .nav, .neutral),
        StudioIconPreset("square.grid.2x2.fill", "Danh Mục", .nav, .accent),
        StudioIconPreset("line.3.horizontal.decrease", "Lọc ≡", .nav, .neutral),
        StudioIconPreset("line.3.horizontal.decrease.circle", "Bộ Lọc", .nav, .accent),
        StudioIconPreset("slider.horizontal.3", "Tùy Lọc", .nav, .accent),
        StudioIconPreset("arrow.up.arrow.down", "Đảo Chiều", .nav, .neutral),
        StudioIconPreset("arrow.up.right", "Xu Hướng ↗", .nav, .accent),
        StudioIconPreset("faceid", "Face ID", .nav, .green),
        StudioIconPreset("touchid", "Touch ID", .nav, .red),
        StudioIconPreset("battery.100", "Pin 100%", .nav, .green),
        StudioIconPreset("battery.25", "Pin Yếu", .nav, .red),
        StudioIconPreset("cellularbars", "Sóng 5G", .nav, .neutral),
        StudioIconPreset("location.fill", "Định Vị", .nav, .accent),
        StudioIconPreset("location.circle.fill", "Vị Trí Hiện Tại", .nav, .green),
        StudioIconPreset("scope", "Tâm Bản Đồ", .nav, .accent),
        StudioIconPreset("map.fill", "Bản Đồ", .nav, .green),
        StudioIconPreset("paperclip", "Đính Kèm", .nav, .neutral),
        StudioIconPreset("mic.slash.fill", "Tắt Micro", .nav, .red),
        StudioIconPreset("speaker.slash.fill", "Tắt Loa", .nav, .red),
        StudioIconPreset("arrow.up.left.and.arrow.down.right", "Toàn Màn", .nav, .neutral),
        StudioIconPreset("arrow.down.right.and.arrow.up.left", "Thu Nhỏ", .nav, .neutral),
        StudioIconPreset("arrow.counterclockwise", "Hoàn Tác", .nav, .neutral),
        StudioIconPreset("photo.fill", "Thư Viện Ảnh", .nav, .accent),
        StudioIconPreset("face.smiling", "Sticker / Emoji", .nav, .amber),
        StudioIconPreset("flashlight.off.fill", "Đèn Flash Tắt", .nav, .neutral),
        StudioIconPreset("flashlight.on.fill", "Đèn Flash Bật", .nav, .amber),
        StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
        StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red)
    ]

    // 3. VIỀN RỖNG — GHÉP CẶP ĐỔI TRẠNG THÁI RỖNG ↔ ĐẶC (26)
    static let outlineIcons: [StudioIconPreset] = [
        StudioIconPreset("heart", "Tim Rỗng", .outline, .neutral),
        StudioIconPreset("hand.thumbsup", "Like Rỗng", .outline, .neutral),
        StudioIconPreset("hand.thumbsdown", "Like Ngược Rỗng", .outline, .neutral),
        StudioIconPreset("hand.thumbsdown.fill", "Like Ngược Đặc", .outline, .neutral),
        StudioIconPreset("star", "Sao Rỗng", .outline, .neutral),
        StudioIconPreset("bookmark", "Lưu Rỗng", .outline, .neutral),
        StudioIconPreset("bell", "Chuông Rỗng", .outline, .neutral),
        StudioIconPreset("circle", "Ô Chọn Trống", .outline, .neutral),
        StudioIconPreset("square", "Checkbox Trống", .outline, .neutral),
        StudioIconPreset("checkmark.square.fill", "Checkbox Đã Tích", .outline, .green),
        StudioIconPreset("eye", "Mắt Rỗng", .outline, .neutral),
        StudioIconPreset("mic", "Mic Rỗng", .outline, .neutral),
        StudioIconPreset("speaker.wave.2", "Loa Rỗng", .outline, .neutral),
        StudioIconPreset("play.circle", "Phát Rỗng", .outline, .accent),
        StudioIconPreset("pause.circle", "Dừng Rỗng", .outline, .amber),
        StudioIconPreset("lock", "Khóa Rỗng", .outline, .cyan),
        StudioIconPreset("plus.circle", "Cộng Rỗng", .outline, .accent),
        StudioIconPreset("house", "Home Rỗng", .outline, .neutral),
        StudioIconPreset("person", "Hồ Sơ Rỗng", .outline, .neutral),
        StudioIconPreset("bubble.left", "Bình Luận Rỗng", .outline, .neutral),
        StudioIconPreset("paperplane", "Gửi Rỗng", .outline, .neutral),
        StudioIconPreset("cart", "Giỏ Rỗng", .outline, .neutral),
        StudioIconPreset("bag", "Túi Rỗng", .outline, .neutral),
        StudioIconPreset("tag", "Thẻ Rỗng", .outline, .neutral),
        StudioIconPreset("flame", "Lửa Rỗng", .outline, .amber),
        StudioIconPreset("crown", "VIP Rỗng", .outline, .amber)
    ]

    // 4. DỊCH VỤ, VÍ, GIAO XE & TMĐT (34)
    static let serviceIcons: [StudioIconPreset] = [
        StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
        StudioIconPreset("qrcode", "Mã QR", .service, .neutral),
        StudioIconPreset("wallet.pass.fill", "Ví Tiền", .service, .accent),
        StudioIconPreset("creditcard.fill", "Thẻ / Nguồn Tiền", .service, .accent),
        StudioIconPreset("banknote.fill", "Tiền Mặt", .service, .green),
        StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .accent),
        StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .green),
        StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .amber),
        StudioIconPreset("drop.fill", "Hóa Đơn Nước", .service, .cyan),
        StudioIconPreset("iphone", "Nạp Điện Thoại", .service, .accent),
        StudioIconPreset("airplane", "Vé Máy Bay", .service, .cyan),
        StudioIconPreset("heart.circle.fill", "Túi / Heo Đất", .service, .red),
        StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .accent),
        StudioIconPreset("bag.fill", "Mua Ngay / Đi Chợ", .service, .accent),
        StudioIconPreset("shippingbox.fill", "Đơn Hàng / Giao", .service, .amber),
        StudioIconPreset("box.truck.fill", "Vận Chuyển", .service, .green),
        StudioIconPreset("storefront.fill", "Cửa Hàng / Mall", .service, .accent),
        StudioIconPreset("tag.fill", "Mã Giảm Giá", .service, .red),
        StudioIconPreset("ticket.fill", "Voucher", .service, .amber),
        StudioIconPreset("percent", "Khuyến Mãi", .service, .red),
        StudioIconPreset("gift.fill", "Quà & Ưu Đãi", .service, .amber),
        StudioIconPreset("car.fill", "Ô Tô / GrabCar", .service, .green),
        StudioIconPreset("bicycle", "Xe Máy / Bike", .service, .green),
        StudioIconPreset("fork.knife", "Đồ Ăn / Food", .service, .amber),
        StudioIconPreset("mappin.and.ellipse", "Điểm Đón / Đến", .service, .red),
        StudioIconPreset("building.2.fill", "Công Ty / Địa Chỉ", .service, .neutral),
        StudioIconPreset("phone.fill", "Gọi Tài Xế / CSKH", .service, .green),
        StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
        StudioIconPreset("doc.text.fill", "Hóa Đơn / Biên Lai", .service, .neutral),
        StudioIconPreset("list.bullet.rectangle.fill", "Lịch Sử / Hoạt Động", .service, .neutral),
        StudioIconPreset("star.fill", "Đánh Giá Sao", .service, .amber),
        StudioIconPreset("flame.fill", "Flash Sale / Hot", .service, .red),
        StudioIconPreset("sparkles", "Dịch Vụ VIP", .service, .accent),
        StudioIconPreset("play.rectangle.fill", "Video Shop", .service, .accent)
    ]

    // 5. MẠNG XÃ HỘI & MEDIA (24)
    static let socialIcons: [StudioIconPreset] = [
        StudioIconPreset("heart.fill", "Thả Tim", .social, .red),
        StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
        StudioIconPreset("bubble.right.fill", "Tin Nhắn / Chat", .social, .accent),
        StudioIconPreset("paperplane.fill", "Gửi / DM", .social, .accent),
        StudioIconPreset("bookmark.fill", "Lưu Lại", .social, .amber),
        StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
        StudioIconPreset("music.note", "Âm Nhạc", .social, .accent),
        StudioIconPreset("music.note.list", "Playlist", .social, .accent),
        StudioIconPreset("video.fill", "Video / Live", .social, .red),
        StudioIconPreset("camera.fill", "Chụp / Quét Ảnh", .social, .neutral),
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
        StudioIconPreset("person.fill", "Hồ Sơ / Tôi", .social, .neutral),
        StudioIconPreset("person.2.fill", "Bạn Bè / Follow", .social, .accent),
        StudioIconPreset("flame.fill", "Xu Hướng", .social, .red),
        StudioIconPreset("tv.fill", "Phát Live", .social, .red),
        StudioIconPreset("airplayvideo", "Cast / AirPlay", .social, .neutral),
        StudioIconPreset("shuffle", "Trộn Bài", .social, .green),
        StudioIconPreset("repeat", "Lặp Lại", .social, .accent),
        StudioIconPreset("gobackward.10", "Tua Lùi 10s", .social, .neutral),
        StudioIconPreset("goforward.10", "Tua Tới 10s", .social, .neutral),
        StudioIconPreset("captions.bubble.fill", "Phụ Đề CC", .social, .neutral),
        StudioIconPreset("square.and.pencil", "Soạn Tin", .social, .accent),
        StudioIconPreset("number", "Kênh # Text", .social, .muted),
        StudioIconPreset("megaphone.fill", "Kênh Channel", .social, .cyan),
        StudioIconPreset("waveform", "Âm Thanh Voice", .social, .green),
        StudioIconPreset("hifispeaker.fill", "Loa / Thiết Bị", .social, .green)
    ]

    // 6. CRYPTO, SÀN & TÀI CHÍNH (20)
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
        StudioIconPreset("link", "Liên Kết / Link", .finance, .cyan),
        StudioIconPreset("wallet.pass.fill", "Ví Crypto", .finance, .accent),
        StudioIconPreset("slider.horizontal.3", "Lọc Lệnh", .finance, .neutral),
        StudioIconPreset("waveform.path.ecg", "Biến Động", .finance, .green),
        StudioIconPreset("gauge.medium", "Tốc Độ / Đòn Bẩy", .finance, .amber),
        StudioIconPreset("briefcase.fill", "Danh Mục", .finance, .accent),
        StudioIconPreset("signature", "Ký Giao Dịch", .finance, .neutral),
        StudioIconPreset("bitcoinsign.circle.fill", "Bitcoin / Coin", .finance, .amber),
        StudioIconPreset("dollarsign.circle.fill", "USD / USDT", .finance, .green),
        StudioIconPreset("arrow.up.arrow.down", "Đổi / Swap", .finance, .accent),
        StudioIconPreset("flame.fill", "Coin Hot", .finance, .red),
        StudioIconPreset("sparkles", "Staking / Earn", .finance, .amber),
        StudioIconPreset("bell.badge.fill", "Cảnh Báo Giá", .finance, .amber),
        StudioIconPreset("compass.drawing", "dApp Browser", .finance, .cyan),
        StudioIconPreset("photo.stack.fill", "NFTs Gallery", .finance, .purple)
    ]

    // 7. ADMIN & DEVOPS — CHUẨN ZERO DEPLOY (24)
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
        StudioIconPreset("slider.vertical.3", "Cấu Hình", .admin, .accent),
        StudioIconPreset("person.2.fill", "Người Online", .admin, .green),
        StudioIconPreset("person.badge.plus", "Đăng Ký Mới", .admin, .cyan),
        StudioIconPreset("person.crop.circle.badge.xmark", "Khóa User", .admin, .red),
        StudioIconPreset("waveform.path.ecg", "Tải Server", .admin, .green),
        StudioIconPreset("gauge.medium", "Hiệu Năng", .admin, .amber),
        StudioIconPreset("flame.fill", "Quá Tải / Hot", .admin, .red),
        StudioIconPreset("arrow.triangle.branch", "Git Branch", .admin, .cyan),
        StudioIconPreset("arrow.triangle.pull", "Pull Request", .admin, .accent),
        StudioIconPreset("dot.radiowaves.left.and.right", "Realtime WS", .admin, .green, .pulse),
        StudioIconPreset("globe", "Tên Miền / DNS", .admin, .cyan),
        StudioIconPreset("tablecells.fill", "Bảng Dữ Liệu", .admin, .green),
        StudioIconPreset("puzzlepiece.extension.fill", "Extensions", .admin, .accent),
        StudioIconPreset("ladybug.fill", "Bug / Debug", .admin, .red)
    ]

    // 8. GAME, SANG TRỌNG & ĐỜI SỐNG (24)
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

    // Smart Opposite Toggle Pair Lookup (For 1-Tap Manual Toggle State Setup!)
    static func oppositeSymbol(for symbol: String) -> String {
        let pairs: [String: String] = [
            "heart": "heart.fill", "heart.fill": "heart",
            "star": "star.fill", "star.fill": "star",
            "bookmark": "bookmark.fill", "bookmark.fill": "bookmark",
            "bell": "bell.fill", "bell.fill": "bell.slash.fill", "bell.badge.fill": "bell.slash.fill",
            "hand.thumbsup": "hand.thumbsup.fill", "hand.thumbsup.fill": "hand.thumbsup",
            "hand.thumbsdown": "hand.thumbsdown.fill", "hand.thumbsdown.fill": "hand.thumbsdown",
            "circle": "checkmark.circle.fill", "checkmark.circle.fill": "circle",
            "square": "checkmark.square.fill", "checkmark.square.fill": "square",
            "eye": "eye.slash.fill", "eye.fill": "eye.slash.fill", "eye.slash.fill": "eye.fill",
            "mic": "mic.slash.fill", "mic.fill": "mic.slash.fill", "mic.slash.fill": "mic.fill",
            "speaker.wave.2": "speaker.slash.fill", "speaker.wave.2.fill": "speaker.slash.fill", "speaker.slash.fill": "speaker.wave.2.fill",
            "play.fill": "pause.fill", "pause.fill": "play.fill",
            "play.circle": "pause.circle.fill", "play.circle.fill": "pause.circle.fill", "pause.circle.fill": "play.circle.fill",
            "lock": "lock.open.fill", "lock.fill": "lock.open.fill", "lock.open.fill": "lock.fill",
            "plus.circle": "checkmark.circle.fill", "plus.circle.fill": "checkmark.circle.fill",
            "wifi": "wifi.slash", "wifi.slash": "wifi",
            "sun.max.fill": "moon.stars.fill", "moon.stars.fill": "sun.max.fill",
            "flashlight.off.fill": "flashlight.on.fill", "flashlight.on.fill": "flashlight.off.fill",
            "stop.fill": "play.circle.fill"
        ]
        return pairs[symbol] ?? "checkmark.circle.fill"
    }

    static let quickAltSymbols: [String] = [
        "heart.fill", "heart", "hand.thumbsdown.fill", "hand.thumbsdown",
        "bookmark.fill", "star.fill", "checkmark.circle.fill", "checkmark.square.fill",
        "xmark.circle.fill", "pause.circle.fill", "play.circle.fill", "eye.slash.fill",
        "eye.fill", "mic.slash.fill", "speaker.slash.fill", "lock.open.fill",
        "lock.fill", "bell.slash.fill", "hand.thumbsup.fill", "flame.fill", "bolt.fill", "crown.fill"
    ]

    static func icons(in group: StudioIconGroup, for theme: StudioThemePack) -> [StudioIconPreset] {
        switch group {
        case .recommended: return recommendedIcons(for: theme)
        case .status:      return statusIcons
        case .nav:         return navIcons
        case .outline:     return outlineIcons
        case .service:     return serviceIcons
        case .social:      return socialIcons
        case .finance:     return financeIcons
        case .admin:       return adminIcons
        case .life:        return lifeIcons
        }
    }

    static func recommendedIcons(for theme: StudioThemePack) -> [StudioIconPreset] {
        switch theme.id {
        // ===== 1. DỊCH VỤ PRO (100% Synced with AppTemplateBuilder) =====
        case "service_pro":
            return [
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("plus.circle.fill", "Tạo Đơn", .social, .accent),
                StudioIconPreset("list.bullet.rectangle.fill", "Đơn Hàng", .service, .cyan),
                StudioIconPreset("wallet.pass.fill", "Nạp Tiền", .service, .green),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("bolt.fill", "Tốc Độ Nhanh", .status, .amber),
                StudioIconPreset("sparkles", "Dịch Vụ VIP", .service, .accent),
                StudioIconPreset("hand.thumbsup.fill", "Tăng Like", .life, .accent),
                StudioIconPreset("person.2.fill", "Tăng Follow", .social, .cyan),
                StudioIconPreset("eye.fill", "Tăng View / Ẩn Số", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("paperplane.fill", "Telegram", .social, .cyan),
                StudioIconPreset("heart.fill", "Thả Tim", .social, .red),
                StudioIconPreset("play.circle.fill", "Video / TikTok", .status, .accent),
                StudioIconPreset("link", "Link Mục Tiêu", .finance, .cyan),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("server.rack", "Chọn Server", .admin, .accent),
                StudioIconPreset("qrcode.viewfinder", "Quét QR Nạp", .service, .accent),
                StudioIconPreset("creditcard.fill", "Chuyển Khoản", .service, .accent),
                StudioIconPreset("arrow.triangle.2.circlepath", "Đang Chạy", .status, .cyan, .spin),
                StudioIconPreset("checkmark.seal.fill", "Hoàn Thành", .status, .green),
                StudioIconPreset("pause.circle.fill", "Tạm Dừng", .status, .amber),
                StudioIconPreset("xmark.circle.fill", "Hủy / Đóng", .status, .red),
                StudioIconPreset("shield.fill", "Bảo Hành", .status, .green),
                StudioIconPreset("crown.fill", "Hạng VIP", .life, .amber),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .cyan),
                StudioIconPreset("slider.horizontal.3", "Bộ Lọc", .nav, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Chi Tiết", .nav, .neutral),
                StudioIconPreset("circle.fill", "Online", .status, .green, .pulse),
                StudioIconPreset("terminal.fill", "Nhật Ký Live", .admin, .green),
                StudioIconPreset("key.fill", "API Key", .finance, .amber),
                StudioIconPreset("tag.fill", "Bảng Giá", .service, .amber),
                StudioIconPreset("bag.fill", "Shopee", .service, .amber),
                StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("tv.fill", "Mắt Live", .social, .red),
                StudioIconPreset("play.rectangle.fill", "YouTube", .service, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Báo Lỗi", .status, .amber),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red)
            ]

        // ===== 2. VÍ MOMO (100% Full Real MoMo Icons — Every Screen & Sheet!) =====
        case "momo_pink":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .accent),
                StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .accent),
                StudioIconPreset("qrcode", "Nhận Tiền / QR", .service, .accent),
                StudioIconPreset("qrcode.viewfinder", "Quét Mã QR", .service, .accent),
                StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .accent),
                StudioIconPreset("building.columns.fill", "Ngân Hàng", .finance, .accent),
                StudioIconPreset("bolt.fill", "Hóa Đơn Điện", .status, .amber),
                StudioIconPreset("drop.fill", "Hóa Đơn Nước", .service, .cyan),
                StudioIconPreset("iphone", "Nạp Điện Thoại", .service, .accent),
                StudioIconPreset("wifi", "Data / Internet", .status, .green),
                StudioIconPreset("tv.fill", "Truyền Hình", .social, .accent),
                StudioIconPreset("wallet.pass.fill", "Ví Trả Sau", .service, .purple),
                StudioIconPreset("heart.circle.fill", "Túi Thần Tài", .service, .red),
                StudioIconPreset("sparkles", "Heo Đất / Tích Lũy", .service, .amber),
                StudioIconPreset("ticket.fill", "Vé Phim / Quà", .service, .amber),
                StudioIconPreset("film.fill", "Rạp Phim", .service, .accent),
                StudioIconPreset("airplane", "Du Lịch / Bay", .service, .cyan),
                StudioIconPreset("banknote.fill", "Thanh Toán Vay", .service, .green),
                StudioIconPreset("ellipsis.circle.fill", "Xem Thêm", .nav, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("gift.fill", "Ưu Đãi", .service, .amber),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử GD", .admin, .neutral),
                StudioIconPreset("person.fill", "Tôi", .social, .neutral),
                StudioIconPreset("creditcard.fill", "Nguồn Tiền", .service, .accent),
                StudioIconPreset("checkmark.shield.fill", "Đang Bảo Vệ", .status, .green),
                StudioIconPreset("checkmark.seal.fill", "Thành Công", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn / Liên Kết", .status, .green),
                StudioIconPreset("circle", "Ô Chọn Trống", .outline, .neutral),
                StudioIconPreset("arrow.triangle.2.circlepath", "Đang Xử Lý", .status, .amber, .spin),
                StudioIconPreset("lock.fill", "Mã PIN / OTP", .status, .accent),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("flashlight.off.fill", "Đèn Flash", .nav, .neutral),
                StudioIconPreset("flashlight.on.fill", "Bật Flash", .nav, .amber),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("photo.fill", "Ảnh QR", .nav, .accent),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("star.fill", "Hạng Vàng / Sao", .service, .amber),
                StudioIconPreset("crown.fill", "Thành Viên VIP", .life, .amber),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark.circle.fill", "Đóng Tròn", .status, .neutral)
            ]

        // ===== 3. GRAB XANH (100% Synced with Real Grab Structure) =====
        case "super_green":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Điểm Đến", .social, .neutral),
                StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
                StudioIconPreset("car.fill", "Ô Tô", .service, .green),
                StudioIconPreset("bicycle", "Xe Máy", .service, .green),
                StudioIconPreset("fork.knife", "Đồ Ăn", .service, .amber),
                StudioIconPreset("shippingbox.fill", "Giao Hàng", .service, .green),
                StudioIconPreset("bag.fill", "Đi Chợ", .service, .green),
                StudioIconPreset("mappin.and.ellipse", "Điểm Đón / Đến", .service, .red),
                StudioIconPreset("location.fill", "Định Vị", .nav, .green),
                StudioIconPreset("location.circle.fill", "Vị Trí Hiện Tại", .nav, .green),
                StudioIconPreset("scope", "Tâm Bản Đồ", .nav, .accent),
                StudioIconPreset("map.fill", "Bản Đồ", .nav, .green),
                StudioIconPreset("arrow.up.arrow.down", "Đổi Điểm A↔B", .nav, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ / Nhà", .social, .accent),
                StudioIconPreset("building.2.fill", "Công Ty", .service, .neutral),
                StudioIconPreset("list.bullet.rectangle.fill", "Hoạt Động", .service, .neutral),
                StudioIconPreset("wallet.pass.fill", "Thanh Toán / Ví", .service, .accent),
                StudioIconPreset("banknote.fill", "Tiền Mặt", .service, .green),
                StudioIconPreset("creditcard.fill", "Thẻ", .service, .accent),
                StudioIconPreset("tag.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("ticket.fill", "Khuyến Mãi", .service, .amber),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("phone.fill", "Gọi Tài Xế", .service, .green),
                StudioIconPreset("bubble.left.fill", "Nhắn Tin", .social, .accent),
                StudioIconPreset("shield.fill", "An Toàn", .status, .cyan),
                StudioIconPreset("clock.fill", "Lịch Sử", .status, .neutral),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("circle", "Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("heart", "Yêu Thích", .outline, .neutral),
                StudioIconPreset("heart.fill", "Đã Thích", .social, .red),
                StudioIconPreset("ellipsis.circle.fill", "Tất Cả", .nav, .neutral),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("cart.fill", "Giỏ Đồ Ăn", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .green),
                StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .accent),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("crown.fill", "Hạng Bạch Kim", .life, .amber),
                StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark.circle.fill", "Hủy Chuyến", .status, .red)
            ]

        // ===== 4. SHOPEE CAM (100% Synced with Real Shopee Structure) =====
        case "ecom_orange":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("camera.fill", "Tìm Bằng Ảnh", .social, .neutral),
                StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .accent),
                StudioIconPreset("bubble.right.fill", "Chat Ngay", .social, .accent),
                StudioIconPreset("qrcode.viewfinder", "Quét Mã", .service, .accent),
                StudioIconPreset("wallet.pass.fill", "ShopeePay", .service, .accent),
                StudioIconPreset("ticket.fill", "Voucher", .service, .amber),
                StudioIconPreset("box.truck.fill", "Freeship / Giao", .service, .green),
                StudioIconPreset("bolt.fill", "Flash Sale", .status, .amber),
                StudioIconPreset("flame.fill", "Bán Chạy", .service, .red),
                StudioIconPreset("storefront.fill", "Shopee Mall", .service, .red),
                StudioIconPreset("video.fill", "Shopee Live", .social, .red),
                StudioIconPreset("play.rectangle.fill", "Shopee Video", .service, .accent),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("bell.fill", "Thông Báo", .status, .amber),
                StudioIconPreset("person.fill", "Tôi", .social, .neutral),
                StudioIconPreset("heart", "Yêu Thích Rỗng", .outline, .neutral),
                StudioIconPreset("heart.fill", "Đã Yêu Thích", .social, .red),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("mappin.and.ellipse", "Địa Chỉ Nhận", .service, .red),
                StudioIconPreset("shippingbox.fill", "Chờ Lấy Hàng", .service, .amber),
                StudioIconPreset("doc.text.fill", "Chờ Xác Nhận", .service, .neutral),
                StudioIconPreset("checkmark.seal.fill", "Chính Hãng", .status, .green),
                StudioIconPreset("square", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.square.fill", "Đã Chọn", .outline, .accent),
                StudioIconPreset("circle", "Chưa Tích", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Tích", .status, .accent),
                StudioIconPreset("banknote.fill", "Tiền Mặt COD", .service, .green),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Xem Thêm", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("sparkles", "Shopee Xu", .service, .amber),
                StudioIconPreset("bag.fill", "Túi Mua Live", .service, .accent),
                StudioIconPreset("gift.fill", "Săn Sale / Quà", .service, .red),
                StudioIconPreset("iphone", "Nạp Thẻ & DV", .service, .green),
                StudioIconPreset("headphones", "Trợ Giúp", .service, .accent),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép Link", .admin, .neutral),
                StudioIconPreset("crown.fill", "Thành Viên VIP", .life, .amber),
                StudioIconPreset("tv.fill", "Shopee Live", .social, .red),
                StudioIconPreset("paperplane.fill", "Gửi Tin", .social, .accent),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark.circle.fill", "Hủy", .status, .red)
            ]

        // ===== 5. LAZADA SÀN (100% Synced with Real Lazada Structure) =====
        case "lazada_blue":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("camera.fill", "Tìm Bằng Ảnh", .social, .neutral),
                StudioIconPreset("qrcode.viewfinder", "Quét Mã", .service, .accent),
                StudioIconPreset("bubble.right.fill", "Tin Nhắn", .social, .accent),
                StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .accent),
                StudioIconPreset("storefront.fill", "LazMall", .service, .red),
                StudioIconPreset("bolt.fill", "LazFlash", .status, .amber),
                StudioIconPreset("ticket.fill", "Voucher Max", .service, .red),
                StudioIconPreset("sparkles", "LazXu", .service, .amber),
                StudioIconPreset("video.fill", "LazLive", .social, .red),
                StudioIconPreset("bag.fill", "LazChoice", .service, .accent),
                StudioIconPreset("box.truck.fill", "Freeship Max", .service, .green),
                StudioIconPreset("wallet.pass.fill", "Ví Lazada", .service, .accent),
                StudioIconPreset("iphone", "Nạp Thẻ", .service, .green),
                StudioIconPreset("gift.fill", "Quà Tặng", .service, .red),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("heart", "Yêu Thích", .outline, .neutral),
                StudioIconPreset("heart.fill", "Đã Thích", .social, .red),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("mappin.and.ellipse", "Địa Chỉ", .service, .red),
                StudioIconPreset("shippingbox.fill", "Chờ Giao", .service, .amber),
                StudioIconPreset("doc.text.fill", "Chờ Thanh Toán", .service, .neutral),
                StudioIconPreset("checkmark.seal.fill", "Chính Hãng", .status, .green),
                StudioIconPreset("square", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.square.fill", "Đã Chọn", .outline, .accent),
                StudioIconPreset("circle", "Chưa Tích", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Tích", .status, .accent),
                StudioIconPreset("banknote.fill", "Tiền Mặt COD", .service, .green),
                StudioIconPreset("headphones", "Trợ Giúp", .service, .accent),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("paperplane.fill", "Gửi Bạn Bè", .social, .cyan),
                StudioIconPreset("calendar", "Điểm Danh", .life, .amber),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Xem Thêm", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark.circle.fill", "Hủy", .status, .red)
            ]

        // ===== 6. TIKI XANH (100% Synced with Real Tiki & TikiNOW Structure) =====
        case "tiki_sky":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .accent),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("square.grid.2x2.fill", "Danh Mục", .nav, .accent),
                StudioIconPreset("bolt.fill", "TikiNOW 2H", .status, .green),
                StudioIconPreset("bubble.right.fill", "Trò Chuyện", .social, .accent),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("book.fill", "Nhà Sách Tiki", .life, .accent),
                StudioIconPreset("storefront.fill", "Tiki Trading", .service, .accent),
                StudioIconPreset("sparkles", "Astra Rewards", .service, .amber),
                StudioIconPreset("bag.fill", "TikiNGON", .service, .green),
                StudioIconPreset("ticket.fill", "Mã Giảm Giá", .service, .amber),
                StudioIconPreset("iphone", "Điện Tử", .service, .accent),
                StudioIconPreset("box.truck.fill", "Giao 2H", .service, .green),
                StudioIconPreset("gift.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("mappin.and.ellipse", "Địa Chỉ Giao", .service, .red),
                StudioIconPreset("heart", "Yêu Thích", .outline, .neutral),
                StudioIconPreset("heart.fill", "Đã Thích", .social, .red),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("shippingbox.fill", "Chờ Lấy Hàng", .service, .amber),
                StudioIconPreset("doc.text.fill", "Chờ Xác Nhận", .service, .neutral),
                StudioIconPreset("checkmark.seal.fill", "Chính Hãng", .status, .green),
                StudioIconPreset("square", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.square.fill", "Đã Chọn", .outline, .accent),
                StudioIconPreset("circle", "Chưa Tích", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Tích", .status, .accent),
                StudioIconPreset("wallet.pass.fill", "TikiPay", .service, .accent),
                StudioIconPreset("banknote.fill", "Tiền Mặt COD", .service, .green),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
                StudioIconPreset("crown.fill", "TikiNOW VIP", .life, .amber),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Xem Thêm", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        // ===== 7. ZALOPAY (100% Synced with Real ZaloPay Structure) =====
        case "zalopay_blue":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("headphones", "Hỗ Trợ", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .accent),
                StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .accent),
                StudioIconPreset("qrcode", "Nhận Tiền QR", .service, .accent),
                StudioIconPreset("qrcode.viewfinder", "Quét QR Đa Năng", .service, .accent),
                StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .accent),
                StudioIconPreset("building.columns.fill", "Chuyển Ngân Hàng", .finance, .accent),
                StudioIconPreset("bolt.fill", "Hóa Đơn Điện", .status, .amber),
                StudioIconPreset("drop.fill", "Hóa Đơn Nước", .service, .cyan),
                StudioIconPreset("iphone", "Nạp ĐT", .service, .accent),
                StudioIconPreset("wifi", "Data 4G", .status, .green),
                StudioIconPreset("heart.circle.fill", "Số Dư Sinh Lời", .service, .green),
                StudioIconPreset("sparkles", "Tài Khoản Tích Lũy", .service, .amber),
                StudioIconPreset("banknote.fill", "Trả Góp", .service, .green),
                StudioIconPreset("ticket.fill", "Vé Phim", .service, .amber),
                StudioIconPreset("airplane", "Du Lịch", .service, .cyan),
                StudioIconPreset("gift.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("ellipsis.circle.fill", "Tất Cả", .nav, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử", .admin, .neutral),
                StudioIconPreset("person.fill", "Cá Nhân", .social, .neutral),
                StudioIconPreset("creditcard.fill", "Nguồn Tiền", .service, .accent),
                StudioIconPreset("checkmark.shield.fill", "An Toàn", .status, .green),
                StudioIconPreset("checkmark.seal.fill", "Thành Công", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Ô Chọn", .outline, .neutral),
                StudioIconPreset("lock.fill", "Mã PIN / OTP", .status, .accent),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("flashlight.off.fill", "Đèn Flash", .nav, .neutral),
                StudioIconPreset("flashlight.on.fill", "Bật Flash", .nav, .amber),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("photo.fill", "Ảnh QR", .nav, .accent),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("wallet.pass.fill", "Ví ZaloPay", .service, .accent),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        // ===== 8. VNPAY QR (100% Synced with Real Ví VNPAY Structure) =====
        case "vnpay_qr":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("qrcode.viewfinder", "VNPAY-QR", .service, .accent),
                StudioIconPreset("qrcode", "Mã QR Nhận Tiền", .service, .accent),
                StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .accent),
                StudioIconPreset("arrow.down.circle.fill", "Nạp Ví", .service, .green),
                StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .amber),
                StudioIconPreset("car.fill", "VNPAY Taxi", .service, .accent),
                StudioIconPreset("airplane", "Vé Máy Bay", .service, .cyan),
                StudioIconPreset("building.2.fill", "Khách Sạn", .service, .accent),
                StudioIconPreset("ticket.fill", "Vé Xem Phim", .service, .red),
                StudioIconPreset("bag.fill", "VnShop", .service, .red),
                StudioIconPreset("cart.fill", "Mua sắm VnShop", .service, .accent),
                StudioIconPreset("film.fill", "Vé xem phim", .service, .accent),
                StudioIconPreset("envelope.fill", "Thông báo", .life, .accent),
                StudioIconPreset("person.fill", "Tài khoản", .social, .neutral),
                StudioIconPreset("sparkles", "Điểm danh / Xu", .service, .amber),
                StudioIconPreset("banknote.fill", "Vay nhanh", .service, .green),
                StudioIconPreset("wifi", "Data 4G/5G", .status, .green),
                StudioIconPreset("star.fill", "Đánh giá", .service, .amber),
                StudioIconPreset("bolt.fill", "Hóa Đơn", .status, .amber),
                StudioIconPreset("iphone", "Nạp ĐT", .service, .accent),
                StudioIconPreset("shippingbox.fill", "Giao Hàng", .service, .green),
                StudioIconPreset("figure.run", "Thể Thao", .life, .green),
                StudioIconPreset("ellipsis.circle.fill", "Xem Thêm", .nav, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("gift.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử", .admin, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("creditcard.fill", "Ngân Hàng", .service, .accent),
                StudioIconPreset("building.columns.fill", "Tài Khoản NH", .finance, .accent),
                StudioIconPreset("wallet.pass.fill", "Ví VNPAY", .service, .accent),
                StudioIconPreset("checkmark.shield.fill", "Soft OTP", .status, .green),
                StudioIconPreset("checkmark.seal.fill", "eKYC / Thành Công", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Ô Chọn", .outline, .neutral),
                StudioIconPreset("lock.fill", "Soft OTP / PIN", .status, .accent),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("flashlight.off.fill", "Đèn Flash", .nav, .neutral),
                StudioIconPreset("flashlight.on.fill", "Bật Flash", .nav, .amber),
                StudioIconPreset("photo.fill", "Ảnh QR", .nav, .accent),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("scope", "Định Vị GPS", .nav, .accent),
                StudioIconPreset("shield.fill", "An Toàn", .status, .cyan),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        // ===== 9-13. NGÂN HÀNG SỐ 1-1 (VIP · TCB · MB · TPB · VCB) =====
        case "bank_vip", "techcombank", "mb_royal", "tpbank_purple", "vcb_emerald":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("headphones", "Hỗ Trợ / RM 24/7", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền 24/7", .service, .accent),
                StudioIconPreset("qrcode.viewfinder", "Quét VietQR", .service, .accent),
                StudioIconPreset("qrcode", "QR Của Tôi", .service, .accent),
                StudioIconPreset("creditcard.fill", "Quản Lý Thẻ", .service, .accent),
                StudioIconPreset("building.columns.fill", "Tài Khoản / NH", .finance, .accent),
                StudioIconPreset("banknote.fill", "Tiết Kiệm / Rút Tiền", .service, .green),
                StudioIconPreset("chart.line.uptrend.xyaxis", "Sinh Lời / Đầu Tư", .finance, .green),
                StudioIconPreset("dollarsign.circle.fill", "Ngoại Tệ FX", .finance, .amber),
                StudioIconPreset("globe", "Chuyển Tiền QT", .finance, .cyan),
                StudioIconPreset("crown.fill", "Hạng Priority / VIP", .life, .amber),
                StudioIconPreset("sparkles", "Rewards / Điểm Thưởng", .service, .amber),
                StudioIconPreset("bolt.fill", "Hóa Đơn Điện", .status, .amber),
                StudioIconPreset("drop.fill", "Hóa Đơn Nước", .service, .cyan),
                StudioIconPreset("iphone", "Nạp ĐT", .service, .accent),
                StudioIconPreset("wifi", "Internet / 4G", .status, .green),
                StudioIconPreset("airplane", "Vé Máy Bay / Phòng Chờ", .service, .cyan),
                StudioIconPreset("car.fill", "Đặt Taxi", .service, .green),
                StudioIconPreset("gift.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("ticket.fill", "Voucher / Quà", .service, .amber),
                StudioIconPreset("bubble.right.fill", "ChatPay / Nhắn Tin", .social, .accent),
                StudioIconPreset("paperplane.fill", "Gửi Ngay", .social, .accent),
                StudioIconPreset("map.fill", "LiveBank / Chi Nhánh", .nav, .accent),
                StudioIconPreset("scope", "Tâm Bản Đồ", .nav, .accent),
                StudioIconPreset("mappin.and.ellipse", "Vị Trí ATM / LiveBank", .service, .red),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("square.grid.2x2.fill", "Khám Phá / Tiện Ích", .nav, .accent),
                StudioIconPreset("clock.arrow.circlepath", "Sao Kê / Lịch Sử", .admin, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("person.fill", "Cá Nhân", .social, .neutral),
                StudioIconPreset("ellipsis.circle.fill", "Xem Thêm", .nav, .neutral),
                StudioIconPreset("lock.fill", "Khóa Thẻ / Smart OTP", .status, .accent),
                StudioIconPreset("checkmark.shield.fill", "Bảo Mật / Smart OTP", .status, .green),
                StudioIconPreset("checkmark.seal.fill", "Thành Công / eKYC", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Ô Chọn", .outline, .neutral),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("flashlight.off.fill", "Đèn Flash", .nav, .neutral),
                StudioIconPreset("flashlight.on.fill", "Bật Flash", .nav, .amber),
                StudioIconPreset("photo.fill", "Ảnh QR", .nav, .accent),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép STK", .admin, .neutral),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("phone.fill", "Gọi RM / Hotline", .service, .green),
                StudioIconPreset("shield.fill", "Bảo Hiểm / An Toàn", .status, .cyan),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        // ===== 14. STRIPE BILLING (SaaS Payment Dashboard 1-1) =====
        case "stripe_clean":
            return [
                StudioIconPreset("house.fill", "Home", .social, .accent),
                StudioIconPreset("dollarsign.circle.fill", "Payments", .finance, .green),
                StudioIconPreset("person.2.fill", "Customers", .social, .accent),
                StudioIconPreset("gearshape.fill", "Settings", .admin, .neutral),
                StudioIconPreset("magnifyingglass", "Search", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Alerts", .status, .red),
                StudioIconPreset("eye.fill", "Show Balance", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Hide Balance", .status, .neutral),
                StudioIconPreset("link", "Payment Link", .finance, .accent),
                StudioIconPreset("doc.text.fill", "Invoice", .service, .accent),
                StudioIconPreset("building.columns.fill", "Payout Bank", .finance, .green),
                StudioIconPreset("arrow.counterclockwise", "Refund", .nav, .red),
                StudioIconPreset("creditcard.fill", "Card", .service, .accent),
                StudioIconPreset("chart.line.uptrend.xyaxis", "MRR Growth", .finance, .green),
                StudioIconPreset("checkmark.seal.fill", "Succeeded", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Active", .status, .green),
                StudioIconPreset("circle", "Option", .outline, .neutral),
                StudioIconPreset("clock.fill", "Pending", .status, .amber),
                StudioIconPreset("exclamationmark.triangle.fill", "Past Due", .status, .red),
                StudioIconPreset("key.fill", "API Keys", .finance, .amber),
                StudioIconPreset("terminal.fill", "Webhook Logs", .admin, .green),
                StudioIconPreset("network", "Webhooks", .admin, .cyan),
                StudioIconPreset("doc.on.doc.fill", "Copy", .admin, .neutral),
                StudioIconPreset("slider.horizontal.3", "Filter", .nav, .accent),
                StudioIconPreset("checkmark.shield.fill", "Radar Safe", .status, .green),
                StudioIconPreset("arrow.up.right", "Payout Out", .nav, .accent),
                StudioIconPreset("arrow.down.left", "Charge In", .nav, .green),
                StudioIconPreset("plus.circle.fill", "Create", .social, .accent),
                StudioIconPreset("chevron.left", "Back", .nav, .neutral),
                StudioIconPreset("chevron.right", "Detail", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Close ×", .nav, .neutral)
            ]

        // ===== 15. BE VÀNG ĐEN (Siêu App Be & Ví Cake 1-1) =====
        case "be_yellow":
            return [
                StudioIconPreset("magnifyingglass", "Tìm Điểm Đến", .social, .neutral),
                StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
                StudioIconPreset("bicycle", "beBike", .service, .accent),
                StudioIconPreset("car.fill", "beCar", .service, .accent),
                StudioIconPreset("fork.knife", "beFood", .service, .amber),
                StudioIconPreset("shippingbox.fill", "beDelivery", .service, .cyan),
                StudioIconPreset("airplane", "Vé Máy Bay", .service, .cyan),
                StudioIconPreset("wallet.pass.fill", "Ví Cake", .service, .accent),
                StudioIconPreset("crown.fill", "Gói beVIP", .life, .amber),
                StudioIconPreset("tag.fill", "Ưu Đãi", .service, .red),
                StudioIconPreset("ticket.fill", "Voucher", .service, .amber),
                StudioIconPreset("ellipsis.circle.fill", "Tất Cả", .nav, .neutral),
                StudioIconPreset("mappin.and.ellipse", "Điểm Đón / Đến", .service, .red),
                StudioIconPreset("scope", "Tâm Bản Đồ", .nav, .accent),
                StudioIconPreset("map.fill", "Bản Đồ", .nav, .accent),
                StudioIconPreset("arrow.up.arrow.down", "Đổi Điểm", .nav, .neutral),
                StudioIconPreset("house.fill", "Trang Chủ / Nhà", .social, .accent),
                StudioIconPreset("building.2.fill", "Công Ty", .service, .neutral),
                StudioIconPreset("list.bullet.rectangle.fill", "Hoạt Động", .service, .neutral),
                StudioIconPreset("banknote.fill", "Tiền Mặt", .service, .green),
                StudioIconPreset("creditcard.fill", "Thẻ", .service, .accent),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("phone.fill", "Gọi Tài Xế", .service, .green),
                StudioIconPreset("bubble.left.fill", "Nhắn Tin", .social, .accent),
                StudioIconPreset("shield.fill", "An Toàn", .status, .cyan),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .accent),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("arrow.up.right", "Tiền Ra", .nav, .red),
                StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green),
                StudioIconPreset("circle", "Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Lỗi", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        case "tiktok_live", "telegram_night", "discord_dark", "spotify_dark", "netflix_cine", "youtube_dark", "instagram_rose", "facebook_blue", "threads_x", "zalo_clean", "whatsapp_dark", "pinterest_red", "reddit_orange", "apple_music", "twitch_purple":
            return [
                StudioIconPreset("airplayvideo", "Cast / TV", .social, .neutral),
                StudioIconPreset("shuffle", "Trộn Bài", .social, .green),
                StudioIconPreset("repeat", "Lặp Lại", .social, .accent),
                StudioIconPreset("gobackward.10", "Lùi 10s", .social, .neutral),
                StudioIconPreset("goforward.10", "Tới 10s", .social, .neutral),
                StudioIconPreset("captions.bubble.fill", "Phụ Đề", .social, .neutral),
                StudioIconPreset("square.and.pencil", "Soạn Tin", .social, .accent),
                StudioIconPreset("number", "Kênh #", .social, .muted),
                StudioIconPreset("megaphone.fill", "Channel", .social, .cyan),
                StudioIconPreset("waveform", "Voice / Sóng", .social, .green),
                StudioIconPreset("hifispeaker.fill", "Thiết Bị", .social, .green),
                StudioIconPreset("play.fill", "Phát", .social, .neutral),
                StudioIconPreset("pause.fill", "Tạm Dừng", .social, .neutral),
                StudioIconPreset("play.circle.fill", "Phát Tròn", .status, .accent),
                StudioIconPreset("pause.circle.fill", "Dừng Tròn", .status, .accent),
                StudioIconPreset("forward.fill", "Bài Sau", .social, .neutral),
                StudioIconPreset("backward.fill", "Bài Trước", .social, .neutral),
                StudioIconPreset("play.rectangle.fill", "Shorts / Video", .service, .red),
                StudioIconPreset("film.fill", "Phim Ảnh", .service, .red),
                StudioIconPreset("music.note.list", "Playlist / Queue", .social, .accent),
                StudioIconPreset("bubble.right.fill", "Hộp Thư / DM", .social, .accent),
                StudioIconPreset("paperplane.fill", "Gửi Tin", .social, .accent),
                StudioIconPreset("paperclip", "Đính Kèm", .nav, .neutral),
                StudioIconPreset("phone.fill", "Gọi Thoại", .service, .green),
                StudioIconPreset("video.fill", "Gọi Video", .social, .accent),
                StudioIconPreset("speaker.wave.2.fill", "Loa Ngoài", .social, .neutral),
                StudioIconPreset("speaker.slash.fill", "Tắt Loa", .nav, .red),
                StudioIconPreset("mic.slash.fill", "Tắt Mic", .nav, .red),
                StudioIconPreset("headphones", "Deafen / Tai Nghe", .service, .accent),
                StudioIconPreset("person.fill", "Hồ Sơ", .social, .neutral),
                StudioIconPreset("person.2.fill", "Bạn Bè / Thành Viên", .social, .accent),
                StudioIconPreset("bell.fill", "Thông Báo", .status, .amber),
                StudioIconPreset("bell.badge.fill", "Tin Mới", .status, .red),
                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("arrow.down.circle.fill", "Tải Về", .service, .green),
                StudioIconPreset("hand.thumbsup", "Like Rỗng", .outline, .neutral),
                StudioIconPreset("hand.thumbsup.fill", "Đã Like", .life, .accent),
                StudioIconPreset("star.fill", "Sao / Premium", .service, .amber),
                StudioIconPreset("crown.fill", "Nitro / VIP", .life, .amber),
                StudioIconPreset("sparkles", "Hiệu Ứng", .service, .accent),
                StudioIconPreset("flame.fill", "Mới & Hot", .social, .red),
                StudioIconPreset("pin.fill", "Ghim", .life, .accent),
                StudioIconPreset("plus", "Tạo +", .nav, .accent),
                StudioIconPreset("plus.circle.fill", "Thêm Mới", .social, .accent),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Ô Trống", .outline, .neutral),
                StudioIconPreset("circle.fill", "Online", .status, .green, .pulse),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("lock.fill", "Bảo Mật", .status, .cyan),
                StudioIconPreset("folder.fill", "Thư Mục / Kho", .admin, .accent),
                StudioIconPreset("ellipsis", "Thêm ⋯", .nav, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark.circle.fill", "Đóng / Rời", .status, .red),
                StudioIconPreset("link", "Sao Chép Link", .finance, .cyan),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo", .status, .amber),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử Xem", .admin, .neutral),
                StudioIconPreset("star", "Yêu Thích Rỗng", .outline, .neutral),
                StudioIconPreset("camera.fill", "Camera / Story", .social, .accent),
                StudioIconPreset("photo.fill", "Ảnh / Thư Viện", .social, .green),
                StudioIconPreset("heart", "Thả Tim Rỗng", .outline, .neutral),
                StudioIconPreset("heart.fill", "Đã Thả Tim", .social, .red),
                StudioIconPreset("bookmark", "Lưu Rỗng", .outline, .neutral),
                StudioIconPreset("bookmark.fill", "Đã Lưu", .life, .amber),
                StudioIconPreset("arrow.2.squarepath", "Đăng Lại / Repost", .finance, .green),
                StudioIconPreset("arrow.up", "Upvote", .nav, .accent),
                StudioIconPreset("arrow.down", "Downvote", .nav, .muted),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("bag.fill", "Marketplace / Shop", .service, .accent),
                StudioIconPreset("icloud.fill", "Cloud Của Tôi", .admin, .cyan),
                StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
                StudioIconPreset("gift.fill", "Tặng Quà / Bits", .service, .amber),
                StudioIconPreset("tv.fill", "Watch / LIVE", .social, .red),
                StudioIconPreset("square.grid.2x2.fill", "Khám Phá / Lưới", .nav, .accent),
                StudioIconPreset("globe", "Bảng Tin / Global", .finance, .cyan),
                StudioIconPreset("mic.fill", "Ghi Âm", .social, .accent),
                StudioIconPreset("face.smiling.fill", "Sticker / Emote", .social, .amber),
                StudioIconPreset("person.3.fill", "Cộng Đồng / Nhóm", .social, .accent),
                StudioIconPreset("music.note", "Âm Nhạc", .social, .accent),
                StudioIconPreset("dot.radiowaves.left.and.right", "Radio / Live", .status, .red),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
                StudioIconPreset("chevron.down", "Thu Gọn", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("heart", "Tim Rỗng", .outline, .neutral),
                StudioIconPreset("heart.fill", "Tim Đỏ", .social, .red),
                StudioIconPreset("hand.thumbsdown", "Like Ngược Rỗng", .outline, .neutral),
                StudioIconPreset("hand.thumbsdown.fill", "Like Ngược Đặc", .outline, .neutral),
                StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral),
                StudioIconPreset("bookmark", "Lưu Rỗng", .outline, .neutral),
                StudioIconPreset("bookmark.fill", "Đã Lưu", .social, .amber),
                StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral),
                StudioIconPreset("music.note", "Đĩa Nhạc", .social, .cyan),
                StudioIconPreset("plus.app.fill", "Nút Đăng +", .social, .accent),
                StudioIconPreset("tv.fill", "LIVE", .social, .red),
                StudioIconPreset("checkmark.seal.fill", "Tích Xanh", .status, .cyan),
                StudioIconPreset("house.fill", "Trang Chủ", .social, .neutral),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("arrow.up.right", "Xu Hướng ↗", .nav, .accent),
                StudioIconPreset("line.3.horizontal.decrease", "Lọc ≡", .nav, .neutral),
                StudioIconPreset("chevron.down", "Xổ Nhánh ⌄", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("photo.fill", "Ảnh Bình Luận", .nav, .neutral),
                StudioIconPreset("face.smiling", "Sticker", .nav, .neutral),
                StudioIconPreset("mic.fill", "Micro", .social, .neutral),
                StudioIconPreset("gift.fill", "Tặng Quà", .service, .amber)
            ]

        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db", "linear", "hacker", "crimson", "dracula", "minimal", "amoled", "titanium", "monochrome", "nord":
            return [
                StudioIconPreset("house.fill", "Tổng Quan", .social, .accent),
                StudioIconPreset("person.2.fill", "Người Online", .admin, .green),
                StudioIconPreset("person.badge.plus", "Đăng Ký Mới", .admin, .cyan),
                StudioIconPreset("person.crop.circle.badge.xmark", "Khóa User", .admin, .red),
                StudioIconPreset("person.fill", "Hồ Sơ / User", .social, .neutral),
                StudioIconPreset("waveform.path.ecg", "Lưu Lượng", .admin, .green),
                StudioIconPreset("gauge.medium", "Hiệu Năng", .admin, .amber),
                StudioIconPreset("chart.line.uptrend.xyaxis", "Thống Kê", .finance, .green),
                StudioIconPreset("chart.bar.fill", "Biểu Đồ", .finance, .accent),
                StudioIconPreset("cpu.fill", "CPU / Node", .finance, .accent),
                StudioIconPreset("memorychip.fill", "RAM / Chip", .admin, .amber),
                StudioIconPreset("externaldrive.fill", "Ổ Cứng", .admin, .cyan),
                StudioIconPreset("dot.radiowaves.left.and.right", "Realtime", .admin, .green, .pulse),
                StudioIconPreset("globe", "Domain / DNS", .admin, .cyan),
                StudioIconPreset("tablecells.fill", "Bảng DB", .admin, .green),
                StudioIconPreset("key.fill", "API Key", .finance, .amber),
                StudioIconPreset("arrow.triangle.branch", "Git Branch", .admin, .cyan),
                StudioIconPreset("arrow.triangle.pull", "Pull Request", .admin, .accent),
                StudioIconPreset("bubble.left.fill", "Discussions", .social, .purple),
                StudioIconPreset("doc.text.fill", "Tệp Mã", .service, .neutral),
                StudioIconPreset("folder.fill", "Thư Mục", .admin, .amber),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("plus.circle.fill", "Tạo Mới", .social, .accent),
                StudioIconPreset("play.circle.fill", "Chạy Lệnh", .status, .green),
                StudioIconPreset("play.fill", "Run", .social, .green),
                StudioIconPreset("puzzlepiece.extension.fill", "Extensions", .admin, .accent),
                StudioIconPreset("ladybug.fill", "Bug / Issue", .admin, .red),
                StudioIconPreset("checklist", "Issues / Task", .life, .accent),
                StudioIconPreset("tray.full.fill", "Inbox", .admin, .cyan),
                StudioIconPreset("star", "Star Rỗng", .outline, .neutral),
                StudioIconPreset("star.fill", "Đã Star", .service, .amber),
                StudioIconPreset("crown.fill", "Cấp VIP", .life, .amber),
                StudioIconPreset("flame.fill", "Khẩn Cấp", .admin, .red),
                StudioIconPreset("bolt.fill", "Deploy / Nhanh", .status, .amber),
                StudioIconPreset("shield.fill", "Tường Lửa", .status, .green),
                StudioIconPreset("checkmark.shield.fill", "WAF / RLS", .status, .green),
                StudioIconPreset("lock.shield.fill", "Bảo Mật", .status, .red),
                StudioIconPreset("lock.open.fill", "Mở Khóa", .status, .green),
                StudioIconPreset("bell.badge.fill", "Cảnh Báo", .status, .red),
                StudioIconPreset("bell.and.waves.left.and.right.fill", "Banner Đẩy", .status, .accent),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo", .status, .amber),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red),
                StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red),
                StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber),
                StudioIconPreset("tray.fill", "Màn Trống", .status, .muted),
                StudioIconPreset("eye.fill", "Hiện Key", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Key", .status, .neutral),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red),
                StudioIconPreset("circle", "Ô Chọn", .outline, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("chevron.left.forwardslash.chevron.right", "Mã Nguồn", .admin, .accent),
                StudioIconPreset("network", "Mạng / API", .admin, .cyan),
                StudioIconPreset("trash.fill", "Xóa", .admin, .red),
                StudioIconPreset("arrow.counterclockwise", "Rollback", .nav, .amber),
                StudioIconPreset("command", "Command Palette", .admin, .cyan),
                StudioIconPreset("square.grid.2x2.fill", "Projects", .nav, .accent),
                StudioIconPreset("iphone", "Thiết Bị iPhone", .admin, .cyan),
                StudioIconPreset("ipad", "Thiết Bị iPad", .admin, .accent),
                StudioIconPreset("laptopcomputer", "Máy Tính / Web", .admin, .neutral),
                StudioIconPreset("server.rack", "Máy Chủ Server", .admin, .accent),
                StudioIconPreset("terminal.fill", "Terminal / CLI", .admin, .green),
                StudioIconPreset("cylinder.split.1x2.fill", "Database", .admin, .cyan),
                StudioIconPreset("paperplane.fill", "Phát Thông Báo", .social, .accent),
                StudioIconPreset("megaphone.fill", "Loa Toàn Server", .social, .amber),
                StudioIconPreset("envelope.fill", "Hộp Tin Nhắn", .life, .cyan),
                StudioIconPreset("wallet.pass.fill", "Nạp Tiền / Ví", .service, .green),
                StudioIconPreset("banknote.fill", "Cộng Số Dư", .service, .green),
                StudioIconPreset("link", "Kết Nối URL", .finance, .cyan),
                StudioIconPreset("wifi", "Mạng Online", .status, .green),
                StudioIconPreset("lock.fill", "Khóa / Block", .status, .red),
                StudioIconPreset("plus", "Thêm Dịch Vụ", .nav, .accent),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử", .admin, .neutral),
                StudioIconPreset("arrow.clockwise", "Test Ping", .admin, .cyan),
                StudioIconPreset("xmark.circle.fill", "Ngắt / Chặn", .status, .red),
                StudioIconPreset("power.circle.fill", "Bật/Tắt Server", .admin, .green),
                StudioIconPreset("square.stack.3d.up.fill", "Cập Nhật Nóng", .admin, .green),
                StudioIconPreset("shield.lefthalf.filled", "Hộp Thư Bảo Mật", .status, .red),
                StudioIconPreset("timer", "Hẹn Giờ Bảo Trì", .life, .amber),
                StudioIconPreset("play.circle.fill", "Mở ONLINE", .status, .green),
                StudioIconPreset("hammer.fill", "Đúc IPA", .admin, .cyan),
                StudioIconPreset("server.rack", "Server", .admin, .neutral),
                StudioIconPreset("cloud.fill", "Render", .admin, .cyan),
                StudioIconPreset("cylinder.split.1x2.fill", "Neon DB", .admin, .green),
                StudioIconPreset("folder.fill", "Kho Tệp", .admin, .neutral),
                StudioIconPreset("xmark.circle.fill", "Hủy Cloud", .status, .red),
                StudioIconPreset("checkmark.seal.fill", "Gói Sẵn Sàng", .status, .green),
                StudioIconPreset("stop.fill", "Dừng Theo Dõi", .status, .amber),
                StudioIconPreset("arrow.triangle.2.circlepath", "Đang Build", .status, .cyan, .spin),
                StudioIconPreset("circle.fill", "Online", .status, .green, .pulse),
                StudioIconPreset("lock.fill", "Kho Riêng Tư", .status, .cyan),
                StudioIconPreset("arrow.clockwise", "Làm Mới", .admin, .cyan),
                StudioIconPreset("arrow.down.doc.fill", "Tải Log", .admin, .amber),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử", .admin, .neutral),
                StudioIconPreset("person.3.fill", "Tài Khoản", .admin, .cyan),
                StudioIconPreset("terminal.fill", "Console", .admin, .green)
            ]

        case "binance_gold", "bybit_amber", "okx_black", "tradingview", "bloomberg_pro", "metamask_fox", "trust_wallet", "phantom_sol", "tonkeeper", "coinbase_blue", "robinhood_neo", "cashapp_neon", "wise_lime", "black_card":
            return [
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("chart.line.uptrend.xyaxis", "Thị Trường / Chart", .finance, .green),
                StudioIconPreset("chart.bar.fill", "Sổ Lệnh / Vol", .finance, .accent),
                StudioIconPreset("arrow.left.arrow.right", "Giao Dịch / Trade", .finance, .accent),
                StudioIconPreset("arrow.2.squarepath", "Swap Token", .finance, .accent),
                StudioIconPreset("arrow.up.arrow.down", "Đổi Chiều", .finance, .accent),
                StudioIconPreset("arrow.up.right", "Gửi / Long", .finance, .green),
                StudioIconPreset("arrow.down.left", "Nhận / Nạp", .finance, .green),
                StudioIconPreset("arrow.down.circle.fill", "Nạp Crypto", .service, .green),
                StudioIconPreset("arrow.up.circle.fill", "Rút Crypto", .service, .amber),
                StudioIconPreset("bitcoinsign.circle.fill", "Bitcoin BTC", .finance, .amber),
                StudioIconPreset("dollarsign.circle.fill", "USDT / USD", .finance, .green),
                StudioIconPreset("wallet.pass.fill", "Tài Sản / Ví", .finance, .accent),
                StudioIconPreset("creditcard.fill", "Mua Thẻ / P2P", .finance, .accent),
                StudioIconPreset("building.columns.fill", "Ngân Hàng", .finance, .cyan),
                StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .accent),
                StudioIconPreset("qrcode", "Mã QR Nhận", .service, .cyan),
                StudioIconPreset("doc.on.doc.fill", "Sao Chép Ví", .admin, .neutral),
                StudioIconPreset("eye.fill", "Hiện Số Dư", .status, .neutral),
                StudioIconPreset("eye.slash.fill", "Ẩn Số Dư", .status, .neutral),
                StudioIconPreset("globe", "Mạng / dApp", .finance, .cyan),
                StudioIconPreset("compass.drawing", "Trình Duyệt Web3", .finance, .cyan),
                StudioIconPreset("photo.stack.fill", "Bộ Sưu Tập NFT", .finance, .purple),
                StudioIconPreset("sparkles", "Earn / Staking", .finance, .amber),
                StudioIconPreset("flame.fill", "Hot / Phái Sinh", .finance, .red),
                StudioIconPreset("bolt.fill", "Nhanh / Gas", .status, .amber),
                StudioIconPreset("gauge.medium", "Đòn Bẩy 20x", .finance, .amber),
                StudioIconPreset("waveform.path.ecg", "Biến Động Live", .finance, .green),
                StudioIconPreset("bell.badge.fill", "Cảnh Báo Giá", .status, .amber),
                StudioIconPreset("bell.fill", "Chuông Giá", .status, .amber),
                StudioIconPreset("magnifyingglass", "Tìm Coin", .social, .neutral),
                StudioIconPreset("slider.horizontal.3", "Chỉ Báo / Lọc", .finance, .neutral),
                StudioIconPreset("clock.arrow.circlepath", "Lịch Sử Lệnh", .admin, .neutral),
                StudioIconPreset("key.fill", "Seed / Private Key", .finance, .amber),
                StudioIconPreset("lock.shield.fill", "Bảo Mật Ví", .status, .green),
                StudioIconPreset("checkmark.shield.fill", "Đã Kiểm Duyệt", .status, .green),
                StudioIconPreset("checkmark.seal.fill", "Xác Nhận", .status, .green),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("circle.fill", "Mainnet Live", .status, .green, .pulse),
                StudioIconPreset("star", "Yêu Thích", .outline, .neutral),
                StudioIconPreset("star.fill", "Đã Ghim", .service, .amber),
                StudioIconPreset("person.2.fill", "Copy Trade / P2P", .social, .cyan),
                StudioIconPreset("person.fill", "Hồ Sơ", .social, .neutral),
                StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("plus.circle.fill", "Tạo Cảnh Báo", .social, .accent),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("signature", "Ký Giao Dịch", .finance, .accent),
                StudioIconPreset("cube.transparent.fill", "Blockchain", .finance, .purple),
                StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo Rủi Ro", .status, .amber),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Margin", .status, .red),
                StudioIconPreset("airplane", "Phòng Chờ VIP", .service, .cyan),
                StudioIconPreset("fork.knife", "Ẩm Thực Michelin", .service, .amber),
                StudioIconPreset("crown.fill", "Concierge VIP", .life, .amber),
                StudioIconPreset("lock.fill", "Khóa Thẻ", .status, .red),
                StudioIconPreset("faceid", "Face ID", .nav, .green),
                StudioIconPreset("paperplane.fill", "Chuyển Quốc Tế", .social, .accent),
                StudioIconPreset("tag.fill", "Boost Ưu Đãi", .service, .green)
            ]

        case "playstation", "xbox_green", "nintendo_red", "esports_rgb", "razer_toxic", "rog_crimson":
            return [
                StudioIconPreset("gamecontroller.fill", "Chơi Game", .life, .accent),
                StudioIconPreset("trophy.fill", "Cúp / Thành Tích", .life, .amber),
                StudioIconPreset("bag.fill", "Cửa Hàng Game", .service, .accent),
                StudioIconPreset("square.grid.2x2.fill", "Thư Viện Game", .nav, .cyan),
                StudioIconPreset("magnifyingglass", "Tìm Game", .social, .neutral),
                StudioIconPreset("person.2.fill", "Bạn Bè Online", .social, .green),
                StudioIconPreset("headphones", "Party Voice", .service, .cyan),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .amber),
                StudioIconPreset("play.fill", "Chơi Cloud / Remote", .social, .accent),
                StudioIconPreset("icloud.fill", "Cloud Gaming", .admin, .cyan),
                StudioIconPreset("arrow.down.circle.fill", "Tải Về Console", .service, .green),
                StudioIconPreset("flame.fill", "Hot / Sale", .social, .red),
                StudioIconPreset("crown.fill", "Plus / Pass", .life, .amber),
                StudioIconPreset("star.fill", "Đánh Giá", .service, .amber),
                StudioIconPreset("cpu.fill", "CPU / GPU", .finance, .accent),
                StudioIconPreset("gauge.medium", "FPS / Boost", .finance, .green),
                StudioIconPreset("bolt.fill", "Overclock / RGB", .status, .amber),
                StudioIconPreset("slider.horizontal.3", "Chỉnh DPI", .finance, .cyan),
                StudioIconPreset("tag.fill", "eShop Deals", .service, .red),
                StudioIconPreset("clock.arrow.circlepath", "Nhật Ký Chơi", .admin, .neutral),
                StudioIconPreset("mic.fill", "Micro Party", .social, .green),
                StudioIconPreset("mic.slash.fill", "Tắt Mic", .nav, .red),
                StudioIconPreset("circle.fill", "Online", .status, .green, .pulse),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Kết Nối", .status, .red)
            ]

        case "duolingo_fun", "notion_paper", "health_med", "kindle_sepia", "zen_paper", "milk_cream", "apple_light", "pearl_white", "sky_breeze", "pastel_peach", "pastel_lavender", "pastel_mint", "sakura_bloom":
            return [
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("book.fill", "Sách / Bài Học", .life, .accent),
                StudioIconPreset("bookmark", "Đánh Dấu Rỗng", .outline, .neutral),
                StudioIconPreset("bookmark.fill", "Đã Đánh Dấu", .life, .amber),
                StudioIconPreset("textformat.size", "Cỡ Chữ Đọc", .nav, .neutral),
                StudioIconPreset("sun.max.fill", "Độ Sáng", .life, .amber),
                StudioIconPreset("moon.fill", "Chế Độ Đêm", .life, .purple),
                StudioIconPreset("flame.fill", "Chuỗi Streak", .social, .amber),
                StudioIconPreset("heart.fill", "Tim / Nhịp Tim", .social, .red),
                StudioIconPreset("sparkles", "Today / AI / Gem", .service, .cyan),
                StudioIconPreset("trophy.fill", "Giải Đấu / BXH", .life, .amber),
                StudioIconPreset("bag.fill", "Cửa Hàng / Store", .service, .accent),
                StudioIconPreset("gamecontroller.fill", "Arcade / Game", .life, .accent),
                StudioIconPreset("square.grid.2x2.fill", "Ứng Dụng", .nav, .accent),
                StudioIconPreset("arrow.down.circle.fill", "Tải Về / Cài", .service, .accent),
                StudioIconPreset("person.fill", "Hồ Sơ", .social, .neutral),
                StudioIconPreset("star.fill", "Xếp Hạng Sao", .service, .amber),
                StudioIconPreset("lock.fill", "Chưa Mở Khóa", .status, .muted),
                StudioIconPreset("checkmark.circle.fill", "Hoàn Thành", .status, .green),
                StudioIconPreset("circle", "Chưa Xong", .outline, .neutral),
                StudioIconPreset("speaker.wave.2.fill", "Phát Âm / Audio", .social, .accent),
                StudioIconPreset("doc.text.fill", "Trang Ghi Chú", .service, .neutral),
                StudioIconPreset("folder.fill", "Thư Mục", .admin, .amber),
                StudioIconPreset("checklist", "Việc Cần Làm", .life, .green),
                StudioIconPreset("tablecells.fill", "Bảng Database", .admin, .cyan),
                StudioIconPreset("plus.circle.fill", "Tạo Mới", .social, .accent),
                StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("figure.walk", "Bước Chân", .life, .green),
                StudioIconPreset("bed.double.fill", "Giấc Ngủ", .life, .purple),
                StudioIconPreset("waveform.path.ecg", "Điện Tâm Đồ", .admin, .red),
                StudioIconPreset("cross.case.fill", "Đặt Lịch Khám", .life, .accent),
                StudioIconPreset("pills.fill", "Nhắc Uống Thuốc", .life, .cyan),
                StudioIconPreset("shield.fill", "Hồ Sơ Y Tế", .status, .red),
                StudioIconPreset("calendar", "Lịch Hẹn", .life, .accent),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        case "liquid_glass", "glass", "gold", "cyber", "royal", "emerald_vip", "deep_ocean", "platinum_lux", "ruby_velvet", "sapphire_night", "rose_gold", "aurora_borealis", "obsidian_violet":
            return [
                StudioIconPreset("house.fill", "Smart Home", .social, .accent),
                StudioIconPreset("sun.max.fill", "Đèn / Thời Tiết", .life, .amber),
                StudioIconPreset("moon.fill", "Ngủ / Tập Trung", .life, .purple),
                StudioIconPreset("snowflake", "Điều Hòa AC", .life, .cyan),
                StudioIconPreset("lock.fill", "Khóa Cửa", .status, .green),
                StudioIconPreset("lock.open.fill", "Mở Cửa", .status, .amber),
                StudioIconPreset("wifi", "Wi-Fi 7", .status, .cyan),
                StudioIconPreset("bolt.fill", "Tự Động Hóa", .status, .amber),
                StudioIconPreset("play.fill", "Phát Nhạc", .social, .onColor),
                StudioIconPreset("pause.fill", "Tạm Dừng", .social, .onColor),
                StudioIconPreset("hifispeaker.fill", "HomePod", .social, .accent),
                StudioIconPreset("crown.fill", "Executive VIP", .life, .amber),
                StudioIconPreset("sparkles", "Apple Intelligence", .service, .cyan),
                StudioIconPreset("shield.fill", "Camera An Ninh", .status, .green),
                StudioIconPreset("slider.horizontal.3", "Điều Chỉnh", .finance, .accent),
                StudioIconPreset("bell.badge.fill", "Cảnh Báo Nhà", .status, .red),
                StudioIconPreset("person.fill", "Thành Viên", .social, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt OS", .admin, .neutral),
                StudioIconPreset("checkmark.circle.fill", "Đã Bật", .status, .green),
                StudioIconPreset("circle", "Đã Tắt", .outline, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        case "espresso", "forest_dark", "sunset", "tet_lunar", "neumorph_soft", "clay_3d", "blueprint_cad", "brutal":
            return [
                StudioIconPreset("house.fill", "Trang Chủ", .social, .accent),
                StudioIconPreset("cup.and.saucer.fill", "Cà Phê / Đồ Uống", .life, .amber),
                StudioIconPreset("bag.fill", "Giỏ Hàng / Shop", .service, .accent),
                StudioIconPreset("star.fill", "Tích Điểm / Sao", .service, .amber),
                StudioIconPreset("leaf.fill", "Thiên Nhiên / Eco", .life, .green),
                StudioIconPreset("timer", "Pomodoro Focus", .life, .cyan),
                StudioIconPreset("speaker.wave.2.fill", "Âm Thanh", .social, .accent),
                StudioIconPreset("airplane", "Du Lịch / Bay", .service, .cyan),
                StudioIconPreset("building.2.fill", "Khách Sạn", .service, .accent),
                StudioIconPreset("map.fill", "Bản Đồ", .service, .green),
                StudioIconPreset("calendar", "Lịch Vạn Niên", .life, .red),
                StudioIconPreset("gift.fill", "Lì Xì / Quà", .service, .red),
                StudioIconPreset("sparkles", "Chúc Tết / AI", .service, .amber),
                StudioIconPreset("sun.max.fill", "Thời Tiết", .life, .amber),
                StudioIconPreset("play.fill", "Phát Nhạc", .social, .accent),
                StudioIconPreset("pause.fill", "Tạm Dừng", .social, .accent),
                StudioIconPreset("ruler.fill", "Đo Đạc CAD", .admin, .cyan),
                StudioIconPreset("square.3.layers.3d", "Layer 3D", .admin, .accent),
                StudioIconPreset("bolt.fill", "Nhanh / Hot", .status, .amber),
                StudioIconPreset("tag.fill", "Ưu Đãi / Giá", .service, .red),
                StudioIconPreset("qrcode", "Mã QR", .service, .accent),
                StudioIconPreset("bell.badge.fill", "Thông Báo", .status, .red),
                StudioIconPreset("person.fill", "Tài Khoản", .social, .neutral),
                StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral),
                StudioIconPreset("plus.circle.fill", "Thêm Mới", .social, .accent),
                StudioIconPreset("checkmark.circle.fill", "Đã Chọn", .status, .green),
                StudioIconPreset("circle", "Chưa Chọn", .outline, .neutral),
                StudioIconPreset("chevron.left", "Quay Lại", .nav, .neutral),
                StudioIconPreset("chevron.right", "Tiếp", .nav, .neutral),
                StudioIconPreset("xmark", "Đóng ×", .nav, .neutral)
            ]

        default:
            switch theme.group {
            case .service: return Array(serviceIcons.prefix(16)) + Array(navIcons.prefix(4))
            case .social:  return Array(socialIcons.prefix(12)) + Array(outlineIcons.prefix(4)) + Array(navIcons.prefix(2))
            case .finance: return Array(financeIcons.prefix(12)) + [navIcons[16], statusIcons[1], statusIcons[6], statusIcons[8]]
            case .admin:   return Array(adminIcons.prefix(12)) + Array(statusIcons.prefix(4))
            case .luxury:  return Array(lifeIcons.prefix(8)) + Array(serviceIcons.prefix(4)) + Array(navIcons.prefix(4))
            case .game:    return Array(lifeIcons.prefix(10)) + Array(statusIcons.prefix(6))
            case .light:   return Array(navIcons.prefix(6)) + Array(outlineIcons.prefix(6)) + Array(serviceIcons.prefix(4))
            }
        }
    }
}

// MARK: - SEPARATE BADGE / LABEL CATALOG (10 Styles · 130+ Pure Structural Labels · Zero Fake Server Numbers!)

enum StudioBadgeStyle: String, CaseIterable, Identifiable, Codable {
    case softPill    = "soft_pill"
    case dotPill     = "dot_pill"
    case solidPill   = "solid_pill"
    case iconPill    = "icon_pill"
    case outlinePill = "outline_pill"
    case plainText   = "plain_text"
    case leftText    = "left_text"
    case rightText   = "right_text"
    case counterDot  = "counter_dot"
    case strikePrice = "strike_price"
    case starRating  = "star_rating"
    case countdown   = "countdown"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .softPill:    return "Nền Mờ"
        case .dotPill:     return "Chấm Màu"
        case .solidPill:   return "Nền Đậm"
        case .iconPill:    return "Kèm Icon"
        case .outlinePill: return "Chỉ Viền"
        case .plainText:   return "Chữ Giữa"
        case .leftText:    return "Chữ Trái"
        case .rightText:   return "Chữ Phải"
        case .counterDot:  return "Chấm Số"
        case .strikePrice: return "Giá Gạch"
        case .starRating:  return "Sao ★"
        case .countdown:   return "Đếm Ngược"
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
    let defaultMotion: StudioMotionEffect

    init(_ text: String, _ style: StudioBadgeStyle, _ tone: StudioSemanticTone, _ symbol: String = "", _ group: StudioBadgeGroup = .status, _ motion: StudioMotionEffect = .none) {
        self.id = "\(group.rawValue)_\(style.rawValue)_\(text)_\(tone.rawValue)"
        self.text = text
        self.style = style
        self.tone = tone
        self.symbol = symbol
        self.group = group
        self.defaultMotion = motion
    }
}

enum StudioBadgeCatalog {
    // 1. TRẠNG THÁI HỆ THỐNG (Thuần cấu trúc, dùng chéo mọi app)
    static let statusBadges: [StudioBadgePreset] = [
        StudioBadgePreset("Online", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Offline", .dotPill, .red, "", .status),
        StudioBadgePreset("Đang chạy", .dotPill, .cyan, "", .status, .pulse),
        StudioBadgePreset("Đang xử lý", .iconPill, .amber, "arrow.triangle.2.circlepath", .status, .spin),
        StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
        StudioBadgePreset("Hoàn thành", .dotPill, .green, "", .status),
        StudioBadgePreset("Chờ duyệt", .softPill, .amber, "", .status),
        StudioBadgePreset("Tạm dừng", .softPill, .amber, "", .status),
        StudioBadgePreset("Thất bại", .softPill, .red, "", .status),
        StudioBadgePreset("Đã hủy", .softPill, .red, "", .status),
        StudioBadgePreset("Hoàn tiền", .softPill, .cyan, "", .status),
        StudioBadgePreset("Bảo trì", .dotPill, .amber, "", .status, .pulse),
        StudioBadgePreset("Đã liên kết", .iconPill, .green, "checkmark.circle.fill", .status),
        StudioBadgePreset("Đã xác thực", .iconPill, .green, "checkmark.seal.fill", .status),
        StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status),
        StudioBadgePreset("Đang tìm xe", .dotPill, .amber, "", .status, .pulse),
        StudioBadgePreset("Tài xế đang đến", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đang di chuyển", .dotPill, .cyan, "", .status, .pulse),
        StudioBadgePreset("Hoàn tất", .softPill, .green, "", .status),
        StudioBadgePreset("Số dư không đủ", .softPill, .red, "", .status),
        StudioBadgePreset("Sai mã PIN / OTP", .softPill, .red, "", .status),
        StudioBadgePreset("Mã hết lượt dùng", .softPill, .amber, "", .status),
        StudioBadgePreset("Mất kết nối mạng", .iconPill, .red, "wifi.slash", .status),
        StudioBadgePreset("Hệ thống bảo trì", .iconPill, .amber, "wrench.and.screwdriver.fill", .status),
        StudioBadgePreset("Đang xử lý...", .iconPill, .cyan, "arrow.triangle.2.circlepath", .status, .spin),
        StudioBadgePreset("Vượt hạn mức", .softPill, .red, "", .status),
        StudioBadgePreset("Hết phiên ĐN", .softPill, .amber, "", .status),
        StudioBadgePreset("Hết hàng", .softPill, .red, "", .status),
        StudioBadgePreset("Không có tài xế", .softPill, .amber, "", .status),
        StudioBadgePreset("Sai link mục tiêu", .softPill, .red, "", .status),
        StudioBadgePreset("Card Declined", .softPill, .red, "", .status),
        StudioBadgePreset("Nhận +500.000đ", .iconPill, .green, "arrow.down.left", .status),
        StudioBadgePreset("Chuyển tiền thành công", .iconPill, .green, "checkmark.seal.fill", .status),
        StudioBadgePreset("Hoàn tiền +25.000đ", .iconPill, .cyan, "sparkles", .status),
        StudioBadgePreset("Nạp tiền thành công", .iconPill, .green, "arrow.down.circle.fill", .status),
        StudioBadgePreset("Tài xế đang tới (2p)", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đơn đang giao tới bạn", .iconPill, .cyan, "box.truck.fill", .status),
        StudioBadgePreset("Đơn hàng hoàn tất", .iconPill, .green, "shippingbox.fill", .status),
        StudioBadgePreset("Voucher mới sắp hết", .iconPill, .amber, "ticket.fill", .status),
        StudioBadgePreset("Cảnh báo đăng nhập", .iconPill, .red, "lock.shield.fill", .status),
        StudioBadgePreset("Chưa có dữ liệu", .outlinePill, .muted, "", .status),
        StudioBadgePreset("Nạp thêm ngay", .solidPill, .accent, "", .service),
        StudioBadgePreset("Thử lại", .solidPill, .accent, "", .service),
        StudioBadgePreset("Chờ xác nhận", .softPill, .amber, "", .status),
        StudioBadgePreset("Chờ lấy hàng", .softPill, .cyan, "", .status),
        StudioBadgePreset("Đang giao", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đã giao", .softPill, .green, "", .status),
        StudioBadgePreset("Còn hàng", .softPill, .green, "", .status),
        StudioBadgePreset("Hết hàng", .softPill, .red, "", .status),
        StudioBadgePreset("•", .counterDot, .red, "", .status),
        StudioBadgePreset("00:00:00", .countdown, .red, "", .status),
        StudioBadgePreset("Đã khóa", .iconPill, .cyan, "lock.fill", .status)
    ]

    // 2. DỊCH VỤ, VÍ, GIAO XE & TMĐT (Thuần cấu trúc, 100% không số giả)
    static let serviceBadges: [StudioBadgePreset] = [
        // Dịch Vụ Pro
        StudioBadgePreset("Dịch Vụ Pro", .plainText, .neutral, "", .service),
        StudioBadgePreset("Số dư", .plainText, .neutral, "", .service),
        StudioBadgePreset("Tạo đơn", .solidPill, .accent, "", .service),
        StudioBadgePreset("Đơn hàng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Chọn server", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Link mục tiêu", .plainText, .neutral, "", .service),
        StudioBadgePreset("Số lượng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Bảo hành", .softPill, .green, "", .service),
        StudioBadgePreset("Nhanh", .softPill, .cyan, "", .service),
        StudioBadgePreset("Auto", .dotPill, .green, "", .service, .pulse),
        StudioBadgePreset("VIP", .solidPill, .amber, "", .service),
        StudioBadgePreset("Chi tiết", .outlinePill, .neutral, "", .service),
        StudioBadgePreset("Hỗ trợ", .iconPill, .cyan, "headphones", .service),
        // Ví MoMo
        StudioBadgePreset("Ví MoMo", .plainText, .neutral, "", .service),
        StudioBadgePreset("Nạp/Rút", .plainText, .neutral, "", .service),
        StudioBadgePreset("Ngân hàng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Heo Đất", .plainText, .neutral, "", .service),
        StudioBadgePreset("Du lịch", .plainText, .neutral, "", .service),
        StudioBadgePreset("Trả góp", .plainText, .neutral, "", .service),
        StudioBadgePreset("Quà của tôi", .plainText, .neutral, "", .service),
        StudioBadgePreset("Tất cả dịch vụ", .plainText, .neutral, "", .service),
        StudioBadgePreset("Smart OTP", .softPill, .accent, "", .service),
        StudioBadgePreset("Gửi lại mã", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Thu thập", .solidPill, .accent, "", .service),
        StudioBadgePreset("Dùng ngay", .softPill, .green, "", .service),
        StudioBadgePreset("Hạng Vàng", .solidPill, .amber, "", .service),
        StudioBadgePreset("Đổi mã PIN", .plainText, .neutral, "", .service),
        StudioBadgePreset("Đăng xuất", .outlinePill, .red, "", .service),
        StudioBadgePreset("Tải ảnh QR", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Đặt vé", .solidPill, .accent, "", .service),
        StudioBadgePreset("Sinh lời", .softPill, .green, "", .service),
        StudioBadgePreset("Miễn lãi", .softPill, .purple, "", .service),
        StudioBadgePreset("Nạp tiền", .solidPill, .accent, "", .service),
        StudioBadgePreset("Rút tiền", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Nhận tiền", .softPill, .accent, "", .service),
        StudioBadgePreset("Quét mã", .solidPill, .accent, "", .service),
        StudioBadgePreset("Ảnh QR", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Mã QR", .outlinePill, .neutral, "", .service),
        StudioBadgePreset("Chuyển tiền", .plainText, .neutral, "", .service),
        StudioBadgePreset("Nguồn tiền", .plainText, .neutral, "", .service),
        StudioBadgePreset("Ví Trả Sau", .softPill, .purple, "", .service),
        StudioBadgePreset("Túi Thần Tài", .softPill, .red, "", .service),
        StudioBadgePreset("Hóa đơn", .plainText, .neutral, "", .service),
        StudioBadgePreset("Nạp ĐT", .plainText, .neutral, "", .service),
        StudioBadgePreset("Data", .plainText, .neutral, "", .service),
        StudioBadgePreset("Vé phim", .plainText, .neutral, "", .service),
        StudioBadgePreset("Xem thêm", .plainText, .neutral, "", .service),
        StudioBadgePreset("Biên lai", .plainText, .neutral, "", .service),
        StudioBadgePreset("Nhập PIN", .plainText, .neutral, "", .service),
        StudioBadgePreset("Miễn phí", .softPill, .green, "", .service),
        StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
        StudioBadgePreset("Tiếp tục", .solidPill, .accent, "", .service),
        StudioBadgePreset("Sao chép", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Chia sẻ", .outlinePill, .neutral, "", .service),
        // Grab Xanh
        StudioBadgePreset("Ô tô", .plainText, .neutral, "", .service),
        StudioBadgePreset("Xe máy", .plainText, .neutral, "", .service),
        StudioBadgePreset("Đồ ăn", .plainText, .neutral, "", .service),
        StudioBadgePreset("Giao hàng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Điểm đón", .plainText, .neutral, "", .service),
        StudioBadgePreset("Điểm đến", .plainText, .neutral, "", .service),
        StudioBadgePreset("Lộ trình", .plainText, .neutral, "", .service),
        StudioBadgePreset("Đặt xe", .solidPill, .accent, "", .service),
        StudioBadgePreset("Ưu tiên", .softPill, .accent, "", .service),
        StudioBadgePreset("Tiết kiệm", .softPill, .green, "", .service),
        StudioBadgePreset("Tiền mặt", .outlinePill, .neutral, "", .service),
        StudioBadgePreset("Thẻ / Ví", .outlinePill, .accent, "", .service),
        StudioBadgePreset("An toàn", .iconPill, .cyan, "shield.fill", .service),
        StudioBadgePreset("Hủy chuyến", .outlinePill, .red, "", .service),
        StudioBadgePreset("Nhà riêng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Công ty", .plainText, .neutral, "", .service),
        StudioBadgePreset("Hoạt động", .plainText, .neutral, "", .service),
        // Shopee Cam
        StudioBadgePreset("MALL", .solidPill, .red, "", .service),
        StudioBadgePreset("Yêu thích", .solidPill, .accent, "", .service),
        StudioBadgePreset("Yêu thích+", .solidPill, .red, "", .service),
        StudioBadgePreset("Chính hãng", .iconPill, .red, "checkmark.seal.fill", .service),
        StudioBadgePreset("Freeship", .softPill, .green, "", .service),
        StudioBadgePreset("Freeship Xtra", .softPill, .cyan, "", .service),
        StudioBadgePreset("Flash Sale", .solidPill, .red, "", .service),
        StudioBadgePreset("Voucher", .softPill, .amber, "", .service),
        StudioBadgePreset("ShopeePay", .softPill, .accent, "", .service),
        StudioBadgePreset("Shopee Live", .solidPill, .red, "", .service),
        StudioBadgePreset("Giỏ hàng", .plainText, .neutral, "", .service),
        StudioBadgePreset("Thêm vào giỏ", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Mua ngay", .solidPill, .accent, "", .service),
        StudioBadgePreset("Thanh toán", .solidPill, .accent, "", .service),
        StudioBadgePreset("Đặt hàng", .solidPill, .accent, "", .service),
        StudioBadgePreset("Phân loại", .outlinePill, .neutral, "", .service),
        StudioBadgePreset("Địa chỉ", .plainText, .neutral, "", .service),
        StudioBadgePreset("Vận chuyển", .plainText, .neutral, "", .service),
        StudioBadgePreset("Chat ngay", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Xem Shop", .outlinePill, .accent, "", .service),
        StudioBadgePreset("Theo dõi", .solidPill, .accent, "", .service),
        StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
        StudioBadgePreset("Giá gốc", .strikePrice, .neutral, "", .service),
        StudioBadgePreset("Bán chạy", .softPill, .red, "", .service),
        StudioBadgePreset("Ưu đãi", .softPill, .amber, "", .service),
        StudioBadgePreset("Khuyến mãi", .softPill, .red, "", .service),
        StudioBadgePreset("Hot", .solidPill, .red, "", .service),
        StudioBadgePreset("Mới", .softPill, .cyan, "", .service),
        StudioBadgePreset("Lưu", .solidPill, .accent, "", .service),
        StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service)
    ]

    // 3. MẠNG XÃ HỘI
    static let socialBadges: [StudioBadgePreset] = [
        StudioBadgePreset("LIVE", .solidPill, .red, "", .social),
        StudioBadgePreset("Đang Follow", .plainText, .neutral, "", .social),
        StudioBadgePreset("Dành cho bạn", .plainText, .neutral, "", .social),
        StudioBadgePreset("Follow", .solidPill, .red, "", .social),
        StudioBadgePreset("Tích Xanh", .iconPill, .cyan, "checkmark.seal.fill", .social),
        StudioBadgePreset("Âm thanh gốc", .iconPill, .neutral, "music.note", .social),
        StudioBadgePreset("Bình luận", .plainText, .neutral, "", .social),
        StudioBadgePreset("· Tác giả", .plainText, .cyan, "", .social),
        StudioBadgePreset("Trả lời", .plainText, .neutral, "", .social),
        StudioBadgePreset("Xem câu trả lời", .plainText, .neutral, "", .social),
        StudioBadgePreset("Tìm kiếm:", .plainText, .neutral, "", .social),
        StudioBadgePreset("HD", .outlinePill, .accent, "", .social),
        StudioBadgePreset("4K HDR", .outlinePill, .amber, "", .social),
        StudioBadgePreset("Đăng ký", .solidPill, .red, "", .social),
        StudioBadgePreset("Đã đăng ký", .softPill, .neutral, "", .social),
        StudioBadgePreset("Shorts", .solidPill, .red, "", .social),
        StudioBadgePreset("Top 10", .solidPill, .red, "", .social),
        StudioBadgePreset("Nitro", .solidPill, .purple, "", .social),
        StudioBadgePreset("Premium", .solidPill, .amber, "", .social),
        StudioBadgePreset("Nhắc tôi", .outlinePill, .neutral, "", .social),
        StudioBadgePreset("Phát", .solidPill, .neutral, "", .social),
        StudioBadgePreset("Tải về", .softPill, .green, "", .social),
        StudioBadgePreset("•", .counterDot, .red, "", .social)
    ]

    // 4. CRYPTO & TÀI CHÍNH
    static let financeBadges: [StudioBadgePreset] = [
        StudioBadgePreset("LONG", .solidPill, .green, "", .finance),
        StudioBadgePreset("SHORT", .solidPill, .red, "", .finance),
        StudioBadgePreset("BTC/USDT", .plainText, .neutral, "", .finance),
        StudioBadgePreset("SPOT", .outlinePill, .amber, "", .finance),
        StudioBadgePreset("WEB3", .softPill, .purple, "", .finance),
        StudioBadgePreset("00:00:00", .countdown, .amber, "", .finance),
        StudioBadgePreset("Giá cũ", .strikePrice, .neutral, "", .finance),
        StudioBadgePreset("1H", .softPill, .accent, "", .finance),
        StudioBadgePreset("Đã xác minh", .iconPill, .green, "checkmark.shield.fill", .finance),
        StudioBadgePreset("VIP PRO", .solidPill, .amber, "", .finance),
        StudioBadgePreset("Cross 20x", .softPill, .amber, "", .finance),
        StudioBadgePreset("APY 12.5%", .softPill, .green, "", .finance),
        StudioBadgePreset("Mainnet", .dotPill, .green, "", .finance, .pulse),
        StudioBadgePreset("Swap 0% Phí", .softPill, .accent, "", .finance),
        StudioBadgePreset("Gas 12 Gwei", .iconPill, .cyan, "bolt.fill", .finance),
        StudioBadgePreset("•", .counterDot, .red, "", .finance)
    ]

    // 5. ADMIN & DEVOPS
    static let adminBadges: [StudioBadgePreset] = [
        StudioBadgePreset("main", .outlinePill, .neutral, "", .admin),
        StudioBadgePreset("ARM64", .softPill, .cyan, "", .admin),
        StudioBadgePreset("IPA", .solidPill, .cyan, "", .admin),
        StudioBadgePreset("ONLINE", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Đang Build", .iconPill, .cyan, "arrow.triangle.2.circlepath", .admin, .spin),
        StudioBadgePreset("Tài khoản", .iconPill, .cyan, "person.3.fill", .admin),
        StudioBadgePreset("Làm mới", .iconPill, .cyan, "arrow.clockwise", .admin),
        StudioBadgePreset("Hủy Cloud", .iconPill, .red, "xmark.circle.fill", .admin),
        StudioBadgePreset("Dừng Theo Dõi", .iconPill, .amber, "stop.fill", .admin),
        StudioBadgePreset("Tải Log", .iconPill, .amber, "arrow.down.doc.fill", .admin),
        StudioBadgePreset("Đang Online", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Tổng User", .softPill, .cyan, "", .admin),
        StudioBadgePreset("Đăng ký mới", .softPill, .green, "", .admin),
        StudioBadgePreset("Uptime 99.98%", .softPill, .green, "", .admin),
        StudioBadgePreset("Ping 18ms", .softPill, .cyan, "", .admin),
        StudioBadgePreset("CPU 24%", .softPill, .accent, "", .admin),
        StudioBadgePreset("RAM 62%", .softPill, .amber, "", .admin),
        StudioBadgePreset("Bảo trì: TẮT", .softPill, .green, "", .admin),
        StudioBadgePreset("Bảo trì: BẬT", .solidPill, .amber, "", .admin),
        StudioBadgePreset("Tường lửa WAF", .iconPill, .green, "checkmark.shield.fill", .admin),
        StudioBadgePreset("Khóa tài khoản", .outlinePill, .red, "", .admin),
        StudioBadgePreset("Cấp VIP", .solidPill, .amber, "", .admin),
        StudioBadgePreset("Khởi động lại", .outlinePill, .amber, "", .admin),
        StudioBadgePreset("Ready", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Production", .softPill, .accent, "", .admin),
        StudioBadgePreset("Rollback", .outlinePill, .amber, "", .admin),
        StudioBadgePreset("RLS Bật", .iconPill, .green, "lock.shield.fill", .admin),
        StudioBadgePreset("200 OK", .softPill, .green, "", .admin),
        StudioBadgePreset("502 Error", .softPill, .red, "", .admin),
        StudioBadgePreset("Cảnh báo quá tải", .iconPill, .red, "exclamationmark.triangle.fill", .admin),
        StudioBadgePreset("Tấn công DDoS", .iconPill, .red, "flame.fill", .admin),
        StudioBadgePreset("Backup Xong", .iconPill, .green, "checkmark.seal.fill", .admin),
        StudioBadgePreset("Actions Xanh", .iconPill, .green, "checkmark.circle.fill", .admin),
        StudioBadgePreset("Urgent", .solidPill, .red, "", .admin),
        StudioBadgePreset("In Progress", .dotPill, .amber, "", .admin, .pulse),
        StudioBadgePreset("•", .counterDot, .red, "", .admin)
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
        // ===== 1. DỊCH VỤ PRO (100% Pure Structural Labels, Zero Fake Numbers!) =====
        case "service_pro":
            return [
                StudioBadgePreset("Dịch Vụ Pro", .plainText, .neutral, "", .service),
                StudioBadgePreset("Số dư", .plainText, .neutral, "", .service),
                StudioBadgePreset("Nạp tiền", .solidPill, .accent, "", .service),
                StudioBadgePreset("VIP", .solidPill, .amber, "", .service),
                StudioBadgePreset("Tạo đơn", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đơn hàng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Chọn server", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Link mục tiêu", .plainText, .neutral, "", .service),
                StudioBadgePreset("Số lượng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Bảo hành", .softPill, .green, "", .service),
                StudioBadgePreset("Nhanh", .softPill, .cyan, "", .service),
                StudioBadgePreset("Auto", .dotPill, .green, "", .service, .pulse),
                StudioBadgePreset("Đang chạy", .dotPill, .cyan, "", .status, .pulse),
                StudioBadgePreset("Chờ duyệt", .softPill, .amber, "", .status),
                StudioBadgePreset("Hoàn thành", .dotPill, .green, "", .status),
                StudioBadgePreset("Tạm dừng", .softPill, .amber, "", .status),
                StudioBadgePreset("Hoàn tiền", .softPill, .cyan, "", .status),
                StudioBadgePreset("Bảo trì", .dotPill, .amber, "", .status, .pulse),
                StudioBadgePreset("Đã hủy", .softPill, .red, "", .status),
                StudioBadgePreset("Chi tiết", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Sao chép", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Hỗ trợ", .iconPill, .cyan, "headphones", .service),
                StudioBadgePreset("Đã xác thực", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Online", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("•", .counterDot, .red, "", .status),
                StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service)
            ]

        // ===== 2. VÍ MOMO (100% Pure Real MoMo Labels & States, Zero Fake Numbers!) =====
        case "momo_pink":
            return [
                StudioBadgePreset("Ví MoMo", .plainText, .neutral, "", .service),
                StudioBadgePreset("Số dư", .plainText, .neutral, "", .service),
                StudioBadgePreset("Nạp tiền", .solidPill, .accent, "", .service),
                StudioBadgePreset("Rút tiền", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Nhận tiền", .softPill, .accent, "", .service),
                StudioBadgePreset("Quét mã", .solidPill, .accent, "", .service),
                StudioBadgePreset("Mã QR", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Chuyển tiền", .plainText, .neutral, "", .service),
                StudioBadgePreset("Thanh toán", .solidPill, .accent, "", .service),
                StudioBadgePreset("Ảnh QR", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Nguồn tiền", .plainText, .neutral, "", .service),
                StudioBadgePreset("Hóa đơn", .plainText, .neutral, "", .service),
                StudioBadgePreset("Nạp ĐT", .plainText, .neutral, "", .service),
                StudioBadgePreset("Data", .plainText, .neutral, "", .service),
                StudioBadgePreset("Ví Trả Sau", .softPill, .purple, "", .service),
                StudioBadgePreset("Túi Thần Tài", .softPill, .red, "", .service),
                StudioBadgePreset("Vé phim", .plainText, .neutral, "", .service),
                StudioBadgePreset("Xem thêm", .plainText, .neutral, "", .service),
                StudioBadgePreset("Ưu đãi", .softPill, .amber, "", .service),
                StudioBadgePreset("Hot", .solidPill, .red, "", .service),
                StudioBadgePreset("Mới", .softPill, .cyan, "", .service),
                StudioBadgePreset("Miễn phí", .softPill, .green, "", .service),
                StudioBadgePreset("Hoàn tiền", .softPill, .cyan, "", .status),
                StudioBadgePreset("Lưu", .solidPill, .accent, "", .service),
                StudioBadgePreset("Nhập PIN", .plainText, .neutral, "", .service),
                StudioBadgePreset("Biên lai", .plainText, .neutral, "", .service),
                StudioBadgePreset("Tiếp tục", .solidPill, .accent, "", .service),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Sao chép", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Chia sẻ", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Đang xử lý", .iconPill, .amber, "arrow.triangle.2.circlepath", .status, .spin),
                StudioBadgePreset("Thất bại", .softPill, .red, "", .status),
                StudioBadgePreset("Đã liên kết", .iconPill, .green, "checkmark.circle.fill", .status),
                StudioBadgePreset("Đã xác thực", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status),
                StudioBadgePreset("Nạp/Rút", .plainText, .neutral, "", .service),
                StudioBadgePreset("Ngân hàng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Heo Đất", .plainText, .neutral, "", .service),
                StudioBadgePreset("Du lịch", .plainText, .neutral, "", .service),
                StudioBadgePreset("Trả góp", .plainText, .neutral, "", .service),
                StudioBadgePreset("Quà của tôi", .plainText, .neutral, "", .service),
                StudioBadgePreset("Tất cả dịch vụ", .plainText, .neutral, "", .service),
                StudioBadgePreset("Smart OTP", .softPill, .accent, "", .service),
                StudioBadgePreset("01:59", .countdown, .accent, "", .status),
                StudioBadgePreset("Gửi lại mã", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Thu thập", .solidPill, .accent, "", .service),
                StudioBadgePreset("Dùng ngay", .softPill, .green, "", .service),
                StudioBadgePreset("Hạng Vàng", .solidPill, .amber, "", .service),
                StudioBadgePreset("Đổi mã PIN", .plainText, .neutral, "", .service),
                StudioBadgePreset("Đăng xuất", .outlinePill, .red, "", .service),
                StudioBadgePreset("Tải ảnh QR", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Đặt vé", .solidPill, .accent, "", .service),
                StudioBadgePreset("Sinh lời", .softPill, .green, "", .service),
                StudioBadgePreset("Miễn lãi", .softPill, .purple, "", .service),
                StudioBadgePreset("Hoàn tất", .softPill, .green, "", .status),
                StudioBadgePreset("•", .counterDot, .red, "", .status),
                StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service)
            ]

        // ===== 3. GRAB XANH (100% Pure Real Grab Labels & States, Zero Fake Numbers!) =====
        case "super_green":
            return [
                StudioBadgePreset("Ô tô", .plainText, .neutral, "", .service),
                StudioBadgePreset("Xe máy", .plainText, .neutral, "", .service),
                StudioBadgePreset("Đồ ăn", .plainText, .neutral, "", .service),
                StudioBadgePreset("Giao hàng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Điểm đón", .plainText, .neutral, "", .service),
                StudioBadgePreset("Điểm đến", .plainText, .neutral, "", .service),
                StudioBadgePreset("Lộ trình", .plainText, .neutral, "", .service),
                StudioBadgePreset("Nhà riêng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Công ty", .plainText, .neutral, "", .service),
                StudioBadgePreset("Đặt xe", .solidPill, .accent, "", .service),
                StudioBadgePreset("Tiếp tục", .solidPill, .accent, "", .service),
                StudioBadgePreset("Ưu tiên", .softPill, .accent, "", .service),
                StudioBadgePreset("Tiết kiệm", .softPill, .green, "", .service),
                StudioBadgePreset("Tiền mặt", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Thẻ / Ví", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Ưu đãi", .softPill, .amber, "", .service),
                StudioBadgePreset("Khuyến mãi", .softPill, .red, "", .service),
                StudioBadgePreset("Freeship", .softPill, .green, "", .service),
                StudioBadgePreset("Bán chạy", .softPill, .red, "", .service),
                StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
                StudioBadgePreset("Hoạt động", .plainText, .neutral, "", .service),
                StudioBadgePreset("An toàn", .iconPill, .cyan, "shield.fill", .service),
                StudioBadgePreset("Đang tìm xe", .dotPill, .amber, "", .status, .pulse),
                StudioBadgePreset("Tài xế đang đến", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("Đang di chuyển", .dotPill, .cyan, "", .status, .pulse),
                StudioBadgePreset("Hoàn tất", .softPill, .green, "", .status),
                StudioBadgePreset("Đã hủy", .softPill, .red, "", .status),
                StudioBadgePreset("Hủy chuyến", .outlinePill, .red, "", .service),
                StudioBadgePreset("Đã liên kết", .iconPill, .green, "checkmark.circle.fill", .status),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Chi tiết", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service)
            ]

        // ===== 4. SHOPEE CAM (100% Pure Real Shopee Labels & States, Zero Fake Numbers!) =====
        case "ecom_orange":
            return [
                StudioBadgePreset("MALL", .solidPill, .red, "", .service),
                StudioBadgePreset("Yêu thích", .solidPill, .accent, "", .service),
                StudioBadgePreset("Yêu thích+", .solidPill, .red, "", .service),
                StudioBadgePreset("Chính hãng", .iconPill, .red, "checkmark.seal.fill", .service),
                StudioBadgePreset("Freeship", .softPill, .green, "", .service),
                StudioBadgePreset("Freeship Xtra", .softPill, .cyan, "", .service),
                StudioBadgePreset("Flash Sale", .solidPill, .red, "", .service),
                StudioBadgePreset("00:00:00", .countdown, .red, "", .status),
                StudioBadgePreset("Voucher", .softPill, .amber, "", .service),
                StudioBadgePreset("ShopeePay", .softPill, .accent, "", .service),
                StudioBadgePreset("Shopee Live", .solidPill, .red, "", .service),
                StudioBadgePreset("Bán chạy", .softPill, .red, "", .service),
                StudioBadgePreset("Giỏ hàng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Thêm vào giỏ", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Mua ngay", .solidPill, .accent, "", .service),
                StudioBadgePreset("Thanh toán", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đặt hàng", .solidPill, .accent, "", .service),
                StudioBadgePreset("Phân loại", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Số lượng", .plainText, .neutral, "", .service),
                StudioBadgePreset("Địa chỉ", .plainText, .neutral, "", .service),
                StudioBadgePreset("Vận chuyển", .plainText, .neutral, "", .service),
                StudioBadgePreset("Nhanh", .softPill, .cyan, "", .service),
                StudioBadgePreset("Chat ngay", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Xem Shop", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Theo dõi", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
                StudioBadgePreset("Giá gốc", .strikePrice, .neutral, "", .service),
                StudioBadgePreset("Tiền mặt", .outlinePill, .neutral, "", .service),
                StudioBadgePreset("Hoàn tiền", .softPill, .cyan, "", .status),
                StudioBadgePreset("Chờ xác nhận", .softPill, .amber, "", .status),
                StudioBadgePreset("Chờ lấy hàng", .softPill, .cyan, "", .status),
                StudioBadgePreset("Đang giao", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("Đã giao", .softPill, .green, "", .status),
                StudioBadgePreset("Đã hủy", .softPill, .red, "", .status),
                StudioBadgePreset("Còn hàng", .softPill, .green, "", .status),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("•", .counterDot, .red, "", .status),
                StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service)
            ]

        case "lazada_blue":
            return [
                StudioBadgePreset("LazMall", .solidPill, .red, "", .service),
                StudioBadgePreset("Freeship Max", .softPill, .green, "", .service),
                StudioBadgePreset("LazFlash", .solidPill, .red, "", .service),
                StudioBadgePreset("00:48:15", .countdown, .red, "", .status),
                StudioBadgePreset("Voucher Max", .softPill, .amber, "", .service),
                StudioBadgePreset("LazXu", .softPill, .amber, "", .service),
                StudioBadgePreset("Chính hãng", .iconPill, .red, "checkmark.seal.fill", .service),
                StudioBadgePreset("Thêm vào giỏ", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Mua ngay", .solidPill, .accent, "", .service),
                StudioBadgePreset("Thanh toán", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đặt hàng", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
                StudioBadgePreset("Giá gốc", .strikePrice, .neutral, "", .service),
                StudioBadgePreset("Đang giao", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("•", .counterDot, .red, "", .status)
            ]

        case "tiki_sky":
            return [
                StudioBadgePreset("TikiNOW 2H", .solidPill, .green, "", .service),
                StudioBadgePreset("Tiki Trading", .solidPill, .accent, "", .service),
                StudioBadgePreset("Chính hãng", .iconPill, .green, "checkmark.seal.fill", .service),
                StudioBadgePreset("Freeship+", .softPill, .green, "", .service),
                StudioBadgePreset("Astra", .softPill, .amber, "", .service),
                StudioBadgePreset("01:12:40", .countdown, .red, "", .status),
                StudioBadgePreset("Thêm vào giỏ", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Mua ngay", .solidPill, .accent, "", .service),
                StudioBadgePreset("Thanh toán", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đặt hàng", .solidPill, .accent, "", .service),
                StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
                StudioBadgePreset("Giá gốc", .strikePrice, .neutral, "", .service),
                StudioBadgePreset("Đang giao", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("•", .counterDot, .red, "", .status)
            ]

        case "zalopay_blue":
            return [
                StudioBadgePreset("ZaloPay", .plainText, .accent, "", .service),
                StudioBadgePreset("QR Đa Năng", .solidPill, .accent, "", .service),
                StudioBadgePreset("Sinh lời", .softPill, .green, "", .service),
                StudioBadgePreset("Miễn phí", .softPill, .green, "", .service),
                StudioBadgePreset("Nạp tiền", .solidPill, .accent, "", .service),
                StudioBadgePreset("Chuyển tiền", .plainText, .neutral, "", .service),
                StudioBadgePreset("Smart OTP", .softPill, .accent, "", .service),
                StudioBadgePreset("01:59", .countdown, .accent, "", .status),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status),
                StudioBadgePreset("Thu thập", .solidPill, .accent, "", .service),
                StudioBadgePreset("•", .counterDot, .red, "", .status)
            ]

        case "vnpay_qr":
            return [
                StudioBadgePreset("VNPAY-QR", .solidPill, .red, "", .service),
                StudioBadgePreset("Quét mã QR", .plainText, .neutral, "", .service),
                StudioBadgePreset("Kích hoạt", .softPill, .accent, "", .service),
                StudioBadgePreset("Điểm danh ngay", .plainText, .accent, "", .service),
                StudioBadgePreset("39K", .solidPill, .red, "", .service),
                StudioBadgePreset("-50%", .solidPill, .red, "", .service),
                StudioBadgePreset("-500K", .solidPill, .red, "", .service),
                StudioBadgePreset("VNPAY Taxi", .solidPill, .accent, "", .service),
                StudioBadgePreset("VnShop", .solidPill, .red, "", .service),
                StudioBadgePreset("eKYC", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Soft OTP", .softPill, .accent, "", .service),
                StudioBadgePreset("01:59", .countdown, .accent, "", .status),
                StudioBadgePreset("Miễn phí", .softPill, .green, "", .service),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status),
                StudioBadgePreset("Ưu đãi", .softPill, .amber, "", .service),
                StudioBadgePreset("•", .counterDot, .red, "", .status)
            ]

        case "bank_vip", "techcombank", "mb_royal", "tpbank_purple", "vcb_emerald":
            return [
                StudioBadgePreset("Napas 24/7", .solidPill, .accent, "", .service),
                StudioBadgePreset("VietQR", .solidPill, .red, "", .service),
                StudioBadgePreset("Miễn phí", .softPill, .green, "", .service),
                StudioBadgePreset("Sinh lời", .softPill, .green, "", .service),
                StudioBadgePreset("Smart OTP", .softPill, .accent, "", .service),
                StudioBadgePreset("01:59", .countdown, .accent, "", .status),
                StudioBadgePreset("Priority", .solidPill, .amber, "", .service),
                StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status),
                StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status),
                StudioBadgePreset("Xác nhận", .solidPill, .accent, "", .service),
                StudioBadgePreset("Tiếp tục", .solidPill, .accent, "", .service),
                StudioBadgePreset("Sao chép", .outlinePill, .accent, "", .service),
                StudioBadgePreset("•", .counterDot, .red, "", .status)
            ]

        case "stripe_clean":
            return [
                StudioBadgePreset("LIVE", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("Succeeded", .softPill, .green, "", .status),
                StudioBadgePreset("Pending", .softPill, .amber, "", .status),
                StudioBadgePreset("Refunded", .softPill, .red, "", .status),
                StudioBadgePreset("Active", .dotPill, .green, "", .status),
                StudioBadgePreset("Instant Payout", .solidPill, .accent, "", .service),
                StudioBadgePreset("Payment Link", .outlinePill, .accent, "", .service),
                StudioBadgePreset("Radar Safe", .iconPill, .green, "checkmark.shield.fill", .status),
                StudioBadgePreset("200 OK", .softPill, .green, "", .status)
            ]

        case "be_yellow":
            return [
                StudioBadgePreset("beBike", .plainText, .neutral, "", .service),
                StudioBadgePreset("beCar", .plainText, .neutral, "", .service),
                StudioBadgePreset("beFood", .plainText, .neutral, "", .service),
                StudioBadgePreset("beDelivery", .plainText, .neutral, "", .service),
                StudioBadgePreset("beVIP", .solidPill, .amber, "", .service),
                StudioBadgePreset("Ví Cake", .softPill, .accent, "", .service),
                StudioBadgePreset("Đặt xe", .solidPill, .accent, "", .service),
                StudioBadgePreset("Freeship", .softPill, .green, "", .service),
                StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service),
                StudioBadgePreset("Tài xế đang đến", .dotPill, .green, "", .status, .pulse)
            ]

        case "tiktok_live":
            return socialBadges
        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db", "linear", "hacker", "crimson", "dracula", "minimal", "amoled", "titanium", "monochrome", "nord":
            return adminBadges
        default:
            switch theme.group {
            case .service: return serviceBadges
            case .social:  return socialBadges
            case .finance: return financeBadges
            case .admin:   return adminBadges
            case .luxury:  return Array(serviceBadges.prefix(10)) + Array(statusBadges.prefix(6))
            case .game:    return [
                StudioBadgePreset("Online", .dotPill, .green, "", .status, .pulse),
                StudioBadgePreset("VIP", .solidPill, .amber, "", .service),
                StudioBadgePreset("00:00:00", .countdown, .amber, "", .status),
                StudioBadgePreset("•", .counterDot, .red, "", .status),
                StudioBadgePreset("LIVE", .solidPill, .red, "", .social)
            ] + Array(statusBadges.prefix(6))
            case .light:   return Array(statusBadges.prefix(6)) + Array(serviceBadges.prefix(10))
            }
        }
    }
}
