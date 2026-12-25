import SwiftUI

// MARK: - Complete Icon Catalog (270+ SF Symbols across 8 Clean Groups)

enum StudioIconGroup: String, CaseIterable, Identifiable {
    case admin   = "admin"
    case status  = "status"
    case nav     = "nav"
    case outline = "outline"
    case service = "service"
    case social  = "social"
    case finance = "finance"
    case life    = "life"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .admin:   return "Admin"
        case .status:  return "Trạng Thái"
        case .nav:     return "Điều Hướng"
        case .outline: return "Viền Rỗng"
        case .service: return "Dịch Vụ"
        case .social:  return "MXH"
        case .finance: return "Crypto"
        case .life:    return "Game & Đời"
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

    init(_ symbol: String, _ title: String, _ group: StudioIconGroup, _ tone: StudioSemanticTone = .cyan, _ motion: StudioMotionEffect = .none) {
        self.id = "\(group.rawValue)_\(symbol)_\(title)"
        self.symbol = symbol
        self.title = title
        self.group = group
        self.tone = tone
        self.defaultMotion = motion
    }
}

enum StudioIconCatalog {
    static let adminIcons: [StudioIconPreset] = [
        StudioIconPreset("hammer.fill", "Đúc IPA", .admin, .cyan, .none),
        StudioIconPreset("server.rack", "Server", .admin, .neutral, .none),
        StudioIconPreset("cloud.fill", "Cloud / Render", .admin, .cyan, .none),
        StudioIconPreset("icloud.and.arrow.up.fill", "Đẩy Lên Cloud", .admin, .cyan, .none),
        StudioIconPreset("cylinder.split.1x2.fill", "Neon DB", .admin, .green, .none),
        StudioIconPreset("folder.fill", "Kho Tệp", .admin, .neutral, .none),
        StudioIconPreset("terminal.fill", "Terminal", .admin, .green, .none),
        StudioIconPreset("chevron.left.forwardslash.chevron.right", "Mã Nguồn", .admin, .cyan, .none),
        StudioIconPreset("gearshape.fill", "Cài Đặt", .admin, .neutral, .none),
        StudioIconPreset("wrench.and.screwdriver.fill", "Công Cụ", .admin, .amber, .none),
        StudioIconPreset("arrow.clockwise", "Làm Mới", .admin, .cyan, .none),
        StudioIconPreset("arrow.down.doc.fill", "Tải Log", .admin, .amber, .none),
        StudioIconPreset("clock.arrow.circlepath", "Lịch Sử Phiên", .admin, .neutral, .none),
        StudioIconPreset("person.3.fill", "Tài Khoản", .admin, .cyan, .none),
        StudioIconPreset("tray.full.fill", "Hàng Đợi", .admin, .neutral, .none),
        StudioIconPreset("externaldrive.fill", "Ổ Lưu Trữ", .admin, .neutral, .none),
        StudioIconPreset("memorychip.fill", "CPU / RAM", .admin, .cyan, .none),
        StudioIconPreset("network", "Mạng / API", .admin, .cyan, .none),
        StudioIconPreset("command", "Lệnh Nhanh", .admin, .neutral, .none),
        StudioIconPreset("trash.fill", "Xóa Sạch", .admin, .red, .none),
        StudioIconPreset("square.and.arrow.up", "Xuất File", .admin, .cyan, .none),
        StudioIconPreset("doc.on.doc.fill", "Sao Chép", .admin, .neutral, .none),
        StudioIconPreset("list.bullet.rectangle.fill", "Nhật Ký", .admin, .neutral, .none),
        StudioIconPreset("slider.vertical.3", "Cấu Hình", .admin, .cyan, .none),
        StudioIconPreset("person.2.fill", "Người Online", .admin, .green, .none),
        StudioIconPreset("person.badge.plus", "Đăng Ký Mới", .admin, .cyan, .none),
        StudioIconPreset("person.crop.circle.badge.xmark", "Khóa User", .admin, .red, .none),
        StudioIconPreset("waveform.path.ecg", "Tải Server", .admin, .green, .none),
        StudioIconPreset("gauge.medium", "Hiệu Năng", .admin, .amber, .none),
        StudioIconPreset("flame.fill", "Quá Tải / Hot", .admin, .red, .none),
        StudioIconPreset("arrow.triangle.branch", "Git Branch", .admin, .cyan, .none),
        StudioIconPreset("arrow.triangle.pull", "Pull Request", .admin, .cyan, .none),
        StudioIconPreset("dot.radiowaves.left.and.right", "Realtime WS", .admin, .green, .pulse),
        StudioIconPreset("globe", "Tên Miền / DNS", .admin, .cyan, .none),
        StudioIconPreset("tablecells.fill", "Bảng Dữ Liệu", .admin, .green, .none),
        StudioIconPreset("puzzlepiece.extension.fill", "Extensions", .admin, .cyan, .none),
        StudioIconPreset("ladybug.fill", "Bug / Debug", .admin, .red, .none),
        StudioIconPreset("power.circle.fill", "Bật/Tắt Server", .admin, .green, .none),
        StudioIconPreset("square.stack.3d.up.fill", "Cập Nhật Nóng", .admin, .green, .none),
        StudioIconPreset("dot.squareshape.split.2x2", "Logo Ma Trận", .admin, .cyan, .none),
        StudioIconPreset("paintpalette.fill", "Bảng Màu Theme", .admin, .amber, .none),
        StudioIconPreset("seal.fill", "Kho Nhãn VIP", .admin, .gold, .none),
        StudioIconPreset("rectangle.3.group.fill", "Điều Hướng Tab", .admin, .cyan, .none),
        StudioIconPreset("sparkles.rectangle.stack.fill", "Banner & Popup", .admin, .amber, .none),
        StudioIconPreset("arrow.down.app.fill", "Cập Nhật App", .admin, .cyan, .none),
        StudioIconPreset("doc.badge.plus", "Nạp Tệp JSON", .admin, .cyan, .none),
        StudioIconPreset("arrow.uturn.backward", "Khôi Phục Gốc", .admin, .amber, .none),
        StudioIconPreset("envelope.open.fill", "Hộp Thư Sạch", .admin, .green, .none),
        StudioIconPreset("person.crop.circle.badge.questionmark", "Trống Tài Khoản", .admin, .muted, .none),
        StudioIconPreset("text.bubble.fill", "Lời Nhắn Bảo Trì", .admin, .amber, .none),
        StudioIconPreset("icloud.fill", "iCloud Sync", .admin, .cyan, .none),
        StudioIconPreset("laptopcomputer", "Máy Tính", .admin, .neutral, .none),
        StudioIconPreset("ipad", "iPad", .admin, .neutral, .none)
    ]

