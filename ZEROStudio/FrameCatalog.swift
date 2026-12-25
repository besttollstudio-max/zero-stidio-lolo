import SwiftUI
import UIKit

enum PieceCategory: String, CaseIterable, Identifiable, Codable {
    case large  = "large"
    case medium = "medium"
    case small  = "small"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .large:  return "Khung Lớn (\(StudioPieceKind.allCases.filter { $0.category == .large }.count))"
        case .medium: return "Khung Vừa (\(StudioPieceKind.allCases.filter { $0.category == .medium }.count))"
        case .small:  return "Ô Nhỏ (\(StudioPieceKind.allCases.filter { $0.category == .small }.count))"
        }
    }

    var icon: String {
        switch self {
        case .large:  return "rectangle.fill"
        case .medium: return "square.grid.2x2.fill"
        case .small:  return "cube.fill"
        }
    }
}

// MARK: - 54 Pure Standalone Frames (No Forced Outer Wrapper · Cross-App Reusable!)

enum StudioPieceKind: String, CaseIterable, Identifiable, Codable {
    // 1. KHUNG LỚN (14)
    case heroCard       = "hero_card"
    case mediumBanner   = "medium_banner"
    case tallContainer  = "tall_container"
    case largeSquare    = "large_square"
    case media16x9      = "media_16x9"
    case sheetCard      = "sheet_card"
    case topBar         = "top_bar"
    case headerBar      = "header_bar"
    case floatingDock   = "floating_dock"
    case dockCenterFAB  = "dock_center_fab"
    case tabBarFlush    = "tab_bar_flush"
    case progressCard   = "progress_card"
    case sunkenPanel    = "sunken_panel"
    case mapCanvas      = "map_canvas"
    case receiptCard    = "receipt_card"
    case numPadGrid     = "num_pad_grid"
    case skeletonCard   = "skeleton_card"
    case emptyStateCard = "empty_state_card"
    case offlineErrorCard = "offline_error_card"
    case metricChart      = "metric_chart"
    case codeBlock        = "code_block"
    case videoPlayer      = "video_player"
    case candleChart      = "candle_chart"
    case orderBookCard    = "order_book_card"
    case swapPairBox        = "swap_pair_box"
    case securityVaultPanel = "security_vault_panel"
    case dotMatrixLogo      = "dot_matrix_logo"

    // 2. KHUNG VỪA & THANH (18)
    case bentoSquare    = "bento_square"
    case bentoTall      = "bento_tall"
    case bentoWide      = "bento_wide"
    case productCard    = "product_card"
    case voucherTicket  = "voucher_ticket"
    case routeTrackCard = "route_track_card"
    case pinCodeRow     = "pin_code_row"
    case bankCard       = "bank_card"
    case kpiThirdTile   = "kpi_third_tile"
    case shortcutTile   = "shortcut_tile"
    case singleRow      = "single_row"
    case richRow        = "rich_row"
    case inputField     = "input_field"
    case textArea       = "text_area"
    case segmentedBar   = "segmented_bar"
    case primaryBtnWide = "primary_btn_wide"
    case outlineBtnWide = "outline_btn_wide"
    case searchBar      = "search_bar"
    case alertStrip     = "alert_strip"
    case pushBannerCard = "push_banner_card"
    case inlineErrorBar = "inline_error_bar"
    case posterCard     = "poster_card"
    case uptimeBars     = "uptime_bars"
    case miniPlayerBar  = "mini_player_bar"
    case chatBubble     = "chat_bubble"
    case mediaSquare    = "media_square"
    case sparklineChart = "sparkline_chart"

    // 3. Ô NHỎ & LINH KIỆN LẺ (22)
    case pillSingle     = "pill_single"
    case statusPill     = "status_pill"
    case vipBadge       = "vip_badge"
    case compactTag     = "compact_tag"
    case countBubble    = "count_bubble"
    case pulseDot       = "pulse_dot"
    case iconBoxSmall   = "icon_box_small"
    case iconBoxLarge   = "icon_box_large"
    case circleIcon     = "circle_icon"
    case avatarSmall    = "avatar_small"
    case avatarStory    = "avatar_story"
    case avatarLarge    = "avatar_large"
    case qrMiniBox      = "qr_mini_box"
    case miniBtnPrimary = "mini_btn_primary"
    case miniBtnSub     = "mini_btn_sub"
    case switchToggle   = "switch_toggle"
    case stepperBox     = "stepper_box"
    case progressThin   = "progress_thin"
    case sliderThin     = "slider_thin"
    case dividerLine    = "divider_line"
    case branchLine     = "branch_line"
    case dashedBox      = "dashed_box"
    case loadingHudBox  = "loading_hud_box"
    case pagerDots      = "pager_dots"
    case ringGauge      = "ring_gauge"

    var id: String { rawValue }

    var category: PieceCategory {
        switch self {
        case .heroCard, .mediumBanner, .tallContainer, .largeSquare, .media16x9,
             .sheetCard, .topBar, .headerBar, .floatingDock, .dockCenterFAB, .tabBarFlush,
             .progressCard, .sunkenPanel, .mapCanvas, .receiptCard, .numPadGrid, .skeletonCard, .emptyStateCard, .offlineErrorCard, .metricChart, .codeBlock, .videoPlayer, .candleChart, .orderBookCard, .swapPairBox, .securityVaultPanel, .dotMatrixLogo:
            return .large
        case .bentoSquare, .bentoTall, .bentoWide, .productCard, .voucherTicket,
             .routeTrackCard, .pinCodeRow, .bankCard, .kpiThirdTile, .shortcutTile,
             .singleRow, .richRow, .inputField, .textArea, .segmentedBar,
             .primaryBtnWide, .outlineBtnWide, .searchBar, .alertStrip, .pushBannerCard, .inlineErrorBar, .posterCard, .uptimeBars, .miniPlayerBar, .chatBubble, .mediaSquare, .sparklineChart:
            return .medium
        default:
            return .small
        }
    }

    var code: String {
        let idx = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return String(format: "%02d", idx)
    }

    var title: String {
        switch self {
        case .heroCard:       return "Khung Đại"
        case .mediumBanner:   return "Khung Banner Vừa"
        case .tallContainer:  return "Khung Cao"
        case .largeSquare:    return "Khung Vuông Lớn"
        case .media16x9:      return "Khung Ảnh / Video"
        case .sheetCard:      return "Khung Bảng Trượt"
        case .topBar:         return "Thanh Đầu Trang"
        case .headerBar:      return "Đầu Trang Màu"
        case .floatingDock:   return "Dock Đáy"
        case .dockCenterFAB:  return "Dock 5 Nút Giữa"
        case .tabBarFlush:    return "Thanh Tab Đáy Tràn"
        case .progressCard:   return "Thẻ Tiến Độ"
        case .sunkenPanel:    return "Khung Nền Chìm"
        case .mapCanvas:      return "Khung Bản Đồ"
        case .receiptCard:    return "Khung Biên Lai"
        case .numPadGrid:     return "Bàn Phím Số 0–9"
        case .skeletonCard:   return "Khung Đang Tải Mờ"
        case .emptyStateCard: return "Khung Màn Trống"
        case .offlineErrorCard: return "Khung Lỗi / Mất Mạng"
        case .metricChart:      return "Biểu Đồ Cột Live"
        case .codeBlock:        return "Khung Mã / Terminal"
        case .videoPlayer:      return "Trình Phát 16:9"
        case .candleChart:      return "Biểu Đồ Nến OHLC"
        case .orderBookCard:    return "Sổ Lệnh Mua / Bán"
        case .swapPairBox:      return "Khung Swap 2 Token"
        case .securityVaultPanel: return "Kho 120 Bảo Mật Server"
        case .dotMatrixLogo:      return "Logo Ma Trận ZERO"

        case .bentoSquare:    return "Ô Vuông Bento"
        case .bentoTall:      return "Ô Chữ Nhật Đứng"
        case .bentoWide:      return "Ô Chữ Nhật Ngang"
        case .productCard:    return "Khung Sản Phẩm"
        case .voucherTicket:  return "Khung Vé Voucher"
        case .routeTrackCard: return "Khung Lộ Trình A→B"
        case .pinCodeRow:     return "Dãy 6 Ô PIN / OTP"
        case .bankCard:       return "Thẻ Ngân Hàng"
        case .kpiThirdTile:   return "Ô Chỉ Số (1/3)"
        case .shortcutTile:   return "Ô Lối Tắt (1/4)"
        case .singleRow:      return "Thanh Dòng Đơn"
        case .richRow:        return "Thanh Dòng 2 Tầng"
        case .inputField:     return "Ô Nhập Dài"
        case .textArea:       return "Ô Nhập Đoạn Văn"
        case .segmentedBar:   return "Thanh Chuyển Mục"
        case .primaryBtnWide: return "Nút Chính Dài"
        case .outlineBtnWide: return "Nút Viền Dài"
        case .searchBar:      return "Thanh Tìm Kiếm"
        case .alertStrip:     return "Dải Cảnh Báo"
        case .pushBannerCard: return "Banner Đẩy Trên Cùng"
        case .inlineErrorBar: return "Thanh Lỗi Đỏ Tại Chỗ"
        case .posterCard:     return "Thẻ Poster Phim"
        case .uptimeBars:     return "Vạch Uptime 99.9%"
        case .miniPlayerBar:  return "Thanh Phát Nhạc Mini"
        case .chatBubble:     return "Bong Bóng Tin Nhắn"
        case .mediaSquare:    return "Ảnh Vuông Album"
        case .sparklineChart: return "Đường Giá Sparkline"

        case .pillSingle:     return "Viên Thuốc"
        case .statusPill:     return "Viên Chấm Màu"
        case .vipBadge:       return "Khung VIP"
        case .compactTag:     return "Thẻ Nhãn Góc"
        case .countBubble:    return "Bong Bóng Số"
        case .pulseDot:       return "Chấm Tín Hiệu"
        case .iconBoxSmall:   return "Hộp Icon Nhỏ"
        case .iconBoxLarge:   return "Hộp Icon Vừa"
        case .circleIcon:     return "Nút Icon Tròn"
        case .avatarSmall:    return "Avatar Tròn Nhỏ"
        case .avatarStory:    return "Avatar Viền Màu"
        case .avatarLarge:    return "Avatar Tròn Lớn"
        case .qrMiniBox:      return "Khung Mã QR"
        case .miniBtnPrimary: return "Nút Chính Nhỏ"
        case .miniBtnSub:     return "Nút Phụ Nhỏ"
        case .switchToggle:   return "Công Tắc Gạt"
        case .stepperBox:     return "Cụm - / +"
        case .progressThin:   return "Rãnh Tiến Độ"
        case .sliderThin:     return "Thanh Trượt"
        case .dividerLine:    return "Đường Ngăn"
        case .branchLine:     return "Gạch Nối Nhánh"
        case .dashedBox:      return "Ô Viền Nét Đứt"
        case .loadingHudBox:  return "Ô Xoay Đang Xử Lý"
        case .pagerDots:      return "Chấm Trang Trượt"
        case .ringGauge:      return "Vòng % CPU / RAM"
        }
    }

