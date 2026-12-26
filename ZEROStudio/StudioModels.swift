import SwiftUI
import UIKit

// MARK: - Edge Dock Modes (True 100% Full-Bleed Edge Snapping)

enum StudioEdgeDock: String, CaseIterable, Identifiable, Codable {
    case none   = "none"
    case top    = "top"
    case bottom = "bottom"
    case full   = "full"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:   return "Tự do"
        case .top:    return "Dính đỉnh"
        case .bottom: return "Dính đáy"
        case .full:   return "Tràn full"
        }
    }

    var uiRectCorners: UIRectCorner {
        switch self {
        case .none:   return .allCorners
        case .top:    return [.bottomLeft, .bottomRight]
        case .bottom: return [.topLeft, .topRight]
        case .full:   return []
        }
    }
}


// MARK: - 15 Core Frames (3 Groups)

enum StudioFrameGroup: String, CaseIterable, Identifiable {
    case layout   = "layout"
    case cards    = "cards"
    case controls = "controls"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .layout:   return "Bố cục & Đầu trang (3)"
        case .cards:    return "Thẻ & Dòng danh sách (6)"
        case .controls: return "Nhập liệu & Điều khiển (6)"
        }
    }

    var icon: String {
        switch self {
        case .layout:   return "rectangle.topthird.inset.filled"
        case .cards:    return "rectangle.stack.fill"
        case .controls: return "slider.horizontal.3"
        }
    }
}

enum StudioFrameKind: String, CaseIterable, Identifiable, Codable {
    case statusStrip2Tier  = "status_strip_2tier"
    case sectionContainer  = "section_container"
    case dividerLine       = "divider_line"
    case liquidTabBar      = "liquid_tab_bar"
    case accentBarRow      = "accent_bar_row"
    case compactTwoTierRow = "compact_two_tier_row"
    case accordionRow      = "accordion_row"
    case coloredBanner     = "colored_banner"
    case statMetricCard    = "stat_metric_card"
    case emptyStateCard    = "empty_state_card"
    case searchBar         = "search_bar"
    case singleInput       = "single_input"
    case multiTextArea     = "multi_text_area"
    case chipFilterRow     = "chip_filter_row"
    case actionButton      = "action_button"
    case switchRow         = "switch_row"

    var id: String { rawValue }

    var group: StudioFrameGroup {
        switch self {
        case .statusStrip2Tier, .sectionContainer, .dividerLine, .liquidTabBar:
            return .layout
        case .accentBarRow, .compactTwoTierRow, .accordionRow, .coloredBanner, .statMetricCard, .emptyStateCard:
            return .cards
        case .searchBar, .singleInput, .multiTextArea, .chipFilterRow, .actionButton, .switchRow:
            return .controls
        }
    }

    var code: String {
        let idx = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return String(format: "%02d", idx)
    }

    var title: String {
        switch self {
        case .statusStrip2Tier:  return "Thanh trạng thái 2 tầng"
        case .sectionContainer:  return "Thẻ chứa + Tiêu đề"
        case .dividerLine:       return "Đường gạch ngăn"
        case .liquidTabBar:      return "Thanh tác vụ Kính lỏng"
        case .accentBarRow:      return "Dòng vạch màu trái"
        case .compactTwoTierRow: return "Dòng 2 tầng gọn"
        case .accordionRow:      return "Dòng xổ mở rộng"
        case .coloredBanner:     return "Thẻ Banner viền màu"
        case .statMetricCard:    return "Thẻ chỉ số & tiến độ"
        case .emptyStateCard:    return "Khung màn trống"
        case .searchBar:         return "Thanh tìm kiếm"
        case .singleInput:       return "Ô nhập 1 dòng"
        case .multiTextArea:     return "Ô nhập nhiều dòng"
        case .chipFilterRow:     return "Dải nút chip lọc"
        case .actionButton:      return "Khung nút bấm"
        case .switchRow:         return "Dòng công tắc gạt"
        }
    }

    var subtitle: String {
        switch self {
        case .statusStrip2Tier:  return "Trạng thái + 5 cột số + tay cầm"
        case .sectionContainer:  return "Vỏ thẻ lớn làm Khung mẹ / Cuộn dọc"
        case .dividerLine:       return "Vạch ngang hoặc đứng chia mục"
        case .liquidTabBar:      return "2-5 nút kính lỏng trượt lò xo · tách nút phải"
        case .accentBarRow:      return "Menu / nền tảng dịch vụ"
        case .compactTwoTierRow: return "Chấm xanh + giá + nút BẬT/TẮT"
        case .accordionRow:      return "Chạm xổ bảng chỉnh tại chỗ"
        case .coloredBanner:     return "Khung ONLINE / Quy tắc bảo vệ"
        case .statMetricCard:    return "Thống kê / Điểm an toàn / Thẻ Bot"
        case .emptyStateCard:    return "Icon + dòng chữ khi trống dữ liệu"
        case .searchBar:         return "Ô kính lúp gõ tìm trực tiếp"
        case .singleInput:       return "Nhập VNĐ / giây / URL + Dán"
        case .multiTextArea:     return "Lời nhắn bảo trì có đếm 0/200"
        case .chipFilterRow:     return "Chip lọc / 10K-500K / 30s-30p"
        case .actionButton:      return "Nút dài / cặp nút / nút nhỏ"
        case .switchRow:         return "Dòng gạt bật/tắt sống kiểu iOS"
        }
    }

    var defaultSize: CGSize {
        switch self {
        case .statusStrip2Tier:  return CGSize(width: 362, height: 84)
        case .sectionContainer:  return CGSize(width: 362, height: 340)
        case .dividerLine:       return CGSize(width: 336, height: 10)
        case .liquidTabBar:      return CGSize(width: 344, height: 64)
        case .accentBarRow:      return CGSize(width: 338, height: 48)
        case .compactTwoTierRow: return CGSize(width: 338, height: 58)
        case .accordionRow:      return CGSize(width: 338, height: 48)
        case .coloredBanner:     return CGSize(width: 338, height: 64)
        case .statMetricCard:    return CGSize(width: 338, height: 96)
        case .emptyStateCard:    return CGSize(width: 338, height: 92)
        case .searchBar:         return CGSize(width: 338, height: 38)
        case .singleInput:       return CGSize(width: 338, height: 40)
        case .multiTextArea:     return CGSize(width: 338, height: 96)
        case .chipFilterRow:     return CGSize(width: 338, height: 34)
        case .actionButton:      return CGSize(width: 164, height: 40)
        case .switchRow:         return CGSize(width: 338, height: 54)
        }
    }

    var minSize: CGSize {
        switch self {
        case .dividerLine:       return CGSize(width: 8, height: 8)
        case .liquidTabBar:      return CGSize(width: 170, height: 46)
        case .actionButton:      return CGSize(width: 52, height: 28)
        case .chipFilterRow:     return CGSize(width: 140, height: 28)
        case .searchBar, .singleInput: return CGSize(width: 90, height: 32)
        default:                 return CGSize(width: 72, height: 36)
        }
    }

    var defaultRadius: Double {
        switch self {
        case .statusStrip2Tier, .sectionContainer: return 15
        case .dividerLine: return 0
        case .liquidTabBar: return 32
        case .searchBar, .singleInput, .multiTextArea: return 9
        case .chipFilterRow: return 8
        case .actionButton: return 10
        default: return 11
        }
    }

    var defaultTone: StudioSemanticTone {
        switch self {
        case .statusStrip2Tier, .coloredBanner, .compactTwoTierRow, .actionButton: return .green
        case .statMetricCard, .liquidTabBar: return .cyan
        case .emptyStateCard, .dividerLine, .searchBar, .singleInput, .multiTextArea: return .muted
        default: return .cyan
        }
    }