    static let statusIcons: [StudioIconPreset] = [
        StudioIconPreset("xmark.circle.fill", "Hủy / Lỗi", .status, .red, .none),
        StudioIconPreset("checkmark.seal.fill", "Xác Nhận", .status, .green, .none),
        StudioIconPreset("checkmark.circle.fill", "Thành Công", .status, .green, .none),
        StudioIconPreset("stop.fill", "Dừng Lại", .status, .amber, .none),
        StudioIconPreset("play.circle.fill", "Chạy Ngay", .status, .green, .none),
        StudioIconPreset("pause.circle.fill", "Tạm Dừng", .status, .amber, .none),
        StudioIconPreset("arrow.triangle.2.circlepath", "Đang Xử Lý", .status, .cyan, .spin),
        StudioIconPreset("rays", "Vòng Tải", .status, .cyan, .spin),
        StudioIconPreset("circle.fill", "Chấm Online", .status, .green, .pulse),
        StudioIconPreset("exclamationmark.triangle.fill", "Cảnh Báo", .status, .amber, .none),
        StudioIconPreset("exclamationmark.octagon.fill", "Lỗi Chặn", .status, .red, .none),
        StudioIconPreset("wifi.slash", "Mất Mạng", .status, .red, .none),
        StudioIconPreset("wrench.and.screwdriver.fill", "Bảo Trì", .status, .amber, .none),
        StudioIconPreset("bell.and.waves.left.and.right.fill", "Thông Báo Đẩy", .status, .cyan, .none),
        StudioIconPreset("tray.fill", "Màn Trống", .status, .muted, .none),
        StudioIconPreset("hourglass", "Đang Chờ", .status, .amber, .none),
        StudioIconPreset("nosign", "Từ Chối", .status, .red, .none),
        StudioIconPreset("lock.shield.fill", "Khóa Bảo Mật", .status, .red, .none),
        StudioIconPreset("arrow.clockwise", "Thử Lại", .status, .cyan, .none),
        StudioIconPreset("exclamationmark.circle.fill", "Báo Đỏ", .status, .red, .none),
        StudioIconPreset("info.circle.fill", "Thông Tin", .status, .cyan, .none),
        StudioIconPreset("lock.fill", "Đã Khóa", .status, .cyan, .none),
        StudioIconPreset("lock.open.fill", "Mở Khóa", .status, .green, .none),
        StudioIconPreset("shield.fill", "Bảo Vệ", .status, .green, .none),
        StudioIconPreset("checkmark.shield.fill", "An Toàn", .status, .green, .none),
        StudioIconPreset("shield.lefthalf.filled", "Tường Lửa", .status, .amber, .none),
        StudioIconPreset("bolt.fill", "Siêu Tốc", .status, .amber, .none),
        StudioIconPreset("wifi", "Wi-Fi", .status, .green, .none),
        StudioIconPreset("antenna.radiowaves.left.and.right", "Phát Sóng", .status, .cyan, .pulse),
        StudioIconPreset("clock.fill", "Lịch Sử / Giờ", .status, .neutral, .none),
        StudioIconPreset("bell.fill", "Chuông Báo", .status, .amber, .none),
        StudioIconPreset("bell.badge.fill", "Có Tin Mới", .status, .red, .none),
        StudioIconPreset("eye.fill", "Hiện Số", .status, .neutral, .none),
        StudioIconPreset("eye.slash.fill", "Đang Ẩn", .status, .neutral, .none),
        StudioIconPreset("power", "Nguồn", .status, .red, .none),
        StudioIconPreset("timer", "Hẹn Giờ Đếm Ngược", .status, .amber, .none),
        StudioIconPreset("sparkle", "Điểm Sáng", .status, .cyan, .none),
        StudioIconPreset("trash", "Xóa", .status, .red, .none),
        StudioIconPreset("doc.on.doc", "Sao Chép Nhanh", .status, .cyan, .none)
    ]

    static let navIcons: [StudioIconPreset] = [
        StudioIconPreset("chevron.left", "Quay Lại <", .nav, .neutral, .none),
        StudioIconPreset("chevron.right", "Đi Tiếp >", .nav, .neutral, .none),
        StudioIconPreset("chevron.down", "Mở Xuống ⌄", .nav, .neutral, .none),
        StudioIconPreset("chevron.up", "Thu Lên ⌃", .nav, .neutral, .none),
        StudioIconPreset("chevron.left.circle.fill", "Nút Lùi", .nav, .neutral, .none),
        StudioIconPreset("xmark", "Đóng ×", .nav, .neutral, .none),
        StudioIconPreset("plus", "Dấu Cộng +", .nav, .cyan, .none),
        StudioIconPreset("minus", "Dấu Trừ −", .nav, .neutral, .none),
        StudioIconPreset("ellipsis", "Ba Chấm ⋯", .nav, .neutral, .none),
        StudioIconPreset("ellipsis.circle.fill", "Xem Thêm", .nav, .neutral, .none),
        StudioIconPreset("line.3.horizontal", "Menu ≡", .nav, .neutral, .none),
        StudioIconPreset("square.grid.2x2.fill", "Danh Mục", .nav, .cyan, .none),
        StudioIconPreset("line.3.horizontal.decrease", "Lọc ≡", .nav, .neutral, .none),
        StudioIconPreset("line.3.horizontal.decrease.circle", "Bộ Lọc", .nav, .cyan, .none),
        StudioIconPreset("slider.horizontal.3", "Tùy Lọc", .nav, .cyan, .none),
        StudioIconPreset("arrow.up.arrow.down", "Đảo Chiều", .nav, .neutral, .none),
        StudioIconPreset("arrow.up.right", "Xu Hướng ↗", .nav, .cyan, .none),
        StudioIconPreset("faceid", "Face ID", .nav, .green, .none),
        StudioIconPreset("touchid", "Touch ID", .nav, .red, .none),
        StudioIconPreset("battery.100", "Pin 100%", .nav, .green, .none),
        StudioIconPreset("battery.25", "Pin Yếu", .nav, .red, .none),
        StudioIconPreset("cellularbars", "Sóng 5G", .nav, .neutral, .none),
        StudioIconPreset("location.fill", "Định Vị", .nav, .cyan, .none),
        StudioIconPreset("location.circle.fill", "Vị Trí Hiện Tại", .nav, .green, .none),
        StudioIconPreset("scope", "Tâm Bản Đồ", .nav, .cyan, .none),
        StudioIconPreset("map.fill", "Bản Đồ", .nav, .green, .none),
        StudioIconPreset("paperclip", "Đính Kèm", .nav, .neutral, .none),
        StudioIconPreset("mic.slash.fill", "Tắt Micro", .nav, .red, .none),
        StudioIconPreset("speaker.slash.fill", "Tắt Loa", .nav, .red, .none),
        StudioIconPreset("arrow.up.left.and.arrow.down.right", "Toàn Màn", .nav, .neutral, .none),
        StudioIconPreset("arrow.down.right.and.arrow.up.left", "Thu Nhỏ", .nav, .neutral, .none),
        StudioIconPreset("arrow.counterclockwise", "Hoàn Tác", .nav, .neutral, .none),
        StudioIconPreset("photo.fill", "Thư Viện Ảnh", .nav, .cyan, .none),
        StudioIconPreset("face.smiling", "Sticker / Emoji", .nav, .amber, .none),
        StudioIconPreset("flashlight.off.fill", "Đèn Flash Tắt", .nav, .neutral, .none),
        StudioIconPreset("flashlight.on.fill", "Đèn Flash Bật", .nav, .amber, .none),
        StudioIconPreset("arrow.down.left", "Tiền Vào", .nav, .green, .none),
        StudioIconPreset("rectangle.portrait.and.arrow.right", "Đăng Xuất", .nav, .red, .none),
        StudioIconPreset("arrow.up", "Mũi Tên Lên", .nav, .neutral, .none),
        StudioIconPreset("arrow.down", "Mũi Tên Xuống", .nav, .neutral, .none),
        StudioIconPreset("square.3.layers.3d", "Lớp Hiển Thị", .nav, .cyan, .none),
        StudioIconPreset("textformat.size", "Cỡ Chữ", .nav, .neutral, .none)
    ]