    var defaultSize: CGSize {
        switch self {
        case .heroCard:       return CGSize(width: 344, height: 168)
        case .mediumBanner:   return CGSize(width: 344, height: 96)
        case .tallContainer:  return CGSize(width: 344, height: 224)
        case .largeSquare:    return CGSize(width: 220, height: 220)
        case .media16x9:      return CGSize(width: 344, height: 156)
        case .sheetCard:      return CGSize(width: 344, height: 170)
        case .topBar:         return CGSize(width: 344, height: 48)
        case .headerBar:      return CGSize(width: 358, height: 86)
        case .floatingDock:   return CGSize(width: 344, height: 58)
        case .dockCenterFAB:  return CGSize(width: 354, height: 64)
        case .tabBarFlush:    return CGSize(width: 358, height: 56)
        case .progressCard:   return CGSize(width: 344, height: 64)
        case .sunkenPanel:    return CGSize(width: 344, height: 136)
        case .mapCanvas:      return CGSize(width: 354, height: 240)
        case .receiptCard:    return CGSize(width: 344, height: 210)
        case .numPadGrid:     return CGSize(width: 330, height: 224)
        case .skeletonCard:   return CGSize(width: 344, height: 112)
        case .emptyStateCard: return CGSize(width: 320, height: 186)
        case .offlineErrorCard: return CGSize(width: 328, height: 176)
        case .metricChart:      return CGSize(width: 344, height: 132)
        case .codeBlock:        return CGSize(width: 344, height: 158)
        case .videoPlayer:      return CGSize(width: 358, height: 202)
        case .candleChart:      return CGSize(width: 350, height: 196)
        case .orderBookCard:    return CGSize(width: 170, height: 214)
        case .swapPairBox:      return CGSize(width: 344, height: 168)
        case .securityVaultPanel: return CGSize(width: 356, height: 520)
        case .dotMatrixLogo:      return CGSize(width: 320, height: 64)

        case .bentoSquare:    return CGSize(width: 166, height: 120)
        case .bentoTall:      return CGSize(width: 166, height: 184)
        case .bentoWide:      return CGSize(width: 240, height: 84)
        case .productCard:    return CGSize(width: 166, height: 176)
        case .voucherTicket:  return CGSize(width: 344, height: 76)
        case .routeTrackCard: return CGSize(width: 344, height: 108)
        case .pinCodeRow:     return CGSize(width: 300, height: 48)
        case .bankCard:       return CGSize(width: 344, height: 84)
        case .kpiThirdTile:   return CGSize(width: 108, height: 80)
        case .shortcutTile:   return CGSize(width: 80,  height: 80)
        case .singleRow:      return CGSize(width: 344, height: 50)
        case .richRow:        return CGSize(width: 344, height: 72)
        case .inputField:     return CGSize(width: 320, height: 46)
        case .textArea:       return CGSize(width: 320, height: 100)
        case .segmentedBar:   return CGSize(width: 320, height: 42)
        case .primaryBtnWide: return CGSize(width: 320, height: 46)
        case .outlineBtnWide: return CGSize(width: 320, height: 44)
        case .searchBar:      return CGSize(width: 320, height: 40)
        case .alertStrip:     return CGSize(width: 320, height: 42)
        case .pushBannerCard: return CGSize(width: 346, height: 74)
        case .inlineErrorBar: return CGSize(width: 340, height: 38)
        case .posterCard:     return CGSize(width: 146, height: 196)
        case .uptimeBars:     return CGSize(width: 344, height: 42)
        case .miniPlayerBar:  return CGSize(width: 346, height: 54)
        case .chatBubble:     return CGSize(width: 244, height: 54)
        case .mediaSquare:    return CGSize(width: 146, height: 146)
        case .sparklineChart: return CGSize(width: 344, height: 108)

        case .pillSingle:     return CGSize(width: 86,  height: 28)
        case .statusPill:     return CGSize(width: 96,  height: 28)
        case .vipBadge:       return CGSize(width: 82,  height: 28)
        case .compactTag:     return CGSize(width: 72,  height: 24)
        case .countBubble:    return CGSize(width: 36,  height: 26)
        case .pulseDot:       return CGSize(width: 26,  height: 26)
        case .iconBoxSmall:   return CGSize(width: 40,  height: 40)
        case .iconBoxLarge:   return CGSize(width: 56,  height: 56)
        case .circleIcon:     return CGSize(width: 42,  height: 42)
        case .avatarSmall:    return CGSize(width: 38,  height: 38)
        case .avatarStory:    return CGSize(width: 46,  height: 46)
        case .avatarLarge:    return CGSize(width: 60,  height: 60)
        case .qrMiniBox:      return CGSize(width: 120, height: 120)
        case .miniBtnPrimary: return CGSize(width: 124, height: 38)
        case .miniBtnSub:     return CGSize(width: 96,  height: 38)
        case .switchToggle:   return CGSize(width: 50,  height: 28)
        case .stepperBox:     return CGSize(width: 86,  height: 32)
        case .progressThin:   return CGSize(width: 200, height: 18)
        case .sliderThin:     return CGSize(width: 200, height: 26)
        case .dividerLine:    return CGSize(width: 260, height: 12)
        case .branchLine:     return CGSize(width: 36,  height: 12)
        case .dashedBox:      return CGSize(width: 128, height: 64)
        case .loadingHudBox:  return CGSize(width: 108, height: 108)
        case .pagerDots:      return CGSize(width: 76, height: 16)
        case .ringGauge:      return CGSize(width: 86, height: 86)
        }
    }

    var minSize: CGSize {
        switch self {
        case .pulseDot, .countBubble: return CGSize(width: 22, height: 22)
        case .dividerLine, .branchLine, .pagerDots: return CGSize(width: 18, height: 8)
        case .progressThin:           return CGSize(width: 60, height: 12)
        default:                      return CGSize(width: 28, height: 24)
        }
    }

    var defaultAccent: Bool {
        switch self {
        case .primaryBtnWide, .miniBtnPrimary, .vipBadge, .headerBar: return true
        default: return false
        }
    }