    var defaultTitleText: String {
        switch self {
        case .statusStrip2Tier:  return "SERVER ONLINE"
        case .sectionContainer:  return "QUẢN LÝ SERVER"
        case .dividerLine:       return ""
        case .liquidTabBar:      return "Hôm nay|Trò chơi|Ứng dụng|Arcade|Tìm kiếm"
        case .accentBarRow:      return "Danh Sách Tài Khoản"
        case .compactTwoTierRow: return "Buff Like Bài Viết (Việt)"
        case .accordionRow:      return "vip"
        case .coloredBanner:     return "SERVER ONLINE"
        case .statMetricCard:    return "CHỈ SỐ AN TOÀN SERVER"
        case .emptyStateCard:    return "Chưa có dữ liệu trong mục này"
        case .searchBar:         return "Tìm kiếm..."
        case .singleInput:       return "Nhập nội dung..."
        case .multiTextArea:     return "Nhập thông báo hiện cho khách..."
        case .chipFilterRow:     return "Tất cả|Online|Đã khóa"
        case .actionButton:      return "Mở ONLINE"
        case .switchRow:         return "Chặn VPN / Proxy"
        }
    }

    var defaultSubText: String {
        switch self {
        case .statusStrip2Tier:  return "v1.0 · 343ms"
        case .sectionContainer:  return "Đồng bộ"
        case .accentBarRow:      return "1 TK"
        case .compactTwoTierRow: return "18.000đ/1K · 50 - 50K"
        case .accordionRow:      return "0đ"
        case .coloredBanner:     return "Khách đăng nhập & chạy dịch vụ bình thường"
        case .statMetricCard:    return "96 / 100"
        case .singleInput:       return "Dán"
        case .switchRow:         return "Đánh dấu & siết IP đổi vùng bất thường"
        case .liquidTabBar:      return "house.fill|gamecontroller.fill|square.grid.2x2.fill|arcade.stick|magnifyingglass"
        default:                 return ""
        }
    }

    var defaultZLayer: Int {
        switch self {
        case .sectionContainer: return 20
        case .statusStrip2Tier: return 40
        case .dividerLine:      return 60
        case .liquidTabBar:     return 140
        default:                return 120
        }
    }
}

// MARK: - 6 Clean Color-Coded Empty Frame Presets

enum StudioColorCategoryPreset: String, CaseIterable, Identifiable {
    case topExpand   = "top_expand"
    case catCyan     = "cat_cyan"
    case catGreen    = "cat_green"
    case catAmber    = "cat_amber"
    case catGold     = "cat_gold"
    case catPurple   = "cat_purple"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topExpand: return "Thanh Đầu Trang"
        case .catCyan:   return "Khung Vạch Cyan"
        case .catGreen:  return "Khung Vạch Xanh Lá"
        case .catAmber:  return "Khung Vạch Vàng"
        case .catGold:   return "Khung Vạch Vàng Kim"
        case .catPurple: return "Khung Vạch Tím"
        }
    }

    var tone: StudioSemanticTone {
        switch self {
        case .topExpand: return .green
        case .catCyan:   return .cyan
        case .catGreen:  return .green
        case .catAmber:  return .amber
        case .catGold:   return .gold
        case .catPurple: return .purple
        }
    }

    var frameKind: StudioFrameKind {
        self == .topExpand ? .statusStrip2Tier : .accentBarRow
    }
}

// MARK: - Frame Role (Khung thường · Khung mẹ chứa trang & cuộn)

enum StudioFrameRole: String, CaseIterable, Identifiable, Codable {
    case normal       = "normal"
    case scrollParent = "scroll_parent"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal:       return "Khung thường"
        case .scrollParent: return "Khung mẹ"
        }
    }

    var icon: String {
        switch self {
        case .normal:       return "square"
        case .scrollParent: return "scroll.fill"
        }
    }

    var hint: String {
        switch self {
        case .normal:       return "Khung thường tự do kéo thả, có thể đặt vào trong Khung mẹ."
        case .scrollParent: return "Làm vỏ Khung to giữ nguyên đứng yên · chứa danh mục, cuộn dọc & mở trang con ngay bên trong!"
        }
    }
}

// MARK: - Touch Interaction ("Chạm"): 4 Clean Modes

enum StudioTouchMode: String, CaseIterable, Identifiable, Codable {
    case off         = "off"
    case expand      = "expand"
    case openPage    = "open_page"
    case morphMenu   = "morph_menu"
    case goBack      = "go_back"
    case liquidGlass = "liquid_glass"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off:         return "Tắt"
        case .expand:      return "Bung"
        case .openPage:    return "Mở trang"
        case .morphMenu:   return "Biến hình"
        case .goBack:      return "Quay lại"
        case .liquidGlass: return "Kính lỏng"
        }
    }
}

struct LiquidTabItemSpec: Identifiable, Equatable {
    let id: Int
    let title: String
    let icon: String
}

enum StudioExpandDirection: String, CaseIterable, Identifiable, Codable {
    case down = "down"
    case up   = "up"
    case zoom = "zoom"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .down: return "Bung xuống"
        case .up:   return "Bung lên"
        case .zoom: return "Phóng to"
        }
    }
}

enum StudioExpandPushMode: String, CaseIterable, Identifiable, Codable {
    case push   = "push"
    case shrink = "shrink"
    case none   = "none"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .push:   return "Đẩy tụt"
        case .shrink: return "Ép co"
        case .none:   return "Đè lên"
        }
    }
}

enum StudioTapFeedback: String, CaseIterable, Identifiable, Codable {
    case none        = "none"
    case jelly       = "jelly"
    case ripple      = "ripple"
    case press3D     = "press_3d"
    case starBurst   = "star_burst"
    case heartBurst  = "heart_burst"
    case shineSweep  = "shine_sweep"
    case heartbeat   = "heartbeat"
    case spin360     = "spin_360"
    case toggleState = "toggle_state"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:        return "Không"
        case .jelly:       return "Nhún thạch"
        case .ripple:      return "Tỏa sóng"
        case .press3D:     return "Nhấn 3D"
        case .starBurst:   return "Bắn sao"
        case .heartBurst:  return "Thả tim"
        case .shineSweep:  return "Quét sáng"
        case .heartbeat:   return "Nhịp tim"
        case .spin360:     return "Xoay 360°"
        case .toggleState: return "Đổi màu"
        }
    }

    var icon: String {
        switch self {
        case .none:        return "minus"
        case .jelly:       return "drop.fill"
        case .ripple:      return "dot.radiowaves.left.and.right"
        case .press3D:     return "square.3.layers.3d.down.forward"
        case .starBurst:   return "sparkles"
        case .heartBurst:  return "heart.fill"
        case .shineSweep:  return "sun.max.fill"
        case .heartbeat:   return "waveform.path.ecg"
        case .spin360:     return "arrow.triangle.2.circlepath"
        case .toggleState: return "circle.lefthalf.filled"
        }
    }
}

enum StudioPageEffect: String, CaseIterable, Identifiable, Codable {
    case blurZoom       = "blur_zoom"
    case fade           = "fade"
    case softSlide      = "soft_slide"
    case staggerLeft    = "stagger_left"
    case staggerRight   = "stagger_right"
    case staggerUp      = "stagger_up"
    case slideRight     = "slide_right"
    case slideLeft      = "slide_left"
    case slideUp        = "slide_up"
    case slideDown      = "slide_down"
    case cardStack      = "card_stack"
    case circularReveal = "circular_reveal"
    case zoom           = "zoom"
    case flipCard       = "flip_card"

    var id: String { rawValue }

    var isStagger: Bool {
        self == .staggerLeft || self == .staggerRight || self == .staggerUp
    }

    var title: String {
        switch self {
        case .blurZoom:       return "Phóng mờ"
        case .fade:           return "Mờ dần"
        case .softSlide:      return "Lướt mờ mép"
        case .staggerLeft:    return "Nối đuôi trái"
        case .staggerRight:   return "Nối đuôi phải"
        case .staggerUp:      return "Nối đuôi lên"
        case .slideRight:     return "Lướt phải"
        case .slideLeft:      return "Lướt trái"
        case .slideUp:        return "Trượt lên"
        case .slideDown:      return "Trượt xuống"
        case .cardStack:      return "Xếp thẻ"
        case .circularReveal: return "Loang tròn"
        case .zoom:           return "Phóng mượt"
        case .flipCard:       return "Lật 3D"
        }
    }
}

