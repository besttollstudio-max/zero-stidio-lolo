import SwiftUI

// MARK: - 3 Clean Frame Groups (EXACTLY 15 CORE FRAMES FROM ZERO ADMIN!)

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
    // 1. Bố cục & Đầu trang (3)
    case statusStrip2Tier  = "status_strip_2tier"
    case sectionContainer  = "section_container"
    case dividerLine       = "divider_line"

    // 2. Thẻ & Dòng danh sách (6)
    case accentBarRow      = "accent_bar_row"
    case compactTwoTierRow = "compact_two_tier_row"
    case accordionRow      = "accordion_row"
    case coloredBanner     = "colored_banner"
    case statMetricCard    = "stat_metric_card"
    case emptyStateCard    = "empty_state_card"

    // 3. Nhập liệu & Điều khiển (6)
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
        case .accentBarRow:      return "Menu 9 mục / 8 nền tảng dịch vụ"
        case .compactTwoTierRow: return "Chấm xanh + giá + nút BẬT/TẮT"
        case .accordionRow:      return "Chạm xổ bảng chỉnh tại chỗ"
        case .coloredBanner:     return "Khung ONLINE / Quy tắc bảo vệ"
        case .statMetricCard:    return "Thống kê / Điểm an toàn / Thẻ Bot"
        case .emptyStateCard:    return "Icon + dòng chữ khi trống dữ liệu"
        case .searchBar:         return "Ô kính lúp gõ tìm trực tiếp"
        case .singleInput:       return "Nhập VNĐ / giây / URL + Dán"
        case .multiTextArea:     return "Lời nhắn bảo trì có đếm 0/200"
        case .chipFilterRow:     return "Chip lọc / 10K-500K / 30s-30p"
        case .actionButton:      return "Nút dài / cặp 2-3 nút / nút nhỏ"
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

// MARK: - Text Alignment & Precision Snap Guide Models

enum StudioTextAlign: String, CaseIterable, Identifiable, Codable {
    case leading  = "leading"
    case center   = "center"
    case trailing = "trailing"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .leading:  return "Trái"
        case .center:   return "Giữa"
        case .trailing: return "Phải"
        }
    }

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

enum StudioAlignAxis {
    case left, centerX, right
    case top, centerY, bottom
}

struct SnapGuideLine: Identifiable, Equatable {
    let id: String
    let isVertical: Bool
    let position: CGFloat
    let isCenter: Bool
}

// MARK: - Interactive Actions & Motion

enum StudioTapActionType: String, CaseIterable, Identifiable, Codable {
    case none             = "none"
    case navigatePage     = "navigate_page"
    case openSheet        = "open_sheet"
    case openAlert        = "open_alert"
    case toggleState      = "toggle_state"
    case toggleVisibility = "toggle_visibility"
    case goBack           = "go_back"
    case showToast        = "show_toast"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:             return "Không"
        case .navigatePage:     return "Chuyển Trang"
        case .openSheet:        return "Mở Bảng"
        case .openAlert:        return "Hộp Thoại"
        case .toggleState:      return "Đổi Trạng Thái"
        case .toggleVisibility: return "Hiện / Ẩn Ô"
        case .goBack:           return "Quay Lại"
        case .showToast:        return "Thông Báo"
        }
    }

    var icon: String {
        switch self {
        case .none:             return "hand.tap"
        case .navigatePage:     return "arrow.right.square.fill"
        case .openSheet:        return "rectangle.bottomhalf.inset.filled"
        case .openAlert:        return "exclamationmark.bubble.fill"
        case .toggleState:      return "arrow.2.squarepath"
        case .toggleVisibility: return "eye.slash.fill"
        case .goBack:           return "chevron.left.circle.fill"
        case .showToast:        return "bell.fill"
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

enum StudioPageKind: String, CaseIterable, Identifiable, Codable {
    case screen = "screen"
    case sheet  = "sheet"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .screen: return "Trang Màn Hình"
        case .sheet:  return "Bảng Trượt"
        }
    }
}

struct StudioAlertPayload: Identifiable, Equatable {
    let id: String = UUID().uuidString
    let title: String
    let message: String
    let targetPageId: String
}

// MARK: - Canvas Piece & Page Models

enum CanvasPieceType: String, Codable {
    case frame = "frame"
    case icon  = "icon"
    case badge = "badge"
    case text  = "text"
}

struct CanvasPiece: Identifiable, Equatable, Codable {
    var id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var pieceType: CanvasPieceType = .frame
    var frameKind: StudioFrameKind = .accentBarRow
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int
    var cornerRadius: Double = 11

    // Editable content
    var titleText: String = ""
    var subText: String = ""
    var iconSymbol: String = ""
    var badgeStyle: StudioBadgeStyle = .softPill
    var tone: StudioSemanticTone = .cyan
    var fxBadge: ZeroBadgeSpec? = nil
    var isToggledOn: Bool = true
    var isCleanEmptyFrame: Bool = false

