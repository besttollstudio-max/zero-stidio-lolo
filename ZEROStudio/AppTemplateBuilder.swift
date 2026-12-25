import SwiftUI

// MARK: - Complete End-to-End Interactive Multi-Page App Builder (Covers ALL 100 Famous Styles!)

private final class PageCraft {
    let id: String
    let name: String
    let kind: StudioPageKind
    let sheetHeight: Double
    let contentHeight: Double
    let builtHeight: Double
    let topBleed: Bool
    let topOverscroll: Bool
    let bottomBleed: Bool
    var pieces: [CanvasPiece] = []
    private var zFrame = 10
    private var zTop = 300

    init(
        id: String,
        name: String,
        kind: StudioPageKind = .screen,
        sheetHeight: Double = 360,
        contentHeight: Double = 0,
        builtHeight: Double = 0,
        topBleed: Bool = false,
        topOverscroll: Bool = false,
        bottomBleed: Bool = false
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.sheetHeight = sheetHeight
        self.contentHeight = contentHeight
        self.builtHeight = builtHeight
        self.topBleed = topBleed
        self.topOverscroll = topOverscroll
        self.bottomBleed = bottomBleed
    }

    @discardableResult
    func frame(
        _ kind: StudioPieceKind,
        id: String? = nil,
        x: Double, y: Double, w: Double, h: Double,
        accent: Bool = false,
        toggled: Bool = true,
        radius: Double? = nil,
        border: StudioBorderStyle? = nil,
        surface: StudioSurfaceStyle? = nil,
        tap: StudioTapActionType = .none,
        targetPage: String = "",
        targetPiece: String = "",
        toast: String = "",
        hidden: Bool = false,
        motion: StudioMotionEffect = .none,
        pin: StudioPinMode = .none,
        hScroll: String = "",
        placeholder: String = ""
    ) -> String {
        zFrame += 1
        let pid = id ?? "f_\(self.id)_\(zFrame)"
        pieces.append(CanvasPiece(
            id: pid, pieceType: .frame, kind: kind,
            x: x, y: y, width: w, height: h, zIndex: zFrame,
            customRadius: radius, customBorder: border, customSurface: surface,
            accentOn: accent, isToggledOn: toggled,
            badgeText: placeholder,
            tapAction: tap, targetPageId: targetPage, targetPieceId: targetPiece,
            actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll
        ))
        return pid
    }

    @discardableResult
    func icon(
        _ symbol: String,
        id: String? = nil,
        x: Double, y: Double, size: Double = 24,
        tone: StudioSemanticTone = .accent,
        tap: StudioTapActionType = .none,
        targetPage: String = "",
        targetPiece: String = "",
        altSymbol: String = "",
        altTone: StudioSemanticTone? = nil,
        toast: String = "",
        hidden: Bool = false,
        motion: StudioMotionEffect = .none,
        pin: StudioPinMode = .none,
        hScroll: String = ""
    ) -> String {
        zTop += 1
        let pid = id ?? "i_\(self.id)_\(zTop)"
        pieces.append(CanvasPiece(
            id: pid, pieceType: .icon, kind: .iconBoxSmall,
            x: x, y: y, width: size, height: size, zIndex: zTop,
            iconSymbol: symbol, semanticTone: tone,
            tapAction: tap, targetPageId: targetPage, targetPieceId: targetPiece,
            altSymbol: altSymbol, altTone: altTone, actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll
        ))
        return pid
    }

    @discardableResult
    func badge(
        _ text: String,
        id: String? = nil,
        x: Double, y: Double, w: Double, h: Double = 26,
        style: StudioBadgeStyle = .softPill,
        tone: StudioSemanticTone = .accent,
        symbol: String = "",
        tap: StudioTapActionType = .none,
        targetPage: String = "",
        targetPiece: String = "",
        altText: String = "",
        altTone: StudioSemanticTone? = nil,
        toast: String = "",
        hidden: Bool = false,
        motion: StudioMotionEffect = .none,
        pin: StudioPinMode = .none,
        hScroll: String = ""
    ) -> String {
        zTop += 1
        let pid = id ?? "b_\(self.id)_\(zTop)"
        pieces.append(CanvasPiece(
            id: pid, pieceType: .badge, kind: .pillSingle,
            x: x, y: y, width: w, height: h, zIndex: zTop,
            iconSymbol: symbol, badgeText: text, badgeStyle: style, semanticTone: tone,
            tapAction: tap, targetPageId: targetPage, targetPieceId: targetPiece,
            altText: altText, altTone: altTone, actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll
        ))
        return pid
    }

    func build() -> StudioPage {
        StudioPage(
            id: id, name: name, kind: kind,
            sheetHeight: sheetHeight, contentHeight: contentHeight,
            builtHeight: builtHeight, topSafeAreaAccent: topBleed,
            topOverscrollAccent: topOverscroll,
            bottomSafeAreaSurface: bottomBleed, pieces: pieces
        )
    }
}

enum AppTemplateBuilder {
    static func buildApp(for theme: StudioThemePack, canvasSize: CGSize) -> [StudioPage] {
        let cw = max(340.0, Double(canvasSize.width))
        let ch = max(620.0, Double(canvasSize.height))

        switch theme.id {
        // === ĐỢT 1 (v2.6): 4 APP ĐẦU CHUẨN 1-1 · KHÔNG SỐ GIẢ · ĐỒNG BỘ 100% 3 KHO ===
        case "service_pro":
            return buildServiceProApp(theme: theme, cw: cw, ch: ch)

        case "momo_pink":
            return buildMoMoApp(theme: theme, cw: cw, ch: ch)

        case "super_green":
            return buildGrabApp(theme: theme, cw: cw, ch: ch)

        case "ecom_orange":
            return buildShopeeApp(theme: theme, cw: cw, ch: ch)

        case "tiktok_live":
            return buildTikTokApp(theme: theme, cw: cw, ch: ch)

        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db",
             "hacker", "linear", "crimson", "nord", "dracula", "minimal", "amoled", "titanium", "monochrome":
            return buildAdminDeployApp(theme: theme, cw: cw, ch: ch)

        case "zalopay_blue", "vnpay_qr", "bank_vip", "techcombank",
             "mb_royal", "tpbank_purple", "vcb_emerald", "stripe_clean", "cashapp_neon", "wise_lime", "black_card":
            return buildWalletBankApp(theme: theme, cw: cw, ch: ch)

        case "lazada_blue", "tiki_sky", "be_yellow":
            return buildServiceShopApp(theme: theme, cw: cw, ch: ch)

        case "binance_gold", "okx_black", "bybit_amber", "coinbase_blue", "metamask_fox",
             "phantom_sol", "tradingview", "bloomberg_pro", "robinhood_neo", "trust_wallet", "tonkeeper":
            return buildCryptoTradeApp(theme: theme, cw: cw, ch: ch)

        case "telegram_night", "discord_dark", "zalo_clean", "whatsapp_dark":
            return buildChatApp(theme: theme, cw: cw, ch: ch)

        case "instagram_rose", "threads_x", "facebook_blue", "pinterest_red", "reddit_orange":
            return buildSocialFeedApp(theme: theme, cw: cw, ch: ch)

        case "spotify_dark", "apple_music", "netflix_cine", "youtube_dark", "twitch_purple":
            return buildMediaStreamApp(theme: theme, cw: cw, ch: ch)

        case "esports_rgb", "razer_toxic", "rog_crimson", "playstation", "xbox_green", "nintendo_red", "synthwave", "gameboy_8bit":
            return buildGamingHubApp(theme: theme, cw: cw, ch: ch)

        default:
            return buildLifestyleBentoApp(theme: theme, cw: cw, ch: ch)
        }
    }

    // Shared 4-Tab Interactive Bottom Dock Helper (Works on Every Screen!)
    private static func addNavDock(
        to p: PageCraft,
        cw: Double, ch: Double,
        activeIndex: Int,
        tabs: [(symbol: String, pageId: String)]
    ) {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockY = ch - 46.0
        p.frame(.singleRow, x: midX, y: dockY, w: fullW, h: 54, radius: 18)
        let step = fullW / Double(max(1, tabs.count))
        for (idx, t) in tabs.enumerated() {
            let tx = pad + step * (Double(idx) + 0.5)
            p.icon(
                t.symbol, x: tx, y: dockY, size: 24,
                tone: idx == activeIndex ? .accent : .neutral,
                tap: idx == activeIndex ? .none : .navigatePage,
                targetPage: t.pageId
            )
        }
    }


    // =========================================================================
    // A. DỊCH VỤ PRO (SMM / BUFF MXH) — 5 MÀN HÌNH + 2 BẢNG TRƯỢT (CHUẨN 1-1 · KHÔNG SỐ GIẢ)
    // =========================================================================
    private static func buildServiceProApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [
            ("house.fill", "sv_home"),
            ("plus.circle.fill", "sv_order"),
            ("list.bullet.rectangle.fill", "sv_history"),
            ("person.fill", "sv_account")
        ]