enum LiquidTabActionType: String, CaseIterable, Identifiable, Codable {
    case off           = "off"
    case switchPage    = "switch_page"
    case morphMenu     = "morph_menu"
    case bottomSheet   = "bottom_sheet"
    case dialog        = "dialog"
    case sideDrawer    = "side_drawer"
    case popoverMenu   = "popover_menu"
    case loadingFlow   = "loading_flow"
    case topBanner     = "top_banner"
    case toggleVisible = "toggle_visible"
    case triggerExpand = "trigger_expand"
    case counterPlus   = "counter_plus"
    case copyText      = "copy_text"
    case shakeError    = "shake_error"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off:           return "Tắt"
        case .switchPage:    return "Đổi trang"
        case .morphMenu:     return "Biến hình"
        case .bottomSheet:   return "Bảng trượt"
        case .dialog:        return "Hộp thoại"
        case .sideDrawer:    return "Ngăn kéo"
        case .popoverMenu:   return "Menu nổi"
        case .loadingFlow:   return "Xử lý → Xong"
        case .topBanner:     return "Thông báo"
        case .toggleVisible: return "Ẩn / Hiện"
        case .triggerExpand: return "Kích bung"
        case .counterPlus:   return "Đếm +1"
        case .copyText:      return "Sao chép"
        case .shakeError:    return "Lắc lỗi"
        }
    }

    var icon: String {
        switch self {
        case .off:           return "xmark"
        case .switchPage:    return "rectangle.on.rectangle"
        case .morphMenu:     return "ellipsis.circle.fill"
        case .bottomSheet:   return "rectangle.bottomhalf.inset.filled"
        case .dialog:        return "macwindow"
        case .sideDrawer:    return "sidebar.left"
        case .popoverMenu:   return "rectangle.grid.1x2.fill"
        case .loadingFlow:   return "arrow.triangle.2.circlepath.circle.fill"
        case .topBanner:     return "bell.badge.fill"
        case .toggleVisible: return "eye.slash.fill"
        case .triggerExpand: return "arrow.up.and.down"
        case .counterPlus:   return "plus.circle.fill"
        case .copyText:      return "doc.on.doc.fill"
        case .shakeError:    return "exclamationmark.triangle.fill"
        }
    }

    var ownsPage: Bool {
        self == .switchPage || self == .morphMenu || self == .bottomSheet || self == .dialog || self == .sideDrawer || self == .popoverMenu
    }

    var supportsTransparentShell: Bool {
        self == .sideDrawer || self == .popoverMenu || self == .bottomSheet || self == .dialog
    }

    var targetsPiece: Bool {
        self == .toggleVisible || self == .triggerExpand
    }

    var needsTextInput: Bool {
        self == .topBanner || self == .shakeError || self == .loadingFlow || self == .copyText
    }
}

struct LiquidTabActionConfig: Equatable, Codable {
    var type: LiquidTabActionType = .off
    var effect: StudioPageEffect = .blurZoom
    var feedback: StudioTapFeedback = .none
    var targetId: String = ""
    var message: String = ""
    var hideOverlayShell: Bool = false

    enum CodingKeys: String, CodingKey {
        case type, effect, feedback, targetId, message, hideOverlayShell
    }

    init(
        type: LiquidTabActionType = .off,
        effect: StudioPageEffect = .blurZoom,
        feedback: StudioTapFeedback = .none,
        targetId: String = "",
        message: String = "",
        hideOverlayShell: Bool = false
    ) {
        self.type = type
        self.effect = effect
        self.feedback = feedback
        self.targetId = targetId
        self.message = message
        self.hideOverlayShell = hideOverlayShell
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        type = try c.decodeIfPresent(LiquidTabActionType.self, forKey: .type) ?? .off
        effect = try c.decodeIfPresent(StudioPageEffect.self, forKey: .effect) ?? .blurZoom
        feedback = try c.decodeIfPresent(StudioTapFeedback.self, forKey: .feedback) ?? .none
        targetId = try c.decodeIfPresent(String.self, forKey: .targetId) ?? ""
        message = try c.decodeIfPresent(String.self, forKey: .message) ?? ""
        hideOverlayShell = try c.decodeIfPresent(Bool.self, forKey: .hideOverlayShell) ?? false
    }
}

struct LiquidTabColorConfig: Equatable, Codable {
    var enabled: Bool = false
    var hue: Double = 193
    var saturation: Double = 0.74
    var brightness: Double = 0.80
}

enum StudioTabOverlayKind: String, Equatable {
    case bottomSheet
    case dialog
    case sideDrawer
    case popoverMenu
    case morphMenu
}

struct StudioTabOverlay: Equatable {
    var barId: String
    var tabIndex: Int
    var kind: StudioTabOverlayKind
    var pageId: String
    var effect: StudioPageEffect
    var title: String
    var isEditing: Bool
    var hideShell: Bool = false
    var anchorPoint: CGPoint? = nil
    var sourceSize: CGSize = CGSize(width: 44, height: 44)
    var customSize: CGSize? = nil
    var ownerPieceId: String? = nil
}

// MARK: - Smart-Split Frame Text Slot ("Tách thông minh từng chữ, chấm ● & dấu •")

enum StudioTextSlotKind: String, Codable, Equatable {
    case dot      = "dot"
    case text     = "text"
    case statPair = "stat_pair"
}

struct StudioFrameTextSlot: Identifiable, Equatable, Codable {
    var id: String
    var kind: StudioTextSlotKind = .text
    var label: String = ""
    var value: String = ""
    /// nil = tự ăn theo màu chính (kể cả màu kéo Hue) của khung; có giá trị = màu riêng cho đúng ô chữ này!
    var customTone: StudioSemanticTone? = nil
    var defaultTone: StudioSemanticTone = .neutral
    var fontSize: Double = 11.5
    var isBold: Bool = true
    var isHidden: Bool = false
    var pulseDot: Bool = true

    var displayTone: StudioSemanticTone {
        customTone ?? defaultTone
    }

    var pillTitle: String {
        switch kind {
        case .dot:
            return label.isEmpty ? "Chấm" : label
        case .statPair:
            let k = label.trimmingCharacters(in: .whitespacesAndNewlines)
            let v = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if k.isEmpty && v.isEmpty { return "Cột" }
            return k.isEmpty ? v : "\(k): \(v)"
        case .text:
            let v = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if v == "LIVE_CLOCK" { return "Giờ sống" }
            if v.isEmpty { return "Chữ trống" }
            return v.count > 16 ? String(v.prefix(15)) + "…" : v
        }
    }
}

struct StudioTopBannerPayload: Equatable, Identifiable {
    var id: String = UUID().uuidString
    var icon: String
    var title: String
    var isError: Bool
    var isSuccess: Bool = false
    var isLoading: Bool = false
    var tintHex: String?
}

// MARK: - 6 Pill Tabs in Editing Drawer (Bảng Sửa)

enum StudioEditTab: String, CaseIterable, Identifiable {
    case text  = "Text"
    case size  = "Phóng to"
    case color = "Màu"
    case shell = "Vỏ trống"
    case frame = "Khung"
    case touch = "Chạm"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .text:  return "textformat"
        case .size:  return "arrow.up.left.and.arrow.down.right"
        case .color: return "paintpalette.fill"
        case .shell: return "rectangle.dashed"
        case .frame: return "square.stack.3d.up.fill"
        case .touch: return "hand.tap.fill"
        }
    }
}

// MARK: - 26 Live Widgets (8 Apple/Neon Switches · 10 Loaders · 8 Server Status Dots)

enum StudioWidgetGroup: String, CaseIterable, Identifiable {
    case switches   = "switches"
    case loaders    = "loaders"
    case statusDots = "status_dots"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .switches:   return "Công Tắc"
        case .loaders:    return "Thanh Load"
        case .statusDots: return "Trạng Thái"
        }
    }

    var icon: String {
        switch self {
        case .switches:   return "switch.2"
        case .loaders:    return "rays"
        case .statusDots: return "dot.radiowaves.left.and.right"
        }
    }
}

enum StudioWidgetKind: String, CaseIterable, Identifiable, Codable {
    case iosClassic      = "ios_classic"
    case iosIO           = "ios_io"
    case iosIcon         = "ios_icon"
    case iosCompact      = "ios_compact"
    case pillOnOff       = "pill_on_off"
    case neonGlow        = "neon_glow"
    case powerButton     = "power_button"
    case checkboxToggle  = "checkbox_toggle"

    case barLinear        = "bar_linear"
    case barStriped       = "bar_striped"
    case barNeonGlow      = "bar_neon_glow"
    case barSegmented     = "bar_segmented"
    case barIndeterminate = "bar_indeterminate"
    case spinArc          = "spin_arc"
    case spinDualRing     = "spin_dual_ring"
    case ringPercent      = "ring_percent"
    case dotsBounce       = "dots_bounce"
    case waveBars         = "wave_bars"

