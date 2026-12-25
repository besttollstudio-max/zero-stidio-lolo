import SwiftUI

enum StudioAtomCategory: String, CaseIterable, Identifiable, Codable {
    case badges  = "badges"
    case icons   = "icons"
    case buttons = "buttons"
    case metrics = "metrics"
    case inputs  = "inputs"
    case layout  = "layout"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .badges:  return "Nhãn & Trạng Thái"
        case .icons:   return "Icon & Hình"
        case .buttons: return "Nút & Công Tắc"
        case .metrics: return "Chỉ Số & Chữ"
        case .inputs:  return "Nhập & Tiến Độ"
        case .layout:  return "Ô Con & Ngăn"
        }
    }

    var shortTitle: String {
        switch self {
        case .badges:  return "Nhãn (6)"
        case .icons:   return "Icon (6)"
        case .buttons: return "Nút (6)"
        case .metrics: return "Chỉ Số (6)"
        case .inputs:  return "Nhập (6)"
        case .layout:  return "Ô Con (6)"
        }
    }

    var icon: String {
        switch self {
        case .badges:  return "capsule.fill"
        case .icons:   return "square.on.circle"
        case .buttons: return "hand.tap.fill"
        case .metrics: return "chart.bar.fill"
        case .inputs:  return "slider.horizontal.below.rectangle"
        case .layout:  return "square.dashed"
        }
    }
}

enum StudioAtomWidthMode: String, CaseIterable, Identifiable, Codable {
    case auto  = "auto"
    case third = "third"
    case half  = "half"
    case full  = "full"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auto:  return "Tự co"
        case .third: return "1/3"
        case .half:  return "Nửa"
        case .full:  return "Tràn"
        }
    }
}

enum StudioAtomSizeScale: String, CaseIterable, Identifiable, Codable {
    case sm = "sm"
    case md = "md"
    case lg = "lg"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sm: return "Nhỏ"
        case .md: return "Vừa"
        case .lg: return "Lớn"
        }
    }

    var factor: CGFloat {
        switch self {
        case .sm: return 0.84
        case .md: return 1.00
        case .lg: return 1.22
        }
    }
}

enum StudioInnerLayout: String, CaseIterable, Identifiable, Codable {
    case wrap     = "wrap"
    case vertical = "vertical"
    case grid2    = "grid2"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wrap:     return "Tự Xếp Ngang"
        case .vertical: return "Xếp Dọc"
        case .grid2:    return "Lưới 2 Cột"
        }
    }

    var icon: String {
        switch self {
        case .wrap:     return "rectangle.grid.3x2"
        case .vertical: return "rectangle.split.1x2"
        case .grid2:    return "square.grid.2x2"
        }
    }
}

// MARK: - 36 Separated Individual Small Frames / Sub-Components

enum StudioAtomKind: String, CaseIterable, Identifiable, Codable {
    // 1. Nhãn & Trạng Thái (6)
    case pillSingle     = "pill_single"
    case statusDotPill  = "status_dot_pill"
    case vipBadge       = "vip_badge"
    case tagCompact     = "tag_compact"
    case countBubble    = "count_bubble"
    case livePulseDot   = "live_pulse_dot"

    // 2. Icon & Hình Khối (6)
    case iconBoxSmall   = "icon_box_small"
    case iconBoxLarge   = "icon_box_large"
    case iconCircle     = "icon_circle"
    case avatarSmall    = "avatar_small"
    case avatarLarge    = "avatar_large"
    case qrMiniBox      = "qr_mini_box"

    // 3. Nút & Công Tắc (6)
    case btnPrimaryMini   = "btn_primary_mini"
    case btnSecondaryMini = "btn_secondary_mini"
    case btnWidePrimary   = "btn_wide_primary"
    case btnWideOutline   = "btn_wide_outline"
    case switchToggle     = "switch_toggle"
    case stepperCounter   = "stepper_counter"

    // 4. Chỉ Số & Chữ (6)
    case metricHeroSlot = "metric_hero_slot"
    case metricTile     = "metric_tile"
    case titleBarSlot   = "title_bar_slot"
    case subtitleSlot   = "subtitle_slot"
    case kvRowSlot      = "kv_row_slot"
    case sparkChartMini = "spark_chart_mini"

    // 5. Ô Nhập & Tiến Độ (6)
    case inputMini      = "input_mini"
    case searchMini     = "search_mini"
    case dropdownMini   = "dropdown_mini"
    case progressThin   = "progress_thin"
    case sliderBarMini  = "slider_bar_mini"
    case codeCopySlot   = "code_copy_slot"

    // 6. Ô Con & Ngăn Cách (6)
    case subCardBox     = "sub_card_box"
    case subSquareTile  = "sub_square_tile"
    case dividerLine    = "divider_line"
    case spacerGap      = "spacer_gap"
    case chevronRowMini = "chevron_row_mini"
    case alertStripMini = "alert_strip_mini"

    var id: String { rawValue }

