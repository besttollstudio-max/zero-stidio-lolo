import SwiftUI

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
        case .statusStrip2Tier, .sectionContainer, .dividerLine:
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
        case .sectionContainer:  return "Vỏ thẻ lớn có tiêu đề & gạch ngang"
        case .dividerLine:       return "Vạch ngang hoặc đứng chia mục"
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
        case .sectionContainer:  return CGSize(width: 362, height: 320)
        case .dividerLine:       return CGSize(width: 336, height: 10)
        case .accentBarRow:      return CGSize(width: 338, height: 46)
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
        case .searchBar, .singleInput, .multiTextArea: return 9
        case .chipFilterRow: return 8
        case .actionButton: return 10
        default: return 11
        }
    }

    var defaultTone: StudioSemanticTone {
        switch self {
        case .statusStrip2Tier, .coloredBanner, .compactTwoTierRow, .actionButton: return .green
        case .statMetricCard: return .cyan
        case .emptyStateCard, .dividerLine, .searchBar, .singleInput, .multiTextArea: return .muted
        default: return .cyan
        }
    }

    var defaultTitleText: String {
        switch self {
        case .statusStrip2Tier:  return "SERVER ONLINE"
        case .sectionContainer:  return "QUẢN LÝ SERVER"
        case .dividerLine:       return ""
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
        default:                 return ""
        }
    }

    var defaultZLayer: Int {
        switch self {
        case .sectionContainer: return 20
        case .statusStrip2Tier: return 40
        case .dividerLine:      return 60
        default:                return 120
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

// MARK: - Clean Canvas Piece Model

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

    var displayTitle: String {
        switch pieceType {
        case .frame:  return frameKind.title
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
}