    case dotPulse        = "dot_pulse"
    case dotRadar        = "dot_radar"
    case dotDoubleRing   = "dot_double_ring"
    case dotOnlineBadge  = "dot_online_badge"
    case dotLivePill     = "dot_live_pill"
    case signalBars      = "signal_bars"
    case heartbeatDot    = "heartbeat_dot"
    case dotPingLive     = "dot_ping_live"

    var id: String { rawValue }

    var group: StudioWidgetGroup {
        switch self {
        case .iosClassic, .iosIO, .iosIcon, .iosCompact, .pillOnOff, .neonGlow, .powerButton, .checkboxToggle:
            return .switches
        case .barLinear, .barStriped, .barNeonGlow, .barSegmented, .barIndeterminate, .spinArc, .spinDualRing, .ringPercent, .dotsBounce, .waveBars:
            return .loaders
        case .dotPulse, .dotRadar, .dotDoubleRing, .dotOnlineBadge, .dotLivePill, .signalBars, .heartbeatDot, .dotPingLive:
            return .statusDots
        }
    }

    var title: String {
        switch self {
        case .iosClassic:       return "Apple iOS Chuẩn"
        case .iosIO:            return "Apple Ký Hiệu I / O"
        case .iosIcon:          return "Apple Kèm Icon"
        case .iosCompact:       return "Apple Mini Gọn"
        case .pillOnOff:        return "Gạt BẬT / TẮT"
        case .neonGlow:         return "Gạt Neon Sáng"
        case .powerButton:      return "Nút Nguồn Bật/Tắt"
        case .checkboxToggle:   return "Ô Tick Chọn"
        case .barLinear:        return "Thanh Load Mượt"
        case .barStriped:       return "Thanh Sọc Sáng"
        case .barNeonGlow:      return "Thanh Neon Tia Sáng"
        case .barSegmented:     return "Thanh LED 10 Ô"
        case .barIndeterminate: return "Thanh Quét Radar"
        case .spinArc:          return "Vòng Xoay ZERO"
        case .spinDualRing:     return "2 Vòng Xoay Ngược"
        case .ringPercent:      return "Vòng Tròn %"
        case .dotsBounce:       return "3 Chấm Nảy Nhịp"
        case .waveBars:         return "Sóng Server 5 Cột"
        case .dotPulse:         return "Chấm Xanh Nhịp Thở"
        case .dotRadar:         return "Chấm Sóng Radar"
        case .dotDoubleRing:    return "Chấm 2 Vòng Sáng"
        case .dotOnlineBadge:   return "SERVER ONLINE"
        case .dotLivePill:      return "Chấm LIVE Động"
        case .signalBars:       return "Sóng Tín Hiệu 4 Vạch"
        case .heartbeatDot:     return "Chấm Nhịp Tim"
        case .dotPingLive:      return "Chấm + Ping ms"
        }
    }

    var defaultSize: CGSize {
        switch self {
        case .iosClassic:       return CGSize(width: 52, height: 31)
        case .iosIO:            return CGSize(width: 54, height: 31)
        case .iosIcon:          return CGSize(width: 56, height: 32)
        case .iosCompact:       return CGSize(width: 40, height: 24)
        case .pillOnOff:        return CGSize(width: 72, height: 30)
        case .neonGlow:         return CGSize(width: 56, height: 31)
        case .powerButton:      return CGSize(width: 44, height: 44)
        case .checkboxToggle:   return CGSize(width: 28, height: 28)
        case .barLinear:        return CGSize(width: 220, height: 24)
        case .barStriped:       return CGSize(width: 220, height: 14)
        case .barNeonGlow:      return CGSize(width: 220, height: 14)
        case .barSegmented:     return CGSize(width: 220, height: 16)
        case .barIndeterminate: return CGSize(width: 220, height: 12)
        case .spinArc:          return CGSize(width: 34, height: 34)
        case .spinDualRing:     return CGSize(width: 40, height: 40)
        case .ringPercent:      return CGSize(width: 56, height: 56)
        case .dotsBounce:       return CGSize(width: 54, height: 24)
        case .waveBars:         return CGSize(width: 48, height: 28)
        case .dotPulse:         return CGSize(width: 22, height: 22)
        case .dotRadar:         return CGSize(width: 28, height: 28)
        case .dotDoubleRing:    return CGSize(width: 28, height: 28)
        case .dotOnlineBadge:   return CGSize(width: 142, height: 28)
        case .dotLivePill:      return CGSize(width: 72, height: 26)
        case .signalBars:       return CGSize(width: 34, height: 24)
        case .heartbeatDot:     return CGSize(width: 26, height: 26)
        case .dotPingLive:      return CGSize(width: 106, height: 26)
        }
    }

    var minSize: CGSize {
        switch self {
        case .dotPulse, .dotRadar, .dotDoubleRing, .heartbeatDot, .checkboxToggle:
            return CGSize(width: 14, height: 14)
        case .spinArc, .spinDualRing, .powerButton, .signalBars:
            return CGSize(width: 20, height: 20)
        case .barLinear, .barStriped, .barNeonGlow, .barSegmented, .barIndeterminate:
            return CGSize(width: 72, height: 8)
        default:
            return CGSize(width: 32, height: 20)
        }
    }

    var defaultTone: StudioSemanticTone {
        switch self {
        case .iosClassic, .iosIO, .pillOnOff, .powerButton, .checkboxToggle,
             .dotPulse, .dotRadar, .dotDoubleRing, .dotOnlineBadge, .signalBars, .heartbeatDot, .dotPingLive:
            return .green
        case .dotLivePill:
            return .red
        case .barSegmented:
            return .amber
        default:
            return .cyan
        }
    }

    var defaultTitleText: String {
        switch self {
        case .dotOnlineBadge: return "SERVER ONLINE"
        case .dotLivePill:    return "LIVE"
        case .pillOnOff:      return "BẬT"
        case .barLinear:      return "Đang tải..."
        default:              return ""
        }
    }

    var supportsCustomText: Bool {
        switch self {
        case .dotOnlineBadge, .dotLivePill, .pillOnOff, .barLinear:
            return true
        default:
            return false
        }
    }
}

// MARK: - Text Alignment & Motion

enum StudioTextAlign: String, CaseIterable, Identifiable, Codable {
    case leading  = "leading"
    case center   = "center"
    case trailing = "trailing"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .leading:  return "text.alignleft"
        case .center:   return "text.aligncenter"
        case .trailing: return "text.alignright"
        }
    }

    var swiftUIAlignment: Alignment {
        switch self {
        case .leading:  return .leading
        case .center:   return .center
        case .trailing: return .trailing
        }
    }

    var multilineAlignment: TextAlignment {
        switch self {
        case .leading:  return .leading
        case .center:   return .center
        case .trailing: return .trailing
        }
    }
}

enum StudioMotionEffect: String, CaseIterable, Identifiable, Codable {
    case none        = "none"
    case spin        = "spin"
    case pulse       = "pulse"
    case progressRun = "progress_run"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:        return "Tĩnh"
        case .spin:        return "Xoay"
        case .pulse:       return "Nhịp Thở"
        case .progressRun: return "Chạy Tiến Độ"
        }
    }

    var icon: String {
        switch self {
        case .none:        return "circle.slash"
        case .spin:        return "arrow.triangle.2.circlepath"
        case .pulse:       return "dot.radiowaves.left.and.right"
        case .progressRun: return "chart.bar.xaxis"
        }
    }
}

// MARK: - Canvas Piece & In-Frame Page Models (Zero Orphan Junk!)

enum CanvasPieceType: String, Codable {
    case frame  = "frame"
    case icon   = "icon"
    case badge  = "badge"
    case text   = "text"
    case widget = "widget"
}

struct CanvasPiece: Identifiable, Equatable, Codable {
    var id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var pieceType: CanvasPieceType = .frame
    var frameKind: StudioFrameKind = .accentBarRow
    var widgetKind: StudioWidgetKind = .iosClassic
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int
    var cornerRadius: Double = 11

