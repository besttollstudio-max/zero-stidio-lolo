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
        case .metrics: return "Chữ & Số (8)"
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
    case freeText       = "free_text"
    case bigNumber      = "big_number"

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
        case .metricHeroSlot, .metricTile, .titleBarSlot, .subtitleSlot, .kvRowSlot, .sparkChartMini, .freeText, .bigNumber:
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
        case .titleBarSlot:     return "Ô Tiêu Đề"
        case .subtitleSlot:     return "Ô Chữ Phụ"
        case .kvRowSlot:        return "Dòng Trái–Phải"
        case .sparkChartMini:   return "Biểu Đồ Cột"
        case .freeText:         return "Khối Chữ Tự Do"
        case .bigNumber:        return "Số Lớn Nổi Bật"

        case .inputMini:        return "Ô Nhập Mỏng"
        case .searchMini:       return "Ô Tìm Kiếm"
        case .dropdownMini:     return "Ô Chọn Menu"
        case .progressThin:     return "Rãnh Tiến Độ"
        case .sliderBarMini:    return "Thanh Trượt"
        case .codeCopySlot:     return "Ô Copy Mã"

        case .subCardBox:       return "1 Thẻ Con Lẻ"
        case .subSquareTile:    return "1 Ô Vuông Con"
        case .dividerLine:      return "Đường Ngăn"
        case .spacerGap:        return "Ô Nét Đứt"
        case .chevronRowMini:   return "Dòng Mũi Tên >"
        case .alertStripMini:   return "Dải Cảnh Báo"
        }
    }

    // Exact compact default size in points (NEVER stretches uncontrollably!)
    var defaultSize: CGSize {
        switch self {
        case .pillSingle:       return CGSize(width: 84,  height: 28)
        case .statusDotPill:    return CGSize(width: 96,  height: 28)
        case .vipBadge:         return CGSize(width: 84,  height: 28)
        case .tagCompact:       return CGSize(width: 78,  height: 26)
        case .countBubble:      return CGSize(width: 38,  height: 28)
        case .livePulseDot:     return CGSize(width: 28,  height: 28)

        case .iconBoxSmall:     return CGSize(width: 40,  height: 40)
        case .iconBoxLarge:     return CGSize(width: 56,  height: 56)
        case .iconCircle:       return CGSize(width: 42,  height: 42)
        case .avatarSmall:      return CGSize(width: 38,  height: 38)
        case .avatarLarge:      return CGSize(width: 58,  height: 58)
        case .qrMiniBox:        return CGSize(width: 72,  height: 72)

        case .btnPrimaryMini:   return CGSize(width: 118, height: 38)
        case .btnSecondaryMini: return CGSize(width: 96,  height: 38)
        case .btnWidePrimary:   return CGSize(width: 256, height: 44)
        case .btnWideOutline:   return CGSize(width: 256, height: 42)
        case .switchToggle:     return CGSize(width: 50,  height: 28)
        case .stepperCounter:   return CGSize(width: 88,  height: 32)

        case .metricHeroSlot:   return CGSize(width: 190, height: 50)
        case .metricTile:       return CGSize(width: 108, height: 64)
        case .titleBarSlot:     return CGSize(width: 164, height: 32)
        case .subtitleSlot:     return CGSize(width: 184, height: 28)
        case .kvRowSlot:        return CGSize(width: 230, height: 36)
        case .sparkChartMini:   return CGSize(width: 184, height: 64)
        case .freeText:         return CGSize(width: 184, height: 34)
        case .bigNumber:        return CGSize(width: 204, height: 48)

        case .inputMini:        return CGSize(width: 236, height: 40)
        case .searchMini:       return CGSize(width: 236, height: 38)
        case .dropdownMini:     return CGSize(width: 168, height: 38)
        case .progressThin:     return CGSize(width: 220, height: 22)
        case .sliderBarMini:    return CGSize(width: 200, height: 28)
        case .codeCopySlot:     return CGSize(width: 210, height: 38)

        case .subCardBox:       return CGSize(width: 152, height: 76)
        case .subSquareTile:    return CGSize(width: 92,  height: 92)
        case .dividerLine:      return CGSize(width: 240, height: 14)
        case .spacerGap:        return CGSize(width: 120, height: 56)
        case .chevronRowMini:   return CGSize(width: 240, height: 40)
        case .alertStripMini:   return CGSize(width: 240, height: 38)
        }
    }

    var minSize: CGSize {
        switch self {
        case .livePulseDot, .countBubble:
            return CGSize(width: 24, height: 24)
        case .dividerLine:
            return CGSize(width: 40, height: 10)
        case .progressThin:
            return CGSize(width: 60, height: 14)
        default:
            return CGSize(width: 28, height: 24)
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

enum StudioAtomIconCatalog {
    static let quickIcons: [String] = [
        "", "none", "bolt.fill", "sparkles", "crown.fill", "lock.fill", "shield.fill",
        "creditcard.fill", "shippingbox.fill", "person.fill",
        "bell.fill", "gearshape.fill", "gift.fill", "star.fill",
        "plus", "checkmark", "arrow.clockwise", "qrcode"
    ]
}