        // --- PAGE 1: TRANG CHỦ DỊCH VỤ PRO ---
        let pHome = PageCraft(id: "sv_home", name: "Trang Chủ")
        pHome.frame(.headerBar, x: midX, y: 46, w: fullW, h: 52, accent: false, radius: 16)
        pHome.icon("circle.fill", x: pad + 18, y: 46, size: 10, tone: .green, motion: .pulse)
        pHome.badge("Dịch Vụ Pro", x: pad + 82, y: 46, w: 112, h: 22, style: .plainText, tone: .neutral)
        pHome.badge("Online", x: pad + 172, y: 46, w: 68, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pHome.icon("headphones", x: cw - pad - 54, y: 46, size: 20, tone: .cyan, tap: .showToast, toast: "Hỗ trợ trực tuyến")
        pHome.icon("bell.badge.fill", x: cw - pad - 20, y: 46, size: 20, tone: .red, tap: .showToast, toast: "Thông báo hệ thống")

        // Thẻ Ví & Hạng Thành Viên
        pHome.frame(.heroCard, x: midX, y: 156, w: fullW, h: 142)
        pHome.badge("Số dư", x: pad + 48, y: 112, w: 72, h: 22, style: .plainText, tone: .neutral)
        pHome.icon("eye.fill", x: pad + 96, y: 112, size: 18, tone: .neutral, tap: .toggleState, altSymbol: "eye.slash.fill", altTone: .neutral)
        pHome.badge("VIP", x: cw - pad - 38, y: 112, w: 50, h: 22, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "sv_account")
        pHome.frame(.sunkenPanel, x: midX, y: 154, w: fullW - 28, h: 36, radius: 10)
        pHome.badge("Auto", x: pad + 56, y: 154, w: 70, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pHome.badge("Đã xác thực", x: cw - pad - 76, y: 154, w: 110, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill")
        pHome.badge("Nạp tiền", x: pad + 72, y: 200, w: 112, h: 32, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_topup")
        pHome.badge("Tạo đơn", x: cw - pad - 72, y: 200, w: 112, h: 32, style: .solidPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_order")

        // 4 Lối Tắt Nền Tảng MXH (Icon rời + Ô rời)
        let gap = 10.0
        let sw = (fullW - gap * 3) / 4.0
        let sy = 272.0
        let plats: [(String, StudioSemanticTone)] = [
            ("hand.thumbsup.fill", .accent),
            ("paperplane.fill", .cyan),
            ("heart.fill", .red),
            ("play.circle.fill", .amber)
        ]
        for (i, pl) in plats.enumerated() {
            let sx = pad + Double(i) * (sw + gap) + sw / 2
            pHome.frame(.shortcutTile, x: sx, y: sy, w: sw, h: 66, tap: .navigatePage, targetPage: "sv_order")
            pHome.icon(pl.0, x: sx, y: sy, size: 24, tone: pl.1, tap: .navigatePage, targetPage: "sv_order")
        }

        // Lưới 2×2 Dịch Vụ Chính
        let bw = (fullW - gap) / 2.0
        let bh = 96.0
        let by1 = 370.0
        let by2 = by1 + bh + gap
        let cards: [(String, String, StudioSemanticTone, String)] = [
            ("Nhanh", "bolt.fill", .amber, "sv_order"),
            ("Bảo hành", "shield.fill", .green, "sv_order"),
            ("Đơn hàng", "list.bullet.rectangle.fill", .cyan, "sv_history"),
            ("Nạp tiền", "qrcode.viewfinder", .accent, "sv_topup")
        ]
        let coords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
        for i in 0..<4 {
            pHome.frame(.bentoSquare, x: coords[i].0, y: coords[i].1, w: bw, h: bh, tap: .navigatePage, targetPage: cards[i].3)
            pHome.icon(cards[i].1, x: coords[i].0 - bw / 2 + 26, y: coords[i].1 - 18, size: 22, tone: cards[i].2, tap: .navigatePage, targetPage: cards[i].3)
            pHome.badge(cards[i].0, x: coords[i].0, y: coords[i].1 + 20, w: bw - 22, h: 24, style: .softPill, tone: cards[i].2, tap: .navigatePage, targetPage: cards[i].3)
        }
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: TẠO ĐƠN DỊCH VỤ ---
        let pOrd = PageCraft(id: "sv_order", name: "Tạo Đơn")
        pOrd.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pOrd.badge("Tạo đơn", x: midX, y: 44, w: 112, h: 24, style: .plainText, tone: .neutral)
        pOrd.icon("server.rack", x: cw - pad - 16, y: 44, size: 20, tone: .accent, tap: .openSheet, targetPage: "sv_sh_server")

        pOrd.frame(.segmentedBar, x: midX, y: 92, w: fullW, h: 40)

        pOrd.badge("Link mục tiêu", x: pad + 58, y: 136, w: 110, h: 20, style: .plainText, tone: .neutral)
        pOrd.frame(.inputField, x: midX, y: 170, w: fullW, h: 44)
        pOrd.icon("link", x: cw - pad - 24, y: 170, size: 18, tone: .cyan, tap: .showToast, toast: "Đã dán link")

        pOrd.frame(.singleRow, x: midX, y: 230, w: fullW, h: 50, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.icon("server.rack", x: pad + 24, y: 230, size: 20, tone: .accent, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.badge("Chọn server", x: pad + 98, y: 230, w: 108, h: 24, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.badge("Nhanh", x: cw - pad - 68, y: 230, w: 62, h: 22, style: .softPill, tone: .cyan, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.icon("chevron.right", x: cw - pad - 18, y: 230, size: 14, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_server")

        pOrd.badge("Số lượng", x: pad + 44, y: 282, w: 80, h: 20, style: .plainText, tone: .neutral)
        pOrd.frame(.stepperBox, x: cw - pad - 56, y: 282, w: 106, h: 32)
        pOrd.frame(.sliderThin, x: midX, y: 320, w: fullW, h: 24)

        pOrd.frame(.singleRow, x: midX, y: 374, w: fullW, h: 48)
        pOrd.icon("shield.fill", x: pad + 24, y: 374, size: 18, tone: .green)
        pOrd.badge("Bảo hành", x: pad + 82, y: 374, w: 84, h: 24, style: .softPill, tone: .green)
        pOrd.frame(.switchToggle, x: cw - pad - 36, y: 374, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pOrd.frame(.primaryBtnWide, x: midX, y: 448, w: fullW, h: 46, accent: true, tap: .navigatePage, targetPage: "sv_history", toast: "Đã gửi đơn lên hệ thống")
        pOrd.badge("Tạo đơn", x: midX, y: 448, w: 120, h: 26, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_history", toast: "Đã gửi đơn lên hệ thống")
        addNavDock(to: pOrd, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        // --- PAGE 3: QUẢN LÝ ĐƠN HÀNG ---
        let pHist = PageCraft(id: "sv_history", name: "Đơn Hàng")
        pHist.badge("Đơn hàng", x: pad + 52, y: 44, w: 96, h: 24, style: .plainText, tone: .neutral)
        pHist.icon("slider.horizontal.3", x: cw - pad - 18, y: 44, size: 20, tone: .neutral, tap: .showToast, toast: "Lọc đơn hàng")

        pHist.badge("Đang chạy", x: pad + 52, y: 88, w: 96, h: 26, style: .dotPill, tone: .cyan, motion: .pulse)
        pHist.badge("Chờ duyệt", x: pad + 150, y: 88, w: 86, h: 26, style: .softPill, tone: .amber)
        pHist.badge("Hoàn thành", x: cw - pad - 54, y: 88, w: 98, h: 26, style: .dotPill, tone: .green)

        // Thẻ Đơn Đang Chạy
        pHist.frame(.heroCard, x: midX, y: 196, w: fullW, h: 144, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.icon("arrow.triangle.2.circlepath", x: pad + 24, y: 152, size: 18, tone: .cyan, motion: .spin)
        pHist.badge("Đang chạy", x: pad + 92, y: 152, w: 96, h: 24, style: .dotPill, tone: .cyan, motion: .pulse)
        pHist.badge("Nhanh", x: cw - pad - 44, y: 152, w: 64, h: 22, style: .softPill, tone: .cyan)
        pHist.frame(.progressThin, x: midX, y: 196, w: fullW - 32, h: 14, motion: .progressRun)
        pHist.badge("Chi tiết", x: pad + 58, y: 238, w: 84, h: 28, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.badge("Tạm dừng", x: cw - pad - 58, y: 238, w: 86, h: 28, style: .softPill, tone: .amber, tap: .toggleState, altText: "Đang chạy", altTone: .cyan)

        // Thẻ Đơn Hoàn Thành
        pHist.frame(.richRow, x: midX, y: 322, w: fullW, h: 74, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.icon("checkmark.seal.fill", x: pad + 30, y: 322, size: 22, tone: .green)
        pHist.badge("Hoàn thành", x: pad + 114, y: 312, w: 102, h: 22, style: .dotPill, tone: .green)
        pHist.badge("Bảo hành", x: pad + 106, y: 336, w: 82, h: 20, style: .softPill, tone: .green)
        pHist.icon("chevron.right", x: cw - pad - 18, y: 322, size: 14, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")

        // Thẻ Đơn Đã Hủy / Hoàn Tiền
        pHist.frame(.richRow, x: midX, y: 408, w: fullW, h: 74, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.icon("xmark.circle.fill", x: pad + 30, y: 408, size: 22, tone: .red)
        pHist.badge("Đã hủy", x: pad + 98, y: 398, w: 74, h: 22, style: .softPill, tone: .red)
        pHist.badge("Hoàn tiền", x: pad + 106, y: 422, w: 84, h: 20, style: .softPill, tone: .cyan)
        pHist.icon("chevron.right", x: cw - pad - 18, y: 408, size: 14, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        addNavDock(to: pHist, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        // --- PAGE 4: NẠP TIỀN TỰ ĐỘNG ---
        let pTop = PageCraft(id: "sv_topup", name: "Nạp Tiền")
        pTop.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pTop.badge("Nạp tiền", x: midX, y: 44, w: 112, h: 24, style: .plainText, tone: .neutral)
        pTop.badge("Auto", x: cw - pad - 38, y: 44, w: 62, h: 22, style: .dotPill, tone: .green, motion: .pulse)

        pTop.frame(.receiptCard, x: midX, y: 200, w: fullW, h: 230)
        pTop.frame(.qrMiniBox, x: midX, y: 158, w: 120, h: 120)
        pTop.badge("Sao chép", x: pad + 78, y: 274, w: 96, h: 28, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã sao chép nội dung")
        pTop.badge("Xác nhận", x: cw - pad - 78, y: 274, w: 96, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_home", toast: "Đang kiểm tra giao dịch")

        pTop.frame(.singleRow, x: midX, y: 364, w: fullW, h: 52)
        pTop.icon("creditcard.fill", x: pad + 26, y: 364, size: 20, tone: .accent)
        pTop.badge("Auto", x: pad + 88, y: 364, w: 68, h: 22, style: .dotPill, tone: .green)
        pTop.badge("Online", x: cw - pad - 48, y: 364, w: 72, h: 22, style: .dotPill, tone: .green)
        addNavDock(to: pTop, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 5: TÀI KHOẢN ---
        let pAcc = PageCraft(id: "sv_account", name: "Tài Khoản")
        pAcc.frame(.avatarLarge, x: midX, y: 92, w: 72, h: 72)
        pAcc.badge("VIP", x: midX - 54, y: 150, w: 54, h: 24, style: .solidPill, tone: .amber)
        pAcc.badge("Đã xác thực", x: midX + 34, y: 150, w: 108, h: 24, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill")

        let accRows: [(String, String, StudioSemanticTone)] = [
            ("Đơn hàng", "list.bullet.rectangle.fill", .cyan),
            ("Nạp tiền", "wallet.pass.fill", .green),
            ("Hỗ trợ", "headphones", .accent)
        ]
        for (i, r) in accRows.enumerated() {
            let ry = 216.0 + Double(i) * 62.0
            pAcc.frame(.singleRow, x: midX, y: ry, w: fullW, h: 52, tap: .navigatePage, targetPage: i == 0 ? "sv_history" : (i == 1 ? "sv_topup" : "sv_home"))
            pAcc.icon(r.1, x: pad + 24, y: ry, size: 20, tone: r.2)
            pAcc.badge(r.0, x: pad + 92, y: ry, w: 100, h: 22, style: .plainText, tone: .neutral)
            pAcc.icon("chevron.right", x: cw - pad - 18, y: ry, size: 14, tone: .neutral)
        }
        pAcc.frame(.singleRow, x: midX, y: 410, w: fullW, h: 50, tap: .openAlert, toast: "Đăng xuất khỏi phiên hiện tại?")
        pAcc.icon("rectangle.portrait.and.arrow.right", x: pad + 24, y: 410, size: 20, tone: .red)
        pAcc.badge("Đã hủy", x: pad + 88, y: 410, w: 74, h: 22, style: .softPill, tone: .red, tap: .openAlert, altText: "Đăng xuất?", toast: "Xác nhận đăng xuất tài khoản")
        addNavDock(to: pAcc, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        // --- SHEET 1: CHỌN SERVER ---
        let shSrv = PageCraft(id: "sv_sh_server", name: "Chọn Server", kind: .sheet, sheetHeight: 330)
        shSrv.badge("Chọn server", x: pad + 66, y: 34, w: 112, h: 24, style: .outlinePill, tone: .accent)
        shSrv.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)

        let srvOpts: [(String, StudioSemanticTone, String)] = [
            ("Nhanh", .cyan, "bolt.fill"),
            ("Bảo hành", .green, "shield.fill"),
            ("VIP", .amber, "crown.fill"),
            ("Bảo trì", .amber, "pause.circle.fill")
        ]
        for (i, s) in srvOpts.enumerated() {
            let sy = 92.0 + Double(i) * 56.0
            shSrv.frame(.singleRow, x: midX, y: sy, w: fullW, h: 46, tap: .goBack, toast: "Đã chọn server")
            shSrv.icon(s.2, x: pad + 24, y: sy, size: 18, tone: s.1)
            shSrv.badge(s.0, x: pad + 92, y: sy, w: 92, h: 24, style: .softPill, tone: s.1, tap: .goBack)
            shSrv.badge(i == 3 ? "Bảo trì" : "Online", x: cw - pad - 48, y: sy, w: 74, h: 22, style: .dotPill, tone: i == 3 ? .amber : .green)
        }

        // --- SHEET 2: CHI TIẾT ĐƠN HÀNG ---
        let shDet = PageCraft(id: "sv_sh_detail", name: "Chi Tiết Đơn", kind: .sheet, sheetHeight: 340)
        shDet.badge("Chi tiết", x: pad + 52, y: 34, w: 86, h: 24, style: .outlinePill, tone: .neutral)
        shDet.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shDet.frame(.receiptCard, x: midX, y: 158, w: fullW, h: 176)
        shDet.badge("Đang chạy", x: pad + 72, y: 102, w: 100, h: 24, style: .dotPill, tone: .cyan, motion: .pulse)
        shDet.badge("Bảo hành", x: cw - pad - 60, y: 102, w: 88, h: 24, style: .softPill, tone: .green)
        shDet.frame(.progressThin, x: midX, y: 196, w: fullW - 36, h: 14, motion: .progressRun)
        shDet.badge("Hoàn tiền", x: pad + 72, y: 282, w: 112, h: 34, style: .softPill, tone: .cyan, tap: .openAlert, altText: "Yêu cầu hoàn tiền?", toast: "Gửi yêu cầu hoàn tiền đơn này")
        shDet.badge("Đóng", x: cw - pad - 72, y: 282, w: 112, h: 34, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pHome.build(), pOrd.build(), pHist.build(), pTop.build(), pAcc.build(), shSrv.build(), shDet.build()]
    }

    // =========================================================================
    // B. VÍ MOMO 1-1 CHUẨN HOÀN THIỆN — 16 MÀN HÌNH + 4 BẢNG TRƯỢT (0 KẼ HỞ · 0 ĐÈ CHỮ · 0 LỖI CUỘN!)
    // =========================================================================
    private static func buildMoMoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addMoMoDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "MoMo", "mm_home"),
                ("gift.fill", "Ưu đãi", "mm_deals"),
                ("qrcode.viewfinder", "Quét mã", "mm_scan_qr"),
                ("clock.arrow.circlepath", "Lịch sử", "mm_hist"),
                ("person.fill", "Tôi", "mm_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(
                        it.0, x: midX, y: dockY - 12, size: 24,
                        tone: .onColor,
                        tap: active == 2 ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                } else {
                    p.icon(
                        it.0, x: ix, y: dockY + 2, size: 20,
                        tone: active == idx ? .accent : .muted,
                        tap: active == idx ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                    p.badge(
                        it.1, x: ix, y: dockY + 21, w: step - 2, h: 14,
                        style: .plainText,
                        tone: active == idx ? .accent : .muted,
                        tap: active == idx ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                }
            }
        }

        func addMoMoTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 186, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 36, y: 27, w: 66, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ VÍ MOMO — LIỀN KHỐI KÉO XUỐNG KHÔNG TÁCH · 0 LỘ CHỮ ĐÁY!
        // =====================================================================
        let pHome = PageCraft(
            id: "mm_home", name: "MoMo · Trang Chủ",
            contentHeight: 1068, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) CỨNG TRÊN CÙNG: Thanh Tìm Kiếm + Tai Nghe + Chuông (Màu #A50064 Liền Khối!)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm dịch vụ, tiện ích...")
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Trung tâm Trợ giúp MoMo 24/7", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "mm_noti", pin: .top)
        pHome.badge("3", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) VÙNG CUỘN DỌC: Khối Hồng Mở Rộng (Nối Sát Từ y=48 Để 0px Kẽ Hở Với Header!)
        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.down.circle.fill", "Nạp/Rút", "mm_topup"),
            ("qrcode", "Nhận tiền", "mm_receive_qr"),
            ("qrcode.viewfinder", "Quét mã", "mm_scan_qr"),
            ("creditcard.fill", "Thanh toán", "mm_sh_confirm")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            let isSheet = q.2.hasPrefix("mm_sh")
            pHome.icon(q.0, x: qx, y: 78, size: 24, tone: .onColor, tap: isSheet ? .openSheet : .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: isSheet ? .openSheet : .navigatePage, targetPage: q.2)
        }

        // Thẻ Số Dư Ví Nổi Lên Mép Cong Hồng
        pHome.frame(.heroCard, x: midX, y: 178, w: fullW, h: 104, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Ví của tôi", x: pad + 48, y: 146, w: 80, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Đã xác thực", x: cw - pad - 66, y: 146, w: 104, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill", tap: .navigatePage, targetPage: "mm_profile")
        let balId = pHome.badge("12.850.000đ", id: "mm_home_bal", x: pad + 78, y: 176, w: 138, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 158, y: 176, size: 19, tone: .muted, tap: .toggleState, targetPiece: balId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+ Nạp tiền", x: cw - pad - 56, y: 176, w: 88, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_topup")
        pHome.badge("Túi Thần Tài · 25.4M", x: pad + 88, y: 210, w: 148, h: 22, style: .softPill, tone: .red, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("Ví Trả Sau · 10M", x: cw - pad - 76, y: 210, w: 126, h: 22, style: .softPill, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")

        // Lưới 12 Dịch Vụ Phẳng Trong Mảng Trắng Sạch
        pHome.frame(.tallContainer, x: midX, y: 360, w: fullW, h: 236, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let svcRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("arrow.left.arrow.right", "Chuyển tiền", .accent, "mm_transfer"),
                ("iphone", "Nạp ĐT", .accent, "mm_mobile"),
                ("wifi", "Data 4G/5G", .green, "mm_mobile"),
                ("bolt.fill", "Hóa đơn", .amber, "mm_bills")
            ],
            [
                ("wallet.pass.fill", "Ví Trả Sau", .purple, "mm_postpaid"),
                ("heart.circle.fill", "Túi Thần Tài", .red, "mm_tuitai"),
                ("ticket.fill", "Vé phim", .amber, "mm_cinema"),
                ("airplane", "Du lịch", .cyan, "mm_bills")
            ],
            [
                ("banknote.fill", "Trả góp", .green, "mm_bills"),
                ("gift.fill", "Quà của tôi", .red, "mm_deals"),
                ("sparkles", "Heo Đất", .amber, "mm_tuitai"),
                ("ellipsis.circle.fill", "Xem thêm", .muted, "mm_sh_allservices")
            ]
        ]
        for r in 0..<3 {
            let ry = 286.0 + Double(r) * 74.0
            for c in 0..<4 {
                let item = svcRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = item.3.hasPrefix("mm_sh")
                let tapAct: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: tapAct, targetPage: item.3)
                pHome.icon(item.0, x: tx, y: ry - 8, size: 20, tone: item.2, tap: tapAct, targetPage: item.3)
                pHome.badge(item.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: tapAct, targetPage: item.3)
            }
        }

        // (C) DẢI BANNER VUỐT NGANG (Dùng .mediumBanner Sạch — KHÔNG Còn Ô Vàng Chip Thẻ!)
        pHome.badge("Khám phá MoMo", x: pad + 62, y: 502, w: 120, h: 20, style: .plainText, tone: .neutral)
        let banW = 288.0
        let banGap = 12.0
        let banY = 574.0
        let banners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Siêu Hội Hoàn Tiền", "Hoàn đến 50% khi quét VietQR", "Hot", .accent, "mm_deals"),
            ("Túi Thần Tài +4.5%", "Nhận tiền lời mỗi ngày · Rút 24/7", "Sinh lời", .green, "mm_tuitai"),
            ("Ví Trả Sau 0% Lãi", "Mua trước trả sau · Miễn lãi 45 ngày", "Miễn lãi", .purple, "mm_postpaid")
        ]
        for (i, b) in banners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + banGap)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 108, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "mm_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 28, w: 72, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "mm_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "mm_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "mm_home_banners")
        }

        // (D) DẢI THẺ QUÀ VOUCHER VUỐT NGANG (Cách Cuống Vé Trái Rõ Ràng, 0 Đè Chữ!)
        pHome.badge("Ưu đãi nổi bật", x: pad + 60, y: 654, w: 118, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 654, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_deals")

        let vouW = 296.0
        let vouY = 714.0
        let homeVouchers: [(String, String, StudioSemanticTone)] = [
            ("Giảm 50K Hóa đơn Điện", "Hot", .red),
            ("Hoàn 10% Quét VietQR", "Hoàn tiền", .cyan),
            ("Giảm 30K Vé Xem Phim", "Mới", .amber)
        ]
        for (i, v) in homeVouchers.enumerated() {
            let vx = pad + vouW / 2.0 + Double(i) * (vouW + 10.0)
            pHome.frame(.voucherTicket, x: vx, y: vouY, w: vouW, h: 76, radius: 14, hScroll: "mm_home_vouchers")
            pHome.badge(v.0, x: vx + 34, y: vouY - 14, w: 194, h: 18, style: .plainText, tone: .neutral, hScroll: "mm_home_vouchers")
            pHome.badge(v.1, x: vx - 22, y: vouY + 14, w: 78, h: 20, style: .softPill, tone: v.2, hScroll: "mm_home_vouchers")
            pHome.badge("Thu thập", x: vx + vouW / 2.0 - 44, y: vouY + 14, w: 72, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green, toast: "Đã lưu thẻ quà vào ví ✓", hScroll: "mm_home_vouchers")
        }

        // (E) TÀI CHÍNH THÔNG MINH (2 Cột)
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.badge("Tài chính thông minh", x: pad + 80, y: 784, w: 158, h: 20, style: .plainText, tone: .neutral)

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.icon("heart.circle.fill", x: pad + 26, y: 824, size: 22, tone: .red, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("Sinh lời", x: pad + halfW - 42, y: 824, w: 66, h: 20, style: .softPill, tone: .green)
        pHome.badge("Túi Thần Tài", x: pad + halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("+4.5%/năm · 25.4M", x: pad + halfW / 2, y: 882, w: halfW - 14, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_tuitai")

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.icon("wallet.pass.fill", x: cw - pad - halfW + 26, y: 824, size: 22, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.badge("Miễn lãi", x: cw - pad - 42, y: 824, w: 66, h: 20, style: .softPill, tone: .purple)
        pHome.badge("Ví Trả Sau", x: cw - pad - halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.badge("Hạn mức 10.000K", x: cw - pad - halfW / 2, y: 882, w: halfW - 14, h: 18, style: .plainText, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")

        // (F) GIAO DỊCH GẦN ĐÂY (Cuộn Thoáng Hẳn Trên Thanh Đáy!)
        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 934, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 934, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_hist")

        pHome.frame(.richRow, x: midX, y: 990, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pHome.icon("arrow.up.right", x: pad + 28, y: 990, size: 20, tone: .red)
        pHome.badge("Chuyển tiền · Minh An", x: pad + 136, y: 978, w: 162, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_receipt")
        pHome.badge("25/12/2026 · Thành công", x: pad + 136, y: 1002, w: 162, h: 16, style: .plainText, tone: .muted)
        pHome.badge("-500.000đ", x: cw - pad - 48, y: 990, w: 82, h: 22, style: .plainText, tone: .red)

        addMoMoDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN (0 ĐÈ PLACEHOLDER · 7 DANH BẠ + 6 MỆNH GIÁ VUỐT NGANG!)
        // =====================================================================
        let pTr = PageCraft(id: "mm_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTr, title: "Chuyển tiền", rightBadge: "Miễn phí")

        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, SĐT, ngân hàng...")

        let contacts = ["Minh An", "Linh Chi", "Tuấn Dev", "Ngọc Hà", "Mẹ", "Hải Nam", "Khánh Ly"]
        for (i, name) in contacts.enumerated() {
            let ax = pad + 32.0 + Double(i) * 72.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(name)", hScroll: "mm_tr_contacts")
            pTr.badge(name, x: ax, y: 224, w: 66, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "mm_tr_contacts")
        }

        // Thẻ Nhập Số Tiền (SunkenPanel cho số tiền mẫu + InputField sạch cho lời nhắn gõ thật!)
        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        pTr.badge("500.000đ", x: pad + 74, y: 304, w: 108, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nhập lời nhắn chuyển tiền...")

        let amts = ["50K", "100K", "200K", "500K", "1TR", "2TR"]
        for (i, a) in amts.enumerated() {
            let cx = pad + 42.0 + Double(i) * 84.0
            pTr.badge(a, x: cx, y: 402, w: 74, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(a)", altTone: .green, hScroll: "mm_tr_amts")
        }

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        pTr.icon("creditcard.fill", x: pad + 24, y: 458, size: 20, tone: .accent)
        pTr.badge("Nguồn tiền", x: pad + 88, y: 458, w: 84, h: 20, style: .plainText, tone: .muted)
        pTr.badge("Ví MoMo · 12.85M", x: cw - pad - 88, y: 458, w: 126, h: 20, style: .plainText, tone: .neutral)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pTr, active: 0)

        // =====================================================================
        // 3. NẠP / RÚT TIỀN (0 ĐÈ PLACEHOLDER!)
        // =====================================================================
        let pTop = PageCraft(id: "mm_topup", name: "Nạp / Rút Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTop, title: "Nạp / Rút tiền")

        pTop.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)

        pTop.frame(.heroCard, x: midX, y: 198, w: fullW, h: 158, radius: 16)
        pTop.badge("Số dư Ví MoMo: 12.850.000đ", x: pad + 114, y: 140, w: 202, h: 20, style: .plainText, tone: .muted)
        pTop.frame(.sunkenPanel, x: midX, y: 180, w: fullW - 26, h: 44, radius: 10)
        pTop.badge("1.000.000đ", x: pad + 82, y: 180, w: 124, h: 26, style: .plainText, tone: .accent)

        let topAmts = ["100K", "200K", "500K", "1TR", "2TR", "5TR"]
        let tw3 = (fullW - 40) / 3.0
        for i in 0..<6 {
            let r = i / 3
            let c = i % 3
            let ax = pad + 14 + Double(c) * (tw3 + 6) + tw3 / 2
            let ay = 226.0 + Double(r) * 32.0
            pTop.badge(topAmts[i], x: ax, y: ay, w: tw3, h: 26, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(topAmts[i])", altTone: .green)
        }

        pTop.frame(.bankCard, x: midX, y: 334, w: fullW, h: 82, radius: 16, tap: .openSheet, targetPage: "mm_sh_source")
        pTop.badge("Vietcombank •••• 8821", x: pad + 138, y: 320, w: 164, h: 22, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        pTop.badge("Đã liên kết · Miễn phí", x: pad + 136, y: 346, w: 158, h: 20, style: .softPill, tone: .green)
        pTop.icon("chevron.right", x: cw - pad - 18, y: 334, size: 15, tone: .muted)

        pTop.badge("Đang bảo vệ chuẩn PCI DSS", x: midX, y: dockY - 104, w: 204, h: 24, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill", pin: .bottom)
        pTop.badge("Nạp tiền ngay", x: midX, y: dockY - 60, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pTop, active: 0)

        // =====================================================================
        // 4. QUÉT MÃ QR (KHÓA CỨNG TOÀN MÀN · ĐÈN FLASH + TIA QUÉT ĐỘNG!)
        // =====================================================================
        let pScan = PageCraft(id: "mm_scan_qr", name: "Quét Mã QR", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã QR", x: midX, y: 27, w: 120, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, toast: "Đã bật/tắt Đèn Flash", pin: .top)

        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Đưa mã VietQR / MoMo vào khung", x: midX, y: 314, w: 230, h: 24, style: .softPill, tone: .accent)

        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)

        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "mm_receive_qr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "mm_receive_qr")
        pScan.badge("Mã của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)

        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "mm_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .green, tap: .openSheet, targetPage: "mm_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)

        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pScan, active: 2)

        // =====================================================================
        // 5. NHẬN TIỀN / MÃ VIETQR CỦA TÔI
        // =====================================================================
        let pRec = PageCraft(id: "mm_receive_qr", name: "Mã QR Nhận Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pRec, title: "Nhận tiền · VietQR")

        pRec.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pRec.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pRec.badge("0988 ••• 686 · Ví MoMo", x: midX, y: 128, w: 182, h: 18, style: .plainText, tone: .muted)
        pRec.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pRec.badge("Miễn phí chuyển nhận 24/7", x: midX, y: 334, w: 200, h: 24, style: .softPill, tone: .green)
        pRec.badge("Tải ảnh QR", x: pad + 64, y: 378, w: 100, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu ảnh mã QR vào máy ✓")
        pRec.badge("Sao chép", x: midX, y: 378, w: 86, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép SĐT nhận tiền ✓")
        pRec.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 86, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_share")

        pRec.badge("Mở Camera Quét Mã", x: midX, y: dockY - 62, w: fullW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "mm_scan_qr", pin: .bottom)
        addMoMoDock(pRec, active: 2)

        // =====================================================================
        // 6. THANH TOÁN HÓA ĐƠN
        // =====================================================================
        let pBill = PageCraft(id: "mm_bills", name: "Hóa Đơn", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pBill, title: "Thanh toán hóa đơn")

        pBill.frame(.searchBar, x: midX, y: 84, w: fullW, h: 38, placeholder: "Tìm mã khách hàng, nhà cung cấp...")
        let billCats: [(String, String, StudioSemanticTone)] = [
            ("bolt.fill", "Điện EVN", .amber),
            ("drop.fill", "Nước", .cyan),
            ("wifi", "Internet", .green),
            ("tv.fill", "Truyền hình", .accent)
        ]
        pBill.frame(.mediumBanner, x: midX, y: 156, w: fullW, h: 86, radius: 16)
        for (i, b) in billCats.enumerated() {
            let bx = pad + 6 + svcW * (Double(i) + 0.5)
            pBill.frame(.circleIcon, x: bx, y: 146, w: 40, h: 40, border: .none, surface: .sunken, tap: .showToast, toast: "Danh mục: \(b.1)")
            pBill.icon(b.0, x: bx, y: 146, size: 19, tone: b.2)
            pBill.badge(b.1, x: bx, y: 178, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }

        pBill.frame(.heroCard, x: midX, y: 290, w: fullW, h: 152, radius: 16)
        pBill.icon("bolt.fill", x: pad + 26, y: 242, size: 22, tone: .amber)
        pBill.badge("Hóa đơn Điện · Tháng 12", x: pad + 132, y: 242, w: 170, h: 22, style: .plainText, tone: .neutral)
        pBill.badge("685.000đ", x: pad + 64, y: 282, w: 104, h: 28, style: .softPill, tone: .accent)
        pBill.badge("Đến hạn", x: cw - pad - 48, y: 282, w: 74, h: 24, style: .softPill, tone: .amber)
        pBill.badge("Thanh toán ngay", x: midX, y: 332, w: fullW - 28, h: 40, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")

        pBill.frame(.singleRow, x: midX, y: 402, w: fullW, h: 52, radius: 14)
        pBill.badge("Tự động thanh toán hàng tháng", x: pad + 114, y: 402, w: 196, h: 20, style: .plainText, tone: .neutral)
        pBill.frame(.switchToggle, x: cw - pad - 36, y: 402, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addMoMoDock(pBill, active: 0)

        // =====================================================================
        // 7. NẠP ĐIỆN THOẠI & DATA 4G/5G (0 ĐÈ PLACEHOLDER · NHÀ MẠNG VUỐT NGANG!)
        // =====================================================================
        let pMob = PageCraft(id: "mm_mobile", name: "Nạp ĐT & Data", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pMob, title: "Nạp ĐT · Data 4G")

        pMob.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)
        pMob.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 42, radius: 12)
        pMob.icon("iphone", x: pad + 22, y: 136, size: 18, tone: .accent)
        pMob.badge("0988 ••• 686 · Viettel", x: pad + 118, y: 136, w: 168, h: 22, style: .plainText, tone: .neutral)

        let telcos = ["Viettel", "VinaPhone", "MobiFone", "Vietnamobile", "Gmobile"]
        for (i, t) in telcos.enumerated() {
            let tx = pad + 52.0 + Double(i) * 106.0
            pMob.badge(t, x: tx, y: 186, w: 96, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(t)", altTone: .green, hScroll: "mm_mob_telcos")
        }

        let cardsMob = ["20.000đ", "50.000đ", "100.000đ", "200.000đ", "300.000đ", "500.000đ"]
        let mw = (fullW - 16) / 3.0
        for i in 0..<6 {
            let r = i / 3
            let c = i % 3
            let mx = pad + Double(c) * (mw + 8) + mw / 2
            let my = 258.0 + Double(r) * 76.0
            pMob.frame(.bentoSquare, x: mx, y: my, w: mw, h: 64, accent: i == 2, radius: 14, tap: .openSheet, targetPage: "mm_sh_confirm")
            pMob.badge(cardsMob[i], x: mx, y: my - 6, w: mw - 8, h: 22, style: .plainText, tone: i == 2 ? .onColor : .neutral, tap: .openSheet, targetPage: "mm_sh_confirm")
            pMob.badge("Hoàn tiền", x: mx, y: my + 16, w: 68, h: 16, style: .softPill, tone: i == 2 ? .onColor : .green)
        }

        pMob.badge("Nạp ngay · 100.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pMob, active: 0)

        // =====================================================================
        // 8. TÚI THẦN TÀI & HEO ĐẤT MOMO
        // =====================================================================
        let pTui = PageCraft(id: "mm_tuitai", name: "Túi Thần Tài", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTui, title: "Túi Thần Tài")

        pTui.frame(.heroCard, x: midX, y: 158, w: fullW, h: 158, radius: 16)
        pTui.badge("Tổng tài sản tích lũy", x: pad + 88, y: 102, w: 152, h: 18, style: .plainText, tone: .muted)
        pTui.badge("Sinh lời 4.5%", x: cw - pad - 58, y: 102, w: 94, h: 22, style: .softPill, tone: .green)
        pTui.badge("25.400.000đ", x: pad + 88, y: 138, w: 154, h: 30, style: .plainText, tone: .red)
        pTui.badge("Tiền lời hôm nay: +3.130đ", x: pad + 108, y: 170, w: 192, h: 20, style: .softPill, tone: .green)
        pTui.badge("Nạp tiền", x: pad + halfW / 2, y: 208, w: halfW - 14, h: 34, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")
        pTui.badge("Rút tiền", x: cw - pad - halfW / 2, y: 208, w: halfW - 14, h: 34, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")

        pTui.frame(.singleRow, x: midX, y: 276, w: fullW, h: 56, radius: 14)
        pTui.icon("sparkles", x: pad + 26, y: 276, size: 22, tone: .amber)
        pTui.badge("Heo Đất MoMo · Nuôi Heo Vàng", x: pad + 148, y: 276, w: 202, h: 20, style: .plainText, tone: .neutral)
        pTui.icon("chevron.right", x: cw - pad - 18, y: 276, size: 14, tone: .muted)

        pTui.frame(.singleRow, x: midX, y: 344, w: fullW, h: 52, radius: 14)
        pTui.badge("Tự động nhận tiền lời mỗi ngày", x: pad + 118, y: 344, w: 204, h: 20, style: .plainText, tone: .neutral)
        pTui.frame(.switchToggle, x: cw - pad - 36, y: 344, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pTui.frame(.richRow, x: midX, y: 422, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pTui.icon("arrow.down.left", x: pad + 28, y: 422, size: 20, tone: .green)
        pTui.badge("Tiền lời Tháng 12", x: pad + 124, y: 410, w: 142, h: 20, style: .plainText, tone: .neutral)
        pTui.badge("Cộng trực tiếp vào Túi", x: pad + 126, y: 434, w: 148, h: 16, style: .plainText, tone: .muted)
        pTui.badge("+94.200đ", x: cw - pad - 48, y: 422, w: 80, h: 22, style: .plainText, tone: .green)
        addMoMoDock(pTui, active: 0)

        // =====================================================================
        // 9. VÍ TRẢ SAU
        // =====================================================================
        let pPost = PageCraft(id: "mm_postpaid", name: "Ví Trả Sau", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pPost, title: "Ví Trả Sau")

        pPost.frame(.bankCard, x: midX, y: 158, w: fullW, h: 158, radius: 16)
        pPost.badge("Hạn mức khả dụng", x: pad + 82, y: 104, w: 138, h: 18, style: .plainText, tone: .muted)
        pPost.badge("Miễn lãi 45 ngày", x: cw - pad - 68, y: 104, w: 112, h: 22, style: .softPill, tone: .purple)
        pPost.badge("8.750.000đ", x: pad + 82, y: 140, w: 144, h: 30, style: .plainText, tone: .purple)
        pPost.frame(.progressThin, x: midX, y: 180, w: fullW - 30, h: 12, motion: .progressRun)
        pPost.badge("Đã dùng: 1.250.000đ / 10.000.000đ", x: pad + 124, y: 206, w: 222, h: 18, style: .plainText, tone: .muted)

        pPost.frame(.singleRow, x: midX, y: 278, w: fullW, h: 54, radius: 14)
        pPost.badge("Dư nợ kỳ này: 1.250.000đ", x: pad + 106, y: 278, w: 186, h: 22, style: .plainText, tone: .neutral)
        pPost.badge("Thanh toán", x: cw - pad - 54, y: 278, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")

        pPost.frame(.richRow, x: midX, y: 356, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pPost.icon("wallet.pass.fill", x: pad + 28, y: 356, size: 20, tone: .purple)
        pPost.badge("Thanh toán Siêu thị", x: pad + 132, y: 344, w: 156, h: 20, style: .plainText, tone: .neutral)
        pPost.badge("21/12 · Miễn lãi", x: pad + 114, y: 368, w: 120, h: 16, style: .plainText, tone: .muted)
        pPost.badge("-450.000đ", x: cw - pad - 48, y: 356, w: 80, h: 22, style: .plainText, tone: .purple)
        addMoMoDock(pPost, active: 0)

        // =====================================================================
        // 10. ĐẶT VÉ XEM PHIM (SUẤT CHIẾU VUỐT NGANG!)
        // =====================================================================
        let pCin = PageCraft(id: "mm_cinema", name: "Đặt Vé Phim", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pCin, title: "Mua vé xem phim")

        pCin.frame(.media16x9, x: midX, y: 158, w: fullW, h: 162, radius: 16)
        pCin.badge("HOT", x: pad + 36, y: 96, w: 48, h: 22, style: .solidPill, tone: .red)
        pCin.badge("4.9", x: cw - pad - 64, y: 96, w: 108, h: 22, style: .starRating, tone: .amber)
        pCin.badge("Chọn suất chiếu hôm nay", x: pad + 98, y: 264, w: 174, h: 20, style: .plainText, tone: .neutral)

        let times = ["10:30", "13:15", "15:40", "17:15", "20:00", "22:10"]
        for (i, t) in times.enumerated() {
            let tx = pad + 44.0 + Double(i) * 86.0
            pCin.badge(t, x: tx, y: 304, w: 78, h: 32, style: i == 4 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(t)", altTone: .green, hScroll: "mm_cin_times")
        }

        pCin.frame(.singleRow, x: midX, y: 366, w: fullW, h: 52, radius: 14)
        pCin.icon("ticket.fill", x: pad + 26, y: 366, size: 20, tone: .amber)
        pCin.badge("CGV Vincom · 2D Phụ đề", x: pad + 132, y: 366, w: 174, h: 20, style: .plainText, tone: .neutral)
        pCin.badge("Ghế H7", x: cw - pad - 42, y: 366, w: 64, h: 22, style: .softPill, tone: .accent)

        pCin.badge("Đặt vé · 110.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pCin, active: 0)

        // =====================================================================
        // 11. ƯU ĐÃI & QUÀ CỦA TÔI (CUỘN DỌC + 6 CHIP VUỐT NGANG!)
        // =====================================================================
        let pDeals = PageCraft(
            id: "mm_deals", name: "Ưu Đãi",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pDeals.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi & Quà của tôi", x: pad + 92, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm voucher, thương hiệu...")

        let dealCats = ["Tất cả", "Ăn uống", "Mua sắm", "Di chuyển", "Hóa đơn", "Hoàn tiền"]
        for (i, d) in dealCats.enumerated() {
            let dx = pad + 46.0 + Double(i) * 94.0
            pDeals.badge(d, x: dx, y: 116, w: 86, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(d)", altTone: .accent, hScroll: "mm_deal_cats")
        }

        let vouchers: [(String, String, StudioSemanticTone)] = [
            ("Giảm 50K Điện · Nước", "Hot", .red),
            ("Hoàn 10% Quét VietQR", "Hoàn tiền", .cyan),
            ("Giảm 30K Vé Xem Phim", "Mới", .amber),
            ("Miễn phí Nạp ĐT 4G", "Miễn phí", .green),
            ("Giảm 25K Highland/Phúc Long", "Hot", .red)
        ]
        for (i, v) in vouchers.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pDeals.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pDeals.badge(v.0, x: pad + 174, y: vy - 12, w: 174, h: 20, style: .plainText, tone: .neutral)
            pDeals.badge(v.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: v.2)
            pDeals.badge("Thu thập", x: cw - pad - 44, y: vy, w: 72, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green, toast: "Đã lưu thẻ quà ✓")
        }
        addMoMoDock(pDeals, active: 1)

        // =====================================================================
        // 12. LỊCH SỬ GIAO DỊCH (CUỘN DỌC + 5 BỘ LỌC VUỐT NGANG!)
        // =====================================================================
        let pHist = PageCraft(
            id: "mm_hist", name: "Lịch Sử",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: pad + 82, y: 22, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm giao dịch, mã GD...")

        let histFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Đang xử lý", "Hoàn tiền"]
        for (i, hf) in histFilters.enumerated() {
            let hx = pad + 46.0 + Double(i) * 94.0
            pHist.badge(hf, x: hx, y: 116, w: 86, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(hf)", altTone: .accent, hScroll: "mm_hist_filters")
        }

        pHist.frame(.heroCard, x: midX, y: 184, w: fullW, h: 78, radius: 14)
        pHist.badge("Tiền vào: +18.500.000đ", x: pad + 94, y: 168, w: 162, h: 20, style: .plainText, tone: .green)
        pHist.badge("Tiền ra: -5.650.000đ", x: pad + 86, y: 198, w: 148, h: 20, style: .plainText, tone: .red)
        pHist.badge("Tháng 12", x: cw - pad - 44, y: 184, w: 68, h: 24, style: .softPill, tone: .accent)

        let txList: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển tiền · Minh An", "25/12 · Thành công", "-500.000đ", .red),
            ("bolt.fill", "Thanh toán Điện EVN", "24/12 · Thành công", "-685.000đ", .amber),
            ("arrow.down.left", "Nhận tiền · Linh Chi", "23/12 · Thành công", "+2.000.000đ", .green),
            ("iphone", "Nạp ĐT Viettel", "22/12 · Thành công", "-100.000đ", .accent),
            ("heart.circle.fill", "Lời Túi Thần Tài", "22/12 · Hoàn tất", "+3.130đ", .green),
            ("ticket.fill", "Đặt vé CGV Cinema", "20/12 · Thành công", "-110.000đ", .amber)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 278.0 + Double(i) * 82.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 136, y: hy - 12, w: 166, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_receipt")
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 48, y: hy, w: 86, h: 22, style: .plainText, tone: t.4)
        }
        addMoMoDock(pHist, active: 3)

        // =====================================================================
        // 13. TÔI / HỒ SƠ & BẢO MẬT (ĐẦY ĐỦ MỌI MỤC, KHÔNG TRỐNG CHÂN TRANG!)
        // =====================================================================
        let pProf = PageCraft(
            id: "mm_profile", name: "Tôi · Cài Đặt",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("0988 ••• 686", x: pad + 114, y: 60, w: 100, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Hạng Vàng", x: cw - pad - 48, y: 44, w: 78, h: 24, style: .solidPill, tone: .amber, pin: .top)
        pProf.badge("Đã xác thực CCCD", x: pad + 144, y: 84, w: 142, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        pProf.icon("creditcard.fill", x: pad + 26, y: 154, size: 20, tone: .accent)
        pProf.badge("Quản lý Tài khoản / Thẻ", x: pad + 132, y: 154, w: 168, h: 22, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 220, w: fullW, h: 56, radius: 14, tap: .navigatePage, targetPage: "mm_deals")
        pProf.icon("gift.fill", x: pad + 26, y: 220, size: 20, tone: .red)
        pProf.badge("Giới thiệu bạn · Nhận 500K", x: pad + 142, y: 220, w: 186, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_deals")
        pProf.badge("Hot", x: cw - pad - 42, y: 220, w: 46, h: 20, style: .solidPill, tone: .red)

        pProf.frame(.singleRow, x: midX, y: 286, w: fullW, h: 56, radius: 14)
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 286, size: 20, tone: .green)
        pProf.badge("Trung tâm bảo mật", x: pad + 118, y: 286, w: 142, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("Đang bảo vệ", x: cw - pad - 60, y: 286, w: 96, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        pProf.frame(.singleRow, x: midX, y: 352, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 352, size: 20, tone: .green)
        pProf.badge("Xác thực Face ID", x: pad + 112, y: 352, w: 130, h: 22, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 352, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 418, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "mm_otp")
        pProf.icon("lock.fill", x: pad + 26, y: 418, size: 20, tone: .accent)
        pProf.badge("Đổi mã PIN / Smart OTP", x: pad + 132, y: 418, w: 170, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_otp")
        pProf.icon("chevron.right", x: cw - pad - 18, y: 418, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 484, w: fullW, h: 54, radius: 14)
        pProf.icon("bell.badge.fill", x: pad + 26, y: 484, size: 20, tone: .amber)
        pProf.badge("Thông báo biến động số dư", x: pad + 142, y: 484, w: 186, h: 22, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 484, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 550, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài CSKH MoMo 1900 54 54 41")
        pProf.icon("headphones", x: pad + 26, y: 550, size: 20, tone: .accent)
        pProf.badge("Trung tâm Trợ giúp 24/7", x: pad + 132, y: 550, w: 170, h: 22, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 550, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 632, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "mm_home", altText: "Đăng xuất khỏi Ví MoMo?", toast: "Bạn cần nhập lại mật khẩu cho lần đăng nhập tiếp theo.")
        addMoMoDock(pProf, active: 4)

        // =====================================================================
        // 14. THÔNG BÁO
        // =====================================================================
        let pNoti = PageCraft(id: "mm_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pNoti, title: "Thông báo")

        let notis = [
            ("Nhận +2.000.000đ từ Linh Chi", "Vừa xong · Giao dịch", "mm_receipt"),
            ("Bạn có thẻ quà Giảm 50K mới!", "15 phút trước · Ưu đãi", "mm_deals"),
            ("Túi Thần Tài vừa cộng +3.130đ lời", "Hôm nay · Tài chính", "mm_tuitai"),
            ("Bảo mật tài khoản đang hoạt động", "Hôm qua · Hệ thống", "mm_profile")
        ]
        for (i, n) in notis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: n.2)
            pNoti.icon("bell.badge.fill", x: pad + 28, y: ny, size: 20, tone: i == 0 ? .green : .accent)
            pNoti.badge(n.0, x: pad + 158, y: ny - 10, w: 214, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 136, y: ny + 14, w: 170, h: 16, style: .plainText, tone: .muted)
        }
        addMoMoDock(pNoti, active: 0)

        // =====================================================================
        // 15. NHẬP MÃ PIN / SMART OTP (KHÓA CỨNG · BÀN PHÍM SỐ SÁT ĐÁY!)
        // =====================================================================
        let pOtp = PageCraft(id: "mm_otp", name: "Nhập PIN / OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("Xác thực an toàn", x: midX, y: 28, w: 150, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)

        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN / Smart OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)

        pOtp.frame(.pinCodeRow, x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "mm_receipt", toast: "Xác thực OTP thành công ✓")
        pOtp.badge("Gửi lại mã", x: midX, y: 278, w: 104, h: 26, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã gửi lại mã Smart OTP mới ✓")

        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "mm_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        // =====================================================================
        // 16. BIÊN LAI GIAO DỊCH THÀNH CÔNG
        // =====================================================================
        let pRecp = PageCraft(id: "mm_receipt", name: "Biên Lai GD", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Giao dịch thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("500.000đ", x: midX, y: 148, w: 160, h: 32, style: .plainText, tone: .accent)
        pRecp.badge("Miễn phí", x: midX, y: 180, w: 76, h: 22, style: .softPill, tone: .green)

        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("NGUYEN MINH AN", x: cw - pad - 76, y: 254, w: 132, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Nguồn tiền", x: pad + 56, y: 290, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("Ví MoMo", x: cw - pad - 48, y: 290, w: 80, h: 20, style: .plainText, tone: .accent)

        pRecp.badge("Mã giao dịch", x: pad + 58, y: 326, w: 96, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("MM2612258891", x: cw - pad - 68, y: 326, w: 118, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Thời gian", x: pad + 50, y: 362, w: 80, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("25/12/2026", x: cw - pad - 56, y: 362, w: 94, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_share", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_home", pin: .bottom)

        // =====================================================================
        // 4 BẢNG TRƯỢT TƯƠNG TÁC (NATIVE FLUSH BOTTOM SHEETS!)
        // =====================================================================

        let shConf = PageCraft(id: "mm_sh_confirm", name: "Xác Nhận GD", kind: .sheet, sheetHeight: 350)
        shConf.badge("Xác nhận giao dịch", x: pad + 88, y: 34, w: 160, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shConf.frame(.singleRow, x: midX, y: 94, w: fullW, h: 54, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        shConf.icon("creditcard.fill", x: pad + 24, y: 94, size: 20, tone: .accent)
        shConf.badge("Ví MoMo · 12.850.000đ", x: pad + 132, y: 94, w: 170, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        shConf.badge("Đổi", x: cw - pad - 36, y: 94, w: 48, h: 24, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_source")

        shConf.frame(.singleRow, x: midX, y: 158, w: fullW, h: 48, radius: 14, tap: .navigatePage, targetPage: "mm_deals")
        shConf.icon("ticket.fill", x: pad + 24, y: 158, size: 19, tone: .amber)
        shConf.badge("Chọn thẻ quà tặng", x: pad + 114, y: 158, w: 146, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Miễn phí", x: cw - pad - 48, y: 158, w: 72, h: 22, style: .softPill, tone: .green)

        shConf.badge("Tổng thanh toán: 500.000đ", x: pad + 104, y: 214, w: 196, h: 24, style: .plainText, tone: .accent)
        shConf.badge("Đang bảo vệ", x: cw - pad - 58, y: 214, w: 98, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        shConf.badge("Xác nhận & Nhập PIN", x: midX, y: 286, w: fullW - 4, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_otp")

        let shSrc = PageCraft(id: "mm_sh_source", name: "Chọn Nguồn Tiền", kind: .sheet, sheetHeight: 350)
        shSrc.badge("Chọn nguồn tiền", x: pad + 78, y: 34, w: 140, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let srcs: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("wallet.pass.fill", "Ví MoMo", "12.850.000đ", .accent, true),
            ("sparkles", "Ví Trả Sau", "Hạn mức 8.75M", .purple, false),
            ("building.columns.fill", "Vietcombank", "•••• 8821", .green, false),
            ("creditcard.fill", "Techcombank", "•••• 3309", .red, false)
        ]
        for (i, s) in srcs.enumerated() {
            let sy = 92.0 + Double(i) * 58.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn nguồn: \(s.1)")
            shSrc.icon(s.0, x: pad + 24, y: sy, size: 20, tone: s.3)
            shSrc.badge(s.1, x: pad + 92, y: sy, w: 102, h: 20, style: .plainText, tone: .neutral, tap: .goBack)
            shSrc.badge(s.2, x: cw - pad - 96, y: sy, w: 98, h: 18, style: .plainText, tone: .muted)
            shSrc.icon(s.4 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.4 ? .accent : .muted, tap: .toggleState, altSymbol: s.4 ? "circle" : "checkmark.circle.fill", altTone: .accent)
        }

        let shAll = PageCraft(id: "mm_sh_allservices", name: "Tất Cả Dịch Vụ", kind: .sheet, sheetHeight: 370)
        shAll.badge("Tất cả dịch vụ", x: pad + 68, y: 34, w: 126, h: 24, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let allItems: [(String, String, StudioSemanticTone, String)] = [
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "mm_transfer"),
            ("arrow.down.circle.fill", "Nạp/Rút", .accent, "mm_topup"),
            ("bolt.fill", "Hóa đơn", .amber, "mm_bills"),
            ("iphone", "Nạp ĐT", .accent, "mm_mobile"),
            ("heart.circle.fill", "Túi Thần Tài", .red, "mm_tuitai"),
            ("wallet.pass.fill", "Ví Trả Sau", .purple, "mm_postpaid"),
            ("ticket.fill", "Vé phim", .amber, "mm_cinema"),
            ("gift.fill", "Ưu đãi", .red, "mm_deals"),
            ("qrcode", "Nhận tiền", .green, "mm_receive_qr"),
            ("qrcode.viewfinder", "Quét mã", .accent, "mm_scan_qr"),
            ("clock.arrow.circlepath", "Lịch sử", .muted, "mm_hist"),
            ("person.fill", "Tài khoản", .neutral, "mm_profile")
        ]
        for (idx, it) in allItems.enumerated() {
            let r = idx / 4
            let c = idx % 4
            let sx = pad + 6 + svcW * (Double(c) + 0.5)
            let sy = 96.0 + Double(r) * 84.0
            shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: .navigatePage, targetPage: it.3)
            shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: .navigatePage, targetPage: it.3)
            shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: it.3)
        }

        let shShare = PageCraft(id: "mm_sh_share", name: "Chia Sẻ", kind: .sheet, sheetHeight: 260)
        shShare.badge("Chia sẻ nhanh", x: pad + 66, y: 34, w: 120, h: 24, style: .plainText, tone: .neutral)
        shShare.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let shActs: [(String, String, StudioSemanticTone)] = [
            ("photo.fill", "Tải ảnh QR", .accent),
            ("doc.on.doc.fill", "Sao chép", .green),
            ("arrowshape.turn.up.right.fill", "Chia sẻ", .cyan),
            ("checkmark.seal.fill", "Lưu biên lai", .amber)
        ]
        let s4 = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let ax = pad + s4 * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: ax, y: 106, w: 48, h: 48, border: .none, surface: .sunken, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: ax, y: 106, size: 21, tone: a.2, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.badge(a.1, x: ax, y: 146, w: s4 - 2, h: 16, style: .plainText, tone: .neutral)
        }
        shShare.badge("Đóng", x: midX, y: 204, w: fullW - 12, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [
            pHome.build(), pTr.build(), pTop.build(), pScan.build(), pRec.build(),
            pBill.build(), pMob.build(), pTui.build(), pPost.build(), pCin.build(),
            pDeals.build(), pHist.build(), pProf.build(), pNoti.build(), pOtp.build(), pRecp.build(),
            shConf.build(), shSrc.build(), shAll.build(), shShare.build()
        ]
    }

    // =========================================================================
    // C. GRAB XANH — 5 MÀN HÌNH + 2 BẢNG TRƯỢT (CHUẨN 1-1 · KHÔNG SỐ GIẢ)
    // =========================================================================
    private static func buildGrabApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [
            ("house.fill", "gr_home"),
            ("list.bullet.rectangle.fill", "gr_activity"),
            ("wallet.pass.fill", "gr_map"),
            ("person.fill", "gr_home")
        ]

        // --- PAGE 1: TRANG CHỦ GRAB ---
        let pHome = PageCraft(id: "gr_home", name: "Trang Chủ")
        pHome.frame(.headerBar, x: midX, y: 54, w: fullW, h: 68, accent: true, radius: 18)
        pHome.frame(.searchBar, x: pad + (fullW - 56) / 2, y: 54, w: fullW - 56, h: 38, tap: .navigatePage, targetPage: "gr_route")
        pHome.icon("qrcode.viewfinder", x: cw - pad - 22, y: 54, size: 22, tone: .neutral, tap: .openSheet, targetPage: "gr_sh_pay")

        // 4 Lối Tắt Chính Grab (Ô tô · Xe máy · Đồ ăn · Giao hàng)
        let gap = 10.0
        let sw = (fullW - gap * 3) / 4.0
        let sy = 140.0
        let gSvcs: [(String, String, StudioSemanticTone, String)] = [
            ("car.fill", "Ô tô", .green, "gr_route"),
            ("bicycle", "Xe máy", .green, "gr_route"),
            ("fork.knife", "Đồ ăn", .amber, "gr_food"),
            ("shippingbox.fill", "Giao hàng", .green, "gr_route")
        ]
        for (i, s) in gSvcs.enumerated() {
            let sx = pad + Double(i) * (sw + gap) + sw / 2
            pHome.frame(.shortcutTile, x: sx, y: sy, w: sw, h: 72, tap: .navigatePage, targetPage: s.3)
            pHome.icon(s.0, x: sx, y: sy - 10, size: 24, tone: s.2, tap: .navigatePage, targetPage: s.3)
            pHome.badge(s.1, x: sx, y: sy + 20, w: sw - 4, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: s.3)
        }

        // Thanh Ví & Ưu Đãi
        let hw = (fullW - gap) / 2.0
        pHome.frame(.singleRow, x: pad + hw / 2, y: 214, w: hw, h: 46, tap: .openSheet, targetPage: "gr_sh_pay")
        pHome.icon("wallet.pass.fill", x: pad + 24, y: 214, size: 18, tone: .accent)
        pHome.badge("Thẻ / Ví", x: pad + hw / 2 + 12, y: 214, w: 80, h: 22, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_pay")

        pHome.frame(.singleRow, x: cw - pad - hw / 2, y: 214, w: hw, h: 46, tap: .openSheet, targetPage: "gr_sh_pay")
        pHome.icon("tag.fill", x: cw - pad - hw + 24, y: 214, size: 18, tone: .red)
        pHome.badge("Ưu đãi", x: cw - pad - hw / 2 + 12, y: 214, w: 74, h: 22, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "gr_sh_pay")

        // Bản Đồ Gợi Ý Chuyến Đi
        pHome.frame(.mapCanvas, x: midX, y: 332, w: fullW, h: 158, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("Đặt xe", x: cw - pad - 54, y: 386, w: 82, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map")

        // Thẻ Khuyến Mãi
        pHome.frame(.voucherTicket, x: midX, y: 466, w: fullW, h: 74, tap: .openSheet, targetPage: "gr_sh_pay")
        pHome.badge("Khuyến mãi", x: pad + 138, y: 454, w: 92, h: 22, style: .softPill, tone: .red)
        pHome.badge("Tiết kiệm", x: pad + 132, y: 482, w: 84, h: 20, style: .softPill, tone: .green)
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: CHỌN LỘ TRÌNH A → B ---
        let pRoute = PageCraft(id: "gr_route", name: "Chọn Lộ Trình")
        pRoute.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pRoute.badge("Lộ trình", x: midX, y: 44, w: 100, h: 24, style: .plainText, tone: .neutral)
        pRoute.icon("map.fill", x: cw - pad - 18, y: 44, size: 20, tone: .green, tap: .navigatePage, targetPage: "gr_map")

        pRoute.frame(.routeTrackCard, x: midX, y: 138, w: fullW, h: 112)
        pRoute.badge("Điểm đón", x: pad + 78, y: 112, w: 86, h: 22, style: .plainText, tone: .neutral)
        pRoute.badge("Điểm đến", x: pad + 78, y: 164, w: 86, h: 22, style: .plainText, tone: .accent)
        pRoute.icon("arrow.up.arrow.down", x: cw - pad - 24, y: 138, size: 18, tone: .neutral, tap: .showToast, toast: "Đã đổi điểm đón / đến")

        pRoute.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, tap: .navigatePage, targetPage: "gr_map")
        pRoute.icon("house.fill", x: pad + 26, y: 238, size: 20, tone: .accent)
        pRoute.badge("Nhà riêng", x: pad + 92, y: 238, w: 88, h: 22, style: .plainText, tone: .neutral)
        pRoute.icon("chevron.right", x: cw - pad - 18, y: 238, size: 14, tone: .neutral)

        pRoute.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, tap: .navigatePage, targetPage: "gr_map")
        pRoute.icon("building.2.fill", x: pad + 26, y: 300, size: 20, tone: .neutral)
        pRoute.badge("Công ty", x: pad + 86, y: 300, w: 78, h: 22, style: .plainText, tone: .neutral)
        pRoute.icon("chevron.right", x: cw - pad - 18, y: 300, size: 14, tone: .neutral)

        pRoute.badge("Tiếp tục", x: midX, y: 382, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map")

        // --- PAGE 3: ĐẶT XE TRÊN BẢN ĐỒ ---
        let pMap = PageCraft(id: "gr_map", name: "Đặt Xe")
        pMap.frame(.mapCanvas, x: midX, y: 168, w: fullW, h: 266, radius: 20)
        pMap.icon("chevron.left", x: pad + 22, y: 54, size: 20, tone: .neutral, tap: .goBack)
        pMap.icon("scope", x: cw - pad - 24, y: 274, size: 22, tone: .accent, tap: .showToast, toast: "Về vị trí hiện tại")

        // Chọn Loại Xe
        pMap.frame(.singleRow, x: midX, y: 344, w: fullW, h: 54, accent: false)
        pMap.icon("bicycle", x: pad + 26, y: 344, size: 22, tone: .green)
        pMap.badge("Xe máy", x: pad + 84, y: 344, w: 74, h: 22, style: .plainText, tone: .neutral)
        pMap.badge("Tiết kiệm", x: cw - pad - 54, y: 344, w: 82, h: 22, style: .softPill, tone: .green)

        pMap.frame(.singleRow, x: midX, y: 408, w: fullW, h: 54)
        pMap.icon("car.fill", x: pad + 26, y: 408, size: 22, tone: .green)
        pMap.badge("Ô tô", x: pad + 76, y: 408, w: 62, h: 22, style: .plainText, tone: .neutral)
        pMap.badge("Ưu tiên", x: cw - pad - 50, y: 408, w: 74, h: 22, style: .softPill, tone: .accent)

        // Thanh Thanh Toán + Đặt Xe
        pMap.badge("Tiền mặt", x: pad + 56, y: 472, w: 88, h: 28, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "gr_sh_pay")
        pMap.badge("Ưu đãi", x: cw - pad - 50, y: 472, w: 78, h: 28, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "gr_sh_pay")
        pMap.badge("Đặt xe", x: midX, y: 526, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver")

        // --- PAGE 4: HOẠT ĐỘNG ---
        let pAct = PageCraft(id: "gr_activity", name: "Hoạt Động")
        pAct.badge("Hoạt động", x: pad + 56, y: 44, w: 102, h: 24, style: .plainText, tone: .neutral)
        pAct.badge("Tài xế đang đến", x: pad + 78, y: 92, w: 132, h: 26, style: .dotPill, tone: .green, motion: .pulse)

        pAct.frame(.routeTrackCard, x: midX, y: 176, w: fullW, h: 112, tap: .openSheet, targetPage: "gr_sh_driver")
        pAct.badge("Điểm đón", x: pad + 78, y: 150, w: 86, h: 20, style: .plainText, tone: .neutral)
        pAct.badge("Điểm đến", x: pad + 78, y: 202, w: 86, h: 20, style: .plainText, tone: .accent)
        pAct.badge("Chi tiết", x: cw - pad - 48, y: 176, w: 72, h: 26, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "gr_sh_driver")

        pAct.frame(.richRow, x: midX, y: 286, w: fullW, h: 68)
        pAct.icon("car.fill", x: pad + 28, y: 286, size: 22, tone: .green)
        pAct.badge("Hoàn tất", x: pad + 104, y: 286, w: 84, h: 24, style: .softPill, tone: .green)
        pAct.badge("Đánh giá", x: cw - pad - 68, y: 286, w: 112, h: 24, style: .starRating, tone: .amber)

        pAct.frame(.richRow, x: midX, y: 368, w: fullW, h: 68)
        pAct.icon("bicycle", x: pad + 28, y: 368, size: 22, tone: .neutral)
        pAct.badge("Đã hủy", x: pad + 98, y: 368, w: 76, h: 24, style: .softPill, tone: .red)
        addNavDock(to: pAct, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        // --- PAGE 5: ĐỒ ĂN GRABFOOD ---
        let pFood = PageCraft(id: "gr_food", name: "Đồ Ăn")
        pFood.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pFood.badge("Đồ ăn", x: midX, y: 44, w: 82, h: 24, style: .plainText, tone: .neutral)
        pFood.frame(.searchBar, x: midX, y: 90, w: fullW, h: 38)

        pFood.badge("Freeship", x: pad + 48, y: 136, w: 82, h: 24, style: .softPill, tone: .green)
        pFood.badge("Khuyến mãi", x: pad + 144, y: 136, w: 94, h: 24, style: .softPill, tone: .red)
        pFood.badge("Bán chạy", x: cw - pad - 48, y: 136, w: 82, h: 24, style: .softPill, tone: .red)

        let fw = (fullW - gap) / 2.0
        for i in 0..<2 {
            let fx = (i == 0) ? (pad + fw / 2) : (cw - pad - fw / 2)
            pFood.frame(.productCard, x: fx, y: 266, w: fw, h: 196, tap: .openSheet, targetPage: "gr_sh_pay")
            pFood.badge("Freeship", x: fx - fw / 2 + 44, y: 192, w: 74, h: 20, style: .softPill, tone: .green)
            pFood.badge("Đánh giá", x: fx, y: 320, w: fw - 16, h: 24, style: .starRating, tone: .amber)
            pFood.badge("Ưu đãi", x: fx, y: 348, w: 72, h: 20, style: .softPill, tone: .amber)
        }
        addNavDock(to: pFood, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- SHEET 1: TÌM TÀI XẾ & AN TOÀN CHUYẾN ĐI ---
        let shDrv = PageCraft(id: "gr_sh_driver", name: "Tài Xế", kind: .sheet, sheetHeight: 330)
        shDrv.badge("Đang tìm xe", x: pad + 72, y: 36, w: 120, h: 26, style: .dotPill, tone: .amber, tap: .toggleState, altText: "Tài xế đang đến", altTone: .green, motion: .pulse)
        shDrv.icon("xmark", x: cw - pad - 16, y: 36, size: 18, tone: .neutral, tap: .goBack)

        shDrv.frame(.singleRow, x: midX, y: 102, w: fullW, h: 66)
        shDrv.frame(.avatarSmall, x: pad + 32, y: 102, w: 44, h: 44)
        shDrv.badge("Đánh giá", x: pad + 124, y: 102, w: 112, h: 24, style: .starRating, tone: .amber)
        shDrv.icon("phone.fill", x: cw - pad - 60, y: 102, size: 22, tone: .green, tap: .showToast, toast: "Đang gọi tài xế")
        shDrv.icon("bubble.left.fill", x: cw - pad - 24, y: 102, size: 22, tone: .accent, tap: .showToast, toast: "Mở nhắn tin tài xế")

        shDrv.badge("An toàn", x: pad + 60, y: 174, w: 94, h: 30, style: .iconPill, tone: .cyan, symbol: "shield.fill", tap: .showToast, toast: "Trung tâm an toàn")
        shDrv.badge("Đang di chuyển", x: cw - pad - 72, y: 174, w: 124, h: 26, style: .dotPill, tone: .cyan, motion: .pulse)

        shDrv.badge("Hủy chuyến", x: midX, y: 256, w: fullW - 12, h: 42, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "gr_home", altText: "Hủy chuyến xe?", toast: "Xác nhận hủy chuyến hiện tại")

        // --- SHEET 2: THANH TOÁN & ƯU ĐÃI ---
        let shPay = PageCraft(id: "gr_sh_pay", name: "Thanh Toán", kind: .sheet, sheetHeight: 320)
        shPay.badge("Thẻ / Ví", x: pad + 52, y: 34, w: 86, h: 24, style: .outlinePill, tone: .accent)
        shPay.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .neutral, tap: .goBack)

        shPay.frame(.singleRow, x: midX, y: 92, w: fullW, h: 48)
        shPay.icon("banknote.fill", x: pad + 24, y: 92, size: 20, tone: .green)
        shPay.badge("Tiền mặt", x: pad + 88, y: 92, w: 82, h: 24, style: .outlinePill, tone: .neutral)
        shPay.icon("checkmark.circle.fill", x: cw - pad - 22, y: 92, size: 20, tone: .green, tap: .toggleState, altSymbol: "circle", altTone: .neutral)

        shPay.frame(.singleRow, x: midX, y: 150, w: fullW, h: 48)
        shPay.icon("creditcard.fill", x: pad + 24, y: 150, size: 20, tone: .accent)
        shPay.badge("Đã liên kết", x: pad + 104, y: 150, w: 104, h: 24, style: .iconPill, tone: .green, symbol: "checkmark.circle.fill")
        shPay.icon("circle", x: cw - pad - 22, y: 150, size: 20, tone: .neutral, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green)

        shPay.badge("Xác nhận", x: midX, y: 244, w: fullW - 12, h: 42, style: .solidPill, tone: .accent, tap: .goBack)

        return [pHome.build(), pRoute.build(), pMap.build(), pAct.build(), pFood.build(), shDrv.build(), shPay.build()]
    }

    // =========================================================================
    // D. SHOPEE CAM — 5 MÀN HÌNH + 2 BẢNG TRƯỢT (CHUẨN 1-1 · KHÔNG SỐ GIẢ)
    // =========================================================================
    private static func buildShopeeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockY = ch - 44.0

        func addShopeeDock(_ p: PageCraft, active: Int) {
            p.frame(.singleRow, x: midX, y: dockY, w: fullW, h: 52, radius: 16)
            let step = fullW / 5.0
            p.icon("house.fill", x: pad + step * 0.5, y: dockY, size: 22, tone: active == 0 ? .accent : .neutral, tap: active == 0 ? .none : .navigatePage, targetPage: "sh_home")
            p.icon("storefront.fill", x: pad + step * 1.5, y: dockY, size: 22, tone: active == 1 ? .red : .neutral, tap: active == 1 ? .none : .navigatePage, targetPage: "sh_detail")
            p.icon("video.fill", x: pad + step * 2.5, y: dockY, size: 22, tone: active == 2 ? .red : .neutral, tap: .showToast, toast: "Shopee Live")
            p.icon("bell.fill", x: pad + step * 3.5, y: dockY, size: 22, tone: active == 3 ? .accent : .neutral, tap: .navigatePage, targetPage: "sh_orders")
            p.icon("person.fill", x: pad + step * 4.5, y: dockY, size: 22, tone: active == 4 ? .accent : .neutral, tap: active == 4 ? .none : .navigatePage, targetPage: "sh_orders")
        }

        // --- PAGE 1: TRANG CHỦ SHOPEE ---
        let pHome = PageCraft(id: "sh_home", name: "Trang Chủ")
        pHome.frame(.headerBar, x: midX, y: 48, w: fullW, h: 56, accent: true, radius: 16)
        pHome.frame(.searchBar, x: pad + (fullW - 86) / 2, y: 48, w: fullW - 86, h: 36)
        pHome.icon("camera.fill", x: cw - pad - 104, y: 48, size: 16, tone: .neutral, tap: .showToast, toast: "Tìm bằng hình ảnh")
        pHome.icon("cart.fill", x: cw - pad - 56, y: 48, size: 20, tone: .neutral, tap: .navigatePage, targetPage: "sh_cart")
        pHome.badge("•", x: cw - pad - 45, y: 38, w: 16, h: 16, style: .counterDot, tone: .red)
        pHome.icon("bubble.right.fill", x: cw - pad - 20, y: 48, size: 20, tone: .neutral, tap: .showToast, toast: "Hộp thư Chat")

        // Banner Khuyến Mãi Chính
        pHome.frame(.media16x9, x: midX, y: 146, w: fullW, h: 118, tap: .navigatePage, targetPage: "sh_detail")
        pHome.badge("MALL", x: pad + 38, y: 104, w: 58, h: 22, style: .solidPill, tone: .red)
        pHome.badge("Freeship Xtra", x: pad + 124, y: 104, w: 102, h: 22, style: .softPill, tone: .cyan)

        // 4 Lối Tắt Shopee (ShopeePay · Voucher · Freeship · Flash Sale)
        let gap = 8.0
        let sw = (fullW - gap * 3) / 4.0
        let sy = 248.0
        let sKeys: [(String, String, StudioSemanticTone, String)] = [
            ("wallet.pass.fill", "ShopeePay", .accent, "sh_checkout"),
            ("ticket.fill", "Voucher", .amber, "sh_sh_voucher"),
            ("box.truck.fill", "Freeship", .green, "sh_sh_voucher"),
            ("bolt.fill", "Flash Sale", .red, "sh_detail")
        ]
        for (i, k) in sKeys.enumerated() {
            let sx = pad + Double(i) * (sw + gap) + sw / 2
            pHome.frame(.shortcutTile, x: sx, y: sy, w: sw, h: 66, tap: k.3.hasPrefix("sh_sh") ? .openSheet : .navigatePage, targetPage: k.3)
            pHome.icon(k.0, x: sx, y: sy - 10, size: 22, tone: k.2, tap: k.3.hasPrefix("sh_sh") ? .openSheet : .navigatePage, targetPage: k.3)
            pHome.badge(k.1, x: sx, y: sy + 18, w: sw - 4, h: 18, style: .plainText, tone: .neutral, tap: k.3.hasPrefix("sh_sh") ? .openSheet : .navigatePage, targetPage: k.3)
        }

        // Dải Flash Sale + Đếm Ngược Thật
        pHome.badge("Flash Sale", x: pad + 52, y: 304, w: 92, h: 24, style: .solidPill, tone: .red)
        pHome.badge("00:00:00", x: pad + 148, y: 304, w: 84, h: 24, style: .countdown, tone: .red)
        pHome.badge("Bán chạy", x: cw - pad - 44, y: 304, w: 76, h: 22, style: .softPill, tone: .red)

        // Lưới Sản Phẩm 2 Cột (ProductCard Rời)
        let pw = (fullW - gap) / 2.0
        for i in 0..<2 {
            let px = (i == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            pHome.frame(.productCard, x: px, y: 422, w: pw, h: 192, tap: .navigatePage, targetPage: "sh_detail")
            pHome.badge(i == 0 ? "MALL" : "Yêu thích", x: px - pw / 2 + 40, y: 344, w: 68, h: 20, style: .solidPill, tone: i == 0 ? .red : .accent)
            pHome.badge("Freeship", x: px - pw / 2 + 44, y: 458, w: 72, h: 20, style: .softPill, tone: .green)
            pHome.badge("Giá gốc", x: px - pw / 2 + 42, y: 486, w: 66, h: 18, style: .strikePrice, tone: .neutral)
            pHome.badge("Đánh giá", x: px, y: 504, w: pw - 16, h: 20, style: .starRating, tone: .amber)
        }
        addShopeeDock(pHome, active: 0)

        // --- PAGE 2: CHI TIẾT SẢN PHẨM ---
        let pDet = PageCraft(id: "sh_detail", name: "Chi Tiết SP")
        pDet.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pDet.icon("arrowshape.turn.up.right.fill", x: cw - pad - 54, y: 44, size: 20, tone: .neutral, tap: .showToast, toast: "Chia sẻ sản phẩm")
        pDet.icon("cart.fill", x: cw - pad - 18, y: 44, size: 20, tone: .accent, tap: .navigatePage, targetPage: "sh_cart")

        pDet.frame(.media16x9, x: midX, y: 162, w: fullW, h: 184)
        pDet.badge("MALL", x: pad + 34, y: 278, w: 56, h: 22, style: .solidPill, tone: .red)
        pDet.badge("Chính hãng", x: pad + 120, y: 278, w: 102, h: 22, style: .iconPill, tone: .red, symbol: "checkmark.seal.fill")
        pDet.icon("heart", x: cw - pad - 20, y: 278, size: 22, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)

        pDet.badge("Giá gốc", x: pad + 42, y: 312, w: 72, h: 20, style: .strikePrice, tone: .neutral)
        pDet.badge("Đánh giá", x: pad + 146, y: 312, w: 112, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Còn hàng", x: cw - pad - 46, y: 312, w: 78, h: 22, style: .softPill, tone: .green)

        pDet.frame(.singleRow, x: midX, y: 364, w: fullW, h: 48, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.badge("Phân loại", x: pad + 56, y: 364, w: 84, h: 24, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.badge("Freeship Xtra", x: cw - pad - 82, y: 364, w: 102, h: 22, style: .softPill, tone: .cyan)
        pDet.icon("chevron.right", x: cw - pad - 18, y: 364, size: 14, tone: .neutral)

        pDet.frame(.singleRow, x: midX, y: 424, w: fullW, h: 52)
        pDet.frame(.avatarSmall, x: pad + 26, y: 424, w: 36, h: 36)
        pDet.badge("Xem Shop", x: pad + 98, y: 424, w: 84, h: 26, style: .outlinePill, tone: .accent)
        pDet.badge("Theo dõi", x: cw - pad - 54, y: 424, w: 84, h: 26, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đang theo dõi", altTone: .green)

        // Thanh Mua Hàng Đáy
        let buyY = ch - 46.0
        pDet.frame(.singleRow, x: midX, y: buyY, w: fullW, h: 54, radius: 16)
        pDet.icon("bubble.right.fill", x: pad + 26, y: buyY, size: 20, tone: .accent, tap: .showToast, toast: "Chat với Shop")
        pDet.badge("Thêm vào giỏ", x: midX - 20, y: buyY, w: 112, h: 36, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.badge("Mua ngay", x: cw - pad - 58, y: buyY, w: 98, h: 36, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant")

        // --- PAGE 3: GIỎ HÀNG ---
        let pCart = PageCraft(id: "sh_cart", name: "Giỏ Hàng")
        pCart.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pCart.badge("Giỏ hàng", x: midX, y: 44, w: 96, h: 24, style: .plainText, tone: .neutral)

        pCart.frame(.richRow, x: midX, y: 122, w: fullW, h: 86)
        pCart.icon("checkmark.square.fill", x: pad + 22, y: 122, size: 20, tone: .accent, tap: .toggleState, altSymbol: "square", altTone: .neutral)
        pCart.badge("MALL", x: pad + 96, y: 102, w: 56, h: 20, style: .solidPill, tone: .red)
        pCart.badge("Phân loại", x: pad + 110, y: 134, w: 80, h: 22, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_variant")
        pCart.frame(.stepperBox, x: cw - pad - 52, y: 134, w: 88, h: 30)

        pCart.frame(.voucherTicket, x: midX, y: 222, w: fullW, h: 72, tap: .openSheet, targetPage: "sh_sh_voucher")
        pCart.badge("Voucher", x: pad + 128, y: 210, w: 78, h: 22, style: .softPill, tone: .amber)
        pCart.badge("Freeship Xtra", x: pad + 142, y: 238, w: 102, h: 20, style: .softPill, tone: .cyan)
        pCart.icon("chevron.right", x: cw - pad - 18, y: 222, size: 14, tone: .neutral)

        pCart.badge("Thanh toán", x: midX, y: 318, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout")

        // --- PAGE 4: THANH TOÁN ---
        let pChk = PageCraft(id: "sh_checkout", name: "Thanh Toán")
        pChk.icon("chevron.left", x: pad + 14, y: 44, size: 20, tone: .neutral, tap: .goBack)
        pChk.badge("Thanh toán", x: midX, y: 44, w: 112, h: 24, style: .plainText, tone: .neutral)

        pChk.frame(.singleRow, x: midX, y: 104, w: fullW, h: 54)
        pChk.icon("mappin.and.ellipse", x: pad + 24, y: 104, size: 20, tone: .red)
        pChk.badge("Địa chỉ", x: pad + 82, y: 104, w: 72, h: 22, style: .plainText, tone: .neutral)
        pChk.icon("chevron.right", x: cw - pad - 18, y: 104, size: 14, tone: .neutral)

        pChk.frame(.singleRow, x: midX, y: 170, w: fullW, h: 52)
        pChk.icon("box.truck.fill", x: pad + 26, y: 170, size: 20, tone: .green)
        pChk.badge("Vận chuyển", x: pad + 96, y: 170, w: 92, h: 22, style: .plainText, tone: .neutral)
        pChk.badge("Nhanh", x: cw - pad - 44, y: 170, w: 66, h: 22, style: .softPill, tone: .cyan)

        pChk.frame(.singleRow, x: midX, y: 234, w: fullW, h: 52, tap: .openSheet, targetPage: "sh_sh_voucher")
        pChk.icon("ticket.fill", x: pad + 26, y: 234, size: 20, tone: .amber)
        pChk.badge("Voucher", x: pad + 88, y: 234, w: 76, h: 22, style: .softPill, tone: .amber)
        pChk.icon("chevron.right", x: cw - pad - 18, y: 234, size: 14, tone: .neutral)

        pChk.frame(.singleRow, x: midX, y: 298, w: fullW, h: 52)
        pChk.icon("wallet.pass.fill", x: pad + 26, y: 298, size: 20, tone: .accent)
        pChk.badge("ShopeePay", x: pad + 98, y: 298, w: 92, h: 22, style: .softPill, tone: .accent)
        pChk.badge("Tiền mặt", x: cw - pad - 54, y: 298, w: 80, h: 22, style: .outlinePill, tone: .neutral)

        pChk.badge("Đặt hàng", x: midX, y: 382, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_orders", toast: "Đặt hàng thành công")

        // --- PAGE 5: TÔI & ĐƠN MUA ---
        let pOrd = PageCraft(id: "sh_orders", name: "Đơn Mua")
        pOrd.frame(.headerBar, x: midX, y: 66, w: fullW, h: 86, accent: true, radius: 18)
        pOrd.frame(.avatarStory, x: pad + 34, y: 66, w: 48, h: 48)
        pOrd.badge("Yêu thích+", x: pad + 114, y: 66, w: 88, h: 24, style: .solidPill, tone: .red)

        // 4 Trạng Thái Đơn Mua
        let stItems: [(String, String, StudioSemanticTone)] = [
            ("doc.text.fill", "Chờ xác nhận", .amber),
            ("shippingbox.fill", "Chờ lấy hàng", .cyan),
            ("box.truck.fill", "Đang giao", .green),
            ("star.fill", "Đánh giá", .amber)
        ]
        for (i, st) in stItems.enumerated() {
            let sx = pad + Double(i) * (sw + gap) + sw / 2
            pOrd.frame(.shortcutTile, x: sx, y: 162, w: sw, h: 68)
            pOrd.icon(st.0, x: sx, y: 150, size: 22, tone: st.2)
            pOrd.badge(st.1, x: sx, y: 180, w: sw - 2, h: 16, style: .plainText, tone: .neutral)
        }

        // Thẻ Theo Dõi Đơn Đang Giao
        pOrd.frame(.heroCard, x: midX, y: 288, w: fullW, h: 146)
        pOrd.badge("Đang giao", x: pad + 62, y: 242, w: 96, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pOrd.badge("Freeship", x: cw - pad - 52, y: 242, w: 78, h: 22, style: .softPill, tone: .green)
        pOrd.frame(.progressThin, x: midX, y: 286, w: fullW - 32, h: 14, motion: .progressRun)
        pOrd.badge("Đã giao", x: pad + 54, y: 330, w: 82, h: 28, style: .softPill, tone: .green, tap: .showToast, toast: "Xác nhận đã nhận hàng")
        pOrd.badge("Đã hủy", x: cw - pad - 52, y: 330, w: 78, h: 28, style: .softPill, tone: .red, tap: .openAlert, altText: "Hủy đơn mua?", toast: "Xác nhận hủy đơn hàng này")
        addShopeeDock(pOrd, active: 4)

        // --- SHEET 1: CHỌN PHÂN LOẠI ---
        let shVar = PageCraft(id: "sh_sh_variant", name: "Phân Loại", kind: .sheet, sheetHeight: 310)
        shVar.frame(.iconBoxLarge, x: pad + 36, y: 58, w: 56, h: 56)
        shVar.badge("Còn hàng", x: pad + 114, y: 48, w: 82, h: 22, style: .softPill, tone: .green)
        shVar.badge("Phân loại", x: pad + 114, y: 74, w: 82, h: 22, style: .outlinePill, tone: .neutral)
        shVar.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .neutral, tap: .goBack)

        shVar.badge("MALL", x: pad + 44, y: 132, w: 68, h: 30, style: .solidPill, tone: .red, tap: .toggleState, altText: "Đã chọn", altTone: .green)
        shVar.badge("Chính hãng", x: pad + 144, y: 132, w: 108, h: 30, style: .iconPill, tone: .red, symbol: "checkmark.seal.fill")

        shVar.badge("Số lượng", x: pad + 46, y: 186, w: 80, h: 22, style: .plainText, tone: .neutral)
        shVar.frame(.stepperBox, x: cw - pad - 52, y: 186, w: 94, h: 32)

        shVar.badge("Thêm vào giỏ", x: pad + (fullW - 10) / 4, y: 248, w: (fullW - 10) / 2, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sh_cart")
        shVar.badge("Mua ngay", x: cw - pad - (fullW - 10) / 4, y: 248, w: (fullW - 10) / 2, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout")

        // --- SHEET 2: SHOPEE VOUCHER ---
        let shVou = PageCraft(id: "sh_sh_voucher", name: "Shopee Voucher", kind: .sheet, sheetHeight: 310)
        shVou.badge("Voucher", x: pad + 48, y: 34, w: 82, h: 24, style: .softPill, tone: .amber)
        shVou.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .neutral, tap: .goBack)

        shVou.frame(.voucherTicket, x: midX, y: 102, w: fullW, h: 70)
        shVou.badge("Freeship Xtra", x: pad + 142, y: 102, w: 106, h: 24, style: .softPill, tone: .cyan)
        shVou.icon("checkmark.circle.fill", x: cw - pad - 24, y: 102, size: 22, tone: .accent, tap: .toggleState, altSymbol: "circle", altTone: .neutral)

        shVou.frame(.voucherTicket, x: midX, y: 182, w: fullW, h: 70)
        shVou.badge("Hoàn tiền", x: pad + 132, y: 182, w: 88, h: 24, style: .softPill, tone: .cyan)
        shVou.icon("circle", x: cw - pad - 24, y: 182, size: 22, tone: .neutral, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .accent)

        shVou.badge("Xác nhận", x: midX, y: 254, w: fullW - 12, h: 42, style: .solidPill, tone: .accent, tap: .goBack)

        return [pHome.build(), pDet.build(), pCart.build(), pChk.build(), pOrd.build(), shVar.build(), shVou.build()]
    }

    // =========================================================================
    // 1. TIKTOK LIVE — 5 FULL SCREENS + 3 INTERACTIVE BOTTOM SHEETS!
    // =========================================================================
    private static func buildTikTokApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockY = ch - 44.0

        func addTikTokDock(_ p: PageCraft, active: Int) {
            p.frame(.singleRow, x: midX, y: dockY, w: fullW, h: 52, radius: 16)
            let step = fullW / 5.0
            p.icon("house.fill", x: pad + step * 0.5, y: dockY, size: 24, tone: active == 0 ? .accent : .neutral, tap: active == 0 ? .none : .navigatePage, targetPage: "tt_feed")
            p.icon("tv.fill", x: pad + step * 1.5, y: dockY, size: 24, tone: active == 1 ? .red : .neutral, tap: active == 1 ? .none : .navigatePage, targetPage: "tt_live")
            p.frame(.miniBtnPrimary, x: midX, y: dockY, w: 46, h: 30, accent: true, radius: 9, tap: .navigatePage, targetPage: "tt_create")
            p.icon("plus", x: midX, y: dockY, size: 17, tone: .neutral, tap: .navigatePage, targetPage: "tt_create")
            p.icon("bubble.right.fill", x: pad + step * 3.5, y: dockY, size: 24, tone: active == 3 ? .accent : .neutral, tap: active == 3 ? .none : .navigatePage, targetPage: "tt_inbox")
            if active != 3 {
                p.badge("5", x: pad + step * 3.5 + 12, y: dockY - 10, w: 18, h: 18, style: .counterDot, tone: .red)
            }
            p.icon("person.fill", x: pad + step * 4.5, y: dockY, size: 24, tone: active == 4 ? .accent : .neutral, tap: active == 4 ? .none : .navigatePage, targetPage: "tt_profile")
        }

        // --- PAGE 1: FEED (Dành cho bạn) ---
        let pFeed = PageCraft(id: "tt_feed", name: "Dành Cho Bạn")
        let videoH = max(420, ch - 110)
        let videoY = 22 + videoH / 2
        pFeed.frame(.tallContainer, x: midX, y: videoY, w: fullW, h: videoH, radius: 20)

        let topY = 48.0
        pFeed.icon("tv.fill", x: pad + 26, y: topY, size: 22, tone: .red, tap: .navigatePage, targetPage: "tt_live", toast: "Đang vào phòng LIVE")
        pFeed.badge("Đang Follow", x: midX - 52, y: topY, w: 96, h: 24, style: .plainText, tone: .neutral, tap: .toggleState, altText: "Bạn bè", altTone: .cyan)
        pFeed.badge("Dành cho bạn", x: midX + 48, y: topY, w: 106, h: 24, style: .plainText, tone: .accent)
        pFeed.icon("magnifyingglass", x: cw - pad - 24, y: topY, size: 22, tone: .neutral, tap: .showToast, toast: "Tìm kiếm xu hướng #ZeroStudio")

        // Right Action Rail (All Live Interactive!)
        let railX = cw - pad - 30
        let ry = videoY + 6
        pFeed.frame(.avatarSmall, x: railX, y: ry - 90, w: 46, h: 46, tap: .navigatePage, targetPage: "tt_profile")
        pFeed.icon("plus.circle.fill", x: railX, y: ry - 66, size: 20, tone: .red, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green, toast: "Đã Follow @studio.live ✓")

        pFeed.icon("heart", x: railX, y: ry - 22, size: 32, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thả tim ❤️")
        pFeed.badge("128K", x: railX, y: ry + 4, w: 54, h: 18, style: .plainText, tone: .neutral, tap: .toggleState, altText: "128.1K", altTone: .red)

        pFeed.icon("bubble.left.fill", x: railX, y: ry + 42, size: 30, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_comment")
        pFeed.badge("4.2K", x: railX, y: ry + 68, w: 54, h: 18, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_comment")

        pFeed.icon("bookmark", x: railX, y: ry + 104, size: 28, tone: .neutral, tap: .toggleState, altSymbol: "bookmark.fill", altTone: .amber, toast: "Đã lưu vào Yêu thích ⭐")
        pFeed.badge("18.5K", x: railX, y: ry + 128, w: 56, h: 18, style: .plainText, tone: .neutral)

        pFeed.icon("arrowshape.turn.up.right.fill", x: railX, y: ry + 162, size: 28, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_share")
        pFeed.badge("9.4K", x: railX, y: ry + 186, w: 54, h: 18, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_share")

        pFeed.frame(.circleIcon, x: railX, y: ry + 224, w: 38, h: 38, tap: .showToast, toast: "Nhạc nền: Âm thanh gốc - Studio")
        pFeed.icon("music.note", x: railX, y: ry + 224, size: 18, tone: .cyan, tap: .showToast, toast: "Nhạc nền: Âm thanh gốc - Studio")

        let botY = videoY + videoH / 2 - 58
        pFeed.badge("@studio.live", x: pad + 72, y: botY - 22, w: 120, h: 24, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tt_profile")
        pFeed.icon("checkmark.seal.fill", x: pad + 138, y: botY - 22, size: 18, tone: .cyan)
        pFeed.badge("LIVE · Chạm xem ngay", x: pad + 88, y: botY + 6, w: 150, h: 24, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "tt_live")
        pFeed.badge("Âm thanh gốc", x: pad + 78, y: botY + 34, w: 132, h: 24, style: .iconPill, tone: .neutral, symbol: "music.note")
        addTikTokDock(pFeed, active: 0)

        // --- PAGE 2: PHÒNG LIVE (Bấm Tặng Quà → Bung Bảng Chọn Quà!) ---
        let pLive = PageCraft(id: "tt_live", name: "Phòng LIVE")
        pLive.frame(.tallContainer, x: midX, y: videoY, w: fullW, h: videoH, radius: 20)
        pLive.frame(.singleRow, x: pad + 92, y: 50, w: 162, h: 38, radius: 19, tap: .navigatePage, targetPage: "tt_profile")
        pLive.badge("@studio.live", x: pad + 80, y: 50, w: 102, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tt_profile")
        pLive.badge("Follow", x: pad + 148, y: 50, w: 56, h: 22, style: .solidPill, tone: .red, tap: .toggleState, altText: "✓", altTone: .green, toast: "Đã Follow Chủ Phòng!")
        pLive.badge("14.8K LIVE", x: cw - pad - 92, y: 50, w: 88, h: 26, style: .dotPill, tone: .red, motion: .pulse)
        pLive.icon("xmark.circle.fill", x: cw - pad - 24, y: 50, size: 26, tone: .neutral, tap: .goBack)

        let liveBot = videoY + videoH / 2 - 44
        pLive.badge("Khách VIP vừa tặng Hoa Hồng 🌹", x: pad + 122, y: liveBot - 76, w: 222, h: 26, style: .softPill, tone: .amber)
        pLive.badge("@minh: Giao diện mượt quá!", x: pad + 112, y: liveBot - 44, w: 204, h: 24, style: .softPill, tone: .neutral)
        pLive.frame(.inputField, x: pad + 102, y: liveBot, w: 184, h: 40, radius: 20, tap: .openSheet, targetPage: "tt_sh_comment")
        pLive.badge("Bình luận...", x: pad + 64, y: liveBot, w: 94, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_comment")
        pLive.frame(.miniBtnPrimary, x: cw - pad - 86, y: liveBot, w: 68, h: 40, accent: true, radius: 20, tap: .openSheet, targetPage: "tt_sh_gift")
        pLive.icon("gift.fill", x: cw - pad - 86, y: liveBot, size: 22, tone: .amber, tap: .openSheet, targetPage: "tt_sh_gift")
        pLive.icon("heart.fill", x: cw - pad - 28, y: liveBot, size: 30, tone: .red, tap: .showToast, toast: "Đã gửi 10 Tim cho LIVE ❤️")
        addTikTokDock(pLive, active: 1)

        // --- PAGE 3: HỒ SƠ CREATOR (Follow · Nhắn Tin · Video Lưới quay về Feed) ---
        let pProf = PageCraft(id: "tt_profile", name: "Hồ Sơ")
        pProf.icon("chevron.left.circle.fill", x: pad + 20, y: 46, size: 26, tone: .neutral, tap: .goBack)
        pProf.badge("@studio.live", x: midX, y: 46, w: 132, h: 24, style: .plainText, tone: .neutral)
        pProf.icon("arrowshape.turn.up.right.fill", x: cw - pad - 20, y: 46, size: 22, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_share")

        pProf.frame(.avatarLarge, x: midX, y: 118, w: 82, h: 82)
        pProf.badge("ZERO STUDIO", x: midX, y: 174, w: 140, h: 24, style: .iconPill, tone: .cyan, symbol: "checkmark.seal.fill")
        pProf.badge("124 Follow", x: midX - 104, y: 210, w: 92, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("2.4M Follower", x: midX, y: 210, w: 108, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("18.9M Thích", x: midX + 104, y: 210, w: 96, h: 22, style: .plainText, tone: .neutral)

        pProf.badge("Follow", x: midX - 66, y: 252, w: 122, h: 36, style: .solidPill, tone: .red, tap: .toggleState, altText: "Đang Follow ✓", altTone: .green, toast: "Đã cập nhật Follow!")
        pProf.badge("Nhắn tin", x: midX + 66, y: 252, w: 116, h: 36, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "tt_inbox")

        let gW = (fullW - 12) / 3.0
        for row in 0..<2 {
            for col in 0..<3 {
                let gx = pad + Double(col) * (gW + 6) + gW / 2
                let gy = 344.0 + Double(row) * 126.0
                pProf.frame(.bentoTall, x: gx, y: gy, w: gW, h: 118, radius: 10, tap: .navigatePage, targetPage: "tt_feed")
                pProf.icon("play.fill", x: gx - gW / 2 + 16, y: gy + 42, size: 13, tone: .neutral, tap: .navigatePage, targetPage: "tt_feed")
                pProf.badge("\(12 + row * 7 + col)K", x: gx, y: gy + 42, w: 46, h: 16, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tt_feed")
            }
        }
        addTikTokDock(pProf, active: 4)

        // --- PAGE 4: QUAY & ĐĂNG VIDEO ---
        let pCreate = PageCraft(id: "tt_create", name: "Đăng Video")
        pCreate.frame(.tallContainer, x: midX, y: videoY, w: fullW, h: videoH, radius: 20)
        pCreate.icon("xmark.circle.fill", x: pad + 26, y: 50, size: 28, tone: .neutral, tap: .goBack)
        pCreate.badge("Âm thanh hot", x: midX, y: 50, w: 136, h: 28, style: .iconPill, tone: .cyan, symbol: "music.note", tap: .showToast, toast: "Đã gắn nhạc Xu Hướng 🎵")
        pCreate.badge("15s", x: midX - 58, y: dockY - 124, w: 48, h: 24, style: .softPill, tone: .neutral, tap: .toggleState, altText: "15s ✓", altTone: .accent)
        pCreate.badge("60s", x: midX, y: dockY - 124, w: 48, h: 24, style: .solidPill, tone: .accent)
        pCreate.badge("LIVE", x: midX + 58, y: dockY - 124, w: 54, h: 24, style: .softPill, tone: .red, tap: .navigatePage, targetPage: "tt_live")
        pCreate.frame(.avatarLarge, x: midX, y: dockY - 62, w: 68, h: 68, accent: true, tap: .toggleState, toast: "Đang quay video...")
        pCreate.badge("Đăng Ngay", x: cw - pad - 58, y: dockY - 62, w: 92, h: 32, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "tt_feed", toast: "Đã đăng video lên Dành cho bạn ✓")
        addTikTokDock(pCreate, active: 2)

        // --- PAGE 5: HỘP THƯ ---
        let pInbox = PageCraft(id: "tt_inbox", name: "Hộp Thư")
        pInbox.badge("Hộp thư", x: midX, y: 46, w: 112, h: 26, style: .plainText, tone: .neutral)
        let senders = ["Hệ thống TikTok", "@studio.live", "Khách hàng VIP", "Bạn bè mới"]
        let previews = ["Video của bạn đạt 128K view!", "Cảm ơn bạn đã Follow ❤️", "Nhắn tin hỏi gói dịch vụ", "Đã thích bình luận của bạn"]
        for i in 0..<4 {
            let iy = 122.0 + Double(i) * 82.0
            pInbox.frame(.richRow, x: midX, y: iy, w: fullW, h: 70, tap: .openSheet, targetPage: "tt_sh_comment")
            pInbox.badge(senders[i], x: pad + 124, y: iy - 12, w: 148, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "tt_sh_comment")
            pInbox.badge(previews[i], x: pad + 146, y: iy + 12, w: 194, h: 18, style: .plainText, tone: .cyan, tap: .openSheet, targetPage: "tt_sh_comment")
            if i < 2 {
                pInbox.badge("\(i + 3)", x: cw - pad - 24, y: iy, w: 30, h: 22, style: .solidPill, tone: .red)
            }
        }
        addTikTokDock(pInbox, active: 3)

        // --- SHEET 1: BẢNG BÌNH LUẬN ---
        let shCmt = PageCraft(id: "tt_sh_comment", name: "Bảng Bình Luận", kind: .sheet, sheetHeight: 370)
        shCmt.badge("4.2K bình luận", x: midX, y: 34, w: 136, h: 22, style: .plainText, tone: .neutral)
        shCmt.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        let cmts = ["@linh: Quá xịn luôn bà ơi!", "@nam.dev: Đúc IPA mượt ghê", "@tuan: Xin link tải app với!"]
        for i in 0..<3 {
            let cy = 96.0 + Double(i) * 64.0
            shCmt.frame(.singleRow, x: midX, y: cy, w: fullW, h: 52)
            shCmt.badge(cmts[i], x: pad + 122, y: cy, w: 220, h: 22, style: .plainText, tone: .neutral)
            shCmt.icon("heart", x: cw - pad - 24, y: cy, size: 20, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
        }
        shCmt.frame(.inputField, x: pad + (fullW - 84) / 2, y: 316, w: fullW - 84, h: 42, radius: 21)
        shCmt.badge("Gửi", x: cw - pad - 36, y: 316, w: 68, h: 36, style: .solidPill, tone: .red, tap: .goBack, toast: "Đã đăng bình luận của bạn ✓")

        // --- SHEET 2: BẢNG CHIA SẺ ---
        let shShare = PageCraft(id: "tt_sh_share", name: "Bảng Chia Sẻ", kind: .sheet, sheetHeight: 280)
        shShare.badge("Gửi đến", x: midX, y: 34, w: 100, h: 22, style: .plainText, tone: .neutral)
        shShare.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        let shActs = [("link", "Sao chép link", StudioSemanticTone.cyan), ("paperplane.fill", "Gửi bạn bè", .accent), ("arrow.down.circle.fill", "Lưu video", .green), ("flag.fill", "Báo cáo", .red)]
        let shStep = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let sx = pad + shStep * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: sx, y: 112, w: 54, h: 54, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: sx, y: 112, size: 24, tone: a.2, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.badge(a.1, x: sx, y: 158, w: shStep - 4, h: 18, style: .plainText, tone: .neutral)
        }
        shShare.badge("Đóng", x: midX, y: 224, w: fullW - 24, h: 38, style: .outlinePill, tone: .neutral, tap: .goBack)

        // --- SHEET 3: BẢNG QUÀ LIVE (Chained inside LIVE room!) ---
        let shGift = PageCraft(id: "tt_sh_gift", name: "Bảng Tặng Quà", kind: .sheet, sheetHeight: 330)
        shGift.badge("Tặng Quà LIVE", x: pad + 72, y: 34, w: 128, h: 22, style: .plainText, tone: .neutral)
        shGift.badge("9.999 Xu", x: cw - pad - 68, y: 34, w: 84, h: 24, style: .softPill, tone: .amber)
        let gifts = [("heart.fill", "Hoa Hồng · 1 xu", StudioSemanticTone.red), ("sparkles", "Pháo Hoa · 99 xu", .cyan), ("crown.fill", "Vương Miện · 500 xu", .amber), ("flame.fill", "Siêu Xe · 2999 xu", .purple)]
        let gw = (fullW - 10) / 2.0
        for i in 0..<4 {
            let gx = (i % 2 == 0) ? (pad + gw / 2) : (cw - pad - gw / 2)
            let gy = (i < 2) ? 104.0 : 190.0
            shGift.frame(.bentoSquare, x: gx, y: gy, w: gw, h: 74, tap: .goBack, toast: "Đã gửi \(gifts[i].1) 🎉")
            shGift.icon(gifts[i].0, x: gx, y: gy - 12, size: 24, tone: gifts[i].2, tap: .goBack, toast: "Đã gửi \(gifts[i].1) 🎉")
            shGift.badge(gifts[i].1, x: gx, y: gy + 18, w: gw - 12, h: 18, style: .plainText, tone: .neutral, tap: .goBack, toast: "Đã gửi \(gifts[i].1) 🎉")
        }
        shGift.badge("Nạp Thêm Xu", x: midX, y: 274, w: fullW - 24, h: 38, style: .solidPill, tone: .amber, tap: .showToast, toast: "Đã nạp +5.000 Xu thành công ✓")

        return [pFeed.build(), pLive.build(), pProf.build(), pCreate.build(), pInbox.build(), shCmt.build(), shShare.build(), shGift.build()]
    }

    // =========================================================================
    // 2. ADMIN / ZERO DEPLOY CONSOLE — 5 FULL SCREENS + 3 BOTTOM SHEETS!
    // =========================================================================
    private static func buildAdminDeployApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0

        func addAdminHeader(_ p: PageCraft, activeTab: Int) {
            p.frame(.singleRow, x: midX, y: 48, w: fullW, h: 52)
            p.icon("circle.fill", x: pad + 18, y: 48, size: 10, tone: .green, motion: .pulse)
            p.badge("@admin · \(theme.name)", x: pad + 104, y: 48, w: 152, h: 22, style: .plainText, tone: .neutral)
            p.badge("Tài khoản", x: cw - pad - 54, y: 48, w: 92, h: 28, style: .iconPill, tone: .cyan, symbol: "person.3.fill", tap: .openSheet, targetPage: "ad_sh_acc")

            let gap = 7.0
            let tabW = (fullW - gap * 4) / 5.0
            let tabY = 108.0
            let items = [
                ("hammer.fill", "ad_ipa"),
                ("server.rack", "ad_srv"),
                ("cloud.fill", "ad_render"),
                ("cylinder.split.1x2.fill", "ad_neon"),
                ("folder.fill", "ad_files")
            ]
            for (i, it) in items.enumerated() {
                let tx = pad + Double(i) * (tabW + gap) + tabW / 2
                p.frame(.shortcutTile, x: tx, y: tabY, w: tabW, h: 48, accent: i == activeTab, tap: i == activeTab ? .none : .navigatePage, targetPage: it.1)
                p.icon(it.0, x: tx, y: tabY, size: 20, tone: i == activeTab ? .neutral : .cyan, tap: i == activeTab ? .none : .navigatePage, targetPage: it.1)
            }
        }

        // --- PAGE 1: IPA BUILDER ---
        let pIpa = PageCraft(id: "ad_ipa", name: "Đúc IPA")
        addAdminHeader(pIpa, activeTab: 0)
        pIpa.frame(.tallContainer, x: midX, y: 368, w: fullW, h: 432)
        pIpa.badge("ĐÚC FILE .IPA TỰ ĐỘNG", x: pad + 104, y: 180, w: 182, h: 24, style: .iconPill, tone: .cyan, symbol: "hammer.fill")
        pIpa.badge("28s", x: cw - pad - 38, y: 180, w: 50, h: 24, style: .softPill, tone: .amber)

        pIpa.frame(.inputField, x: midX, y: 228, w: fullW - 24, h: 42, tap: .navigatePage, targetPage: "ad_files")
        pIpa.icon("lock.fill", x: pad + 32, y: 228, size: 15, tone: .cyan)
        pIpa.badge("zero-studio-ios", x: pad + 112, y: 228, w: 136, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ad_files")
        pIpa.badge("main", x: cw - pad - 48, y: 228, w: 54, h: 22, style: .outlinePill, tone: .neutral)

        pIpa.frame(.sunkenPanel, x: midX, y: 286, w: fullW - 24, h: 52, tap: .navigatePage, targetPage: "ad_files")
        pIpa.icon("checkmark.seal.fill", x: pad + 34, y: 286, size: 24, tone: .green)
        pIpa.badge("ZERO_STUDIO_v2.4.zip", x: pad + 138, y: 286, w: 168, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ad_files")

        pIpa.badge("Thay sạch nhánh khi đẩy", x: pad + 104, y: 340, w: 176, h: 22, style: .plainText, tone: .neutral)
        pIpa.frame(.switchToggle, x: cw - pad - 42, y: 340, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState, toast: "Đã đổi chế độ Thay sạch nhánh")

        pIpa.badge("Tự lọc log khi đúc lỗi", x: pad + 96, y: 378, w: 162, h: 22, style: .plainText, tone: .neutral)
        pIpa.frame(.switchToggle, x: cw - pad - 42, y: 378, w: 48, h: 26, accent: false, toggled: true, tap: .toggleState, toast: "Đã đổi chế độ Tự lọc log")

        let bw1 = (fullW - 34) * 0.64
        let bw2 = (fullW - 34) * 0.36
        pIpa.frame(.miniBtnSub, x: pad + 12 + bw1 / 2, y: 432, w: bw1, h: 46, tap: .toggleState, toast: "Đã đổi trạng thái Theo Dõi")
        pIpa.badge("Dừng Theo Dõi", x: pad + 12 + bw1 / 2, y: 432, w: 132, h: 26, style: .iconPill, tone: .amber, symbol: "stop.fill", tap: .toggleState, altText: "Đẩy & Đúc Ngay", altTone: .green, toast: "Đã chuyển trạng thái Build!")

        pIpa.frame(.miniBtnSub, x: cw - pad - 12 - bw2 / 2, y: 432, w: bw2, h: 46, tap: .openSheet, targetPage: "ad_sh_cancel")
        pIpa.icon("xmark.circle.fill", x: cw - pad - 12 - bw2 / 2, y: 423, size: 18, tone: .red, tap: .openSheet, targetPage: "ad_sh_cancel")
        pIpa.badge("Hủy Cloud", x: cw - pad - 12 - bw2 / 2, y: 442, w: 80, h: 18, style: .plainText, tone: .red, tap: .openSheet, targetPage: "ad_sh_cancel")

        let halfB = (fullW - 34) / 2.0
        pIpa.badge("Tải Log Gần Nhất", x: pad + 12 + halfB / 2, y: 484, w: halfB, h: 34, style: .iconPill, tone: .amber, symbol: "arrow.down.doc.fill", tap: .openSheet, targetPage: "ad_sh_log")
        pIpa.badge("Lịch Sử Phiên", x: cw - pad - 12 - halfB / 2, y: 484, w: halfB, h: 34, style: .iconPill, tone: .neutral, symbol: "clock.arrow.circlepath", tap: .navigatePage, targetPage: "ad_render")

        pIpa.badge("Xcode đang biên dịch ARM64...", x: pad + 122, y: 528, w: 206, h: 22, style: .iconPill, tone: .cyan, symbol: "arrow.triangle.2.circlepath", motion: .spin)
        pIpa.badge("49%", x: cw - pad - 38, y: 528, w: 46, h: 20, style: .plainText, tone: .cyan)
        pIpa.frame(.progressThin, x: midX, y: 554, w: fullW - 28, h: 14, motion: .progressRun)

        // --- PAGE 2: SERVER ---
        let pSrv = PageCraft(id: "ad_srv", name: "Server")
        addAdminHeader(pSrv, activeTab: 1)
        let srvs = [("admin-core-api", "ONLINE · 24ms", StudioSemanticTone.green), ("render-worker-01", "ONLINE · 41ms", .green), ("backup-node-sg", "Đang ngủ", .amber)]
        for i in 0..<3 {
            let sy = 194.0 + Double(i) * 96.0
            pSrv.frame(.mediumBanner, x: midX, y: sy, w: fullW, h: 82)
            pSrv.icon("server.rack", x: pad + 26, y: sy - 12, size: 22, tone: .cyan)
            pSrv.badge(srvs[i].0, x: pad + 114, y: sy - 14, w: 146, h: 22, style: .plainText, tone: .neutral)
            pSrv.badge(srvs[i].1, x: cw - pad - 68, y: sy - 14, w: 108, h: 22, style: .dotPill, tone: srvs[i].2, tap: .toggleState, altText: "ONLINE · 18ms", altTone: .green, toast: "Đã đánh thức \(srvs[i].0) ⚡")
            pSrv.badge("Đánh thức", x: pad + 68, y: sy + 20, w: 96, h: 24, style: .softPill, tone: .cyan, tap: .showToast, toast: "Đang gửi lệnh Wake tới \(srvs[i].0)...")
            pSrv.badge("Xem Log", x: cw - pad - 54, y: sy + 20, w: 80, h: 24, style: .outlinePill, tone: .amber, tap: .openSheet, targetPage: "ad_sh_log")
        }

        // --- PAGE 3: RENDER ---
        let pRen = PageCraft(id: "ad_render", name: "Render Cloud")
        addAdminHeader(pRen, activeTab: 2)
        pRen.frame(.heroCard, x: midX, y: 230, w: fullW, h: 152)
        pRen.badge("Render Free Tier · Auto Wake", x: pad + 124, y: 182, w: 214, h: 24, style: .iconPill, tone: .cyan, symbol: "cloud.fill")
        pRen.badge("Deploy #142 · Xanh ✓", x: pad + 98, y: 224, w: 162, h: 24, style: .dotPill, tone: .green)
        pRen.badge("Deploy Lại Ngay", x: midX, y: 274, w: fullW - 36, h: 36, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đang Deploy Cloud...", altTone: .amber, toast: "Đã kích hoạt Deploy trên Render 🚀")
        pRen.badge("Mở Nhật Ký Build", x: midX, y: 344, w: fullW, h: 42, style: .iconPill, tone: .amber, symbol: "arrow.down.doc.fill", tap: .openSheet, targetPage: "ad_sh_log")

        // --- PAGE 4: NEON DB ---
        let pNeon = PageCraft(id: "ad_neon", name: "Neon DB")
        addAdminHeader(pNeon, activeTab: 3)
        pNeon.frame(.heroCard, x: midX, y: 230, w: fullW, h: 154)
        pNeon.badge("PostgreSQL 16 · SSL Ready", x: pad + 122, y: 182, w: 206, h: 24, style: .iconPill, tone: .green, symbol: "cylinder.split.1x2.fill")
        pNeon.badge("Dung lượng: 48MB / 512MB", x: pad + 114, y: 222, w: 192, h: 22, style: .plainText, tone: .neutral)
        pNeon.frame(.progressThin, x: midX, y: 256, w: fullW - 36, h: 14)
        pNeon.badge("Sao Lưu Dữ Liệu Ngay", x: midX, y: 290, w: fullW - 36, h: 34, style: .solidPill, tone: .green, tap: .showToast, toast: "Đã tạo Snapshot Neon DB thành công ✓")

        // --- PAGE 5: KHO TỆP ---
        let pFiles = PageCraft(id: "ad_files", name: "Kho Tệp")
        addAdminHeader(pFiles, activeTab: 4)
        let zips = ["ZERO_STUDIO_v2.4.zip", "ADMIN_PRO_v3.1.zip", "CLIENT_TOOL_v1.8.zip"]
        for i in 0..<3 {
            let fy = 192.0 + Double(i) * 74.0
            pFiles.frame(.singleRow, x: midX, y: fy, w: fullW, h: 60, tap: .navigatePage, targetPage: "ad_ipa", toast: "Đã chọn \(zips[i]) để đúc IPA")
            pFiles.icon("folder.fill", x: pad + 26, y: fy, size: 22, tone: .cyan, tap: .navigatePage, targetPage: "ad_ipa")
            pFiles.badge(zips[i], x: pad + 132, y: fy, w: 168, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ad_ipa", toast: "Đã chọn \(zips[i])")
            pFiles.badge("Dùng", x: cw - pad - 38, y: fy, w: 54, h: 26, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "ad_ipa", toast: "Đã nạp \(zips[i]) ✓")
        }

        // --- SHEET 1: XÁC NHẬN HỦY CLOUD ---
        let shCancel = PageCraft(id: "ad_sh_cancel", name: "Xác Nhận Hủy", kind: .sheet, sheetHeight: 270)
        shCancel.icon("xmark.circle.fill", x: midX, y: 58, size: 42, tone: .red)
        shCancel.badge("Hủy tiến trình đúc IPA trên Cloud?", x: midX, y: 108, w: fullW - 24, h: 24, style: .plainText, tone: .neutral)
        shCancel.badge("Xác Nhận Hủy Ngay", x: midX, y: 162, w: fullW - 28, h: 40, style: .solidPill, tone: .red, tap: .goBack, toast: "Đã gửi lệnh hủy GitHub Actions ✓")
        shCancel.badge("Giữ Lại & Tiếp Tục", x: midX, y: 214, w: fullW - 28, h: 38, style: .outlinePill, tone: .neutral, tap: .goBack)

        // --- SHEET 2: XEM LOG LỖI ---
        let shLog = PageCraft(id: "ad_sh_log", name: "Nhật Ký Log", kind: .sheet, sheetHeight: 330)
        shLog.badge("Nhật ký GitHub Actions", x: pad + 98, y: 34, w: 174, h: 22, style: .plainText, tone: .amber)
        shLog.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shLog.frame(.sunkenPanel, x: midX, y: 152, w: fullW, h: 172)
        shLog.badge("[1/3] xcodegen generate · OK", x: pad + 114, y: 98, w: 204, h: 20, style: .plainText, tone: .green)
        shLog.badge("[2/3] xcodebuild ARM64 · OK", x: pad + 114, y: 132, w: 204, h: 20, style: .plainText, tone: .cyan)
        shLog.badge("[3/3] Package IPA · 100%", x: pad + 104, y: 166, w: 184, h: 20, style: .plainText, tone: .green)
        shLog.badge("Sao Chép Toàn Bộ Log", x: midX, y: 274, w: fullW - 24, h: 38, style: .solidPill, tone: .amber, tap: .goBack, toast: "Đã sao chép Log vào bộ nhớ tạm ✓")

        // --- SHEET 3: TÀI KHOẢN KEYCHAIN ---
        let shAcc = PageCraft(id: "ad_sh_acc", name: "Tài Khoản", kind: .sheet, sheetHeight: 290)
        shAcc.badge("Kết nối GitHub · Render · Neon", x: pad + 124, y: 34, w: 220, h: 22, style: .plainText, tone: .cyan)
        shAcc.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shAcc.badge("GitHub Token · Đã lưu Keychain", x: midX, y: 94, w: fullW - 20, h: 34, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill")
        shAcc.badge("Render API · Đang hoạt động", x: midX, y: 140, w: fullW - 20, h: 34, style: .iconPill, tone: .cyan, symbol: "cloud.fill")
        shAcc.badge("Kiểm Tra Kết Nối", x: midX, y: 214, w: fullW - 24, h: 40, style: .solidPill, tone: .accent, tap: .goBack, toast: "Tất cả 3 kết nối đều XANH ✓")

        return [pIpa.build(), pSrv.build(), pRen.build(), pNeon.build(), pFiles.build(), shCancel.build(), shLog.build(), shAcc.build()]
    }

    // =========================================================================
    // 3. VÍ ĐIỆN TỬ & NGÂN HÀNG — 5 FULL SCREENS + 2 SHEETS (END-TO-END PAY FLOW!)
    // =========================================================================
    private static func buildWalletBankApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("house.fill", "wb_home"), ("qrcode.viewfinder", "wb_qr"), ("doc.text.fill", "wb_hist"), ("gift.fill", "wb_vip")]

        // --- PAGE 1: TRANG CHỦ VÍ ---
        let pHome = PageCraft(id: "wb_home", name: "Trang Chủ")
        pHome.frame(.avatarSmall, x: pad + 20, y: 44, w: 38, h: 38)
        pHome.badge("Xin chào · \(theme.name)", x: pad + 114, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        pHome.icon("qrcode.viewfinder", x: cw - pad - 54, y: 44, size: 22, tone: .accent, tap: .navigatePage, targetPage: "wb_qr")
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 44, size: 22, tone: .red, tap: .showToast, toast: "Bạn có 2 ưu đãi mới!")

        pHome.frame(.heroCard, x: midX, y: 152, w: fullW, h: 150)
        pHome.badge("Số dư khả dụng", x: pad + 76, y: 106, w: 124, h: 22, style: .plainText, tone: .neutral)
        pHome.badge("VIP 3", x: cw - pad - 44, y: 106, w: 62, h: 24, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "wb_vip")
        pHome.badge("12.850.000đ", x: pad + 92, y: 146, w: 156, h: 28, style: .softPill, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .neutral)
        pHome.icon("eye.fill", x: cw - pad - 34, y: 146, size: 20, tone: .neutral, tap: .toggleState, altSymbol: "eye.slash.fill", altTone: .neutral, toast: "Chạm vào số dư để ẩn/hiện")
        pHome.badge("+ Nạp Tiền", x: pad + 74, y: 196, w: 116, h: 32, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "wb_qr")
        pHome.badge("Chuyển tiền", x: pad + 196, y: 196, w: 112, h: 32, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "wb_transfer")

        let gap = 10.0
        let sw = (fullW - gap * 3) / 4.0
        let sy = 272.0
        let scs = [("arrow.down.circle.fill", "wb_qr", StudioSemanticTone.green), ("arrow.up.circle.fill", "wb_transfer", .amber), ("qrcode.viewfinder", "wb_qr", .accent), ("gift.fill", "wb_vip", .red)]
        for (i, sc) in scs.enumerated() {
            let sx = pad + Double(i) * (sw + gap) + sw / 2
            pHome.frame(.shortcutTile, x: sx, y: sy, w: sw, h: 66, tap: .navigatePage, targetPage: sc.1)
            pHome.icon(sc.0, x: sx, y: sy, size: 24, tone: sc.2, tap: .navigatePage, targetPage: sc.1)
        }

        let bw = (fullW - gap) / 2.0
        let bh = 86.0
        let by1 = 366.0
        let by2 = by1 + bh + gap
        let tiles = [
            ("Nạp QR Bank", "qrcode", "wb_qr", StudioSemanticTone.accent),
            ("Chuyển Nhanh", "arrow.left.arrow.right", "wb_transfer", .green),
            ("Lịch Sử GD", "doc.text.fill", "wb_hist", .cyan),
            ("Kho Ưu Đãi", "gift.fill", "wb_vip", .amber)
        ]
        let coords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
        for i in 0..<4 {
            pHome.frame(.bentoSquare, x: coords[i].0, y: coords[i].1, w: bw, h: bh, tap: .navigatePage, targetPage: tiles[i].2)
            pHome.icon(tiles[i].1, x: coords[i].0 - bw / 2 + 26, y: coords[i].1 - 16, size: 22, tone: tiles[i].3, tap: .navigatePage, targetPage: tiles[i].2)
            pHome.badge(tiles[i].0, x: coords[i].0, y: coords[i].1 + 20, w: bw - 14, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: tiles[i].2)
        }
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: NẠP TIỀN & QR (Bấm Tạo QR → Bung Bảng QR → Bấm Đã Chuyển → Trang Thành Công!) ---
        let pQr = PageCraft(id: "wb_qr", name: "Nạp Tiền QR")
        pQr.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pQr.badge("Nạp Tiền Tự Động", x: midX, y: 44, w: 158, h: 24, style: .plainText, tone: .neutral)
        pQr.frame(.heroCard, x: midX, y: 158, w: fullW, h: 146)
        pQr.badge("Chọn nhanh mệnh giá", x: pad + 92, y: 112, w: 156, h: 20, style: .plainText, tone: .neutral)
        let amts = ["100.000đ", "500.000đ", "1.000.000đ"]
        let aw = (fullW - 44) / 3.0
        for i in 0..<3 {
            let ax = pad + 14 + Double(i) * (aw + 8) + aw / 2
            pQr.badge(amts[i], x: ax, y: 162, w: aw, h: 36, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(amts[i])", altTone: .green)
        }
        pQr.badge("Tạo Mã QR Nạp Ngay", x: midX, y: 274, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "wb_sh_qr")
        addNavDock(to: pQr, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        // --- PAGE 3: CHUYỂN KHOẢN (Bấm Tiếp Tục → Bung Bảng OTP → Xác Nhận → Thành Công!) ---
        let pTr = PageCraft(id: "wb_transfer", name: "Chuyển Khoản")
        pTr.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pTr.badge("Chuyển Tiền 24/7", x: midX, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        pTr.frame(.tallContainer, x: midX, y: 230, w: fullW, h: 280)
        pTr.badge("Người nhận: NGUYEN MINH AN", x: midX, y: 132, w: fullW - 32, h: 34, style: .softPill, tone: .accent)
        pTr.badge("Số tiền: 500.000đ", x: midX, y: 184, w: fullW - 32, h: 38, style: .outlinePill, tone: .neutral)
        pTr.badge("Lời nhắn: Chuyển khoản dịch vụ", x: midX, y: 236, w: fullW - 32, h: 34, style: .softPill, tone: .neutral)
        pTr.badge("Tiếp Tục & Xác Thực OTP", x: midX, y: 312, w: fullW - 32, h: 42, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "wb_sh_otp")
        addNavDock(to: pTr, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 4: LỊCH SỬ GIAO DỊCH ---
        let pHist = PageCraft(id: "wb_hist", name: "Lịch Sử")
        pHist.badge("Lịch Sử Giao Dịch", x: midX, y: 44, w: 158, h: 24, style: .plainText, tone: .neutral)
        let txs = [("Nạp tiền QR", "+500.000đ", StudioSemanticTone.green), ("Thanh toán đơn #88", "-120.000đ", .red), ("Hoàn tiền VIP", "+45.000đ", .green), ("Chuyển khoản nhanh", "-250.000đ", .red)]
        for i in 0..<4 {
            let hy = 122.0 + Double(i) * 76.0
            pHist.frame(.singleRow, x: midX, y: hy, w: fullW, h: 64, tap: .showToast, toast: "Biên lai: \(txs[i].0) (\(txs[i].1)) ✓")
            pHist.badge(txs[i].0, x: pad + 92, y: hy, w: 152, h: 22, style: .plainText, tone: .neutral)
            pHist.badge(txs[i].1, x: cw - pad - 58, y: hy, w: 92, h: 24, style: .softPill, tone: txs[i].2)
        }
        addNavDock(to: pHist, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        // --- PAGE 5: ƯU ĐÃI VIP ---
        let pVip = PageCraft(id: "wb_vip", name: "Ưu Đãi VIP")
        pVip.badge("Kho Quà & Voucher", x: midX, y: 44, w: 162, h: 24, style: .plainText, tone: .neutral)
        let vcs = ["Giảm 50K phí dịch vụ", "Hoàn tiền 10% Nạp QR", "Tặng 1 tháng gói PRO"]
        for i in 0..<3 {
            let vy = 128.0 + Double(i) * 86.0
            pVip.frame(.mediumBanner, x: midX, y: vy, w: fullW, h: 72)
            pVip.badge(vcs[i], x: pad + 114, y: vy, w: 186, h: 22, style: .plainText, tone: .neutral)
            pVip.badge("Lưu Mã", x: cw - pad - 48, y: vy, w: 74, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã Lưu ✓", altTone: .green, toast: "Đã lưu voucher vào ví!")
        }
        addNavDock(to: pVip, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        // --- PAGE 6: GIAO DỊCH THÀNH CÔNG ---
        let pDone = PageCraft(id: "wb_done", name: "Thành Công")
        pDone.icon("checkmark.seal.fill", x: midX, y: 186, size: 76, tone: .green)
        pDone.badge("Giao Dịch Thành Công!", x: midX, y: 256, w: 220, h: 28, style: .plainText, tone: .green)
        pDone.badge("+500.000đ · Xử lý 2 giây", x: midX, y: 296, w: 204, h: 28, style: .softPill, tone: .accent)
        pDone.badge("Xem Lịch Sử", x: midX, y: 374, w: fullW - 36, h: 42, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "wb_hist")
        pDone.badge("Về Trang Chủ", x: midX, y: 428, w: fullW - 36, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "wb_home")

        // --- SHEET 1: MÃ QR CHUYỂN KHOẢN (Chained to Thành Công!) ---
        let shQr = PageCraft(id: "wb_sh_qr", name: "Bảng Mã QR", kind: .sheet, sheetHeight: 370)
        shQr.badge("Quét Mã VietQR 24/7", x: midX, y: 34, w: 168, h: 22, style: .plainText, tone: .neutral)
        shQr.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shQr.frame(.qrMiniBox, x: midX, y: 146, w: 146, h: 146)
        shQr.badge("Nội dung: NAPVIP889", x: midX, y: 242, w: 178, h: 26, style: .softPill, tone: .amber, tap: .showToast, toast: "Đã sao chép nội dung chuyển khoản ✓")
        shQr.badge("Tôi Đã Chuyển Khoản ✓", x: midX, y: 304, w: fullW - 24, h: 42, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "wb_done", toast: "Hệ thống đã cộng tiền vào ví!")

        // --- SHEET 2: XÁC THỰC OTP (Chained to Thành Công!) ---
        let shOtp = PageCraft(id: "wb_sh_otp", name: "Xác Thực OTP", kind: .sheet, sheetHeight: 280)
        shOtp.badge("Xác Nhận Chuyển 500.000đ", x: midX, y: 38, w: 206, h: 22, style: .plainText, tone: .neutral)
        shOtp.badge("Mã Smart OTP: 842 916", x: midX, y: 102, w: 196, h: 36, style: .softPill, tone: .accent)
        shOtp.badge("Xác Nhận Chuyển Ngay", x: midX, y: 172, w: fullW - 24, h: 42, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "wb_done", toast: "Chuyển tiền thành công ✓")
        shOtp.badge("Hủy", x: midX, y: 224, w: fullW - 24, h: 36, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pHome.build(), pQr.build(), pTr.build(), pHist.build(), pVip.build(), pDone.build(), shQr.build(), shOtp.build()]
    }

    // =========================================================================
    // 4. SÀN TMĐT & APP DỊCH VỤ — 5 FULL SCREENS + 2 SHEETS!
    // =========================================================================
    private static func buildServiceShopApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("house.fill", "sp_home"), ("cart.fill", "sp_cart"), ("shippingbox.fill", "sp_orders"), ("person.fill", "sp_home")]

        let pHome = PageCraft(id: "sp_home", name: "Cửa Hàng")
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 44, w: fullW - 76, h: 40)
        pHome.icon("cart.fill", x: cw - pad - 48, y: 44, size: 22, tone: .accent, tap: .navigatePage, targetPage: "sp_cart")
        pHome.badge("2", x: cw - pad - 36, y: 34, w: 18, h: 18, style: .counterDot, tone: .red)
        pHome.icon("shippingbox.fill", x: cw - pad - 14, y: 44, size: 22, tone: .amber, tap: .navigatePage, targetPage: "sp_orders")

        pHome.frame(.media16x9, x: midX, y: 150, w: fullW, h: 140, tap: .navigatePage, targetPage: "sp_detail")
        pHome.badge("MALL", x: pad + 44, y: 104, w: 62, h: 24, style: .solidPill, tone: .red)
        pHome.badge("01:24:59", x: pad + 132, y: 104, w: 88, h: 24, style: .countdown, tone: .red)
        pHome.badge("Auto 10s · Chạm xem gói", x: pad + 106, y: 194, w: 174, h: 26, style: .dotPill, tone: .green, tap: .navigatePage, targetPage: "sp_detail")

        let gap = 10.0
        let bw = (fullW - gap) / 2.0
        let bh = 114.0
        let by1 = 304.0
        let by2 = by1 + bh + gap
        let items = [("Gói Tăng Nhanh", "99.000đ", "HOT", StudioSemanticTone.red), ("Gói VIP Tháng", "299.000đ", "Auto 10s", .green), ("Combo Doanh Nghiệp", "599.000đ", "★ 5.0", .amber), ("Dịch Vụ Riêng", "199.000đ", "VIP", .accent)]
        let coords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
        for i in 0..<4 {
            pHome.frame(.bentoSquare, x: coords[i].0, y: coords[i].1, w: bw, h: bh, tap: .navigatePage, targetPage: "sp_detail")
            pHome.badge(items[i].2, x: coords[i].0 - bw / 2 + 44, y: coords[i].1 - 34, w: 68, h: 22, style: .softPill, tone: items[i].3)
            pHome.badge(items[i].0, x: coords[i].0, y: coords[i].1 + 4, w: bw - 14, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sp_detail")
            pHome.badge(items[i].1, x: coords[i].0, y: coords[i].1 + 32, w: bw - 20, h: 22, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "sp_detail")
        }
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: CHI TIẾT GÓI ---
        let pDet = PageCraft(id: "sp_detail", name: "Chi Tiết Gói")
        pDet.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pDet.badge("Chi Tiết Dịch Vụ", x: midX, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        pDet.frame(.media16x9, x: midX, y: 164, w: fullW, h: 174)
        pDet.badge("4.9", x: pad + 64, y: 278, w: 112, h: 24, style: .starRating, tone: .amber)
        pDet.badge("599.000đ", x: pad + 178, y: 350, w: 88, h: 24, style: .strikePrice, tone: .neutral)
        pDet.badge("Gói VIP Tự Động 24/7", x: pad + 104, y: 314, w: 186, h: 26, style: .plainText, tone: .neutral)
        pDet.badge("299.000đ", x: pad + 62, y: 350, w: 108, h: 28, style: .softPill, tone: .accent)
        pDet.badge("Thêm Giỏ Hàng", x: pad + bw / 2, y: 426, w: bw, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sp_cart", toast: "Đã thêm vào giỏ hàng ✓")
        pDet.badge("Mua Ngay", x: cw - pad - bw / 2, y: 426, w: bw, h: 44, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sp_sh_buy")
        addNavDock(to: pDet, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 3: GIỎ HÀNG ---
        let pCart = PageCraft(id: "sp_cart", name: "Giỏ Hàng")
        pCart.badge("Giỏ Hàng (2)", x: midX, y: 44, w: 126, h: 24, style: .plainText, tone: .neutral)
        pCart.frame(.mediumBanner, x: midX, y: 132, w: fullW, h: 80)
        pCart.badge("Gói VIP Tự Động ×1", x: pad + 106, y: 120, w: 174, h: 22, style: .plainText, tone: .neutral)
        pCart.badge("299.000đ", x: pad + 64, y: 148, w: 92, h: 22, style: .softPill, tone: .accent)
        pCart.badge("Tổng: 299.000đ", x: pad + 82, y: 242, w: 136, h: 26, style: .plainText, tone: .neutral)
        pCart.badge("Thanh Toán Ngay", x: midX, y: 298, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sp_done", toast: "Đặt đơn thành công ✓")
        addNavDock(to: pCart, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        // --- PAGE 4: THEO DÕI ĐƠN ---
        let pOrd = PageCraft(id: "sp_orders", name: "Đơn Hàng")
        pOrd.badge("Đơn Hàng Của Tôi", x: midX, y: 44, w: 158, h: 24, style: .plainText, tone: .neutral)
        pOrd.frame(.heroCard, x: midX, y: 178, w: fullW, h: 164)
        pOrd.badge("Đơn #ORD-209 · Đang chạy", x: pad + 114, y: 128, w: 194, h: 24, style: .dotPill, tone: .green)
        pOrd.frame(.progressThin, x: midX, y: 174, w: fullW - 36, h: 14, motion: .progressRun)
        pOrd.badge("Tiến độ: 72% · Auto 10s", x: pad + 106, y: 204, w: 174, h: 20, style: .plainText, tone: .cyan)
        pOrd.badge("Hủy Đơn", x: cw - pad - 54, y: 232, w: 84, h: 28, style: .iconPill, tone: .red, symbol: "xmark.circle.fill", tap: .openSheet, targetPage: "sp_sh_cancel")
        addNavDock(to: pOrd, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        // --- PAGE 5: ĐẶT ĐƠN THÀNH CÔNG ---
        let pDone = PageCraft(id: "sp_done", name: "Đặt Thành Công")
        pDone.icon("checkmark.seal.fill", x: midX, y: 186, size: 74, tone: .green)
        pDone.badge("Chốt Đơn Thành Công!", x: midX, y: 254, w: 214, h: 26, style: .plainText, tone: .green)
        pDone.badge("Theo Dõi Đơn Ngay", x: midX, y: 332, w: fullW - 32, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sp_orders")
        pDone.badge("Quay Lại Cửa Hàng", x: midX, y: 388, w: fullW - 32, h: 40, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "sp_home")

        // --- SHEET 1: CHỌN PHÂN LOẠI & CHỐT ĐƠN ---
        let shBuy = PageCraft(id: "sp_sh_buy", name: "Bảng Chọn Gói", kind: .sheet, sheetHeight: 310)
        shBuy.badge("Chọn Phân Loại Gói", x: pad + 88, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shBuy.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shBuy.badge("Gói Thường · 99K", x: pad + bw / 2, y: 102, w: bw, h: 38, style: .outlinePill, tone: .neutral, tap: .toggleState, altText: "✓ Thường · 99K", altTone: .accent)
        shBuy.badge("Gói VIP · 299K", x: cw - pad - bw / 2, y: 102, w: bw, h: 38, style: .solidPill, tone: .accent)
        shBuy.badge("Voucher Freeship -30K", x: midX, y: 162, w: fullW - 20, h: 32, style: .softPill, tone: .green)
        shBuy.badge("Chốt Đơn Ngay · 269.000đ", x: midX, y: 234, w: fullW - 24, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sp_done", toast: "Đã gửi đơn lên hệ thống ✓")

        // --- SHEET 2: XÁC NHẬN HỦY ĐƠN ---
        let shCan = PageCraft(id: "sp_sh_cancel", name: "Hủy Đơn", kind: .sheet, sheetHeight: 250)
        shCan.icon("xmark.circle.fill", x: midX, y: 54, size: 38, tone: .red)
        shCan.badge("Bạn muốn hủy đơn #ORD-209?", x: midX, y: 100, w: 220, h: 22, style: .plainText, tone: .neutral)
        shCan.badge("Xác Nhận Hủy", x: midX, y: 152, w: fullW - 28, h: 40, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "sp_home", toast: "Đã hủy đơn & hoàn tiền ví ✓")
        shCan.badge("Quay Lại", x: midX, y: 202, w: fullW - 28, h: 34, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pHome.build(), pDet.build(), pCart.build(), pOrd.build(), pDone.build(), shBuy.build(), shCan.build()]
    }

    // =========================================================================
    // 5. CRYPTO & TRADING — 4 FULL SCREENS + 2 ORDER SHEETS!
    // =========================================================================
    private static func buildCryptoTradeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("chart.line.uptrend.xyaxis", "cr_mkt"), ("briefcase.fill", "cr_pos"), ("arrow.2.squarepath", "cr_swap"), ("wallet.pass.fill", "cr_wal")]

        let pMkt = PageCraft(id: "cr_mkt", name: "Thị Trường")
        pMkt.icon("bitcoinsign.circle.fill", x: pad + 18, y: 44, size: 28, tone: .amber)
        pMkt.badge("BTC / USDT", x: pad + 88, y: 44, w: 108, h: 24, style: .plainText, tone: .neutral)
        pMkt.badge("+5.82%", x: cw - pad - 92, y: 44, w: 68, h: 24, style: .softPill, tone: .green)
        pMkt.badge("SPOT", x: cw - pad - 26, y: 44, w: 50, h: 24, style: .outlinePill, tone: .amber)

        pMkt.frame(.heroCard, x: midX, y: 180, w: fullW, h: 204)
        pMkt.icon("chart.line.uptrend.xyaxis", x: midX, y: 168, size: 62, tone: .green)
        let tfs = ["15m", "1H", "4H", "1D"]
        for i in 0..<4 {
            pMkt.badge(tfs[i], x: pad + 38 + Double(i) * 58, y: 252, w: 48, h: 24, style: .softPill, tone: i == 1 ? .accent : .neutral, tap: .toggleState, altText: "\(tfs[i]) ●", altTone: .accent)
        }

        let gap = 10.0
        let bw = (fullW - gap) / 2.0
        pMkt.badge("MUA / LONG", x: pad + bw / 2, y: 334, w: bw, h: 46, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "cr_sh_long")
        pMkt.badge("BÁN / SHORT", x: cw - pad - bw / 2, y: 334, w: bw, h: 46, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "cr_sh_long")

        pMkt.frame(.singleRow, x: midX, y: 404, w: fullW, h: 52, tap: .navigatePage, targetPage: "cr_pos")
        pMkt.badge("1 Vị Thế Đang Mở · +18.4%", x: pad + 118, y: 404, w: 204, h: 22, style: .dotPill, tone: .green, tap: .navigatePage, targetPage: "cr_pos")
        addNavDock(to: pMkt, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: VỊ THẾ ---
        let pPos = PageCraft(id: "cr_pos", name: "Vị Thế")
        pPos.badge("Vị Thế Đang Mở", x: midX, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        pPos.frame(.heroCard, x: midX, y: 172, w: fullW, h: 162)
        pPos.badge("LONG 20x · BTC/USDT", x: pad + 102, y: 122, w: 168, h: 24, style: .solidPill, tone: .green)
        pPos.badge("+$428.50 (+18.4%)", x: pad + 98, y: 166, w: 168, h: 26, style: .softPill, tone: .green)
        pPos.badge("Chốt Lời Ngay (TP)", x: midX, y: 218, w: fullW - 36, h: 36, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "cr_wal", toast: "Đã chốt lời +$428.50 vào ví ✓")
        addNavDock(to: pPos, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        // --- PAGE 3: SWAP ---
        let pSwap = PageCraft(id: "cr_swap", name: "Swap Coin")
        pSwap.badge("Swap Nhanh Web3", x: midX, y: 44, w: 152, h: 24, style: .plainText, tone: .neutral)
        pSwap.frame(.mediumBanner, x: midX, y: 136, w: fullW, h: 82)
        pSwap.badge("Bán: 1.000 USDT", x: pad + 92, y: 136, w: 156, h: 24, style: .softPill, tone: .neutral)
        pSwap.icon("arrow.2.squarepath", x: midX, y: 196, size: 28, tone: .accent, tap: .showToast, toast: "Đã đảo cặp Swap")
        pSwap.frame(.mediumBanner, x: midX, y: 256, w: fullW, h: 82)
        pSwap.badge("Nhận: 0.0102 BTC", x: pad + 94, y: 256, w: 162, h: 24, style: .softPill, tone: .amber)
        pSwap.badge("Xác Nhận Swap Ngay", x: midX, y: 344, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "cr_wal", toast: "Swap 1.000 USDT → BTC thành công ✓")
        addNavDock(to: pSwap, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        // --- PAGE 4: VÍ CRYPTO ---
        let pWal = PageCraft(id: "cr_wal", name: "Ví Tài Sản")
        pWal.badge("Tổng Tài Sản", x: midX, y: 44, w: 132, h: 24, style: .plainText, tone: .neutral)
        pWal.frame(.heroCard, x: midX, y: 156, w: fullW, h: 140)
        pWal.badge("$24,850.40", x: midX, y: 138, w: 168, h: 32, style: .softPill, tone: .accent, tap: .toggleState, altText: "••••••••", altTone: .neutral)
        pWal.badge("Nạp Coin QR", x: midX, y: 192, w: 146, h: 32, style: .solidPill, tone: .amber, tap: .openSheet, targetPage: "cr_sh_dep")
        addNavDock(to: pWal, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        // --- SHEET 1: ĐẶT LỆNH LONG/SHORT ---
        let shLong = PageCraft(id: "cr_sh_long", name: "Bảng Đặt Lệnh", kind: .sheet, sheetHeight: 300)
        shLong.badge("Đặt Lệnh BTC / USDT", x: pad + 92, y: 34, w: 164, h: 22, style: .plainText, tone: .neutral)
        shLong.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shLong.badge("Đòn bẩy: 20x", x: pad + 72, y: 94, w: 112, h: 28, style: .softPill, tone: .amber, tap: .toggleState, altText: "Đòn bẩy: 50x", altTone: .red)
        shLong.badge("Khối lượng: 500 USDT", x: cw - pad - 96, y: 94, w: 164, h: 28, style: .outlinePill, tone: .neutral)
        shLong.frame(.sliderThin, x: midX, y: 152, w: fullW - 24, h: 26)
        shLong.badge("Khớp Lệnh Ngay", x: midX, y: 228, w: fullW - 24, h: 44, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "cr_pos", toast: "Đã khớp lệnh LONG 20x ✓")

        // --- SHEET 2: ĐỊA CHỈ VÍ QR ---
        let shDep = PageCraft(id: "cr_sh_dep", name: "Nạp Coin QR", kind: .sheet, sheetHeight: 330)
        shDep.badge("Nạp USDT (TRC20)", x: midX, y: 34, w: 154, h: 22, style: .plainText, tone: .neutral)
        shDep.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shDep.frame(.qrMiniBox, x: midX, y: 138, w: 136, h: 136)
        shDep.badge("Sao Chép Địa Chỉ Ví", x: midX, y: 262, w: fullW - 28, h: 40, style: .solidPill, tone: .amber, tap: .goBack, toast: "Đã sao chép địa chỉ TRC20 ✓")

        return [pMkt.build(), pPos.build(), pSwap.build(), pWal.build(), shLong.build(), shDep.build()]
    }

    // =========================================================================
    // 6. CHAT & CỘNG ĐỒNG — 4 FULL SCREENS + 1 SHEET!
    // =========================================================================
    private static func buildChatApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("bubble.right.fill", "ch_list"), ("phone.fill", "ch_call"), ("person.2.fill", "ch_list"), ("gearshape.fill", "ch_set")]

        let pList = PageCraft(id: "ch_list", name: "Đoạn Chat")
        pList.badge(theme.name, x: pad + 64, y: 42, w: 120, h: 26, style: .plainText, tone: .neutral)
        pList.icon("plus.circle.fill", x: cw - pad - 18, y: 42, size: 26, tone: .accent, tap: .openSheet, targetPage: "ch_sh_new")
        pList.frame(.searchBar, x: midX, y: 88, w: fullW, h: 38)

        let chats = ["Nhóm Admin Core", "Khách VIP 3", "Thông báo Bot", "Hỗ trợ 24/7"]
        for i in 0..<4 {
            let cy = 164.0 + Double(i) * 78.0
            pList.frame(.richRow, x: midX, y: cy, w: fullW, h: 66, tap: .navigatePage, targetPage: "ch_room")
            pList.badge(chats[i], x: pad + 118, y: cy - 10, w: 144, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ch_room")
            pList.badge("Đang hoạt động", x: pad + 106, y: cy + 14, w: 122, h: 18, style: .plainText, tone: .green, tap: .navigatePage, targetPage: "ch_room")
            if i < 2 { pList.badge("\(i + 4)", x: cw - pad - 24, y: cy, w: 30, h: 22, style: .solidPill, tone: .accent) }
        }
        addNavDock(to: pList, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: PHÒNG CHAT ---
        let pRoom = PageCraft(id: "ch_room", name: "Phòng Chat")
        pRoom.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pRoom.badge("Nhóm Admin Core", x: midX - 10, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        pRoom.icon("phone.fill", x: cw - pad - 20, y: 44, size: 22, tone: .green, tap: .navigatePage, targetPage: "ch_call")

        pRoom.badge("Server Render vừa Wake xong!", x: pad + 120, y: 124, w: 222, h: 34, style: .softPill, tone: .neutral)
        pRoom.badge("Quá ngon, chuẩn bị đúc v2.4 🚀", x: cw - pad - 122, y: 174, w: 226, h: 34, style: .solidPill, tone: .accent)
        pRoom.badge("Đã nhận lệnh, chạy xanh 100% ✓", x: pad + 124, y: 224, w: 228, h: 34, style: .softPill, tone: .green)

        let inY = ch - 56
        pRoom.frame(.inputField, x: pad + (fullW - 76) / 2, y: inY, w: fullW - 76, h: 42, radius: 21)
        pRoom.icon("paperplane.fill", x: cw - pad - 28, y: inY, size: 28, tone: .accent, tap: .showToast, toast: "Đã gửi tin nhắn ✓")

        // --- PAGE 3: GỌI VOICE LIVE ---
        let pCall = PageCraft(id: "ch_call", name: "Đang Gọi")
        pCall.badge("● 02:18 · Đang kết nối", x: midX, y: 68, w: 174, h: 26, style: .dotPill, tone: .green)
        pCall.frame(.avatarLarge, x: midX, y: 196, w: 108, h: 108)
        pCall.badge("Admin Core", x: midX, y: 274, w: 132, h: 26, style: .plainText, tone: .neutral)
        pCall.icon("mic.fill", x: midX - 86, y: 420, size: 34, tone: .neutral, tap: .toggleState, altSymbol: "mic.slash.fill", altTone: .amber, toast: "Đã bật/tắt Micro")
        pCall.icon("speaker.wave.2.fill", x: midX, y: 420, size: 34, tone: .accent, tap: .toggleState, altTone: .neutral, toast: "Đã bật/tắt Loa ngoài")
        pCall.icon("xmark.circle.fill", x: midX + 86, y: 420, size: 42, tone: .red, tap: .navigatePage, targetPage: "ch_list", toast: "Đã kết thúc cuộc gọi")

        // --- PAGE 4: CÀI ĐẶT ---
        let pSet = PageCraft(id: "ch_set", name: "Cài Đặt")
        pSet.badge("Cài Đặt Chat", x: midX, y: 44, w: 136, h: 24, style: .plainText, tone: .neutral)
        let opts = ["Thông báo tin nhắn", "Bảo mật 2 lớp", "Trạng thái Online"]
        for i in 0..<3 {
            let oy = 122.0 + Double(i) * 68.0
            pSet.frame(.singleRow, x: midX, y: oy, w: fullW, h: 54)
            pSet.badge(opts[i], x: pad + 96, y: oy, w: 162, h: 22, style: .plainText, tone: .neutral)
            pSet.frame(.switchToggle, x: cw - pad - 38, y: oy, w: 48, h: 26, accent: i == 0, toggled: true, tap: .toggleState)
        }
        addNavDock(to: pSet, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        // --- SHEET 1: TẠO NHÓM MỚI ---
        let shNew = PageCraft(id: "ch_sh_new", name: "Tạo Nhóm", kind: .sheet, sheetHeight: 260)
        shNew.badge("Tạo Cuộc Trò Chuyện Mới", x: midX, y: 36, w: 196, h: 22, style: .plainText, tone: .neutral)
        shNew.frame(.inputField, x: midX, y: 102, w: fullW - 24, h: 42)
        shNew.badge("Tạo & Mở Phòng Ngay", x: midX, y: 174, w: fullW - 24, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "ch_room", toast: "Đã tạo phòng mới ✓")

        return [pList.build(), pRoom.build(), pCall.build(), pSet.build(), shNew.build()]
    }

    // =========================================================================
    // 7. SOCIAL FEED (Instagram, Threads/X, Facebook, Pinterest, Reddit)
    // =========================================================================
    private static func buildSocialFeedApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("house.fill", "sf_feed"), ("magnifyingglass", "sf_feed"), ("plus.app.fill", "sf_story"), ("person.fill", "sf_prof")]

        let pFeed = PageCraft(id: "sf_feed", name: "Bảng Tin")
        pFeed.badge(theme.name, x: pad + 62, y: 42, w: 118, h: 26, style: .plainText, tone: .neutral)
        pFeed.icon("heart.fill", x: cw - pad - 54, y: 42, size: 22, tone: .red, tap: .showToast, toast: "24 lượt thích mới ❤️")
        pFeed.icon("paperplane.fill", x: cw - pad - 18, y: 42, size: 22, tone: .accent, tap: .openSheet, targetPage: "sf_sh_cmt")

        let stStep = fullW / 5.0
        for i in 0..<5 {
            pFeed.frame(.avatarSmall, x: pad + stStep * (Double(i) + 0.5), y: 98, w: 50, h: 50, accent: i == 0, tap: .navigatePage, targetPage: "sf_story")
        }

        pFeed.frame(.avatarSmall, x: pad + 20, y: 158, w: 34, h: 34, tap: .navigatePage, targetPage: "sf_prof")
        pFeed.badge("@creator.pro", x: pad + 92, y: 158, w: 108, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sf_prof")
        pFeed.icon("checkmark.seal.fill", x: pad + 150, y: 158, size: 16, tone: .cyan)
        pFeed.frame(.media16x9, x: midX, y: 282, w: fullW, h: 206)

        let ay = 406.0
        pFeed.icon("heart", x: pad + 20, y: ay, size: 24, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thích bài viết ❤️")
        pFeed.icon("bubble.left.fill", x: pad + 58, y: ay, size: 22, tone: .neutral, tap: .openSheet, targetPage: "sf_sh_cmt")
        pFeed.icon("paperplane.fill", x: pad + 94, y: ay, size: 22, tone: .neutral, tap: .showToast, toast: "Đã chia sẻ bài viết ✓")
        pFeed.icon("bookmark", x: cw - pad - 18, y: ay, size: 22, tone: .neutral, tap: .toggleState, altSymbol: "bookmark.fill", altTone: .amber, toast: "Đã lưu bài viết ⭐")
        pFeed.badge("24.8K lượt thích", x: pad + 72, y: ay + 32, w: 132, h: 20, style: .plainText, tone: .neutral)
        addNavDock(to: pFeed, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        let pStory = PageCraft(id: "sf_story", name: "Xem Story")
        pStory.frame(.tallContainer, x: midX, y: ch * 0.48, w: fullW, h: ch - 110, radius: 22)
        pStory.frame(.progressThin, x: midX, y: 46, w: fullW - 24, h: 10)
        pStory.badge("@creator.pro · 2 phút trước", x: pad + 106, y: 76, w: 184, h: 22, style: .plainText, tone: .neutral)
        pStory.icon("xmark.circle.fill", x: cw - pad - 24, y: 76, size: 26, tone: .neutral, tap: .goBack)
        pStory.icon("heart", x: cw - pad - 30, y: ch - 86, size: 30, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thả tim Story ❤️")

        let pProf = PageCraft(id: "sf_prof", name: "Trang Cá Nhân")
        pProf.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pProf.badge("@creator.pro", x: midX, y: 44, w: 128, h: 24, style: .plainText, tone: .neutral)
        pProf.frame(.avatarLarge, x: midX, y: 120, w: 80, h: 80)
        pProf.badge("Theo Dõi", x: midX, y: 186, w: 156, h: 36, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đang Theo Dõi ✓", altTone: .green)
        addNavDock(to: pProf, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        let shCmt = PageCraft(id: "sf_sh_cmt", name: "Bình Luận", kind: .sheet, sheetHeight: 300)
        shCmt.badge("Bình luận nổi bật", x: midX, y: 34, w: 146, h: 22, style: .plainText, tone: .neutral)
        shCmt.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shCmt.badge("@an: Ảnh đẹp quá trời!", x: midX, y: 98, w: fullW - 24, h: 34, style: .softPill, tone: .neutral)
        shCmt.badge("Gửi Bình Luận", x: midX, y: 228, w: fullW - 24, h: 40, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã đăng bình luận ✓")

        return [pFeed.build(), pStory.build(), pProf.build(), shCmt.build()]
    }

    // =========================================================================
    // 8. MUSIC, CINEMA & STREAMING (Spotify, Apple Music, Netflix, YouTube, Twitch)
    // =========================================================================
    private static func buildMediaStreamApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("house.fill", "ms_home"), ("play.circle.fill", "ms_play"), ("music.note.list", "ms_lib"), ("person.fill", "ms_home")]

        let pHome = PageCraft(id: "ms_home", name: "Khám Phá")
        pHome.badge("Tất cả", x: pad + 38, y: 44, w: 68, h: 26, style: .solidPill, tone: .accent)
        pHome.badge("Xu hướng", x: pad + 120, y: 44, w: 82, h: 26, style: .softPill, tone: .neutral)
        pHome.badge("LIVE", x: pad + 200, y: 44, w: 62, h: 26, style: .dotPill, tone: .red)

        pHome.frame(.media16x9, x: midX, y: 162, w: fullW, h: 176, tap: .navigatePage, targetPage: "ms_play")
        pHome.badge("HD 4K", x: pad + 44, y: 98, w: 64, h: 22, style: .outlinePill, tone: .accent)
        pHome.icon("play.circle.fill", x: midX, y: 162, size: 54, tone: .accent, tap: .navigatePage, targetPage: "ms_play")

        let bw = (fullW - 10) / 2.0
        let coords = [(pad + bw / 2, 314.0), (cw - pad - bw / 2, 314.0), (pad + bw / 2, 414.0), (cw - pad - bw / 2, 414.0)]
        for i in 0..<4 {
            pHome.frame(.bentoSquare, x: coords[i].0, y: coords[i].1, w: bw, h: 88, tap: .navigatePage, targetPage: "ms_play")
            pHome.icon(i % 2 == 0 ? "music.note" : "play.fill", x: coords[i].0, y: coords[i].1, size: 24, tone: .accent, tap: .navigatePage, targetPage: "ms_play")
        }

        let py = ch - 110
        pHome.frame(.singleRow, x: midX, y: py, w: fullW, h: 50, tap: .navigatePage, targetPage: "ms_play")
        pHome.badge("Đang phát · Mix Pro", x: pad + 104, y: py, w: 152, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ms_play")
        pHome.icon("play.fill", x: cw - pad - 24, y: py, size: 20, tone: .accent, tap: .toggleState, altSymbol: "pause.fill", altTone: .accent)
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        // --- PAGE 2: TRÌNH PHÁT FULL ---
        let pPlay = PageCraft(id: "ms_play", name: "Trình Phát")
        pPlay.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pPlay.badge("Đang Phát", x: midX, y: 44, w: 112, h: 24, style: .plainText, tone: .neutral)
        pPlay.icon("music.note.list", x: cw - pad - 20, y: 44, size: 22, tone: .accent, tap: .openSheet, targetPage: "ms_sh_q")

        pPlay.frame(.largeSquare, x: midX, y: 210, w: 236, h: 236, radius: 22)
        pPlay.icon("music.note", x: midX, y: 210, size: 62, tone: .accent)
        pPlay.badge("Midnight Synth · Studio Mix", x: midX, y: 360, w: 236, h: 26, style: .plainText, tone: .neutral)
        pPlay.frame(.sliderThin, x: midX, y: 404, w: fullW - 24, h: 24)
        pPlay.icon("backward.fill", x: midX - 82, y: 468, size: 28, tone: .neutral, tap: .showToast, toast: "Bài trước ⏮")
        pPlay.icon("pause.circle.fill", x: midX, y: 468, size: 58, tone: .accent, tap: .toggleState, altSymbol: "play.circle.fill", altTone: .accent)
        pPlay.icon("forward.fill", x: midX + 82, y: 468, size: 28, tone: .neutral, tap: .showToast, toast: "Bài tiếp theo ⏭")

        let pLib = PageCraft(id: "ms_lib", name: "Thư Viện")
        pLib.badge("Playlist Của Bạn", x: midX, y: 44, w: 148, h: 24, style: .plainText, tone: .neutral)
        for i in 0..<3 {
            let ly = 122.0 + Double(i) * 76.0
            pLib.frame(.richRow, x: midX, y: ly, w: fullW, h: 64, tap: .navigatePage, targetPage: "ms_play")
            pLib.badge("Tuyển Tập #\(i + 1)", x: pad + 112, y: ly, w: 138, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ms_play")
        }
        addNavDock(to: pLib, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        let shQ = PageCraft(id: "ms_sh_q", name: "Hàng Đợi Phát", kind: .sheet, sheetHeight: 280)
        shQ.badge("Tiếp theo trong danh sách", x: pad + 114, y: 34, w: 204, h: 22, style: .plainText, tone: .neutral)
        shQ.icon("xmark.circle.fill", x: cw - pad - 18, y: 34, size: 22, tone: .neutral, tap: .goBack)
        shQ.badge("1. Neon Dreams (03:42)", x: midX, y: 98, w: fullW - 24, h: 34, style: .softPill, tone: .accent, tap: .goBack, toast: "Đang phát: Neon Dreams 🎵")
        shQ.badge("2. Night Drive (04:15)", x: midX, y: 146, w: fullW - 24, h: 34, style: .softPill, tone: .neutral, tap: .goBack, toast: "Đang phát: Night Drive 🎵")

        return [pHome.build(), pPlay.build(), pLib.build(), shQ.build()]
    }

    // =========================================================================
    // 9. GAMING & ESPORTS HUB — 4 FULL SCREENS + 1 MATCH SHEET!
    // =========================================================================
    private static func buildGamingHubApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("gamecontroller.fill", "gm_lobby"), ("bag.fill", "gm_shop"), ("trophy.fill", "gm_rank"), ("person.fill", "gm_lobby")]

        let pLob = PageCraft(id: "gm_lobby", name: "Sảnh Chính")
        pLob.frame(.avatarSmall, x: pad + 20, y: 44, w: 38, h: 38)
        pLob.badge("LV. 99", x: pad + 78, y: 44, w: 62, h: 24, style: .solidPill, tone: .amber)
        pLob.badge("ONLINE", x: pad + 158, y: 44, w: 78, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pLob.icon("trophy.fill", x: cw - pad - 20, y: 44, size: 22, tone: .amber, tap: .navigatePage, targetPage: "gm_rank")

        pLob.frame(.media16x9, x: midX, y: 160, w: fullW, h: 168)
        pLob.icon("gamecontroller.fill", x: midX, y: 146, size: 48, tone: .accent)
        pLob.badge("PLAY NOW", x: midX, y: 212, w: 128, h: 32, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gm_sh_match")

        let bw = (fullW - 10) / 2.0
        pLob.frame(.bentoSquare, x: pad + bw / 2, y: 320, w: bw, h: 108, tap: .navigatePage, targetPage: "gm_shop")
        pLob.icon("bag.fill", x: pad + bw / 2, y: 304, size: 26, tone: .amber, tap: .navigatePage, targetPage: "gm_shop")
        pLob.badge("Cửa Hàng Skin", x: pad + bw / 2, y: 342, w: bw - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gm_shop")

        pLob.frame(.bentoSquare, x: cw - pad - bw / 2, y: 320, w: bw, h: 108, tap: .navigatePage, targetPage: "gm_rank")
        pLob.icon("trophy.fill", x: cw - pad - bw / 2, y: 304, size: 26, tone: .purple, tap: .navigatePage, targetPage: "gm_rank")
        pLob.badge("Bảng Xếp Hạng", x: cw - pad - bw / 2, y: 342, w: bw - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gm_rank")
        addNavDock(to: pLob, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        let pShop = PageCraft(id: "gm_shop", name: "Shop Skin")
        pShop.badge("Cửa Hàng Vật Phẩm", x: midX, y: 44, w: 162, h: 24, style: .plainText, tone: .neutral)
        let skins = ["Kiếm Rồng VIP · 500 Gem", "Giáp Cyber · 990 Gem", "Hiệu Ứng Hạ Gục · 350 Gem"]
        for i in 0..<3 {
            let sy = 128.0 + Double(i) * 84.0
            pShop.frame(.mediumBanner, x: midX, y: sy, w: fullW, h: 72)
            pShop.badge(skins[i], x: pad + 114, y: sy, w: 194, h: 22, style: .plainText, tone: .neutral)
            pShop.badge("Mua", x: cw - pad - 38, y: sy, w: 58, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã Có", altTone: .green, toast: "Đã trang bị \(skins[i]) ✓")
        }
        addNavDock(to: pShop, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        let pRank = PageCraft(id: "gm_rank", name: "Xếp Hạng")
        pRank.badge("Top Cao Thủ Server", x: midX, y: 44, w: 168, h: 24, style: .plainText, tone: .amber)
        let tops = ["#1 ZERO.PRO · 9.850đ", "#2 SHADOW · 9.420đ", "#3 NOVA · 9.100đ"]
        for i in 0..<3 {
            let ry = 124.0 + Double(i) * 68.0
            pRank.frame(.singleRow, x: midX, y: ry, w: fullW, h: 54)
            pRank.badge(tops[i], x: pad + 112, y: ry, w: 196, h: 22, style: .plainText, tone: i == 0 ? .amber : .neutral)
        }
        addNavDock(to: pRank, cw: cw, ch: ch, activeIndex: 2, tabs: dockTabs)

        let shMatch = PageCraft(id: "gm_sh_match", name: "Tìm Trận", kind: .sheet, sheetHeight: 260)
        shMatch.badge("Đã Tìm Thấy Trận Đấu!", x: midX, y: 48, w: 194, h: 24, style: .dotPill, tone: .green)
        shMatch.badge("Ping 18ms · 10/10 Người chơi", x: midX, y: 98, w: 220, h: 22, style: .plainText, tone: .neutral)
        shMatch.badge("CHẤP NHẬN VÀO TRẬN", x: midX, y: 166, w: fullW - 28, h: 44, style: .solidPill, tone: .green, tap: .goBack, toast: "Đang tải bản đồ trận đấu 🎮")
        shMatch.badge("Hủy", x: midX, y: 218, w: fullW - 28, h: 34, style: .outlinePill, tone: .red, tap: .goBack)

        return [pLob.build(), pShop.build(), pRank.build(), shMatch.build()]
    }

    // =========================================================================
    // 10. LUXURY, APPLE LIGHT, NOTION, PASTEL & LIFESTYLE BENTO — 4 SCREENS + 1 SHEET!
    // =========================================================================
    private static func buildLifestyleBentoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockTabs = [("house.fill", "lf_home"), ("checklist", "lf_tasks"), ("crown.fill", "lf_home"), ("gearshape.fill", "lf_set")]

        let pHome = PageCraft(id: "lf_home", name: "Tổng Quan")
        pHome.badge(theme.name, x: pad + 72, y: 44, w: 132, h: 26, style: .plainText, tone: .neutral)
        pHome.badge(theme.badge, x: cw - pad - 42, y: 44, w: 68, h: 24, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "lf_sh_vip")

        pHome.frame(.heroCard, x: midX, y: 156, w: fullW, h: 154)
        pHome.badge("ONLINE", x: pad + 56, y: 108, w: 82, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pHome.icon("crown.fill", x: cw - pad - 32, y: 108, size: 22, tone: .amber, tap: .openSheet, targetPage: "lf_sh_vip")
        pHome.frame(.progressThin, x: midX, y: 202, w: fullW - 32, h: 14)

        let gap = 10.0
        let bw = (fullW - gap) / 2.0
        let smallH = 88.0
        let bigH = smallH * 2 + gap
        let topB = 254.0

        pHome.frame(.bentoTall, x: pad + bw / 2, y: topB + bigH / 2, w: bw, h: bigH, tap: .openSheet, targetPage: "lf_sh_vip")
        pHome.icon("sparkles", x: pad + bw / 2, y: topB + bigH / 2 - 14, size: 32, tone: .accent, tap: .openSheet, targetPage: "lf_sh_vip")
        pHome.badge("Nâng Cấp VIP", x: pad + bw / 2, y: topB + bigH / 2 + 32, w: 108, h: 24, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "lf_sh_vip")

        pHome.frame(.bentoSquare, x: cw - pad - bw / 2, y: topB + smallH / 2, w: bw, h: smallH, tap: .navigatePage, targetPage: "lf_tasks")
        pHome.icon("checklist", x: cw - pad - bw / 2, y: topB + smallH / 2 - 8, size: 24, tone: .green, tap: .navigatePage, targetPage: "lf_tasks")
        pHome.badge("Công Việc", x: cw - pad - bw / 2, y: topB + smallH / 2 + 24, w: bw - 14, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lf_tasks")

        pHome.frame(.bentoSquare, x: cw - pad - bw / 2, y: topB + smallH + gap + smallH / 2, w: bw, h: smallH, tap: .navigatePage, targetPage: "lf_set")
        pHome.icon("gearshape.fill", x: cw - pad - bw / 2, y: topB + smallH + gap + smallH / 2 - 8, size: 24, tone: .amber, tap: .navigatePage, targetPage: "lf_set")
        pHome.badge("Cài Đặt", x: cw - pad - bw / 2, y: topB + smallH + gap + smallH / 2 + 24, w: bw - 14, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lf_set")

        pHome.badge("Bắt Đầu Ngay", x: midX, y: topB + bigH + 38, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "lf_tasks")
        addNavDock(to: pHome, cw: cw, ch: ch, activeIndex: 0, tabs: dockTabs)

        let pTasks = PageCraft(id: "lf_tasks", name: "Công Việc")
        pTasks.icon("chevron.left.circle.fill", x: pad + 18, y: 44, size: 26, tone: .neutral, tap: .goBack)
        pTasks.badge("Danh Sách Hôm Nay", x: midX, y: 44, w: 162, h: 24, style: .plainText, tone: .neutral)
        let tks = ["Hoàn thiện giao diện App", "Kiểm tra kết nối Cloud", "Đúc bản IPA mới nhất"]
        for i in 0..<3 {
            let ty = 122.0 + Double(i) * 68.0
            pTasks.frame(.singleRow, x: midX, y: ty, w: fullW, h: 54)
            pTasks.badge(tks[i], x: pad + 114, y: ty, w: 196, h: 22, style: .plainText, tone: .neutral)
            pTasks.icon("circle", x: cw - pad - 24, y: ty, size: 22, tone: .neutral, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green, toast: "Đã hoàn thành ✓")
        }
        addNavDock(to: pTasks, cw: cw, ch: ch, activeIndex: 1, tabs: dockTabs)

        let pSet = PageCraft(id: "lf_set", name: "Cài Đặt")
        pSet.badge("Tùy Chỉnh", x: midX, y: 44, w: 122, h: 24, style: .plainText, tone: .neutral)
        let sNames = ["Đồng bộ iCloud", "Thông báo đẩy", "Khóa FaceID"]
        for i in 0..<3 {
            let sy = 122.0 + Double(i) * 68.0
            pSet.frame(.singleRow, x: midX, y: sy, w: fullW, h: 54)
            pSet.badge(sNames[i], x: pad + 92, y: sy, w: 154, h: 22, style: .plainText, tone: .neutral)
            pSet.frame(.switchToggle, x: cw - pad - 38, y: sy, w: 48, h: 26, accent: i == 0, toggled: true, tap: .toggleState)
        }
        addNavDock(to: pSet, cw: cw, ch: ch, activeIndex: 3, tabs: dockTabs)

        let pDone = PageCraft(id: "lf_done", name: "Kích Hoạt VIP")
        pDone.icon("crown.fill", x: midX, y: 184, size: 70, tone: .amber)
        pDone.badge("Chào Mừng Thành Viên VIP!", x: midX, y: 252, w: 236, h: 26, style: .plainText, tone: .amber)
        pDone.badge("Về Trang Chủ", x: midX, y: 332, w: fullW - 32, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "lf_home")

        let shVip = PageCraft(id: "lf_sh_vip", name: "Gói VIP", kind: .sheet, sheetHeight: 280)
        shVip.badge("Nâng Cấp \(theme.name) PRO", x: midX, y: 38, w: 204, h: 24, style: .plainText, tone: .amber)
        shVip.badge("Mở khóa toàn bộ tính năng cao cấp", x: midX, y: 90, w: 236, h: 22, style: .plainText, tone: .neutral)
        shVip.badge("Kích Hoạt Ngay · Miễn Phí Thử", x: midX, y: 162, w: fullW - 24, h: 44, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "lf_done", toast: "Đã kích hoạt VIP thành công 👑")
        shVip.badge("Để Sau", x: midX, y: 216, w: fullW - 24, h: 36, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pHome.build(), pTasks.build(), pSet.build(), pDone.build(), shVip.build()]
    }
}