    var titleText: String = ""
    var subText: String = ""
    var iconSymbol: String = ""
    var badgeStyle: StudioBadgeStyle = .softPill
    var tone: StudioSemanticTone = .cyan
    var fxBadge: ZeroBadgeSpec? = nil
    var isToggledOn: Bool = true
    var isCleanEmptyFrame: Bool = false

    var fontSize: Double = 14
    var isBoldText: Bool = true
    var textAlign: StudioTextAlign = .leading
    var useMonoFont: Bool = true

    var motionEffect: StudioMotionEffect = .none
    var isDisabled: Bool = false
    var isLocked: Bool = false

    // Container & In-Frame Pages
    var frameRole: StudioFrameRole = .normal
    var parentId: String? = nil
    var pageId: String? = nil
    var scrollContentHeight: Double = 0

    // Touch Effect ("Chạm")
    var touchMode: StudioTouchMode = .off
    var expandDirection: StudioExpandDirection = .down
    var expandPushMode: StudioExpandPushMode = .push
    var expandHeight: Double = 0
    var expandStateOnly: Bool = true
    var pageEffect: StudioPageEffect = .slideRight
    var targetPageId: String = ""

    // Edge-to-Edge Full-Bleed & Clean Borderless Toggle
    var edgeDock: StudioEdgeDock = .none
    var hideBorder: Bool = false
    var hideBackground: Bool = false

    // Custom Color Controls (Dải màu Hue + Thanh kéo Sáng-Tối cho Viền/Chữ & Nền khung)
    var useCustomColor: Bool = false
    var customHue: Double = 193
    var customSaturation: Double = 0.74
    var customBrightness: Double = 0.80
    var applyColorToBorder: Bool = false

    var useCustomFill: Bool = false
    var fillHue: Double = 220
    var fillSaturation: Double = 0.24
    var fillBrightness: Double = 0.14

    // Liquid Glass Interaction ("Kính lỏng" — Works for both Preset Tab Bar & Any Custom Shell!)
    var liquidStretch: Double = 0.78
    var liquidBounce: Double = 0.80
    var liquidDarkness: Double = 0.88
    var liquidShowLabels: Bool = true
    var liquidDetachedRight: Bool = false
    var liquidTabActions: [LiquidTabActionConfig] = []
    var liquidTabColors: [LiquidTabColorConfig] = []
    var tapFeedback: StudioTapFeedback = .none

    // v4.4 Smart-Split Text Slots & Morph Menu Dimensions
    var textSlots: [StudioFrameTextSlot] = []
    var showStatusDot: Bool = true
    var showBulletSep: Bool = true
    var morphMenuWidth: Double = 238
    var morphMenuHeight: Double = 224
    var edgeFadeStyle: StudioEdgeFadeStyle = .none
    var edgeFadeAxis: StudioEdgeFadeAxis = .vertical
    var edgeFadeSize: Double = 44

    enum CodingKeys: String, CodingKey {
        case id, pieceType, frameKind, widgetKind, x, y, width, height, zIndex, cornerRadius
        case titleText, subText, iconSymbol, badgeStyle, tone, fxBadge, isToggledOn, isCleanEmptyFrame
        case fontSize, isBoldText, textAlign, useMonoFont
        case motionEffect, isDisabled, isLocked
        case frameRole, parentId, pageId, scrollContentHeight
        case touchMode, expandDirection, expandPushMode, expandHeight, expandStateOnly, pageEffect, targetPageId
        case edgeDock, hideBorder, hideBackground
        case useCustomColor, customHue, customSaturation, customBrightness, applyColorToBorder
        case useCustomFill, fillHue, fillSaturation, fillBrightness
        case liquidStretch, liquidBounce, liquidDarkness, liquidShowLabels, liquidDetachedRight, liquidTabActions, liquidTabColors, tapFeedback
        case textSlots, showStatusDot, showBulletSep, morphMenuWidth, morphMenuHeight, edgeFadeStyle, edgeFadeAxis, edgeFadeSize
    }