    // Standalone Text Styling
    var fontSize: Double = 14
    var isBoldText: Bool = true
    var textAlign: StudioTextAlign = .leading
    var useMonoFont: Bool = true

    // Interactive wiring
    var tapAction: StudioTapActionType = .none
    var targetPageId: String = ""
    var targetPieceId: String = ""
    var altText: String = ""
    var altSymbol: String = ""
    var altTone: StudioSemanticTone? = nil
    var actionToast: String = ""
    var isHiddenByDefault: Bool = false
    var motionEffect: StudioMotionEffect = .none
    var isDisabled: Bool = false
    var isLocked: Bool = false

    enum CodingKeys: String, CodingKey {
        case id, pieceType, frameKind, x, y, width, height, zIndex, cornerRadius
        case titleText, subText, iconSymbol, badgeStyle, tone, fxBadge, isToggledOn, isCleanEmptyFrame
        case fontSize, isBoldText, textAlign, useMonoFont
        case tapAction, targetPageId, targetPieceId, altText, altSymbol, altTone, actionToast, isHiddenByDefault, motionEffect, isDisabled, isLocked
    }

    init(
        id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        pieceType: CanvasPieceType = .frame,
        frameKind: StudioFrameKind = .accentBarRow,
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
        tapAction: StudioTapActionType = .none,
        targetPageId: String = "",
        targetPieceId: String = "",
        altText: String = "",
        altSymbol: String = "",
        altTone: StudioSemanticTone? = nil,
        actionToast: String = "",
        isHiddenByDefault: Bool = false,
        motionEffect: StudioMotionEffect = .none,
        isDisabled: Bool = false,
        isLocked: Bool = false
    ) {
        self.id = id
        self.pieceType = pieceType
        self.frameKind = frameKind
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
        self.tapAction = tapAction
        self.targetPageId = targetPageId
        self.targetPieceId = targetPieceId
        self.altText = altText
        self.altSymbol = altSymbol
        self.altTone = altTone
        self.actionToast = actionToast
        self.isHiddenByDefault = isHiddenByDefault
        self.motionEffect = motionEffect
        self.isDisabled = isDisabled
        self.isLocked = isLocked
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "pc_\(Int.random(in: 1000...9999))"
        pieceType = try c.decodeIfPresent(CanvasPieceType.self, forKey: .pieceType) ?? .frame
        frameKind = try c.decodeIfPresent(StudioFrameKind.self, forKey: .frameKind) ?? .accentBarRow
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 180
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 180
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 160
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 46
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
        tapAction = try c.decodeIfPresent(StudioTapActionType.self, forKey: .tapAction) ?? .none
        targetPageId = try c.decodeIfPresent(String.self, forKey: .targetPageId) ?? ""
        targetPieceId = try c.decodeIfPresent(String.self, forKey: .targetPieceId) ?? ""
        altText = try c.decodeIfPresent(String.self, forKey: .altText) ?? ""
        altSymbol = try c.decodeIfPresent(String.self, forKey: .altSymbol) ?? ""
        altTone = try c.decodeIfPresent(StudioSemanticTone.self, forKey: .altTone)
        actionToast = try c.decodeIfPresent(String.self, forKey: .actionToast) ?? ""
        isHiddenByDefault = try c.decodeIfPresent(Bool.self, forKey: .isHiddenByDefault) ?? false
        motionEffect = try c.decodeIfPresent(StudioMotionEffect.self, forKey: .motionEffect) ?? .none
        isDisabled = try c.decodeIfPresent(Bool.self, forKey: .isDisabled) ?? false
        isLocked = try c.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
    }

    var displayTitle: String {
        switch pieceType {
        case .frame: return frameKind.title
        case .icon:  return "Icon"
        case .text:  return titleText.isEmpty ? "Chữ" : titleText
        case .badge:
            if let fx = fxBadge { return fx.text.isEmpty ? fx.name : fx.text }
            return titleText.isEmpty ? "Nhãn" : titleText
        }
    }

    var minSize: CGSize {
        switch pieceType {
        case .frame: return frameKind.minSize
        case .icon:  return CGSize(width: 14, height: 14)
        case .text:  return CGSize(width: 28, height: 18)
        case .badge:
            if badgeStyle == .counterDot { return CGSize(width: 16, height: 16) }
            return CGSize(width: 32, height: 20)
        }
    }

    var isLiveControlFrame: Bool {
        guard pieceType == .frame else { return false }
        switch frameKind {
        case .searchBar, .singleInput, .multiTextArea, .chipFilterRow, .switchRow, .accordionRow, .compactTwoTierRow:
            return true
        default:
            return false
        }
    }

    var isInteractive: Bool {
        if isDisabled { return false }
        return tapAction != .none || isLiveControlFrame
    }
}

struct StudioPage: Identifiable, Equatable, Codable {
    var id: String = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var name: String
    var kind: StudioPageKind = .screen
    var sheetHeight: Double = 360
    var pieces: [CanvasPiece] = []
}

struct StudioWorkspaceSnapshot: Codable {
    var currentPageId: String
    var pages: [StudioPage]
}