    var category: StudioAtomCategory {
        switch self {
        case .pillSingle, .statusDotPill, .vipBadge, .tagCompact, .countBubble, .livePulseDot:
            return .badges
        case .iconBoxSmall, .iconBoxLarge, .iconCircle, .avatarSmall, .avatarLarge, .qrMiniBox:
            return .icons
        case .btnPrimaryMini, .btnSecondaryMini, .btnWidePrimary, .btnWideOutline, .switchToggle, .stepperCounter:
            return .buttons
        case .metricHeroSlot, .metricTile, .titleBarSlot, .subtitleSlot, .kvRowSlot, .sparkChartMini:
            return .metrics
        case .inputMini, .searchMini, .dropdownMini, .progressThin, .sliderBarMini, .codeCopySlot:
            return .inputs
        case .subCardBox, .subSquareTile, .dividerLine, .spacerGap, .chevronRowMini, .alertStripMini:
            return .layout
        }
    }

    var numberCode: String {
        let idx = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return String(format: "%02d", idx)
    }

    var title: String {
        switch self {
        case .pillSingle:       return "1 Viên Thuốc"
        case .statusDotPill:    return "Viên Chấm Xanh"
        case .vipBadge:         return "Nhãn Hạng VIP"
        case .tagCompact:       return "Thẻ Nhãn Góc"
        case .countBubble:      return "Bong Bóng Số"
        case .livePulseDot:     return "Chấm Tín Hiệu"

        case .iconBoxSmall:     return "Hộp Icon Nhỏ"
        case .iconBoxLarge:     return "Hộp Icon Vừa"
        case .iconCircle:       return "Nút Icon Tròn"
        case .avatarSmall:      return "Avatar Nhỏ"
        case .avatarLarge:      return "Avatar Vừa"
        case .qrMiniBox:        return "Ô QR / Ảnh Nhỏ"

        case .btnPrimaryMini:   return "Nút Chính Nhỏ"
        case .btnSecondaryMini: return "Nút Phụ Nhỏ"
        case .btnWidePrimary:   return "Nút Chính Dài"
        case .btnWideOutline:   return "Nút Viền Dài"
        case .switchToggle:     return "Công Tắc Gạt"
        case .stepperCounter:   return "Cụm Tăng Giảm"

        case .metricHeroSlot:   return "Khung Số Lớn"
        case .metricTile:       return "1 Ô Chỉ Số"
        case .titleBarSlot:     return "Thanh Tiêu Đề"
        case .subtitleSlot:     return "Thanh Chữ Phụ"
        case .kvRowSlot:        return "Dòng Trái–Phải"
        case .sparkChartMini:   return "Biểu Đồ Cột"

        case .inputMini:        return "Ô Nhập Mỏng"
        case .searchMini:       return "Ô Tìm Kiếm"
        case .dropdownMini:     return "Ô Chọn Menu"
        case .progressThin:     return "Rãnh Tiến Độ"
        case .sliderBarMini:    return "Thanh Trượt"
        case .codeCopySlot:     return "Ô Copy Mã"

        case .subCardBox:       return "1 Thẻ Con Lẻ"
        case .subSquareTile:    return "1 Ô Vuông Con"
        case .dividerLine:      return "Đường Ngăn"
        case .spacerGap:        return "Khoảng Trống"
        case .chevronRowMini:   return "Dòng Mũi Tên >"
        case .alertStripMini:   return "Dải Cảnh Báo"
        }
    }

    var defaultWidthMode: StudioAtomWidthMode {
        switch self {
        case .pillSingle, .statusDotPill, .vipBadge, .tagCompact, .countBubble, .livePulseDot,
             .iconBoxSmall, .iconBoxLarge, .iconCircle, .avatarSmall, .avatarLarge, .qrMiniBox,
             .btnPrimaryMini, .btnSecondaryMini, .switchToggle, .stepperCounter:
            return .auto
        case .metricTile, .subSquareTile:
            return .half
        case .btnWidePrimary, .btnWideOutline, .metricHeroSlot, .titleBarSlot, .subtitleSlot,
             .kvRowSlot, .sparkChartMini, .inputMini, .searchMini, .dropdownMini,
             .progressThin, .sliderBarMini, .codeCopySlot, .subCardBox,
             .dividerLine, .spacerGap, .chevronRowMini, .alertStripMini:
            return .full
        }
    }

    var defaultAccentHighlight: Bool {
        switch self {
        case .btnPrimaryMini, .btnWidePrimary, .vipBadge:
            return true
        default:
            return false
        }
    }
}

struct StudioChildAtom: Identifiable, Equatable, Codable {
    var id: String = "atm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var kind: StudioAtomKind
    var widthMode: StudioAtomWidthMode
    var sizeScale: StudioAtomSizeScale = .md
    var accentHighlight: Bool
    var customRadius: Double? = nil
    var customBorder: StudioBorderStyle? = nil
    var customSurface: StudioSurfaceStyle? = nil
    var isToggledOn: Bool = true
    var customLabel: String = ""
    var customIcon: String = ""

    init(kind: StudioAtomKind, widthMode: StudioAtomWidthMode? = nil, accentHighlight: Bool? = nil, customLabel: String = "", customIcon: String = "") {
        self.kind = kind
        self.widthMode = widthMode ?? kind.defaultWidthMode
        self.accentHighlight = accentHighlight ?? kind.defaultAccentHighlight
        self.customLabel = customLabel
        self.customIcon = customIcon
    }
}

enum StudioAtomIconCatalog {
    static let quickIcons: [String] = [
        "", "bolt.fill", "sparkles", "lock.fill", "shield.fill",
        "creditcard.fill", "shippingbox.fill", "person.fill",
        "bell.fill", "gearshape.fill", "gift.fill", "star.fill",
        "plus", "checkmark", "arrow.clockwise", "qrcode"
    ]
}