    static let outlineIcons: [StudioIconPreset] = [
        StudioIconPreset("heart", "Tim Rỗng", .outline, .neutral, .none),
        StudioIconPreset("hand.thumbsup", "Like Rỗng", .outline, .neutral, .none),
        StudioIconPreset("hand.thumbsdown", "Like Ngược Rỗng", .outline, .neutral, .none),
        StudioIconPreset("hand.thumbsdown.fill", "Like Ngược Đặc", .outline, .neutral, .none),
        StudioIconPreset("star", "Sao Rỗng", .outline, .neutral, .none),
        StudioIconPreset("bookmark", "Lưu Rỗng", .outline, .neutral, .none),
        StudioIconPreset("bell", "Chuông Rỗng", .outline, .neutral, .none),
        StudioIconPreset("circle", "Ô Chọn Trống", .outline, .neutral, .none),
        StudioIconPreset("square", "Checkbox Trống", .outline, .neutral, .none),
        StudioIconPreset("checkmark.square.fill", "Checkbox Đã Tích", .outline, .green, .none),
        StudioIconPreset("eye", "Mắt Rỗng", .outline, .neutral, .none),
        StudioIconPreset("mic", "Mic Rỗng", .outline, .neutral, .none),
        StudioIconPreset("speaker.wave.2", "Loa Rỗng", .outline, .neutral, .none),
        StudioIconPreset("play.circle", "Phát Rỗng", .outline, .cyan, .none),
        StudioIconPreset("pause.circle", "Dừng Rỗng", .outline, .amber, .none),
        StudioIconPreset("lock", "Khóa Rỗng", .outline, .cyan, .none),
        StudioIconPreset("plus.circle", "Cộng Rỗng", .outline, .cyan, .none),
        StudioIconPreset("house", "Home Rỗng", .outline, .neutral, .none),
        StudioIconPreset("person", "Hồ Sơ Rỗng", .outline, .neutral, .none),
        StudioIconPreset("bubble.left", "Bình Luận Rỗng", .outline, .neutral, .none),
        StudioIconPreset("paperplane", "Gửi Rỗng", .outline, .neutral, .none),
        StudioIconPreset("cart", "Giỏ Rỗng", .outline, .neutral, .none),
        StudioIconPreset("bag", "Túi Rỗng", .outline, .neutral, .none),
        StudioIconPreset("tag", "Thẻ Rỗng", .outline, .neutral, .none),
        StudioIconPreset("flame", "Lửa Rỗng", .outline, .amber, .none),
        StudioIconPreset("crown", "VIP Rỗng", .outline, .amber, .none)
    ]

    static let serviceIcons: [StudioIconPreset] = [
        StudioIconPreset("qrcode.viewfinder", "Quét QR", .service, .cyan, .none),
        StudioIconPreset("qrcode", "Mã QR", .service, .neutral, .none),
        StudioIconPreset("wallet.pass.fill", "Ví Tiền", .service, .cyan, .none),
        StudioIconPreset("creditcard.fill", "Thẻ / Nguồn Tiền", .service, .cyan, .none),
        StudioIconPreset("banknote.fill", "Tiền Mặt", .service, .green, .none),
        StudioIconPreset("arrow.left.arrow.right", "Chuyển Tiền", .service, .cyan, .none),
        StudioIconPreset("arrow.down.circle.fill", "Nạp Tiền", .service, .green, .none),
        StudioIconPreset("arrow.up.circle.fill", "Rút Tiền", .service, .amber, .none),
        StudioIconPreset("drop.fill", "Hóa Đơn Nước", .service, .cyan, .none),
        StudioIconPreset("iphone", "Nạp Điện Thoại", .service, .cyan, .none),
        StudioIconPreset("airplane", "Vé Máy Bay", .service, .cyan, .none),
        StudioIconPreset("heart.circle.fill", "Túi / Heo Đất", .service, .red, .none),
        StudioIconPreset("cart.fill", "Giỏ Hàng", .service, .cyan, .none),
        StudioIconPreset("bag.fill", "Mua Ngay / Đi Chợ", .service, .cyan, .none),
        StudioIconPreset("shippingbox.fill", "Đơn Hàng / Giao", .service, .amber, .none),
        StudioIconPreset("box.truck.fill", "Vận Chuyển", .service, .green, .none),
        StudioIconPreset("storefront.fill", "Cửa Hàng / Mall", .service, .cyan, .none),
        StudioIconPreset("tag.fill", "Mã Giảm Giá", .service, .red, .none),
        StudioIconPreset("ticket.fill", "Voucher", .service, .amber, .none),
        StudioIconPreset("percent", "Khuyến Mãi", .service, .red, .none),
        StudioIconPreset("gift.fill", "Quà & Ưu Đãi", .service, .amber, .none),
        StudioIconPreset("car.fill", "Ô Tô / GrabCar", .service, .green, .none),
        StudioIconPreset("bicycle", "Xe Máy / Bike", .service, .green, .none),
        StudioIconPreset("fork.knife", "Đồ Ăn / Food", .service, .amber, .none),
        StudioIconPreset("mappin.and.ellipse", "Điểm Đón / Đến", .service, .red, .none),
        StudioIconPreset("building.2.fill", "Công Ty / Địa Chỉ", .service, .neutral, .none),
        StudioIconPreset("phone.fill", "Gọi Tài Xế / CSKH", .service, .green, .none),
        StudioIconPreset("headphones", "Hỗ Trợ 24/7", .service, .cyan, .none),
        StudioIconPreset("doc.text.fill", "Hóa Đơn / Biên Lai", .service, .neutral, .none),
        StudioIconPreset("list.bullet.rectangle.fill", "Lịch Sử / Hoạt Động", .service, .neutral, .none),
        StudioIconPreset("star.fill", "Đánh Giá Sao", .service, .amber, .none),
        StudioIconPreset("flame.fill", "Flash Sale / Hot", .service, .red, .none),
        StudioIconPreset("sparkles", "Dịch Vụ VIP", .service, .cyan, .none),
        StudioIconPreset("play.rectangle.fill", "Video Shop", .service, .cyan, .none)
    ]