    init(
        id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        pieceType: CanvasPieceType = .frame,
        frameKind: StudioFrameKind = .accentBarRow,
        widgetKind: StudioWidgetKind = .iosClassic,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        zIndex: Int,
        cornerRadius: Double = 11,
        titleText: String = "",
        subText: String = "",
        iconSymbol: String = "",
        badgeStyle: StudioBadgeStyle = .softPill,
        tone: StudioSemanticTone = .cyan,
        fxBadge: ZeroBadgeSpec? = nil,
        isToggledOn: Bool = true,
        isCleanEmptyFrame: Bool = false,
        fontSize: Double = 14,
        isBoldText: Bool = true,
        textAlign: StudioTextAlign = .leading,
        useMonoFont: Bool = true,
        motionEffect: StudioMotionEffect = .none,
        isDisabled: Bool = false,
        isLocked: Bool = false,
        frameRole: StudioFrameRole = .normal,
        parentId: String? = nil,
        pageId: String? = nil,
        scrollContentHeight: Double = 0,
        touchMode: StudioTouchMode = .off,
        expandDirection: StudioExpandDirection = .down,
        expandPushMode: StudioExpandPushMode = .push,
        expandHeight: Double = 0,
        expandStateOnly: Bool = true,
        pageEffect: StudioPageEffect = .slideRight,
        targetPageId: String = "",
        edgeDock: StudioEdgeDock = .none,
        hideBorder: Bool = false,
        hideBackground: Bool = false,
        useCustomColor: Bool = false,
        customHue: Double = 193,
        customSaturation: Double = 0.74,
        customBrightness: Double = 0.80,
        applyColorToBorder: Bool = false,
        useCustomFill: Bool = false,
        fillHue: Double = 220,
        fillSaturation: Double = 0.24,
        fillBrightness: Double = 0.14,
        liquidStretch: Double = 0.78,
        liquidBounce: Double = 0.80,
        liquidDarkness: Double = 0.88,
        liquidShowLabels: Bool = true,
        liquidDetachedRight: Bool = false,
        liquidTabActions: [LiquidTabActionConfig] = [],
        liquidTabColors: [LiquidTabColorConfig] = [],
        tapFeedback: StudioTapFeedback = .none,
        textSlots: [StudioFrameTextSlot] = [],
        showStatusDot: Bool = true,
        showBulletSep: Bool = true,
        morphMenuWidth: Double = 238,
        morphMenuHeight: Double = 224,
        edgeFadeStyle: StudioEdgeFadeStyle = .none,
        edgeFadeAxis: StudioEdgeFadeAxis = .vertical,
        edgeFadeSize: Double = 44
    ) {
        self.id = id
        self.pieceType = pieceType
        self.frameKind = frameKind
        self.widgetKind = widgetKind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.zIndex = zIndex
        self.cornerRadius = cornerRadius
        self.titleText = titleText
        self.subText = subText
        self.iconSymbol = iconSymbol
        self.badgeStyle = badgeStyle
        self.tone = tone
        self.fxBadge = fxBadge
        self.isToggledOn = isToggledOn
        self.isCleanEmptyFrame = isCleanEmptyFrame
        self.fontSize = fontSize
        self.isBoldText = isBoldText
        self.textAlign = textAlign
        self.useMonoFont = useMonoFont
        self.motionEffect = motionEffect
        self.isDisabled = isDisabled
        self.isLocked = isLocked
        self.frameRole = frameRole
        self.parentId = parentId
        self.pageId = pageId
        self.scrollContentHeight = scrollContentHeight
        self.touchMode = touchMode
        self.expandDirection = expandDirection
        self.expandPushMode = expandPushMode
        self.expandHeight = expandHeight
        self.expandStateOnly = expandStateOnly
        self.pageEffect = pageEffect
        self.targetPageId = targetPageId
        self.edgeDock = edgeDock
        self.hideBorder = hideBorder
        self.hideBackground = hideBackground
        self.useCustomColor = useCustomColor
        self.customHue = customHue
        self.customSaturation = customSaturation
        self.customBrightness = customBrightness
        self.applyColorToBorder = applyColorToBorder
        self.useCustomFill = useCustomFill
        self.fillHue = fillHue
        self.fillSaturation = fillSaturation
        self.fillBrightness = fillBrightness
        self.liquidStretch = liquidStretch
        self.liquidBounce = liquidBounce
        self.liquidDarkness = liquidDarkness
        self.liquidShowLabels = liquidShowLabels
        self.liquidDetachedRight = liquidDetachedRight
        self.liquidTabActions = liquidTabActions
        self.liquidTabColors = liquidTabColors
        self.tapFeedback = tapFeedback
        self.textSlots = textSlots
        self.showStatusDot = showStatusDot
        self.showBulletSep = showBulletSep
        self.morphMenuWidth = morphMenuWidth
        self.morphMenuHeight = morphMenuHeight
        self.edgeFadeStyle = edgeFadeStyle
        self.edgeFadeAxis = edgeFadeAxis
        self.edgeFadeSize = edgeFadeSize
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "pc_\(Int.random(in: 1000...9999))"
        pieceType = try c.decodeIfPresent(CanvasPieceType.self, forKey: .pieceType) ?? .frame
        frameKind = try c.decodeIfPresent(StudioFrameKind.self, forKey: .frameKind) ?? .accentBarRow
        widgetKind = try c.decodeIfPresent(StudioWidgetKind.self, forKey: .widgetKind) ?? .iosClassic
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 180
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 180
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 160
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 48
        zIndex = try c.decodeIfPresent(Int.self, forKey: .zIndex) ?? 100
        cornerRadius = try c.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? 11
        titleText = try c.decodeIfPresent(String.self, forKey: .titleText) ?? ""
        subText = try c.decodeIfPresent(String.self, forKey: .subText) ?? ""
        iconSymbol = try c.decodeIfPresent(String.self, forKey: .iconSymbol) ?? ""
        badgeStyle = try c.decodeIfPresent(StudioBadgeStyle.self, forKey: .badgeStyle) ?? .softPill
        tone = try c.decodeIfPresent(StudioSemanticTone.self, forKey: .tone) ?? .cyan
        fxBadge = try c.decodeIfPresent(ZeroBadgeSpec.self, forKey: .fxBadge)
        isToggledOn = try c.decodeIfPresent(Bool.self, forKey: .isToggledOn) ?? true
        isCleanEmptyFrame = try c.decodeIfPresent(Bool.self, forKey: .isCleanEmptyFrame) ?? false
        fontSize = try c.decodeIfPresent(Double.self, forKey: .fontSize) ?? 14
        isBoldText = try c.decodeIfPresent(Bool.self, forKey: .isBoldText) ?? true
        textAlign = try c.decodeIfPresent(StudioTextAlign.self, forKey: .textAlign) ?? .leading
        useMonoFont = try c.decodeIfPresent(Bool.self, forKey: .useMonoFont) ?? true
        motionEffect = try c.decodeIfPresent(StudioMotionEffect.self, forKey: .motionEffect) ?? .none
        isDisabled = try c.decodeIfPresent(Bool.self, forKey: .isDisabled) ?? false
        isLocked = try c.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
        let rawRole = (try? c.decodeIfPresent(String.self, forKey: .frameRole)) ?? "normal"
        frameRole = StudioFrameRole(rawValue: rawRole) ?? .normal
        parentId = try c.decodeIfPresent(String.self, forKey: .parentId)
        pageId = try c.decodeIfPresent(String.self, forKey: .pageId)
        scrollContentHeight = try c.decodeIfPresent(Double.self, forKey: .scrollContentHeight) ?? 0
        let rawMode = (try? c.decodeIfPresent(String.self, forKey: .touchMode)) ?? "off"
        touchMode = StudioTouchMode(rawValue: rawMode) ?? .off
        let rawDir = (try? c.decodeIfPresent(String.self, forKey: .expandDirection)) ?? "down"
        expandDirection = StudioExpandDirection(rawValue: rawDir) ?? .down
        let rawPush = (try? c.decodeIfPresent(String.self, forKey: .expandPushMode)) ?? "push"
        expandPushMode = StudioExpandPushMode(rawValue: rawPush) ?? .push
        expandHeight = try c.decodeIfPresent(Double.self, forKey: .expandHeight) ?? 0
        expandStateOnly = try c.decodeIfPresent(Bool.self, forKey: .expandStateOnly) ?? true
        let rawEff = (try? c.decodeIfPresent(String.self, forKey: .pageEffect)) ?? "slide_right"
        pageEffect = StudioPageEffect(rawValue: rawEff) ?? .slideRight
        targetPageId = try c.decodeIfPresent(String.self, forKey: .targetPageId) ?? ""
        edgeDock = try c.decodeIfPresent(StudioEdgeDock.self, forKey: .edgeDock) ?? .none
        hideBorder = try c.decodeIfPresent(Bool.self, forKey: .hideBorder) ?? false
        hideBackground = try c.decodeIfPresent(Bool.self, forKey: .hideBackground) ?? false
        useCustomColor = try c.decodeIfPresent(Bool.self, forKey: .useCustomColor) ?? false
        customHue = try c.decodeIfPresent(Double.self, forKey: .customHue) ?? 193
        customSaturation = try c.decodeIfPresent(Double.self, forKey: .customSaturation) ?? 0.74
        customBrightness = try c.decodeIfPresent(Double.self, forKey: .customBrightness) ?? 0.80
        applyColorToBorder = try c.decodeIfPresent(Bool.self, forKey: .applyColorToBorder) ?? false
        useCustomFill = try c.decodeIfPresent(Bool.self, forKey: .useCustomFill) ?? false
        fillHue = try c.decodeIfPresent(Double.self, forKey: .fillHue) ?? 220
        fillSaturation = try c.decodeIfPresent(Double.self, forKey: .fillSaturation) ?? 0.24
        fillBrightness = try c.decodeIfPresent(Double.self, forKey: .fillBrightness) ?? 0.14
        liquidStretch = try c.decodeIfPresent(Double.self, forKey: .liquidStretch) ?? 0.78
        liquidBounce = try c.decodeIfPresent(Double.self, forKey: .liquidBounce) ?? 0.80
        liquidDarkness = try c.decodeIfPresent(Double.self, forKey: .liquidDarkness) ?? 0.88
        liquidShowLabels = try c.decodeIfPresent(Bool.self, forKey: .liquidShowLabels) ?? true
        liquidDetachedRight = try c.decodeIfPresent(Bool.self, forKey: .liquidDetachedRight) ?? false
        liquidTabActions = try c.decodeIfPresent([LiquidTabActionConfig].self, forKey: .liquidTabActions) ?? []
        liquidTabColors = try c.decodeIfPresent([LiquidTabColorConfig].self, forKey: .liquidTabColors) ?? []
        tapFeedback = try c.decodeIfPresent(StudioTapFeedback.self, forKey: .tapFeedback) ?? .none
        textSlots = try c.decodeIfPresent([StudioFrameTextSlot].self, forKey: .textSlots) ?? []
        showStatusDot = try c.decodeIfPresent(Bool.self, forKey: .showStatusDot) ?? true
        showBulletSep = try c.decodeIfPresent(Bool.self, forKey: .showBulletSep) ?? true
        morphMenuWidth = try c.decodeIfPresent(Double.self, forKey: .morphMenuWidth) ?? 238
        morphMenuHeight = try c.decodeIfPresent(Double.self, forKey: .morphMenuHeight) ?? 224
        let rawEdgeStyle = (try? c.decodeIfPresent(String.self, forKey: .edgeFadeStyle)) ?? "none"
        edgeFadeStyle = StudioEdgeFadeStyle(rawValue: rawEdgeStyle) ?? .none
        let rawEdgeAxis = (try? c.decodeIfPresent(String.self, forKey: .edgeFadeAxis)) ?? "vertical"
        edgeFadeAxis = StudioEdgeFadeAxis(rawValue: rawEdgeAxis) ?? .vertical
        edgeFadeSize = try c.decodeIfPresent(Double.self, forKey: .edgeFadeSize) ?? 44
    }


    // MARK: - Smart-Split Text Slots Resolver (Tách riêng chấm ●, từng chữ & cụm dấu •)

    var frameHasStatusDot: Bool {
        guard pieceType == .frame && !isCleanEmptyFrame else { return false }
        switch frameKind {
        case .statusStrip2Tier, .compactTwoTierRow, .coloredBanner:
            return true
        default:
            return false
        }
    }

    var frameUsesBulletSeparators: Bool {
        guard pieceType == .frame && !isCleanEmptyFrame else { return false }
        if frameKind == .statusStrip2Tier { return true }
        return subText.contains("·") || subText.contains("•")
    }