    // Per-App Curated Recommended Frames (100% Synced with AppTemplateBuilder!)
    static func recommended(for theme: StudioThemePack) -> [StudioPieceKind] {
        switch theme.id {
        case "service_pro":
            return [
                .headerBar, .tabBarFlush, .heroCard, .mediumBanner,
                .tallContainer, .searchBar, .kpiThirdTile, .shortcutTile, .bentoSquare,
                .singleRow, .richRow, .segmentedBar, .inputField,
                .stepperBox, .sliderThin, .switchToggle, .progressThin,
                .receiptCard, .qrMiniBox, .sunkenPanel, .avatarStory,
                .avatarLarge, .primaryBtnWide, .miniBtnPrimary, .miniBtnSub,
                .circleIcon, .pagerDots, .dividerLine, .floatingDock, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "momo_pink":
            return [
                .headerBar, .searchBar, .heroCard, .mediumBanner, .tallContainer, .bankCard,
                .shortcutTile, .bentoSquare, .voucherTicket, .dockCenterFAB,
                .singleRow, .richRow, .segmentedBar, .qrMiniBox,
                .media16x9, .inputField, .pinCodeRow, .numPadGrid,
                .receiptCard, .sunkenPanel, .progressThin, .switchToggle,
                .avatarSmall, .avatarStory, .avatarLarge, .iconBoxSmall, .circleIcon, .posterCard, .pagerDots,
                .primaryBtnWide, .outlineBtnWide, .miniBtnPrimary, .dividerLine,
                .alertStrip, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "super_green":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .media16x9, .bankCard,
                .shortcutTile, .mapCanvas, .routeTrackCard, .voucherTicket,
                .productCard, .singleRow, .richRow, .inputField,
                .sunkenPanel, .stepperBox, .switchToggle, .bentoSquare,
                .avatarSmall, .avatarStory, .circleIcon, .primaryBtnWide,
                .outlineBtnWide, .miniBtnPrimary, .miniBtnSub, .dividerLine,
                .floatingDock, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "ecom_orange":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .media16x9, .receiptCard,
                .shortcutTile, .bentoSquare, .productCard, .voucherTicket,
                .singleRow, .richRow, .inputField, .sunkenPanel,
                .stepperBox, .avatarSmall, .avatarStory, .iconBoxLarge,
                .circleIcon, .primaryBtnWide, .outlineBtnWide, .miniBtnPrimary,
                .miniBtnSub, .progressThin, .dividerLine, .floatingDock,
                .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard,
                .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "lazada_blue":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .media16x9, .receiptCard,
                .shortcutTile, .bentoSquare, .productCard, .voucherTicket,
                .singleRow, .richRow, .inputField, .sunkenPanel,
                .stepperBox, .avatarSmall, .avatarStory, .iconBoxLarge,
                .circleIcon, .progressThin, .dividerLine, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "tiki_sky":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .media16x9, .receiptCard,
                .shortcutTile, .bentoSquare, .productCard, .voucherTicket,
                .singleRow, .richRow, .inputField, .sunkenPanel,
                .stepperBox, .switchToggle, .avatarSmall, .avatarStory,
                .iconBoxLarge, .circleIcon, .progressThin, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "zalopay_blue":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .shortcutTile,
                .bentoSquare, .voucherTicket, .singleRow, .richRow,
                .segmentedBar, .qrMiniBox, .media16x9, .inputField,
                .pinCodeRow, .numPadGrid, .receiptCard, .sunkenPanel,
                .progressThin, .switchToggle, .avatarSmall, .avatarStory,
                .iconBoxSmall, .circleIcon, .pagerDots, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "vnpay_qr":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .mapCanvas,
                .routeTrackCard, .productCard, .shortcutTile, .bentoSquare,
                .voucherTicket, .singleRow, .richRow, .segmentedBar,
                .qrMiniBox, .media16x9, .inputField, .pinCodeRow,
                .numPadGrid, .receiptCard, .sunkenPanel, .progressThin,
                .switchToggle, .sliderThin, .dividerLine, .avatarSmall, .avatarStory, .iconBoxSmall, .circleIcon, .pillSingle, .posterCard, .pagerDots,
                .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "bank_vip":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .singleRow, .richRow, .segmentedBar, .qrMiniBox,
                .media16x9, .inputField, .pinCodeRow, .numPadGrid,
                .receiptCard, .sunkenPanel, .progressThin, .sliderThin,
                .switchToggle, .avatarSmall, .avatarStory, .circleIcon,
                .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "techcombank":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .voucherTicket, .singleRow, .richRow, .segmentedBar,
                .qrMiniBox, .media16x9, .inputField, .pinCodeRow,
                .numPadGrid, .receiptCard, .sunkenPanel, .progressThin,
                .sliderThin, .switchToggle, .avatarSmall, .avatarStory,
                .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "mb_royal":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .voucherTicket, .singleRow, .richRow, .segmentedBar,
                .qrMiniBox, .media16x9, .inputField, .pinCodeRow,
                .numPadGrid, .receiptCard, .sunkenPanel, .progressThin,
                .sliderThin, .switchToggle, .avatarSmall, .avatarStory,
                .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "tpbank_purple":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .mapCanvas, .singleRow, .richRow, .segmentedBar,
                .qrMiniBox, .media16x9, .inputField, .pinCodeRow,
                .numPadGrid, .receiptCard, .sunkenPanel, .progressThin,
                .sliderThin, .switchToggle, .avatarSmall, .avatarStory,
                .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "vcb_emerald":
            return [
                .headerBar, .dockCenterFAB, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .voucherTicket, .singleRow, .richRow, .segmentedBar,
                .qrMiniBox, .media16x9, .inputField, .pinCodeRow,
                .numPadGrid, .receiptCard, .sunkenPanel, .progressThin,
                .sliderThin, .switchToggle, .avatarSmall, .avatarStory,
                .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "stripe_clean":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .bankCard, .bentoSquare,
                .singleRow, .richRow, .segmentedBar, .inputField,
                .receiptCard, .sunkenPanel, .progressThin, .switchToggle,
                .avatarSmall, .avatarStory, .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "be_yellow":
            return [
                .headerBar, .tabBarFlush, .searchBar, .heroCard,
                .mediumBanner, .tallContainer, .media16x9, .bankCard,
                .shortcutTile, .mapCanvas, .routeTrackCard, .voucherTicket,
                .productCard, .singleRow, .richRow, .inputField,
                .sunkenPanel, .stepperBox, .switchToggle, .bentoSquare,
                .avatarSmall, .avatarStory, .circleIcon, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        case "tiktok_live", "telegram_night", "discord_dark", "spotify_dark", "netflix_cine", "youtube_dark":
            return [
                .headerBar, .tabBarFlush, .tallContainer, .heroCard, .mediumBanner,
                .videoPlayer, .posterCard, .mediaSquare, .media16x9, .miniPlayerBar,
                .chatBubble, .singleRow, .richRow, .searchBar, .segmentedBar,
                .bentoSquare, .bentoTall, .shortcutTile, .sunkenPanel,
                .avatarSmall, .avatarStory, .avatarLarge, .iconBoxSmall, .circleIcon,
                .inputField, .switchToggle, .progressThin, .sliderThin,
                .pillSingle, .miniBtnPrimary, .pagerDots, .branchLine, .dividerLine,
                .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard,
                .emptyStateCard, .offlineErrorCard, .loadingHudBox
            ]
        default:
            switch theme.group {
            case .service:
                return [.headerBar, .heroCard, .searchBar, .shortcutTile, .bentoSquare, .productCard, .voucherTicket, .singleRow, .richRow, .inputField, .qrMiniBox, .receiptCard, .primaryBtnWide, .floatingDock]
            case .social:
                return [
                    .headerBar, .tabBarFlush, .tallContainer, .heroCard, .mediumBanner,
                    .videoPlayer, .posterCard, .mediaSquare, .media16x9, .miniPlayerBar,
                    .chatBubble, .singleRow, .richRow, .searchBar, .segmentedBar,
                    .bentoSquare, .bentoTall, .shortcutTile, .sunkenPanel,
                    .avatarSmall, .avatarStory, .avatarLarge, .iconBoxSmall, .circleIcon,
                    .inputField, .switchToggle, .progressThin, .sliderThin,
                    .pillSingle, .miniBtnPrimary, .pagerDots, .branchLine, .dividerLine,
                    .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard,
                    .emptyStateCard, .offlineErrorCard, .loadingHudBox
                ]
            case .finance:
                return [
                    .headerBar, .tabBarFlush, .heroCard, .bankCard, .mediumBanner, .tallContainer,
                    .sunkenPanel, .candleChart, .orderBookCard, .sparklineChart, .swapPairBox,
                    .metricChart, .ringGauge, .bentoSquare, .kpiThirdTile, .shortcutTile, .mediaSquare,
                    .singleRow, .richRow, .searchBar, .segmentedBar, .inputField,
                    .sliderThin, .progressThin, .switchToggle, .qrMiniBox, .numPadGrid,
                    .pinCodeRow, .receiptCard, .avatarSmall, .avatarStory, .iconBoxSmall,
                    .circleIcon, .pillSingle, .primaryBtnWide, .outlineBtnWide, .dividerLine,
                    .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard,
                    .emptyStateCard, .offlineErrorCard, .loadingHudBox
                ]
            case .admin:
                return [
                    .headerBar, .tabBarFlush, .topBar, .heroCard, .mediumBanner,
                    .tallContainer, .sunkenPanel, .metricChart, .codeBlock,
                    .uptimeBars, .ringGauge, .sparklineChart, .securityVaultPanel, .dotMatrixLogo, .dockCenterFAB, .kpiThirdTile, .bentoSquare, .bentoTall, .branchLine,
                    .shortcutTile, .singleRow, .richRow, .searchBar, .segmentedBar,
                    .inputField, .textArea, .switchToggle, .progressThin, .sliderThin,
                    .avatarSmall, .avatarStory, .avatarLarge, .iconBoxSmall, .circleIcon,
                    .pillSingle, .statusPill, .alertStrip, .dividerLine, .sheetCard,
                    .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard,
                    .offlineErrorCard, .loadingHudBox
                ]
            case .game:
                return [
                    .headerBar, .tabBarFlush, .heroCard, .mediumBanner, .tallContainer,
                    .posterCard, .videoPlayer, .mediaSquare, .media16x9, .bentoSquare,
                    .bentoTall, .kpiThirdTile, .shortcutTile, .singleRow, .richRow,
                    .searchBar, .segmentedBar, .avatarSmall, .avatarStory, .avatarLarge,
                    .iconBoxSmall, .circleIcon, .progressCard, .progressThin, .ringGauge,
                    .sliderThin, .metricChart, .sparklineChart, .codeBlock, .uptimeBars, .miniPlayerBar, .voucherTicket, .switchToggle, .inputField, .vipBadge,
                    .pulseDot, .sheetCard, .pushBannerCard, .inlineErrorBar, .skeletonCard,
                    .emptyStateCard, .offlineErrorCard, .loadingHudBox
                ]
            case .light:
                return [
                    .headerBar, .tabBarFlush, .topBar, .heroCard, .mediumBanner,
                    .tallContainer, .sunkenPanel, .posterCard, .mediaSquare, .media16x9,
                    .bentoSquare, .kpiThirdTile, .shortcutTile, .singleRow, .richRow,
                    .searchBar, .segmentedBar, .inputField, .textArea, .switchToggle,
                    .progressThin, .sliderThin, .ringGauge, .sparklineChart, .metricChart,
                    .avatarSmall, .avatarStory, .avatarLarge, .iconBoxSmall, .circleIcon,
                    .primaryBtnWide, .outlineBtnWide, .pillSingle, .voucherTicket, .qrMiniBox, .bankCard, .dividerLine, .sheetCard,
                    .pushBannerCard, .inlineErrorBar, .skeletonCard, .emptyStateCard,
                    .offlineErrorCard, .loadingHudBox
                ]
            case .luxury:
                return [
                    .headerBar, .tabBarFlush, .heroCard, .mediumBanner, .tallContainer,
                    .sunkenPanel, .bankCard, .miniPlayerBar, .ringGauge, .metricChart,
                    .bentoSquare, .kpiThirdTile, .shortcutTile, .singleRow, .richRow,
                    .searchBar, .segmentedBar, .inputField, .switchToggle, .sliderThin,
                    .progressThin, .avatarSmall, .avatarStory, .iconBoxSmall, .circleIcon,
                    .qrMiniBox, .dividerLine, .sheetCard, .pushBannerCard, .inlineErrorBar,
                    .skeletonCard, .emptyStateCard, .offlineErrorCard, .loadingHudBox
                ]
            default:
                return [.heroCard, .bentoTall, .bentoSquare, .singleRow, .media16x9, .avatarLarge, .switchToggle, .progressThin, .primaryBtnWide, .floatingDock]
            }
        }
    }
}

// MARK: - 6 Multi-Piece Sets (Drop Completely Separate Movable Pieces — NO Outer Box!)

enum StudioSeparateSet: String, CaseIterable, Identifiable {
    case grid2x2      = "set_grid_2x2"
    case pair1x2      = "set_pair_1x2"
    case cols1x3      = "set_cols_1x3"
    case shortcuts1x4 = "set_shortcuts_1x4"
    case bentoAsym    = "set_bento_asym"
    case dualButtons  = "set_dual_buttons"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grid2x2:      return "Lưới 2×2 (4 ô rời)"
        case .pair1x2:      return "Đôi Trái–Phải (2 ô rời)"
        case .cols1x3:      return "3 Cột Chỉ Số (3 ô rời)"
        case .shortcuts1x4: return "4 Ô Lối Tắt (4 ô rời)"
        case .bentoAsym:    return "Bento Lệch (3 ô rời)"
        case .dualButtons:  return "Cặp Nút (2 nút rời)"
        }
    }
}

// MARK: - Canvas Piece Model & Multi-Page Interactive Store

enum CanvasPieceType: String, Codable {
    case frame = "frame"
    case icon  = "icon"
    case badge = "badge"
}

struct CanvasPiece: Identifiable, Equatable, Codable {
    var id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var pieceType: CanvasPieceType = .frame
    var kind: StudioPieceKind = .heroCard
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int
    var customRadius: Double? = nil
    var customBorder: StudioBorderStyle? = nil
    var customSurface: StudioSurfaceStyle? = nil
    var accentOn: Bool = false
    var isToggledOn: Bool = true

    // Standalone Icon & Badge Properties
    var iconSymbol: String = ""
    var badgeText: String = ""
    var badgeStyle: StudioBadgeStyle = .softPill
    var semanticTone: StudioSemanticTone = .accent
    var fxBadge: ZeroBadgeSpec? = nil

    // Live Interactive Prototyping & Multi-Page Chaining
    var tapAction: StudioTapActionType = .none
    var targetPageId: String = ""
    var targetPieceId: String = ""
    var altText: String = ""
    var altSymbol: String = ""
    var altTone: StudioSemanticTone? = nil
    var actionToast: String = ""
    var isHiddenByDefault: Bool = false

    // Live Motion Effects, Sticky Pinning & Disabled State
    var motionEffect: StudioMotionEffect = .none
    var pinMode: StudioPinMode = .none
    var hScrollGroup: String = ""
    var radioGroup: String = ""
    var isDefaultSelected: Bool = false
    var altStyle: StudioBadgeStyle? = nil
    var syncText: String = ""
    var isDisabled: Bool = false
    var isLocked: Bool = false

    enum CodingKeys: String, CodingKey {
        case id, pieceType, kind, x, y, width, height, zIndex
        case customRadius, customBorder, customSurface, accentOn, isToggledOn
        case iconSymbol, badgeText, badgeStyle, semanticTone, fxBadge
        case tapAction, targetPageId, targetPieceId, altText, altSymbol, altTone, actionToast, isHiddenByDefault
        case motionEffect, pinMode, hScrollGroup, radioGroup, isDefaultSelected, altStyle, syncText, isDisabled, isLocked
    }

    init(
        id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        pieceType: CanvasPieceType = .frame,
        kind: StudioPieceKind = .heroCard,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        zIndex: Int,
        customRadius: Double? = nil,
        customBorder: StudioBorderStyle? = nil,
        customSurface: StudioSurfaceStyle? = nil,
        accentOn: Bool = false,
        isToggledOn: Bool = true,
        iconSymbol: String = "",
        badgeText: String = "",
        badgeStyle: StudioBadgeStyle = .softPill,
        semanticTone: StudioSemanticTone = .accent,
        fxBadge: ZeroBadgeSpec? = nil,
        tapAction: StudioTapActionType = .none,
        targetPageId: String = "",
        targetPieceId: String = "",
        altText: String = "",
        altSymbol: String = "",
        altTone: StudioSemanticTone? = nil,
        actionToast: String = "",
        isHiddenByDefault: Bool = false,
        motionEffect: StudioMotionEffect = .none,
        pinMode: StudioPinMode = .none,
        hScrollGroup: String = "",
        radioGroup: String = "",
        isDefaultSelected: Bool = false,
        altStyle: StudioBadgeStyle? = nil,
        syncText: String = "",
        isDisabled: Bool = false,
        isLocked: Bool = false
    ) {
        self.id = id
        self.pieceType = pieceType
        self.kind = kind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.zIndex = zIndex
        self.customRadius = customRadius
        self.customBorder = customBorder
        self.customSurface = customSurface
        self.accentOn = accentOn
        self.isToggledOn = isToggledOn
        self.iconSymbol = iconSymbol
        self.badgeText = badgeText
        self.badgeStyle = badgeStyle
        self.semanticTone = semanticTone
        self.fxBadge = fxBadge
        self.tapAction = tapAction
        self.targetPageId = targetPageId
        self.targetPieceId = targetPieceId
        self.altText = altText
        self.altSymbol = altSymbol
        self.altTone = altTone
        self.actionToast = actionToast
        self.isHiddenByDefault = isHiddenByDefault
        self.motionEffect = motionEffect
        self.pinMode = pinMode
        self.hScrollGroup = hScrollGroup
        self.radioGroup = radioGroup
        self.isDefaultSelected = isDefaultSelected
        self.altStyle = altStyle
        self.syncText = syncText
        self.isDisabled = isDisabled
        self.isLocked = isLocked
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "pc_\(Int.random(in: 1000...9999))"
        pieceType = try c.decodeIfPresent(CanvasPieceType.self, forKey: .pieceType) ?? .frame
        kind = try c.decodeIfPresent(StudioPieceKind.self, forKey: .kind) ?? .heroCard
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 180
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 180
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 140
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 80
        zIndex = try c.decodeIfPresent(Int.self, forKey: .zIndex) ?? 100
        customRadius = try c.decodeIfPresent(Double.self, forKey: .customRadius)
        customBorder = try c.decodeIfPresent(StudioBorderStyle.self, forKey: .customBorder)
        customSurface = try c.decodeIfPresent(StudioSurfaceStyle.self, forKey: .customSurface)
        accentOn = try c.decodeIfPresent(Bool.self, forKey: .accentOn) ?? false
        isToggledOn = try c.decodeIfPresent(Bool.self, forKey: .isToggledOn) ?? true
        iconSymbol = try c.decodeIfPresent(String.self, forKey: .iconSymbol) ?? ""
        badgeText = try c.decodeIfPresent(String.self, forKey: .badgeText) ?? ""
        badgeStyle = try c.decodeIfPresent(StudioBadgeStyle.self, forKey: .badgeStyle) ?? .softPill
        semanticTone = try c.decodeIfPresent(StudioSemanticTone.self, forKey: .semanticTone) ?? .accent
        fxBadge = try c.decodeIfPresent(ZeroBadgeSpec.self, forKey: .fxBadge)
        tapAction = try c.decodeIfPresent(StudioTapActionType.self, forKey: .tapAction) ?? .none
        targetPageId = try c.decodeIfPresent(String.self, forKey: .targetPageId) ?? ""
        targetPieceId = try c.decodeIfPresent(String.self, forKey: .targetPieceId) ?? ""
        altText = try c.decodeIfPresent(String.self, forKey: .altText) ?? ""
        altSymbol = try c.decodeIfPresent(String.self, forKey: .altSymbol) ?? ""
        altTone = try c.decodeIfPresent(StudioSemanticTone.self, forKey: .altTone)
        actionToast = try c.decodeIfPresent(String.self, forKey: .actionToast) ?? ""
        isHiddenByDefault = try c.decodeIfPresent(Bool.self, forKey: .isHiddenByDefault) ?? false
        motionEffect = try c.decodeIfPresent(StudioMotionEffect.self, forKey: .motionEffect) ?? .none
        pinMode = try c.decodeIfPresent(StudioPinMode.self, forKey: .pinMode) ?? .none
        hScrollGroup = try c.decodeIfPresent(String.self, forKey: .hScrollGroup) ?? ""
        radioGroup = try c.decodeIfPresent(String.self, forKey: .radioGroup) ?? ""
        isDefaultSelected = try c.decodeIfPresent(Bool.self, forKey: .isDefaultSelected) ?? false
        altStyle = try c.decodeIfPresent(StudioBadgeStyle.self, forKey: .altStyle)
        syncText = try c.decodeIfPresent(String.self, forKey: .syncText) ?? ""
        isDisabled = try c.decodeIfPresent(Bool.self, forKey: .isDisabled) ?? false
        isLocked = try c.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
    }

    var displayTitle: String {
        switch pieceType {
        case .frame: return kind.title
        case .icon:  return "Icon"
        case .badge:
            if let fx = fxBadge {
                if !fx.text.isEmpty { return fx.text }
                if !fx.name.isEmpty { return fx.name }
            }
            return badgeText.isEmpty ? "Nhãn" : badgeText
        }
    }

    var isLiveControlFrame: Bool {
        guard pieceType == .frame else { return false }
        switch kind {
        case .segmentedBar, .sliderThin, .stepperBox, .inputField, .searchBar, .textArea, .pinCodeRow, .numPadGrid, .securityVaultPanel:
            return true
        default:
            return false
        }
    }

    var isInteractive: Bool {
        if isDisabled { return false }
        if tapAction != .none { return true }
        if !radioGroup.isEmpty || !syncText.isEmpty { return true }
        if pieceType == .frame && kind == .switchToggle { return true }
        return false
    }

    var minSize: CGSize {
        switch pieceType {
        case .frame: return kind.minSize
        case .icon:  return CGSize(width: 14, height: 14)
        case .badge:
            if badgeStyle == .counterDot { return CGSize(width: 16, height: 16) }
            return CGSize(width: 34, height: 20)
        }
    }

    func effectiveRadius(global: Double) -> CGFloat {
        if let cr = customRadius { return CGFloat(cr) }
        if pieceType == .frame && kind.category == .small { return CGFloat(min(global, 14)) }
        return CGFloat(global)
    }

    func effectiveBorder(global: StudioBorderStyle) -> StudioBorderStyle {
        customBorder ?? global
    }

    func effectiveSurface(global: StudioSurfaceStyle) -> StudioSurfaceStyle {
        customSurface ?? global
    }
}

struct PureWorkspaceSnapshot: Codable {
    var themeId: String
    var globalRadius: Double
    var globalBorder: StudioBorderStyle
    var globalSurface: StudioSurfaceStyle
    var pieces: [CanvasPiece]
}

struct MultiPageWorkspaceSnapshot: Codable {
    var themeId: String
    var globalRadius: Double
    var globalBorder: StudioBorderStyle
    var globalSurface: StudioSurfaceStyle
    var currentPageId: String
    var pages: [StudioPage]
}

@MainActor
final class CanvasStore: ObservableObject {
    @Published var themeId: String = "zero_admin"
    @Published var globalRadius: Double = 14
    @Published var globalBorder: StudioBorderStyle = .thin
    @Published var globalSurface: StudioSurfaceStyle = .flat

    @Published var pages: [StudioPage] = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
    @Published var currentPageId: String = "pg_main"
    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 740)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []
    @Published var customBgHex: String = ""
    @Published var customBgName: String = ""

    // Full-Screen Live Preview Runtime
    @Published var isPreviewMode: Bool = false
    @Published var previewPageId: String = "pg_main"
    @Published var previewNavStack: [String] = []
    @Published var previewSheetStack: [String] = []
    @Published var previewAltStateIds: Set<String> = []
    @Published var previewToggledVisibilityIds: Set<String> = []
    @Published var previewAlert: StudioAlertPayload? = nil
    @Published var previewPushBanner: StudioPushBannerPayload? = nil
    @Published var previewLoading: StudioLoadingOverlayPayload? = nil
    @Published var previewShakeCounts: [String: Int] = [:]
    @Published var previewErrorBorderIds: Set<String> = []
    @Published var previewSegmentIndex: [String: Int] = [:]
    private var pushBannerTask: Task<Void, Never>? = nil
    private var loadingTask: Task<Void, Never>? = nil
    @Published var previewSliderValue: [String: Double] = [:]
    @Published var previewStepperValue: [String: Int] = [:]
    @Published var previewInputText: [String: String] = [:]
    @Published var previewPinCount: [String: Int] = [:]
    @Published var previewPagePinCount: [String: Int] = [:]
    @Published var previewRadioSelected: [String: String] = [:]
    @Published var previewDynamicText: [String: String] = [:]
    @Published var previewNavDirection: StudioNavDirection = .tab
    @Published var previewEnteredAt: Date = Date()

    private let storageKey = "zero_studio_v2_4_app_workspace"
    private let legacyKey  = "zero_studio_v2_pure_canvas"
    private let customBadgesKey = "zero_studio_custom_badges_v1"
    private let customBgHexKey  = "zero_studio_custom_bg_hex_v1"
    private let customBgNameKey = "zero_studio_custom_bg_name_v1"
    private var toastTask: Task<Void, Never>? = nil

    var theme: StudioThemePack { StudioThemeCatalog.pack(id: themeId) }

    var effectiveBg: Color {
        let h = customBgHex.trimmingCharacters(in: .whitespacesAndNewlines)
        return h.isEmpty ? theme.bg : Color(studioHex: h)
    }

    func setCustomBackground(hex: String, name: String) {
        StudioHaptics.medium()
        customBgHex = hex
        customBgName = name
        UserDefaults.standard.set(hex, forKey: customBgHexKey)
        UserDefaults.standard.set(name, forKey: customBgNameKey)
        showToast("🎨 Đã đổi phông nền: \(name)")
    }

    func resetCustomBackground() {
        StudioHaptics.light()
        customBgHex = ""
        customBgName = ""
        UserDefaults.standard.removeObject(forKey: customBgHexKey)
        UserDefaults.standard.removeObject(forKey: customBgNameKey)
        showToast("Đã khôi phục nền mặc định của Theme")
    }

    func togglePieceLock(_ id: String) {
        StudioHaptics.medium()
        var nowLocked = false
        updatePiece(id) {
            $0.isLocked.toggle()
            nowLocked = $0.isLocked
        }
        showToast(nowLocked ? "🔒 Đã khóa ô này — chạm chọn không bị xê dịch" : "🔓 Đã mở khóa kéo thả ô này")
    }

    var currentPageIndex: Int {
        pages.firstIndex(where: { $0.id == currentPageId }) ?? 0
    }

    var currentPage: StudioPage {
        pages.indices.contains(currentPageIndex) ? pages[currentPageIndex] : StudioPage(id: "pg_main", name: "Trang 1")
    }

    var screenPages: [StudioPage] {
        pages.filter { $0.kind == .screen }
    }

    var sheetPages: [StudioPage] {
        pages.filter { $0.kind == .sheet }
    }

    var pieces: [CanvasPiece] {
        get { currentPage.pieces }
        set {
            guard pages.indices.contains(currentPageIndex) else { return }
            pages[currentPageIndex].pieces = newValue
        }
    }

    var sortedPieces: [CanvasPiece] {
        pieces.sorted { $0.zIndex < $1.zIndex }
    }

    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    var activePreviewPage: StudioPage {
        if let p = pages.first(where: { $0.id == previewPageId }) { return p }
        return screenPages.first ?? currentPage
    }

    var previousPreviewPage: StudioPage? {
        guard let prevId = previewNavStack.last else { return nil }
        return pages.first(where: { $0.id == prevId })
    }

    var activePreviewSheet: StudioPage? {
        guard let topId = previewSheetStack.last else { return nil }
        return pages.first(where: { $0.id == topId })
    }

    init() {
        load()
        loadCustomBadges()
        customBgHex = UserDefaults.standard.string(forKey: customBgHexKey) ?? ""
        customBgName = UserDefaults.standard.string(forKey: customBgNameKey) ?? ""
        if pages.isEmpty {
            pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
        }
        if !pages.contains(where: { $0.id == currentPageId }) {
            currentPageId = pages[0].id
        }
        previewPageId = screenPages.first?.id ?? pages[0].id
    }

    // MARK: - Preview Mode Runtime

    func enterPreview() {
        StudioHaptics.medium()
        selectedId = nil
        let startPage: String = {
            if currentPage.kind == .screen { return currentPage.id }
            return screenPages.first?.id ?? pages[0].id
        }()
        previewPageId = startPage
        previewNavStack = []
        previewSheetStack = currentPage.kind == .sheet ? [currentPage.id] : []
        previewAltStateIds = []
        previewToggledVisibilityIds = []
        previewAlert = nil
        previewPushBanner = nil
        previewLoading = nil
        previewShakeCounts = [:]
        previewErrorBorderIds = []
        pushBannerTask?.cancel()
        loadingTask?.cancel()
        previewSegmentIndex = [:]
        previewSliderValue = [:]
        previewStepperValue = [:]
        previewInputText = [:]
        previewPinCount = [:]
        previewPagePinCount = [:]
        previewRadioSelected = [:]
        previewDynamicText = [:]
        previewNavDirection = .tab
        previewEnteredAt = Date()
        withAnimation(.easeInOut(duration: 0.22)) {
            isPreviewMode = true
        }
    }

    func exitPreview() {
        StudioHaptics.light()
        withAnimation(.easeInOut(duration: 0.20)) {
            isPreviewMode = false
            previewSheetStack = []
            previewNavStack = []
            previewAlert = nil
            previewPushBanner = nil
            previewLoading = nil
            previewShakeCounts = [:]
            previewErrorBorderIds = []
        }
        pushBannerTask?.cancel()
        loadingTask?.cancel()
    }

    func dismissTopPreviewSheet() {
        guard !previewSheetStack.isEmpty else { return }
        StudioHaptics.soft()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            _ = previewSheetStack.popLast()
        }
    }