    static let socialIcons: [StudioIconPreset] = [
        StudioIconPreset("heart.fill", "Thả Tim", .social, .red, .none),
        StudioIconPreset("bubble.left.fill", "Bình Luận", .social, .neutral, .none),
        StudioIconPreset("bubble.right.fill", "Tin Nhắn / Chat", .social, .cyan, .none),
        StudioIconPreset("paperplane.fill", "Gửi / DM", .social, .cyan, .none),
        StudioIconPreset("bookmark.fill", "Lưu Lại", .social, .amber, .none),
        StudioIconPreset("arrowshape.turn.up.right.fill", "Chia Sẻ", .social, .neutral, .none),
        StudioIconPreset("music.note", "Âm Nhạc", .social, .cyan, .none),
        StudioIconPreset("music.note.list", "Playlist", .social, .cyan, .none),
        StudioIconPreset("video.fill", "Video / Live", .social, .red, .none),
        StudioIconPreset("camera.fill", "Chụp / Quét Ảnh", .social, .neutral, .none),
        StudioIconPreset("mic.fill", "Micro / Voice", .social, .cyan, .none),
        StudioIconPreset("play.fill", "Phát", .social, .neutral, .none),
        StudioIconPreset("pause.fill", "Tạm Dừng", .social, .neutral, .none),
        StudioIconPreset("forward.fill", "Bài Sau", .social, .neutral, .none),
        StudioIconPreset("backward.fill", "Bài Trước", .social, .neutral, .none),
        StudioIconPreset("speaker.wave.2.fill", "Âm Lượng", .social, .neutral, .none),
        StudioIconPreset("plus.app.fill", "Đăng Bài", .social, .cyan, .none),
        StudioIconPreset("plus.circle.fill", "Thêm Mới", .social, .cyan, .none),
        StudioIconPreset("house.fill", "Trang Chủ", .social, .neutral, .none),
        StudioIconPreset("magnifyingglass", "Tìm Kiếm", .social, .neutral, .none),
        StudioIconPreset("person.fill", "Hồ Sơ / Tôi", .social, .neutral, .none),
        StudioIconPreset("person.2.fill", "Bạn Bè / Follow", .social, .cyan, .none),
        StudioIconPreset("flame.fill", "Xu Hướng", .social, .red, .none),
        StudioIconPreset("tv.fill", "Phát Live", .social, .red, .none),
        StudioIconPreset("airplayvideo", "Cast / AirPlay", .social, .neutral, .none),
        StudioIconPreset("shuffle", "Trộn Bài", .social, .green, .none),
        StudioIconPreset("repeat", "Lặp Lại", .social, .cyan, .none),
        StudioIconPreset("gobackward.10", "Tua Lùi 10s", .social, .neutral, .none),
        StudioIconPreset("goforward.10", "Tua Tới 10s", .social, .neutral, .none),
        StudioIconPreset("captions.bubble.fill", "Phụ Đề CC", .social, .neutral, .none),
        StudioIconPreset("square.and.pencil", "Soạn Tin", .social, .cyan, .none),
        StudioIconPreset("number", "Kênh # Text", .social, .muted, .none),
        StudioIconPreset("megaphone.fill", "Kênh Channel", .social, .cyan, .none),
        StudioIconPreset("waveform", "Âm Thanh Voice", .social, .green, .none),
        StudioIconPreset("hifispeaker.fill", "Loa / Thiết Bị", .social, .green, .none),
        StudioIconPreset("at", "Threads @", .social, .neutral, .none),
        StudioIconPreset("bubble.left.and.bubble.right.fill", "X / Thảo Luận", .social, .neutral, .none),
        StudioIconPreset("film.fill", "Rạp Phim / Video", .social, .cyan, .none),
        StudioIconPreset("face.smiling.fill", "Cảm Xúc", .social, .amber, .none)
    ]