    private var frameSupportsSubSlot: Bool {
        switch frameKind {
        case .emptyStateCard, .searchBar, .multiTextArea, .actionButton, .dividerLine, .liquidTabBar:
            return false
        default:
            return true
        }
    }

    func smartSlot(by id: String) -> StudioFrameTextSlot? {
        resolvedSmartSlots.first(where: { $0.id == id })
    }

    var resolvedSmartSlots: [StudioFrameTextSlot] {
        guard pieceType == .frame && frameKind != .liquidTabBar && frameKind != .dividerLine else { return [] }

        // 1. Clean Empty Frame mode: NEVER burst hardcoded templates! Only user-typed clean lines!
        if isCleanEmptyFrame {
            let cleanLines = textSlots.filter { $0.id.hasPrefix("clean_") }
            if !cleanLines.isEmpty {
                return cleanLines
            }
            return [
                StudioFrameTextSlot(
                    id: "clean_0",
                    kind: .text,
                    label: "",
                    value: titleText,
                    customTone: nil,
                    defaultTone: .onColor,
                    fontSize: 13.0,
                    isBold: true,
                    isHidden: false
                )
            ]
        }

        // 2. Semantic smart-split slots for structured frames (each slot has stable ID for live server binding)
        var defaults: [StudioFrameTextSlot] = []
        let baseTitle = titleText.isEmpty ? frameKind.defaultTitleText : titleText
        let baseSub = subText

        switch frameKind {
        case .statusStrip2Tier:
            let rawSub = baseSub.isEmpty ? "v1.0 · 343ms" : baseSub
            let parts = rawSub
                .replacingOccurrences(of: "•", with: "·")
                .split(separator: "·")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            let verVal = parts.indices.contains(0) ? parts[0] : "v1.0"
            let pingVal = parts.indices.contains(1) ? parts[1] : "343ms"

            defaults = [
                StudioFrameTextSlot(id: "dot", kind: .dot, label: "Chấm", value: "", customTone: nil, defaultTone: tone, fontSize: 8.0, isBold: true, isHidden: !showStatusDot, pulseDot: motionEffect == .pulse),
                StudioFrameTextSlot(id: "title", kind: .text, label: "", value: baseTitle, customTone: nil, defaultTone: tone, fontSize: 11.5, isBold: true),
                StudioFrameTextSlot(id: "ver", kind: .text, label: "", value: verVal, customTone: nil, defaultTone: .cyan, fontSize: 10.5, isBold: false),
                StudioFrameTextSlot(id: "ping", kind: .text, label: "", value: pingVal, customTone: nil, defaultTone: .cyan, fontSize: 10.5, isBold: false),
                StudioFrameTextSlot(id: "clock", kind: .text, label: "", value: "LIVE_CLOCK", customTone: nil, defaultTone: .neutral, fontSize: 10.5, isBold: false),
                StudioFrameTextSlot(id: "stat_0", kind: .statPair, label: "ONL", value: "0", customTone: nil, defaultTone: .green, fontSize: 10.2, isBold: true),
                StudioFrameTextSlot(id: "stat_1", kind: .statPair, label: "TK", value: "1", customTone: nil, defaultTone: .onColor, fontSize: 10.2, isBold: true),
                StudioFrameTextSlot(id: "stat_2", kind: .statPair, label: "ĐƠN", value: "0", customTone: nil, defaultTone: .neutral, fontSize: 10.2, isBold: true),
                StudioFrameTextSlot(id: "stat_3", kind: .statPair, label: "DV", value: "48/48", customTone: nil, defaultTone: .gold, fontSize: 10.2, isBold: true),
                StudioFrameTextSlot(id: "stat_4", kind: .statPair, label: "THƯ", value: "0", customTone: nil, defaultTone: .muted, fontSize: 10.2, isBold: true)
            ]

        case .compactTwoTierRow, .coloredBanner:
            defaults.append(StudioFrameTextSlot(id: "dot", kind: .dot, label: "Chấm", value: "", customTone: nil, defaultTone: tone, fontSize: 8.0, isBold: true, isHidden: !showStatusDot, pulseDot: motionEffect == .pulse))
            defaults.append(StudioFrameTextSlot(id: "title", kind: .text, label: "", value: baseTitle, customTone: nil, defaultTone: frameKind == .coloredBanner ? tone : .onColor, fontSize: 12.2, isBold: true))
            let subParts = baseSub.replacingOccurrences(of: "•", with: "·").split(separator: "·").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            if subParts.count > 1 {
                for (i, sp) in subParts.enumerated() {
                    defaults.append(StudioFrameTextSlot(id: "sub_\(i)", kind: .text, label: "", value: sp, customTone: nil, defaultTone: frameKind == .compactTwoTierRow ? .gold : .neutral, fontSize: 10.5, isBold: false))
                }
            } else {
                defaults.append(StudioFrameTextSlot(id: "sub", kind: .text, label: "", value: baseSub, customTone: nil, defaultTone: frameKind == .compactTwoTierRow ? .gold : .neutral, fontSize: 10.5, isBold: false))
            }

        case .chipFilterRow:
            let rawChips = baseTitle.split(separator: "|").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            let list = rawChips.isEmpty ? ["Tất cả", "Đang chạy", "Xong"] : rawChips
            for (i, c) in list.enumerated() {
                defaults.append(StudioFrameTextSlot(id: "chip_\(i)", kind: .text, label: "", value: c, customTone: nil, defaultTone: tone, fontSize: 10.8, isBold: true))
            }

        default:
            defaults.append(StudioFrameTextSlot(id: "title", kind: .text, label: "", value: baseTitle, customTone: nil, defaultTone: frameKind == .actionButton ? tone : .onColor, fontSize: 12.5, isBold: true))
            if frameSupportsSubSlot {
                let effectiveSub = (frameKind == .statMetricCard && baseSub.isEmpty) ? "96 / 100" : baseSub
                let subParts = effectiveSub.replacingOccurrences(of: "•", with: "·").split(separator: "·").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                if subParts.count > 1 {
                    for (i, sp) in subParts.enumerated() {
                        defaults.append(StudioFrameTextSlot(id: "sub_\(i)", kind: .text, label: "", value: sp, customTone: nil, defaultTone: frameKind == .statMetricCard ? tone : .muted, fontSize: 10.8, isBold: frameKind == .statMetricCard))
                    }
                } else {
                    defaults.append(StudioFrameTextSlot(id: "sub", kind: .text, label: "", value: effectiveSub, customTone: nil, defaultTone: frameKind == .statMetricCard ? tone : .muted, fontSize: frameKind == .statMetricCard ? 13.5 : 10.8, isBold: frameKind == .statMetricCard))
                }
            }
        }

        let map = Dictionary(uniqueKeysWithValues: textSlots.map { ($0.id, $0) })
        return defaults.map { def in
            if var ov = map[def.id] {
                ov.defaultTone = def.defaultTone
                if def.id == "dot" {
                    ov.isHidden = !showStatusDot || ov.isHidden
                }
                return ov
            }
            return def
        }
    }

    func liquidAction(at index: Int) -> LiquidTabActionConfig {
        guard index >= 0 && index < liquidTabActions.count else { return LiquidTabActionConfig() }
        return liquidTabActions[index]
    }

    func liquidTabColorConfig(at index: Int) -> LiquidTabColorConfig {
        guard index >= 0 && index < liquidTabColors.count else { return LiquidTabColorConfig() }
        return liquidTabColors[index]
    }

    func liquidTabCustomColor(at index: Int) -> Color? {
        let cfg = liquidTabColorConfig(at: index)
        guard cfg.enabled else { return nil }
        return StudioColorMath.color(hue: cfg.hue, saturation: cfg.saturation, brightness: cfg.brightness)
    }

    func liquidTabAccentColor(at index: Int) -> Color {
        liquidTabCustomColor(at: index) ?? effectiveAccentColor
    }

    func liquidTabHex(at index: Int) -> String {
        let cfg = liquidTabColorConfig(at: index)
        if cfg.enabled {
            return StudioColorMath.hexString(hue: cfg.hue, saturation: cfg.saturation, brightness: cfg.brightness)
        }
        return effectiveAccentHex
    }