    func showPushBanner(title: String, message: String, icon: String = "bell.badge.fill", tone: StudioSemanticTone = .accent, targetPageId: String = "") {
        pushBannerTask?.cancel()
        StudioHaptics.medium()
        let payload = StudioPushBannerPayload(
            appLabel: theme.name.uppercased(),
            title: title.isEmpty ? theme.name : title,
            message: message.isEmpty ? "Bạn có thông báo mới" : message,
            iconSymbol: icon.isEmpty ? "bell.badge.fill" : icon,
            tone: tone,
            targetPageId: targetPageId
        )
        withAnimation(.spring(response: 0.34, dampingFraction: 0.80)) {
            previewPushBanner = payload
        }
        pushBannerTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_600_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                if self.previewPushBanner?.id == payload.id {
                    self.previewPushBanner = nil
                }
            }
        }
    }

    func dismissPushBanner() {
        pushBannerTask?.cancel()
        StudioHaptics.soft()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.86)) {
            previewPushBanner = nil
        }
    }

    func tapPushBanner() {
        guard let banner = previewPushBanner else { return }
        dismissPushBanner()
        guard !banner.targetPageId.isEmpty, let dest = pages.first(where: { $0.id == banner.targetPageId }) else { return }
        if dest.kind == .sheet {
            StudioHaptics.medium()
            withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                if previewSheetStack.last != dest.id { previewSheetStack.append(dest.id) }
            }
        } else {
            StudioHaptics.light()
            previewNavDirection = .push
            withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                previewSheetStack = []
                if previewPageId != dest.id {
                    previewNavStack.append(previewPageId)
                    previewPageId = dest.id
                }
            }
        }
    }

    func triggerShake(targetId: String, pageId: String, errorToast: String = "") {
        StudioHaptics.error()
        if !targetId.isEmpty {
            withAnimation(.default) {
                previewShakeCounts[targetId, default: 0] += 1
            }
            previewErrorBorderIds.insert(targetId)
            if let page = pages.first(where: { $0.id == pageId }),
               let targetP = page.pieces.first(where: { $0.id == targetId }),
               targetP.isHiddenByDefault {
                withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                    _ = previewToggledVisibilityIds.insert(targetId)
                }
            }
            let capturedId = targetId
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                withAnimation(.easeOut(duration: 0.25)) {
                    _ = self?.previewErrorBorderIds.remove(capturedId)
                }
            }
        }
        if !errorToast.isEmpty {
            showToast(errorToast)
        }
    }

    func dismissPreviewAlert() {
        StudioHaptics.soft()
        withAnimation(.easeOut(duration: 0.16)) {
            previewAlert = nil
            previewPushBanner = nil
            previewLoading = nil
            previewShakeCounts = [:]
            previewErrorBorderIds = []
        }
        pushBannerTask?.cancel()
        loadingTask?.cancel()
    }

    func confirmPreviewAlert() {
        guard let alert = previewAlert else { return }
        StudioHaptics.medium()
        withAnimation(.easeOut(duration: 0.16)) {
            previewAlert = nil
            previewPushBanner = nil
            previewLoading = nil
            previewShakeCounts = [:]
            previewErrorBorderIds = []
        }
        pushBannerTask?.cancel()
        loadingTask?.cancel()
        if !alert.targetPageId.isEmpty, let dest = pages.first(where: { $0.id == alert.targetPageId }) {
            if dest.kind == .sheet {
                withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                    previewSheetStack.append(dest.id)
                }
            } else {
                previewNavDirection = .push
                withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                    previewSheetStack = []
                    if previewPageId != dest.id {
                        previewNavStack.append(previewPageId)
                        previewPageId = dest.id
                    }
                }
            }
        }
        if !alert.confirmToast.isEmpty {
            showToast(alert.confirmToast)
        }
    }

    func isPieceVisibleInPreview(_ piece: CanvasPiece) -> Bool {
        let flipped = previewToggledVisibilityIds.contains(piece.id)
        return piece.isHiddenByDefault ? flipped : !flipped
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func popPreviewPage() {
        guard let prev = previewNavStack.popLast() else { return }
        dismissKeyboard()
        StudioHaptics.light()
        previewNavDirection = .pop
        withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
            previewPageId = prev
        }
    }

    func linkedRadioPiece(for piece: CanvasPiece, onPageId pageId: String) -> CanvasPiece? {
        guard piece.pieceType == .frame,
              !piece.isDisabled,
              !piece.isInteractive,
              !piece.isLiveControlFrame,
              (piece.kind == .singleRow || piece.kind == .richRow || piece.kind == .voucherTicket || piece.kind == .bankCard),
              let page = pages.first(where: { $0.id == pageId }) else {
            return nil
        }
        let halfW = piece.width / 2.0 + 4.0
        let halfH = piece.height / 2.0 + 4.0
        return page.pieces.first { candidate in
            candidate.id != piece.id
                && !candidate.isDisabled
                && !candidate.radioGroup.isEmpty
                && abs(candidate.x - piece.x) <= halfW
                && abs(candidate.y - piece.y) <= halfH
        }
    }

    func resolvedPieceForPreview(_ piece: CanvasPiece, onPageId pageId: String = "") -> CanvasPiece {
        var p = piece

        let isAlt: Bool = {
            if !piece.radioGroup.isEmpty {
                let key = "\(pageId)::\(piece.radioGroup)"
                guard let selId = previewRadioSelected[key] else { return false }
                return piece.isDefaultSelected ? (selId != piece.id) : (selId == piece.id)
            }
            return previewAltStateIds.contains(piece.id)
        }()

        if isAlt {
            switch piece.pieceType {
            case .frame:
                if p.kind == .switchToggle {
                    p.isToggledOn.toggle()
                } else if !p.radioGroup.isEmpty {
                    if p.customBorder == .bold {
                        p.customBorder = .thin
                    } else if !p.accentOn {
                        p.customBorder = .bold
                    } else {
                        p.accentOn.toggle()
                    }
                } else {
                    p.accentOn.toggle()
                }
            case .icon:
                if !p.altSymbol.isEmpty { p.iconSymbol = p.altSymbol }
                if let at = p.altTone { p.semanticTone = at }
            case .badge:
                if !p.altText.isEmpty {
                    p.badgeText = p.altText
                    p.fxBadge?.text = p.altText
                }
                if !p.altSymbol.isEmpty {
                    p.iconSymbol = p.altSymbol
                    p.fxBadge?.icon = p.altSymbol
                }
                if let aStyle = p.altStyle { p.badgeStyle = aStyle }
                if let at = p.altTone { p.semanticTone = at }
            }
        }

        if let dyn = previewDynamicText[piece.id], !dyn.isEmpty {
            p.badgeText = dyn
            p.fxBadge?.text = dyn
        }

        return p
    }

    func currentPinCount(pageId: String, pieceId: String) -> Int {
        if let pCount = previewPagePinCount[pageId] { return pCount }
        return previewPinCount[pieceId] ?? 0
    }

    func handleNumPadKey(_ key: String, onPageId pageId: String, sourcePiece: CanvasPiece) {
        let cur = previewPagePinCount[pageId] ?? 0
        var next = cur
        if key == "del" {
            StudioHaptics.soft()
            next = max(0, cur - 1)
        } else if key == "faceid" {
            StudioHaptics.success()
            next = 6
        } else {
            StudioHaptics.light()
            next = min(6, cur + 1)
        }
        withAnimation(.spring(response: 0.20, dampingFraction: 0.68)) {
            previewPagePinCount[pageId] = next
        }
        if next >= 6 && sourcePiece.tapAction != .none {
            if key != "faceid" { StudioHaptics.success() }
            let captured = sourcePiece
            let pid = pageId
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) { [weak self] in
                guard let self = self, self.isPreviewMode else { return }
                self.previewPagePinCount[pid] = 0
                self.handlePreviewTap(captured, onPageId: pid)
            }
        }
    }

    func handlePreviewTap(_ piece: CanvasPiece, onPageId pageId: String = "") {
        guard !piece.isDisabled else { return }
        dismissKeyboard()

        var didRadioOrSync = false

        // 1. Single-Select Radio Group Engine
        if !piece.radioGroup.isEmpty {
            let key = "\(pageId)::\(piece.radioGroup)"
            StudioHaptics.selection()
            withAnimation(.spring(response: 0.22, dampingFraction: 0.78)) {
                previewRadioSelected[key] = piece.id
            }
            didRadioOrSync = true
        }

        // 2. Live Dynamic Target Text Sync (Amounts, Prices, Selected Options)
        if !piece.targetPieceId.isEmpty && !piece.syncText.isEmpty {
            withAnimation(.easeInOut(duration: 0.16)) {
                previewDynamicText[piece.targetPieceId] = piece.syncText
            }
            didRadioOrSync = true
        }

        let effAction: StudioTapActionType = {
            if piece.tapAction != .none { return piece.tapAction }
            if piece.pieceType == .frame && piece.kind == .switchToggle { return .toggleState }
            return .none
        }()

        if !piece.radioGroup.isEmpty && effAction == .toggleState {
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
            return
        }

        guard effAction != .none else {
            if didRadioOrSync && !piece.actionToast.isEmpty { showToast(piece.actionToast) }
            return
        }

        switch effAction {
        case .none:
            break

        case .toggleState:
            StudioHaptics.selection()
            withAnimation(.spring(response: 0.22, dampingFraction: 0.74)) {
                if previewAltStateIds.contains(piece.id) {
                    previewAltStateIds.remove(piece.id)
                } else {
                    previewAltStateIds.insert(piece.id)
                }
                if !piece.targetPieceId.isEmpty && piece.syncText.isEmpty {
                    if previewAltStateIds.contains(piece.targetPieceId) {
                        previewAltStateIds.remove(piece.targetPieceId)
                    } else {
                        previewAltStateIds.insert(piece.targetPieceId)
                    }
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }

        case .navigatePage:
            guard let dest = pages.first(where: { $0.id == piece.targetPageId }) else {
                if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
                return
            }
            if dest.kind == .sheet {
                StudioHaptics.medium()
                withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                    if previewSheetStack.last != dest.id {
                        previewSheetStack.append(dest.id)
                    }
                }
            } else {
                let isDockTab = (piece.pinMode == .bottom && (piece.pieceType == .icon || piece.badgeStyle == .plainText))
                if isDockTab {
                    StudioHaptics.selection()
                    previewNavDirection = .tab
                    withAnimation(.easeInOut(duration: 0.14)) {
                        previewSheetStack = []
                        previewNavStack = []
                        previewPageId = dest.id
                    }
                } else {
                    StudioHaptics.light()
                    previewNavDirection = .push
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                        previewSheetStack = []
                        if previewPageId != dest.id {
                            previewNavStack.append(previewPageId)
                            previewPageId = dest.id
                        }
                    }
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }

        case .openSheet:
            guard let dest = pages.first(where: { $0.id == piece.targetPageId }) else {
                if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
                return
            }
            StudioHaptics.medium()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                if previewSheetStack.last != dest.id {
                    previewSheetStack.append(dest.id)
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }

        case .openAlert:
            StudioHaptics.medium()
            let t = piece.altText.isEmpty ? "Xác nhận thao tác?" : piece.altText
            let msg = piece.actionToast.isEmpty ? "Bạn có chắc chắn muốn thực hiện hành động này không?" : piece.actionToast
            let cta = piece.syncText.isEmpty ? "Xác nhận" : piece.syncText
            withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                previewAlert = StudioAlertPayload(
                    title: t,
                    message: msg,
                    confirmLabel: cta,
                    cancelLabel: "Hủy",
                    targetPageId: piece.targetPageId,
                    confirmToast: "Đã xác nhận ✓",
                    isError: false,
                    iconSymbol: "exclamationmark.circle.fill"
                )
            }

        case .showErrorAlert:
            StudioHaptics.error()
            let t = piece.altText.isEmpty ? "Không thể thực hiện giao dịch" : piece.altText
            let msg = piece.actionToast.isEmpty ? "Số dư khả dụng không đủ hoặc thông tin chưa hợp lệ. Vui lòng kiểm tra lại." : piece.actionToast
            let cta = piece.syncText.isEmpty ? "Thử lại" : piece.syncText
            let sym = piece.altSymbol.isEmpty ? "exclamationmark.octagon.fill" : piece.altSymbol
            withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) {
                previewAlert = StudioAlertPayload(
                    title: t,
                    message: msg,
                    confirmLabel: cta,
                    cancelLabel: "Đóng",
                    targetPageId: piece.targetPageId,
                    confirmToast: "",
                    isError: true,
                    iconSymbol: sym
                )
            }

        case .showPushBanner:
            let t = piece.altText.isEmpty ? theme.name : piece.altText
            let msg = piece.actionToast.isEmpty ? "Bạn vừa nhận được thông báo mới" : piece.actionToast
            let sym = piece.altSymbol.isEmpty ? (piece.iconSymbol.isEmpty ? "bell.and.waves.left.and.right.fill" : piece.iconSymbol) : piece.altSymbol
            let tn = piece.altTone ?? piece.semanticTone
            showPushBanner(title: t, message: msg, icon: sym, tone: tn, targetPageId: piece.targetPageId)

        case .triggerShakeError:
            let tid = piece.targetPieceId.isEmpty ? piece.id : piece.targetPieceId
            let msg = piece.actionToast.isEmpty ? "Thông tin chưa hợp lệ · Vui lòng thử lại" : piece.actionToast
            triggerShake(targetId: tid, pageId: pageId, errorToast: msg)

        case .showLoadingThen:
            loadingTask?.cancel()
            StudioHaptics.medium()
            let loadTitle = piece.altText.isEmpty ? "Đang xử lý..." : piece.altText
            let targetPg = piece.targetPageId
            let doneToast = piece.actionToast
            withAnimation(.easeOut(duration: 0.16)) {
                previewLoading = StudioLoadingOverlayPayload(title: loadTitle)
            }
            loadingTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 850_000_000)
                guard !Task.isCancelled, self.isPreviewMode else { return }
                withAnimation(.easeOut(duration: 0.16)) {
                    self.previewLoading = nil
                }
                StudioHaptics.success()
                if !targetPg.isEmpty, let dest = self.pages.first(where: { $0.id == targetPg }) {
                    if dest.kind == .sheet {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                            if self.previewSheetStack.last != dest.id {
                                self.previewSheetStack.append(dest.id)
                            }
                        }
                    } else {
                        self.previewNavDirection = .push
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                            self.previewSheetStack = []
                            if self.previewPageId != dest.id {
                                self.previewNavStack.append(self.previewPageId)
                                self.previewPageId = dest.id
                            }
                        }
                    }
                }
                if !doneToast.isEmpty {
                    self.showToast(doneToast)
                }
            }

        case .toggleVisibility:
            StudioHaptics.selection()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) {
                if !piece.targetPieceId.isEmpty {
                    let targets = piece.targetPieceId
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                    for tid in targets {
                        if previewToggledVisibilityIds.contains(tid) {
                            previewToggledVisibilityIds.remove(tid)
                        } else {
                            previewToggledVisibilityIds.insert(tid)
                        }
                    }
                }
                if !piece.altSymbol.isEmpty || !piece.altText.isEmpty || piece.altTone != nil {
                    if previewAltStateIds.contains(piece.id) {
                        previewAltStateIds.remove(piece.id)
                    } else {
                        previewAltStateIds.insert(piece.id)
                    }
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }

        case .goBack:
            StudioHaptics.light()
            if !previewSheetStack.isEmpty {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                    _ = previewSheetStack.popLast()
                }
            } else if let prev = previewNavStack.popLast() {
                previewNavDirection = .pop
                withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                    previewPageId = prev
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }

        case .showToast:
            StudioHaptics.light()
            showToast(piece.actionToast.isEmpty ? "Đã thực hiện ✓" : piece.actionToast)
        }
    }

    // MARK: - Page & Sheet CRUD (Edit Mode)

    @discardableResult
    func addPage(name: String? = nil, kind: StudioPageKind = .screen, switchToIt: Bool = true) -> StudioPage {
        StudioHaptics.medium()
        let countOfKind = pages.filter { $0.kind == kind }.count + 1
        let defaultName = kind == .screen ? "Trang \(countOfKind)" : "Bảng \(countOfKind)"
        let pg = StudioPage(name: (name?.isEmpty == false ? name! : defaultName), kind: kind, sheetHeight: 360, pieces: [])
        pages.append(pg)
        if switchToIt {
            currentPageId = pg.id
            selectedId = nil
        }
        save()
        showToast("+ \(pg.name)")
        return pg
    }

    func switchEditPage(_ id: String) {
        guard pages.contains(where: { $0.id == id }) else { return }
        StudioHaptics.selection()
        currentPageId = id
        selectedId = nil
        save()
    }

    func renamePage(_ id: String, name: String) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        pages[idx].name = cleaned
        save()
    }

    func updateSheetHeight(_ id: String, height: Double) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        pages[idx].sheetHeight = max(220, min(560, height))
        save()
    }

    func duplicatePage(_ id: String) {
        guard let orig = pages.first(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        var copy = orig
        copy.id = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.name = "\(orig.name) (2)"
        copy.pieces = orig.pieces.map { p in
            var np = p
            np.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
            return np
        }
        pages.append(copy)
        currentPageId = copy.id
        selectedId = nil
        save()
        showToast("Đã nhân đôi \(orig.name)")
    }

    func deletePage(_ id: String) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        if pages[idx].kind == .screen && screenPages.count <= 1 {
            showToast("Cần giữ lại ít nhất 1 trang chính")
            return
        }
        StudioHaptics.light()
        pages.remove(at: idx)
        if currentPageId == id {
            currentPageId = pages.first?.id ?? "pg_main"
            selectedId = nil
        }
        save()
        showToast("Đã xóa trang")
    }

    // MARK: - Theme & Global Style

    func selectTheme(_ pack: StudioThemePack) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.2)) {
            themeId = pack.id
            globalRadius = pack.defaultRadius
            globalBorder = pack.defaultBorder
            globalSurface = pack.defaultSurface
        }
        save()
        showToast("Phong cách: \(pack.name)")
    }

    func setGlobalRadius(_ val: Double) {
        globalRadius = val
        save()
    }

    func setGlobalBorder(_ style: StudioBorderStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.16)) { globalBorder = style }
        save()
    }

    func setGlobalSurface(_ style: StudioSurfaceStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.16)) { globalSurface = style }
        save()
    }

    // MARK: - Piece Spawning & Manipulation (Current Page)

    private func nextZ(for cat: PieceCategory) -> Int {
        switch cat {
        case .large:
            let maxL = pieces.filter { $0.pieceType == .frame && $0.kind.category == .large }.map(\.zIndex).max() ?? 10
            return min(90, maxL + 1)
        case .medium:
            let maxM = pieces.filter { $0.pieceType == .frame && $0.kind.category != .small }.map(\.zIndex).max() ?? 100
            return max(100, min(190, maxM + 1))
        case .small:
            let maxAll = pieces.map(\.zIndex).max() ?? 200
            return max(200, maxAll + 1)
        }
    }

    func addPiece(_ kind: StudioPieceKind) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let sz = kind.defaultSize
        let w = min(Double(sz.width), cw - 28)
        let h = min(Double(sz.height), ch - 32)

        let step = Double(pieces.count % 6) * 14.0
        let cx = min(cw - w / 2 - 10, max(w / 2 + 10, cw / 2 + (kind.category == .small ? step - 28 : 0)))
        let cy = min(ch - h / 2 - 20, max(h / 2 + 16, ch * 0.36 + step))

        let defMotion: StudioMotionEffect = {
            switch kind {
            case .pulseDot:                   return .pulse
            case .progressThin, .progressCard: return .progressRun
            default:                          return .none
            }
        }()

        let p = CanvasPiece(
            kind: kind,
            x: cx,
            y: cy,
            width: w,
            height: h,
            zIndex: nextZ(for: kind.category),
            accentOn: kind.defaultAccent,
            motionEffect: defMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let step = Double(pieces.count % 7) * 14.0
        let cx = min(cw - 32, max(32, cw / 2 + step - 42))
        let cy = min(ch - 32, max(32, ch * 0.38 + step - 20))
        let maxZ = pieces.map(\.zIndex).max() ?? 300

        let p = CanvasPiece(
            pieceType: .icon,
            kind: .iconBoxSmall,
            x: cx,
            y: cy,
            width: 32,
            height: 32,
            zIndex: max(300, maxZ + 1),
            iconSymbol: preset.symbol,
            semanticTone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Icon: \(preset.title)")
    }

    func addBadge(_ preset: StudioBadgePreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let step = Double(pieces.count % 7) * 14.0

        let estW: Double
        let estH: Double
        switch preset.style {
        case .counterDot:
            estW = preset.text.count <= 1 ? 20.0 : (preset.text.count == 2 ? 28.0 : 36.0)
            estH = 20.0
        case .starRating:
            estW = 112.0
            estH = 26.0
        case .countdown:
            estW = 92.0
            estH = 26.0
        case .strikePrice:
            estW = max(62.0, Double(preset.text.count) * 8.2 + 12.0)
            estH = 22.0
        default:
            estW = max(56.0, min(190.0, Double(preset.text.count) * 8.4 + (preset.style == .iconPill || preset.style == .dotPill ? 40.0 : 26.0)))
            estH = 28.0
        }

        let cx = min(cw - estW / 2 - 12, max(estW / 2 + 12, cw / 2 + step - 36))
        let cy = min(ch - 32, max(32, ch * 0.38 + step - 10))
        let maxZ = pieces.map(\.zIndex).max() ?? 320

        let p = CanvasPiece(
            pieceType: .badge,
            kind: .pillSingle,
            x: cx,
            y: cy,
            width: estW,
            height: estH,
            zIndex: max(320, maxZ + 1),
            iconSymbol: preset.symbol,
            badgeText: preset.text,
            badgeStyle: preset.style,
            semanticTone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn: \(preset.text)")
    }

    func addFxBadge(_ spec: ZeroBadgeSpec) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let step = Double(pieces.count % 7) * 14.0

        let estW: Double
        let estH: Double
        if spec.shape == .iconOnly {
            estW = 34.0
            estH = 34.0
        } else {
            let extra = spec.icon.isEmpty ? 30.0 : 48.0
            estW = max(64.0, min(240.0, Double(spec.text.count) * 8.6 + extra))
            estH = 28.0
        }

        let cx = min(cw - estW / 2 - 12, max(estW / 2 + 12, cw / 2 + step - 36))
        let cy = min(ch - 32, max(32, ch * 0.38 + step - 10))
        let maxZ = pieces.map(\.zIndex).max() ?? 340

        let p = CanvasPiece(
            pieceType: .badge,
            kind: .pillSingle,
            x: cx,
            y: cy,
            width: estW,
            height: estH,
            zIndex: max(340, maxZ + 1),
            iconSymbol: spec.icon,
            badgeText: spec.text.isEmpty ? spec.name : spec.text,
            badgeStyle: .solidPill,
            semanticTone: .accent,
            fxBadge: spec
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn động: \(spec.text.isEmpty ? spec.name : spec.text)")
    }

    func saveCustomBadge(_ spec: ZeroBadgeSpec) {
        StudioHaptics.success()
        var saved = spec
        if saved.id.isEmpty {
            saved.id = "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        }
        customBadges.removeAll { $0.id == saved.id }
        customBadges.insert(saved, at: 0)
        persistCustomBadges()
        showToast("✓ Đã lưu nhãn: \(saved.text.isEmpty ? saved.name : saved.text)")
    }

    func deleteCustomBadge(_ id: String) {
        StudioHaptics.light()
        customBadges.removeAll { $0.id == id }
        persistCustomBadges()
        showToast("Đã xóa nhãn tự tạo")
    }

    private func persistCustomBadges() {
        if let data = try? JSONEncoder().encode(customBadges) {
            UserDefaults.standard.set(data, forKey: customBadgesKey)
        }
    }

    private func loadCustomBadges() {
        if let data = UserDefaults.standard.data(forKey: customBadgesKey),
           let decoded = try? JSONDecoder().decode([ZeroBadgeSpec].self, from: data) {
            customBadges = decoded
        }
    }

    func addSeparateSet(_ set: StudioSeparateSet) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let fullW = cw - 32
        let left = 16.0
        let baseY = min(ch - 140, max(90, ch * 0.32 + Double((pieces.count % 3) * 20)))
        let gap = 10.0
        var z = nextZ(for: .medium)

        func push(_ kind: StudioPieceKind, x: Double, y: Double, w: Double, h: Double, accent: Bool = false) {
            z += 1
            pieces.append(CanvasPiece(kind: kind, x: x, y: y, width: w, height: h, zIndex: z, accentOn: accent))
        }

        switch set {
        case .grid2x2:
            let tw = (fullW - gap) / 2
            let th = 104.0
            push(.bentoSquare, x: left + tw / 2, y: baseY, w: tw, h: th)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: th)
            push(.bentoSquare, x: left + tw / 2, y: baseY + th + gap, w: tw, h: th)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY + th + gap, w: tw, h: th)
        case .pair1x2:
            let tw = (fullW - gap) / 2
            push(.bentoSquare, x: left + tw / 2, y: baseY, w: tw, h: 106)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: 106)
        case .cols1x3:
            let tw = (fullW - gap * 2) / 3
            for i in 0..<3 {
                push(.kpiThirdTile, x: left + Double(i) * (tw + gap) + tw / 2, y: baseY, w: tw, h: 82)
            }
        case .shortcuts1x4:
            let tw = (fullW - gap * 3) / 4
            for i in 0..<4 {
                push(.shortcutTile, x: left + Double(i) * (tw + gap) + tw / 2, y: baseY, w: tw, h: tw)
            }
        case .bentoAsym:
            let tw = (fullW - gap) / 2
            let smallH = 82.0
            let bigH = smallH * 2 + gap
            push(.bentoTall, x: left + tw / 2, y: baseY + bigH / 2 - smallH / 2, w: tw, h: bigH)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: smallH)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY + smallH + gap, w: tw, h: smallH)
        case .dualButtons:
            let w1 = (fullW - gap) * 0.64
            let w2 = (fullW - gap) * 0.36
            push(.miniBtnPrimary, x: left + w1 / 2, y: baseY, w: w1, h: 46, accent: true)
            push(.miniBtnSub, x: left + w1 + gap + w2 / 2, y: baseY, w: w2, h: 46)
        }

        selectedId = pieces.last?.id
        save()
        showToast("+ \(set.title)")
    }

    func applyAppBlueprint(for pack: StudioThemePack, openPreviewImmediately: Bool = true) {
        StudioHaptics.medium()
        let builtPages = AppTemplateBuilder.buildApp(for: pack, canvasSize: canvasSize)
        guard !builtPages.isEmpty else { return }

        withAnimation(.easeInOut(duration: 0.2)) {
            themeId = pack.id
            globalRadius = pack.defaultRadius
            globalBorder = pack.defaultBorder
            globalSurface = pack.defaultSurface
            pages = builtPages
            currentPageId = builtPages[0].id
            selectedId = nil
        }
        save()

        let scrCount = builtPages.filter { $0.kind == .screen }.count
        let shtCount = builtPages.filter { $0.kind == .sheet }.count
        if openPreviewImmediately {
            enterPreview()
            showToast("App \(pack.name) (\(scrCount) trang · \(shtCount) bảng)")
        } else {
            showToast("Đã dựng \(pack.name) (\(scrCount) trang · \(shtCount) bảng)")
        }
    }

    func commitPosition(id: String, dx: Double, dy: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        let hw = pieces[idx].width / 2
        let hh = pieces[idx].height / 2
        pieces[idx].x = max(hw, min(cw - hw, pieces[idx].x + dx))
        pieces[idx].y = max(hh, min(ch - hh, pieces[idx].y + dy))
        save()
    }

    func updatePiece(_ id: String, mutate: (inout CanvasPiece) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        mutate(&pieces[idx])
        save()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(cw - 8, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(ch - 16, height))
        save()
    }

    func bringToFront(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let maxZ = pieces.map(\.zIndex).max() ?? 200
        pieces[idx].zIndex = maxZ + 1
        save()
        showToast("Đã đưa lên trên")
    }

    func sendToBack(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let minZ = pieces.map(\.zIndex).min() ?? 10
        pieces[idx].zIndex = minZ - 1
        save()
        showToast("Đã đưa xuống dưới")
    }

    func duplicate(_ id: String) {
        guard let orig = pieces.first(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(560, max(Double(canvasSize.height), currentPage.contentHeight))
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(cw - copy.width / 2 - 6, orig.x + 16)
        copy.y = min(ch - copy.height / 2 - 16, orig.y + 16)
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        pieces.remove(at: idx)
        if selectedId == id { selectedId = nil }
        save()
    }

    func clearCurrentPage() {
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        save()
        showToast("Đã xóa sạch trang này")
    }

    func clearAllPages() {
        StudioHaptics.medium()
        pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
        currentPageId = "pg_main"
        selectedId = nil
        save()
        showToast("Đã làm trống toàn bộ dự án")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) { toastText = nil }
            }
        }
    }

    private func save() {
        let snap = MultiPageWorkspaceSnapshot(
            themeId: themeId,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface,
            currentPageId: currentPageId,
            pages: pages
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let snap = try? JSONDecoder().decode(MultiPageWorkspaceSnapshot.self, from: data),
           !snap.pages.isEmpty {
            themeId = snap.themeId
            globalRadius = snap.globalRadius
            globalBorder = snap.globalBorder
            globalSurface = snap.globalSurface
            pages = snap.pages
            currentPageId = snap.currentPageId
            return
        }
        if let data = UserDefaults.standard.data(forKey: legacyKey),
           let old = try? JSONDecoder().decode(PureWorkspaceSnapshot.self, from: data) {
            themeId = old.themeId
            globalRadius = old.globalRadius
            globalBorder = old.globalBorder
            globalSurface = old.globalSurface
            pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: old.pieces)]
            currentPageId = "pg_main"
        }
    }
}