    static let financeIcons: [StudioIconPreset] = [
        StudioIconPreset("chart.line.uptrend.xyaxis", "Tăng Trưởng", .finance, .green, .none),
        StudioIconPreset("chart.bar.fill", "Biểu Đồ Cột", .finance, .cyan, .none),
        StudioIconPreset("chart.pie.fill", "Tỷ Trọng", .finance, .amber, .none),
        StudioIconPreset("bitcoinsign.circle.fill", "Bitcoin", .finance, .amber, .none),
        StudioIconPreset("dollarsign.circle.fill", "USD / Coin", .finance, .green, .none),
        StudioIconPreset("arrow.up.right", "Mua / Long", .finance, .green, .none),
        StudioIconPreset("arrow.down.right", "Bán / Short", .finance, .red, .none),
        StudioIconPreset("arrow.2.squarepath", "Swap Coin", .finance, .cyan, .none),
        StudioIconPreset("building.columns.fill", "Ngân Hàng", .finance, .cyan, .none),
        StudioIconPreset("key.fill", "Private Key", .finance, .amber, .none),
        StudioIconPreset("globe", "Mạng Web3", .finance, .cyan, .none),
        StudioIconPreset("cpu.fill", "Mining / Node", .finance, .cyan, .none),
        StudioIconPreset("cube.transparent.fill", "Blockchain", .finance, .purple, .none),
        StudioIconPreset("link", "Liên Kết / Link", .finance, .cyan, .none),
        StudioIconPreset("wallet.pass.fill", "Ví Crypto", .finance, .cyan, .none),
        StudioIconPreset("slider.horizontal.3", "Lọc Lệnh", .finance, .neutral, .none),
        StudioIconPreset("waveform.path.ecg", "Biến Động", .finance, .green, .none),
        StudioIconPreset("gauge.medium", "Tốc Độ / Đòn Bẩy", .finance, .amber, .none),
        StudioIconPreset("briefcase.fill", "Danh Mục", .finance, .cyan, .none),
        StudioIconPreset("signature", "Ký Giao Dịch", .finance, .neutral, .none),
        StudioIconPreset("arrow.up.arrow.down", "Đổi / Swap", .finance, .cyan, .none),
        StudioIconPreset("flame.fill", "Coin Hot", .finance, .red, .none),
        StudioIconPreset("sparkles", "Staking / Earn", .finance, .amber, .none),
        StudioIconPreset("bell.badge.fill", "Cảnh Báo Giá", .finance, .amber, .none),
        StudioIconPreset("compass.drawing", "dApp Browser", .finance, .cyan, .none),
        StudioIconPreset("photo.stack.fill", "NFTs Gallery", .finance, .purple, .none)
    ]

    static let lifeIcons: [StudioIconPreset] = [
        StudioIconPreset("crown.fill", "Vương Miện VIP", .life, .amber, .none),
        StudioIconPreset("diamond.fill", "Kim Cương", .life, .cyan, .none),
        StudioIconPreset("gamecontroller.fill", "Tay Cầm Game", .life, .cyan, .none),
        StudioIconPreset("trophy.fill", "Cúp Hạng", .life, .amber, .none),
        StudioIconPreset("rosette", "Huy Chương", .life, .amber, .none),
        StudioIconPreset("bolt.shield.fill", "Giáp / Buff", .life, .purple, .none),
        StudioIconPreset("medal.fill", "Thành Tích", .life, .amber, .none),
        StudioIconPreset("book.fill", "Sách / Học", .life, .cyan, .none),
        StudioIconPreset("heart.text.square.fill", "Sức Khỏe", .life, .red, .none),
        StudioIconPreset("figure.run", "Thể Thao", .life, .green, .none),
        StudioIconPreset("cup.and.saucer.fill", "Cà Phê", .life, .amber, .none),
        StudioIconPreset("leaf.fill", "Xanh / Eco", .life, .green, .none),
        StudioIconPreset("sun.max.fill", "Ban Ngày", .life, .amber, .none),
        StudioIconPreset("moon.stars.fill", "Ban Đêm", .life, .purple, .none),
        StudioIconPreset("paintbrush.fill", "Thiết Kế", .life, .cyan, .none),
        StudioIconPreset("wand.and.stars", "Phép Màu AI", .life, .purple, .none),
        StudioIconPreset("calendar", "Lịch Trình", .life, .cyan, .none),
        StudioIconPreset("checklist", "Công Việc", .life, .green, .none),
        StudioIconPreset("note.text", "Ghi Chú", .life, .neutral, .none),
        StudioIconPreset("envelope.fill", "Hộp Thư", .life, .cyan, .none),
        StudioIconPreset("pin.fill", "Đã Ghim", .life, .red, .none),
        StudioIconPreset("flag.fill", "Đánh Dấu", .life, .amber, .none),
        StudioIconPreset("hand.thumbsup.fill", "Thích", .life, .cyan, .none),
        StudioIconPreset("hand.raised.fill", "Chặn / Dừng", .life, .red, .none),
        StudioIconPreset("snowflake", "Băng Tuyết", .life, .cyan, .none),
        StudioIconPreset("moon.fill", "Chế Độ Tối", .life, .purple, .none),
        StudioIconPreset("bed.double.fill", "Khách Sạn", .life, .cyan, .none),
        StudioIconPreset("cross.case.fill", "Y Tế", .life, .red, .none),
        StudioIconPreset("pills.fill", "Thuốc / Sức Khỏe", .life, .green, .none),
        StudioIconPreset("figure.walk", "Đi Bộ", .life, .green, .none),
        StudioIconPreset("ruler.fill", "Thước Đo", .life, .amber, .none)
    ]

    static var allIcons: [StudioIconPreset] {
        adminIcons + statusIcons + navIcons + outlineIcons + serviceIcons + socialIcons + financeIcons + lifeIcons
    }

    static func icons(in group: StudioIconGroup) -> [StudioIconPreset] {
        switch group {
        case .admin:   return adminIcons
        case .status:  return statusIcons
        case .nav:     return navIcons
        case .outline: return outlineIcons
        case .service: return serviceIcons
        case .social:  return socialIcons
        case .finance: return financeIcons
        case .life:    return lifeIcons
        }
    }

    static func oppositeSymbol(for symbol: String) -> String {
        let pairs: [String: String] = [
            "heart": "heart.fill", "heart.fill": "heart",
            "star": "star.fill", "star.fill": "star",
            "bookmark": "bookmark.fill", "bookmark.fill": "bookmark",
            "bell": "bell.fill", "bell.fill": "bell.slash.fill",
            "hand.thumbsup": "hand.thumbsup.fill", "hand.thumbsup.fill": "hand.thumbsup",
            "hand.thumbsdown": "hand.thumbsdown.fill", "hand.thumbsdown.fill": "hand.thumbsdown",
            "circle": "checkmark.circle.fill", "checkmark.circle.fill": "circle",
            "square": "checkmark.square.fill", "checkmark.square.fill": "square",
            "eye": "eye.slash.fill", "eye.fill": "eye.slash.fill", "eye.slash.fill": "eye.fill",
            "mic": "mic.slash.fill", "mic.fill": "mic.slash.fill", "mic.slash.fill": "mic.fill",
            "play.fill": "pause.fill", "pause.fill": "play.fill",
            "lock": "lock.open.fill", "lock.fill": "lock.open.fill", "lock.open.fill": "lock.fill",
            "wifi": "wifi.slash", "wifi.slash": "wifi"
        ]
        return pairs[symbol] ?? "checkmark.circle.fill"
    }