    var liquidTabItems: [LiquidTabItemSpec] {
        let defaultNames = ["Hôm nay", "Trò chơi", "Ứng dụng", "Arcade", "Tìm kiếm"]
        let defaultIcons = ["house.fill", "gamecontroller.fill", "square.grid.2x2.fill", "arcade.stick", "magnifyingglass"]
        let rawTitles = titleText.split(separator: "|", omittingEmptySubsequences: false).map { String($0) }
        let rawIcons = subText.split(separator: "|", omittingEmptySubsequences: false).map { String($0) }
        let names = rawTitles.count >= 2 ? Array(rawTitles.prefix(5)) : defaultNames
        let icons = rawIcons.count >= 2 ? Array(rawIcons.prefix(5)) : defaultIcons
        let count = max(2, min(5, names.count))
        return (0..<count).map { i in
            let t = i < names.count ? names[i] : defaultNames[i % defaultNames.count]
            let ic = (i < icons.count && !icons[i].isEmpty) ? icons[i] : defaultIcons[i % defaultIcons.count]
            return LiquidTabItemSpec(id: i, title: t, icon: ic)
        }
    }

    var effectiveAccentColor: Color {
        if useCustomColor {
            return StudioColorMath.color(hue: customHue, saturation: customSaturation, brightness: customBrightness)
        }
        return tone.color
    }

    var effectiveSoftBgColor: Color {
        if useCustomColor {
            return StudioColorMath.softBg(hue: customHue, saturation: customSaturation, brightness: customBrightness)
        }
        return tone.softBg
    }

    var effectiveOnSolidText: Color {
        if useCustomColor {
            return StudioColorMath.onSolidText(hue: customHue, saturation: customSaturation, brightness: customBrightness)
        }
        return tone.onSolidText
    }

    var effectiveAccentHex: String {
        if useCustomColor {
            return StudioColorMath.hexString(hue: customHue, saturation: customSaturation, brightness: customBrightness)
        }
        let d = tone.defaultHSB
        return StudioColorMath.hexString(hue: d.hue, saturation: d.sat, brightness: d.bri)
    }

    var effectiveFillColor: Color? {
        guard useCustomFill else { return nil }
        return StudioColorMath.color(hue: fillHue, saturation: fillSaturation, brightness: fillBrightness)
    }

    var effectiveFillHex: String {
        StudioColorMath.hexString(hue: fillHue, saturation: fillSaturation, brightness: fillBrightness)
    }

    var isExpandHostFrame: Bool {
        pieceType == .frame && frameRole != .scrollParent && touchMode == .expand
    }

    var effectiveExpandHeight: Double {
        let minExp = height + 40.0
        if expandHeight >= minExp { return expandHeight }
        return max(minExp, max(height + 160.0, 240.0))
    }

    var displayTitle: String {
        switch pieceType {
        case .frame:
            if frameRole == .scrollParent { return "Khung mẹ" }
            return frameKind.title
        case .icon:   return "Icon"
        case .text:   return titleText.isEmpty ? "Chữ" : titleText
        case .widget: return widgetKind.title
        case .badge:
            if let fx = fxBadge { return fx.text.isEmpty ? fx.name : fx.text }
            return titleText.isEmpty ? "Nhãn" : titleText
        }
    }

    var minSize: CGSize {
        switch pieceType {
        case .frame:  return frameKind.minSize
        case .icon:   return CGSize(width: 14, height: 14)
        case .text:   return CGSize(width: 28, height: 18)
        case .widget: return widgetKind.minSize
        case .badge:
            if badgeStyle == .counterDot { return CGSize(width: 16, height: 16) }
            return CGSize(width: 32, height: 20)
        }
    }

    var isLiveInteractiveControl: Bool {
        if pieceType == .widget { return true }
        guard pieceType == .frame else { return false }
        switch frameKind {
        case .searchBar, .singleInput, .multiTextArea, .chipFilterRow, .switchRow, .accordionRow, .compactTwoTierRow, .liquidTabBar:
            return true
        default:
            return false
        }
    }
}

struct StudioInnerPage: Identifiable, Equatable, Codable {
    var id: String = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var containerId: String
    var name: String
}


// MARK: - Edge Fade & Default Phone Screen Config ("Mờ 2 Đầu & Màn Hình Điện Thoại Mặc Định")

enum StudioEdgeFadeStyle: String, CaseIterable, Identifiable, Codable {
    case none      = "none"
    case fade      = "fade"
    case frostBlur = "frost_blur"
    case fadeDepth = "fade_depth"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:      return "Tắt"
        case .fade:      return "Mờ tan"
        case .frostBlur: return "Kính mờ"
        case .fadeDepth: return "Mờ + Thu"
        }
    }

    var shortHint: String {
        switch self {
        case .none:      return "Cắt phẳng sắc cạnh mặc định."
        case .fade:      return "Tan mờ trong suốt êm ở 2 đầu, đẹp cả khi ẩn nền."
        case .frostBlur: return "Sương kính mờ nhẹ ở 2 mép như cuộn iOS hiện đại."
        case .fadeDepth: return "Tan mờ 2 đầu kèm thu nhẹ có chiều sâu khi vuốt qua."
        }
    }
}

enum StudioEdgeFadeAxis: String, CaseIterable, Identifiable, Codable {
    case vertical   = "vertical"
    case horizontal = "horizontal"
    case both       = "both"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .vertical:   return "Trên · Dưới"
        case .horizontal: return "Trái · Phải"
        case .both:       return "4 cạnh"
        }
    }
}

struct StudioScreenConfig: Equatable, Codable {
    var scrollEnabled: Bool = false
    var scrollHeight: Double = 0
    var edgeFadeStyle: StudioEdgeFadeStyle = .none
    var edgeFadeAxis: StudioEdgeFadeAxis = .vertical
    var edgeFadeSize: Double = 48

    var isAnyFeatureActive: Bool {
        scrollEnabled || edgeFadeStyle != .none
    }

    enum CodingKeys: String, CodingKey {
        case scrollEnabled, scrollHeight, edgeFadeStyle, edgeFadeAxis, edgeFadeSize
    }

    init(
        scrollEnabled: Bool = false,
        scrollHeight: Double = 0,
        edgeFadeStyle: StudioEdgeFadeStyle = .none,
        edgeFadeAxis: StudioEdgeFadeAxis = .vertical,
        edgeFadeSize: Double = 48
    ) {
        self.scrollEnabled = scrollEnabled
        self.scrollHeight = scrollHeight
        self.edgeFadeStyle = edgeFadeStyle
        self.edgeFadeAxis = edgeFadeAxis
        self.edgeFadeSize = edgeFadeSize
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        scrollEnabled = try c.decodeIfPresent(Bool.self, forKey: .scrollEnabled) ?? false
        scrollHeight = try c.decodeIfPresent(Double.self, forKey: .scrollHeight) ?? 0
        let rawStyle = (try? c.decodeIfPresent(String.self, forKey: .edgeFadeStyle)) ?? "none"
        edgeFadeStyle = StudioEdgeFadeStyle(rawValue: rawStyle) ?? .none
        let rawAxis = (try? c.decodeIfPresent(String.self, forKey: .edgeFadeAxis)) ?? "vertical"
        edgeFadeAxis = StudioEdgeFadeAxis(rawValue: rawAxis) ?? .vertical
        edgeFadeSize = try c.decodeIfPresent(Double.self, forKey: .edgeFadeSize) ?? 48
    }
}

struct StudioWorkspaceV5: Equatable, Codable {
    var pieces: [CanvasPiece]
    var innerPages: [StudioInnerPage]
    var screenConfig: StudioScreenConfig = StudioScreenConfig()

    enum CodingKeys: String, CodingKey {
        case pieces, innerPages, screenConfig
    }

    init(pieces: [CanvasPiece], innerPages: [StudioInnerPage], screenConfig: StudioScreenConfig = StudioScreenConfig()) {
        self.pieces = pieces
        self.innerPages = innerPages
        self.screenConfig = screenConfig
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        pieces = try c.decodeIfPresent([CanvasPiece].self, forKey: .pieces) ?? []
        innerPages = try c.decodeIfPresent([StudioInnerPage].self, forKey: .innerPages) ?? []
        screenConfig = try c.decodeIfPresent(StudioScreenConfig.self, forKey: .screenConfig) ?? StudioScreenConfig()
    }
}