    static let quickAltSymbols: [String] = [
        "checkmark.circle.fill", "xmark.circle.fill", "heart.fill", "heart",
        "bookmark.fill", "star.fill", "lock.open.fill", "lock.fill",
        "eye.slash.fill", "eye.fill", "pause.circle.fill", "play.circle.fill",
        "hand.thumbsdown.fill", "bell.slash.fill", "flame.fill", "bolt.fill", "crown.fill"
    ]
}

// MARK: - Complete Static Badge Catalog (12 Styles · 260+ Presets)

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
    case admin   = "admin"
    case status  = "status"
    case service = "service"
    case social  = "social"
    case finance = "finance"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .admin:   return "Admin"
        case .status:  return "Trạng Thái"
        case .service: return "Dịch Vụ"
        case .social:  return "MXH"
        case .finance: return "Crypto"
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

    init(_ text: String, _ style: StudioBadgeStyle, _ tone: StudioSemanticTone, _ symbol: String = "", _ group: StudioBadgeGroup = .admin, _ motion: StudioMotionEffect = .none) {
        self.id = "\(group.rawValue)_\(style.rawValue)_\(text)"
        self.text = text
        self.style = style
        self.tone = tone
        self.symbol = symbol
        self.group = group
        self.defaultMotion = motion
    }
}

enum StudioBadgeCatalog {
    static let adminBadges: [StudioBadgePreset] = [
        StudioBadgePreset("SERVER ONLINE", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("SERVER BẢO TRÌ", .dotPill, .red, "", .admin, .pulse),
        StudioBadgePreset("HẸN BẢO TRÌ", .dotPill, .amber, "", .admin, .pulse),
        StudioBadgePreset("BẬT", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("TẮT", .softPill, .muted, "", .admin, .none),
        StudioBadgePreset("KHÓA", .softPill, .red, "", .admin, .none),
        StudioBadgePreset("Khóa cứng", .iconPill, .green, "lock.fill", .admin, .none),
        StudioBadgePreset("+ Tạo", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("+ Thêm", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("+ Đăng", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Bật hết", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Tắt hết", .softPill, .red, "", .admin, .none),
        StudioBadgePreset("Đọc hết", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Chưa lưu", .softPill, .amber, "", .admin, .none),
        StudioBadgePreset("CHỜ BẬT", .plainText, .muted, "", .admin, .none),
        StudioBadgePreset("ĐANG CANH", .plainText, .green, "", .admin, .none),
        StudioBadgePreset("CHỜ KÍCH HOẠT", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("AN TOÀN", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("BOT-01", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-02", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-03", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-04", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-05", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-06", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("BOT-07", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("48/48", .plainText, .gold, "", .admin, .none),
        StudioBadgePreset("10/10", .plainText, .gold, "", .admin, .none),
        StudioBadgePreset("0đ", .plainText, .gold, "", .admin, .none),
        StudioBadgePreset("10K", .softPill, .neutral, "", .admin, .none),
        StudioBadgePreset("50K", .softPill, .neutral, "", .admin, .none),
        StudioBadgePreset("100K", .softPill, .neutral, "", .admin, .none),
        StudioBadgePreset("500K", .softPill, .neutral, "", .admin, .none),
        StudioBadgePreset("30s", .softPill, .amber, "", .admin, .none),
        StudioBadgePreset("5p", .outlinePill, .amber, "", .admin, .none),
        StudioBadgePreset("v1.0", .plainText, .cyan, "", .admin, .none),
        StudioBadgePreset("7 gói", .plainText, .green, "", .admin, .none),
        StudioBadgePreset("Menu", .iconPill, .muted, "chevron.left", .admin, .none),
        StudioBadgePreset("Nền tảng", .iconPill, .muted, "chevron.left", .admin, .none),
        StudioBadgePreset("Dán", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("main", .outlinePill, .neutral, "", .admin, .none),
        StudioBadgePreset("ARM64", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("IPA", .solidPill, .cyan, "", .admin, .none),
        StudioBadgePreset("ONLINE", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Đang Build", .iconPill, .cyan, "arrow.triangle.2.circlepath", .admin, .spin),
        StudioBadgePreset("Tài khoản", .iconPill, .cyan, "person.3.fill", .admin, .none),
        StudioBadgePreset("Làm mới", .iconPill, .cyan, "arrow.clockwise", .admin, .none),
        StudioBadgePreset("Hủy Cloud", .iconPill, .red, "xmark.circle.fill", .admin, .none),
        StudioBadgePreset("Dừng Theo Dõi", .iconPill, .amber, "stop.fill", .admin, .none),
        StudioBadgePreset("Tải Log", .iconPill, .amber, "arrow.down.doc.fill", .admin, .none),
        StudioBadgePreset("Đang Online", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Tổng User", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("Đăng ký mới", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Uptime 99.98%", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Ping 18ms", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("CPU 24%", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("RAM 62%", .softPill, .amber, "", .admin, .none),
        StudioBadgePreset("Bảo trì: TẮT", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("Bảo trì: BẬT", .solidPill, .amber, "", .admin, .none),
        StudioBadgePreset("Tường lửa WAF", .iconPill, .green, "checkmark.shield.fill", .admin, .none),
        StudioBadgePreset("Khóa tài khoản", .outlinePill, .red, "", .admin, .none),
        StudioBadgePreset("Cấp VIP", .solidPill, .amber, "", .admin, .none),
        StudioBadgePreset("Khởi động lại", .outlinePill, .amber, "", .admin, .none),
        StudioBadgePreset("Ready", .dotPill, .green, "", .admin, .pulse),
        StudioBadgePreset("Production", .softPill, .cyan, "", .admin, .none),
        StudioBadgePreset("Rollback", .outlinePill, .amber, "", .admin, .none),
        StudioBadgePreset("RLS Bật", .iconPill, .green, "lock.shield.fill", .admin, .none),
        StudioBadgePreset("200 OK", .softPill, .green, "", .admin, .none),
        StudioBadgePreset("502 Error", .softPill, .red, "", .admin, .none),
        StudioBadgePreset("Cảnh báo quá tải", .iconPill, .red, "exclamationmark.triangle.fill", .admin, .none),
        StudioBadgePreset("Tấn công DDoS", .iconPill, .red, "flame.fill", .admin, .none),
        StudioBadgePreset("Backup Xong", .iconPill, .green, "checkmark.seal.fill", .admin, .none),
        StudioBadgePreset("Actions Xanh", .iconPill, .green, "checkmark.circle.fill", .admin, .none),
        StudioBadgePreset("Urgent", .solidPill, .red, "", .admin, .none),
        StudioBadgePreset("In Progress", .dotPill, .amber, "", .admin, .pulse),
        StudioBadgePreset("•", .counterDot, .red, "", .admin, .none)
    ]

    static let statusBadges: [StudioBadgePreset] = [
        StudioBadgePreset("Online", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Offline", .dotPill, .red, "", .status, .none),
        StudioBadgePreset("Đang chạy", .dotPill, .cyan, "", .status, .pulse),
        StudioBadgePreset("Đang xử lý", .iconPill, .amber, "arrow.triangle.2.circlepath", .status, .spin),
        StudioBadgePreset("Thành công", .iconPill, .green, "checkmark.seal.fill", .status, .none),
        StudioBadgePreset("Hoàn thành", .dotPill, .green, "", .status, .none),
        StudioBadgePreset("Chờ duyệt", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Tạm dừng", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Thất bại", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Đã hủy", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Hoàn tiền", .softPill, .cyan, "", .status, .none),
        StudioBadgePreset("Bảo trì", .dotPill, .amber, "", .status, .pulse),
        StudioBadgePreset("Đã liên kết", .iconPill, .green, "checkmark.circle.fill", .status, .none),
        StudioBadgePreset("Đã xác thực", .iconPill, .green, "checkmark.seal.fill", .status, .none),
        StudioBadgePreset("Đang bảo vệ", .iconPill, .green, "checkmark.shield.fill", .status, .none),
        StudioBadgePreset("Đang tìm xe", .dotPill, .amber, "", .status, .pulse),
        StudioBadgePreset("Tài xế đang đến", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đang di chuyển", .dotPill, .cyan, "", .status, .pulse),
        StudioBadgePreset("Hoàn tất", .softPill, .green, "", .status, .none),
        StudioBadgePreset("Số dư không đủ", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Sai mã PIN / OTP", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Mã hết lượt dùng", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Mất kết nối mạng", .iconPill, .red, "wifi.slash", .status, .none),
        StudioBadgePreset("Hệ thống bảo trì", .iconPill, .amber, "wrench.and.screwdriver.fill", .status, .none),
        StudioBadgePreset("Đang xử lý...", .iconPill, .cyan, "arrow.triangle.2.circlepath", .status, .spin),
        StudioBadgePreset("Vượt hạn mức", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Hết phiên ĐN", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Hết hàng", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Không có tài xế", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Sai link mục tiêu", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Card Declined", .softPill, .red, "", .status, .none),
        StudioBadgePreset("Nhận +500.000đ", .iconPill, .green, "arrow.down.left", .status, .none),
        StudioBadgePreset("Chuyển tiền thành công", .iconPill, .green, "checkmark.seal.fill", .status, .none),
        StudioBadgePreset("Hoàn tiền +25.000đ", .iconPill, .cyan, "sparkles", .status, .none),
        StudioBadgePreset("Nạp tiền thành công", .iconPill, .green, "arrow.down.circle.fill", .status, .none),
        StudioBadgePreset("Tài xế đang tới (2p)", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đơn đang giao tới bạn", .iconPill, .cyan, "box.truck.fill", .status, .none),
        StudioBadgePreset("Đơn hàng hoàn tất", .iconPill, .green, "shippingbox.fill", .status, .none),
        StudioBadgePreset("Voucher mới sắp hết", .iconPill, .amber, "ticket.fill", .status, .none),
        StudioBadgePreset("Cảnh báo đăng nhập", .iconPill, .red, "lock.shield.fill", .status, .none),
        StudioBadgePreset("Chưa có dữ liệu", .outlinePill, .muted, "", .status, .none),
        StudioBadgePreset("Nạp thêm ngay", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Thử lại", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Chờ xác nhận", .softPill, .amber, "", .status, .none),
        StudioBadgePreset("Chờ lấy hàng", .softPill, .cyan, "", .status, .none),
        StudioBadgePreset("Đang giao", .dotPill, .green, "", .status, .pulse),
        StudioBadgePreset("Đã giao", .softPill, .green, "", .status, .none),
        StudioBadgePreset("Còn hàng", .softPill, .green, "", .status, .none),
        StudioBadgePreset("•", .counterDot, .red, "", .status, .none),
        StudioBadgePreset("00:00:00", .countdown, .red, "", .status, .none),
        StudioBadgePreset("Đã khóa", .iconPill, .cyan, "lock.fill", .status, .none)
    ]

    static let serviceBadges: [StudioBadgePreset] = [
        StudioBadgePreset("Dịch Vụ Pro", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Số dư", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Tạo đơn", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Đơn hàng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Chọn server", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Link mục tiêu", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Số lượng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Bảo hành", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Nhanh", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Auto", .dotPill, .green, "", .service, .pulse),
        StudioBadgePreset("VIP", .solidPill, .amber, "", .service, .none),
        StudioBadgePreset("Chi tiết", .outlinePill, .neutral, "", .service, .none),
        StudioBadgePreset("Hỗ trợ", .iconPill, .cyan, "headphones", .service, .none),
        StudioBadgePreset("Ví MoMo", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Nạp/Rút", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Ngân hàng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Heo Đất", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Du lịch", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Trả góp", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Quà của tôi", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Tất cả dịch vụ", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Smart OTP", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Gửi lại mã", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Thu thập", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Dùng ngay", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Hạng Vàng", .solidPill, .amber, "", .service, .none),
        StudioBadgePreset("Đổi mã PIN", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Đăng xuất", .outlinePill, .red, "", .service, .none),
        StudioBadgePreset("Tải ảnh QR", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Đặt vé", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Sinh lời", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Miễn lãi", .softPill, .purple, "", .service, .none),
        StudioBadgePreset("Nạp tiền", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Rút tiền", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Nhận tiền", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Quét mã", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Ảnh QR", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Mã QR", .outlinePill, .neutral, "", .service, .none),
        StudioBadgePreset("Chuyển tiền", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Nguồn tiền", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Ví Trả Sau", .softPill, .purple, "", .service, .none),
        StudioBadgePreset("Túi Thần Tài", .softPill, .red, "", .service, .none),
        StudioBadgePreset("Hóa đơn", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Nạp ĐT", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Data", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Vé phim", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Xem thêm", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Biên lai", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Nhập PIN", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Miễn phí", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Xác nhận", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Tiếp tục", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Sao chép", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Chia sẻ", .outlinePill, .neutral, "", .service, .none),
        StudioBadgePreset("Ô tô", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Xe máy", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Đồ ăn", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Giao hàng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Điểm đón", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Điểm đến", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Lộ trình", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Đặt xe", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Ưu tiên", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Tiết kiệm", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Tiền mặt", .outlinePill, .neutral, "", .service, .none),
        StudioBadgePreset("Thẻ / Ví", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("An toàn", .iconPill, .cyan, "shield.fill", .service, .none),
        StudioBadgePreset("Hủy chuyến", .outlinePill, .red, "", .service, .none),
        StudioBadgePreset("Nhà riêng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Công ty", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Hoạt động", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("MALL", .solidPill, .red, "", .service, .none),
        StudioBadgePreset("Yêu thích", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Yêu thích+", .solidPill, .red, "", .service, .none),
        StudioBadgePreset("Chính hãng", .iconPill, .red, "checkmark.seal.fill", .service, .none),
        StudioBadgePreset("Freeship", .softPill, .green, "", .service, .none),
        StudioBadgePreset("Freeship Xtra", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Flash Sale", .solidPill, .red, "", .service, .none),
        StudioBadgePreset("Voucher", .softPill, .amber, "", .service, .none),
        StudioBadgePreset("ShopeePay", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Shopee Live", .solidPill, .red, "", .service, .none),
        StudioBadgePreset("Giỏ hàng", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Thêm vào giỏ", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Mua ngay", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Thanh toán", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Đặt hàng", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Phân loại", .outlinePill, .neutral, "", .service, .none),
        StudioBadgePreset("Địa chỉ", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Vận chuyển", .plainText, .neutral, "", .service, .none),
        StudioBadgePreset("Chat ngay", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Xem Shop", .outlinePill, .cyan, "", .service, .none),
        StudioBadgePreset("Theo dõi", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Đánh giá", .starRating, .amber, "", .service, .none),
        StudioBadgePreset("Giá gốc", .strikePrice, .neutral, "", .service, .none),
        StudioBadgePreset("Bán chạy", .softPill, .red, "", .service, .none),
        StudioBadgePreset("Ưu đãi", .softPill, .amber, "", .service, .none),
        StudioBadgePreset("Khuyến mãi", .softPill, .red, "", .service, .none),
        StudioBadgePreset("Hot", .solidPill, .red, "", .service, .none),
        StudioBadgePreset("Mới", .softPill, .cyan, "", .service, .none),
        StudioBadgePreset("Lưu", .solidPill, .cyan, "", .service, .none),
        StudioBadgePreset("Đóng", .outlinePill, .neutral, "", .service, .none)
    ]

    static let socialBadges: [StudioBadgePreset] = [
        StudioBadgePreset("LIVE", .solidPill, .red, "", .social, .none),
        StudioBadgePreset("Đang Follow", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("Dành cho bạn", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("Follow", .solidPill, .red, "", .social, .none),
        StudioBadgePreset("Tích Xanh", .iconPill, .cyan, "checkmark.seal.fill", .social, .none),
        StudioBadgePreset("Âm thanh gốc", .iconPill, .neutral, "music.note", .social, .none),
        StudioBadgePreset("Bình luận", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("· Tác giả", .plainText, .cyan, "", .social, .none),
        StudioBadgePreset("Trả lời", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("Xem câu trả lời", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("Tìm kiếm:", .plainText, .neutral, "", .social, .none),
        StudioBadgePreset("HD", .outlinePill, .cyan, "", .social, .none),
        StudioBadgePreset("4K HDR", .outlinePill, .amber, "", .social, .none),
        StudioBadgePreset("Đăng ký", .solidPill, .red, "", .social, .none),
        StudioBadgePreset("Đã đăng ký", .softPill, .neutral, "", .social, .none),
        StudioBadgePreset("Shorts", .solidPill, .red, "", .social, .none),
        StudioBadgePreset("Top 10", .solidPill, .red, "", .social, .none),
        StudioBadgePreset("Nitro", .solidPill, .purple, "", .social, .none),
        StudioBadgePreset("Premium", .solidPill, .amber, "", .social, .none),
        StudioBadgePreset("Nhắc tôi", .outlinePill, .neutral, "", .social, .none),
        StudioBadgePreset("Phát", .solidPill, .neutral, "", .social, .none),
        StudioBadgePreset("Tải về", .softPill, .green, "", .social, .none),
        StudioBadgePreset("•", .counterDot, .red, "", .social, .none)
    ]

    static let financeBadges: [StudioBadgePreset] = [
        StudioBadgePreset("LONG", .solidPill, .green, "", .finance, .none),
        StudioBadgePreset("SHORT", .solidPill, .red, "", .finance, .none),
        StudioBadgePreset("BTC/USDT", .plainText, .neutral, "", .finance, .none),
        StudioBadgePreset("SPOT", .outlinePill, .amber, "", .finance, .none),
        StudioBadgePreset("WEB3", .softPill, .purple, "", .finance, .none),
        StudioBadgePreset("00:00:00", .countdown, .amber, "", .finance, .none),
        StudioBadgePreset("Giá cũ", .strikePrice, .neutral, "", .finance, .none),
        StudioBadgePreset("1H", .softPill, .cyan, "", .finance, .none),
        StudioBadgePreset("Đã xác minh", .iconPill, .green, "checkmark.shield.fill", .finance, .none),
        StudioBadgePreset("VIP PRO", .solidPill, .amber, "", .finance, .none),
        StudioBadgePreset("Cross 20x", .softPill, .amber, "", .finance, .none),
        StudioBadgePreset("APY 12.5%", .softPill, .green, "", .finance, .none),
        StudioBadgePreset("Mainnet", .dotPill, .green, "", .finance, .pulse),
        StudioBadgePreset("Swap 0% Phí", .softPill, .cyan, "", .finance, .none),
        StudioBadgePreset("Gas 12 Gwei", .iconPill, .cyan, "bolt.fill", .finance, .none),
        StudioBadgePreset("•", .counterDot, .red, "", .finance, .none)
    ]

    static var allBadges: [StudioBadgePreset] {
        adminBadges + statusBadges + serviceBadges + socialBadges + financeBadges
    }

    static func badges(in group: StudioBadgeGroup) -> [StudioBadgePreset] {
        switch group {
        case .admin:   return adminBadges
        case .status:  return statusBadges
        case .service: return serviceBadges
        case .social:  return socialBadges
        case .finance: return financeBadges
        }
    }
}
