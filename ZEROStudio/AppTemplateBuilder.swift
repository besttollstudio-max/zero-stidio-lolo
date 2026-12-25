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
    // A. DỊCH VỤ PRO (SMM) 1-1 TRÀN VIỀN — 8 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    private static func buildServiceProApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addServiceDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "sv_home"),
                ("plus.circle.fill", "Tạo đơn", "sv_order"),
                ("list.bullet.rectangle.fill", "Đơn hàng", "sv_history"),
                ("person.fill", "Tài khoản", "sv_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(
                    it.0, x: ix, y: dockY - 7, size: 20,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
                p.badge(
                    it.1, x: ix, y: dockY + 13, w: step - 4, h: 14,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addServiceTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 72, h: 22, style: .solidPill, tone: .onColor, tap: rightPage.isEmpty ? .none : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ DỊCH VỤ PRO (CUỘN DỌC 1060pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "sv_home", name: "Dịch Vụ Pro",
            contentHeight: 1064, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Xanh Ghim Cứng Trên Cùng
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("circle.fill", x: pad + 12, y: 27, size: 9, tone: .green, motion: .pulse, pin: .top)
        pHome.badge("Dịch Vụ Pro", x: pad + 72, y: 27, w: 106, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("Online", x: pad + 158, y: 27, w: 66, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Hỗ trợ Telegram 24/7", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sv_noti", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Vùng Xanh Mở Rộng Cuộn Liền Khối (0px Kẽ Hở!)
        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let statStep = fullW / 3.0
        let quickStats: [(String, String, String)] = [
            ("Đang chạy: 4", "bolt.fill", "sv_history"),
            ("Hoàn thành: 128", "checkmark.seal.fill", "sv_history"),
            ("Log trực tiếp", "terminal.fill", "sv_logs")
        ]
        for (i, st) in quickStats.enumerated() {
            let sx = pad + statStep * (Double(i) + 0.5)
            pHome.icon(st.1, x: sx, y: 76, size: 18, tone: .onColor, tap: .navigatePage, targetPage: st.2)
            pHome.badge(st.0, x: sx, y: 99, w: statStep - 4, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: st.2)
        }

        // Thẻ Số Dư & Hạng CTV VIP (Bấm Mắt Ẩn/Hiện Đồng Bộ!)
        pHome.frame(.heroCard, x: midX, y: 178, w: fullW, h: 106, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Số dư tài khoản", x: pad + 62, y: 146, w: 112, h: 18, style: .plainText, tone: .muted)
        pHome.badge("CTV VIP", x: cw - pad - 48, y: 146, w: 72, h: 22, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "sv_pricing")
        let svBalId = pHome.badge("4.850.000đ", id: "sv_home_bal", x: pad + 76, y: 176, w: 132, h: 28, style: .plainText, tone: .cyan, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 154, y: 176, size: 19, tone: .muted, tap: .toggleState, targetPiece: svBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+ Nạp tiền", x: cw - pad - 56, y: 176, w: 88, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_topup")
        pHome.badge("Auto VietQR 10s", x: pad + 78, y: 212, w: 128, h: 22, style: .dotPill, tone: .green, motion: .pulse, tap: .navigatePage, targetPage: "sv_topup")
        pHome.badge("Tạo đơn nhanh", x: cw - pad - 68, y: 212, w: 112, h: 22, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_order")

        // Lưới 4×2 Nền Tảng MXH (Phẳng Trong 1 Khung Sạch, Icon Tròn)
        pHome.frame(.tallContainer, x: midX, y: 332, w: fullW, h: 176, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let platRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("hand.thumbsup.fill", "Facebook", .accent, "sv_order"),
                ("play.circle.fill", "TikTok", .red, "sv_order"),
                ("heart.fill", "Instagram", .purple, "sv_order"),
                ("paperplane.fill", "Telegram", .cyan, "sv_order")
            ],
            [
                ("play.rectangle.fill", "YouTube", .red, "sv_order"),
                ("bag.fill", "Shopee", .amber, "sv_order"),
                ("tag.fill", "Bảng giá", .green, "sv_pricing"),
                ("terminal.fill", "Log Live", .cyan, "sv_logs")
            ]
        ]
        for r in 0..<2 {
            let ry = 288.0 + Double(r) * 78.0
            for c in 0..<4 {
                let it = platRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: .navigatePage, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: .navigatePage, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: it.3)
            }
        }

        // (C) DẢI BANNER KHUYẾN MÃI VUỐT NGANG (hScroll: "sv_home_banners")
        pHome.badge("Ưu đãi hệ thống", x: pad + 64, y: 446, w: 128, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 516.0
        let svBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Thưởng Nạp VietQR +10%", "Tự động cộng tiền sau 10 giây", "AUTO", .accent, "sv_topup"),
            ("Server VIP Tốc Độ Cao", "Bảo hành 30 ngày · Không tụt", "VIP", .amber, "sv_pricing"),
            ("Chiết Khấu Đại Lý 25%", "Hỗ trợ API & Webhook riêng", "PRO", .cyan, "sv_account")
        ]
        for (i, b) in svBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 106, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "sv_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 44, y: banY - 26, w: 62, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "sv_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "sv_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "sv_home_banners")
        }

        // (D) DẢI DỊCH VỤ HOT VUỐT NGANG (hScroll: "sv_home_hot")
        pHome.badge("Gói chạy nhiều nhất", x: pad + 92, y: 596, w: 182, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Bảng giá", x: cw - pad - 38, y: 596, w: 72, h: 18, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "sv_pricing")

        let hotW = 166.0
        let hotY = 664.0
        let hotSvcs: [(String, String, String, StudioSemanticTone)] = [
            ("Buff Like FB", "15đ / lượt", "Nhanh", .accent),
            ("View TikTok", "8đ / lượt", "Auto", .cyan),
            ("Follow IG", "42đ / lượt", "Bảo hành", .purple),
            ("Mem Telegram", "35đ / lượt", "VIP", .green)
        ]
        for (i, h) in hotSvcs.enumerated() {
            let hx = pad + hotW / 2.0 + Double(i) * (hotW + 10.0)
            pHome.frame(.bentoSquare, x: hx, y: hotY, w: hotW, h: 98, radius: 14, tap: .navigatePage, targetPage: "sv_order", hScroll: "sv_home_hot")
            pHome.badge(h.2, x: hx - hotW / 2.0 + 42, y: hotY - 26, w: 68, h: 20, style: .softPill, tone: h.3, hScroll: "sv_home_hot")
            pHome.badge(h.0, x: hx, y: hotY + 4, w: hotW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sv_order", hScroll: "sv_home_hot")
            pHome.badge(h.1, x: hx, y: hotY + 28, w: hotW - 14, h: 18, style: .plainText, tone: .cyan, hScroll: "sv_home_hot")
        }

        // (E) ĐƠN HÀNG ĐANG CHẠY TRỰC TIẾP
        pHome.badge("Đơn đang chạy", x: pad + 56, y: 742, w: 112, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Tất cả", x: cw - pad - 28, y: 742, w: 54, h: 18, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "sv_history")

        pHome.frame(.heroCard, x: midX, y: 822, w: fullW, h: 124, radius: 16, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.icon("arrow.triangle.2.circlepath", x: pad + 24, y: 782, size: 17, tone: .cyan, motion: .spin)
        pHome.badge("#ORD-9824 · Follow TikTok", x: pad + 132, y: 782, w: 182, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.badge("68%", x: cw - pad - 30, y: 782, w: 42, h: 20, style: .plainText, tone: .cyan)
        pHome.frame(.progressThin, x: midX, y: 816, w: fullW - 28, h: 12, motion: .progressRun)
        pHome.badge("680 / 1.000 · Delay 5s", x: pad + 88, y: 852, w: 156, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Xem Log", x: cw - pad - 48, y: 852, w: 76, h: 26, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_logs")

        pHome.frame(.richRow, x: midX, y: 942, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.icon("checkmark.seal.fill", x: pad + 33, y: 942, size: 22, tone: .green)
        pHome.badge("#ORD-9821 · Like FB", x: pad + 144, y: 930, w: 160, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.badge("500 / 500 · Bảo hành", x: pad + 144, y: 954, w: 160, h: 16, style: .plainText, tone: .muted)
        pHome.badge("Hoàn thành", x: cw - pad - 54, y: 942, w: 88, h: 22, style: .dotPill, tone: .green)

        addServiceDock(pHome, active: 0)

        // =====================================================================
        // 2. TẠO ĐƠN DỊCH VỤ (CUỘN DỌC 760pt · 2 DẢI CHIP VUỐT NGANG!)
        // =====================================================================
        let pOrd = PageCraft(
            id: "sv_order", name: "Tạo Đơn",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pOrd, title: "Tạo đơn dịch vụ", rightBadge: "Bảng giá", rightPage: "sv_pricing")

        // Dải Nền Tảng Vuốt Ngang
        let ordPlats = ["Facebook", "TikTok", "Instagram", "Telegram", "YouTube", "Shopee"]
        for (i, pl) in ordPlats.enumerated() {
            let px = pad + 48.0 + Double(i) * 96.0
            pOrd.badge(pl, x: px, y: 80, w: 88, h: 28, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(pl)", altTone: .green, hScroll: "sv_ord_plats")
        }

        // Dải Loại Dịch Vụ Vuốt Ngang
        let ordTypes = ["Tăng Follow", "Tăng Like", "Tăng View", "Mắt Live", "Bình luận", "Share"]
        for (i, tp) in ordTypes.enumerated() {
            let tx = pad + 52.0 + Double(i) * 102.0
            pOrd.badge(tp, x: tx, y: 120, w: 94, h: 26, style: i == 0 ? .softPill : .outlinePill, tone: .cyan, tap: .toggleState, altText: "✓ \(tp)", altTone: .cyan, hScroll: "sv_ord_types")
        }

        // Link Mục Tiêu (Sạch 100%, Không Đè Placeholder!)
        pOrd.badge("Link mục tiêu / ID kênh", x: pad + 88, y: 164, w: 174, h: 18, style: .plainText, tone: .muted)
        pOrd.frame(.inputField, x: midX, y: 198, w: fullW, h: 44, radius: 12, placeholder: "Dán link bài viết, kênh hoặc ID...")

        // Chọn Server
        pOrd.badge("Máy chủ (Server)", x: pad + 64, y: 242, w: 126, h: 18, style: .plainText, tone: .muted)
        pOrd.frame(.singleRow, x: midX, y: 278, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.icon("server.rack", x: pad + 24, y: 278, size: 19, tone: .cyan)
        pOrd.badge("SV3 · Tốc độ nhanh · 18đ", x: pad + 132, y: 278, w: 176, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.badge("Online", x: cw - pad - 60, y: 278, w: 66, h: 22, style: .dotPill, tone: .green)
        pOrd.icon("chevron.right", x: cw - pad - 16, y: 278, size: 14, tone: .muted)

        // Số Lượng & Time Delay
        pOrd.frame(.heroCard, x: midX, y: 394, w: fullW, h: 152, radius: 16)
        pOrd.badge("Số lượng (mặc định 1.000)", x: pad + 98, y: 344, w: 174, h: 18, style: .plainText, tone: .neutral)
        pOrd.frame(.stepperBox, x: cw - pad - 56, y: 344, w: 94, h: 30)
        pOrd.frame(.sliderThin, x: midX, y: 382, w: fullW - 28, h: 22)

        pOrd.badge("Time Delay (giây giữa các phiên)", x: pad + 114, y: 416, w: 206, h: 18, style: .plainText, tone: .muted)
        pOrd.badge("5s", x: cw - pad - 32, y: 416, w: 42, h: 22, style: .softPill, tone: .amber)
        pOrd.frame(.sliderThin, x: midX, y: 446, w: fullW - 28, h: 22)

        // Bảo Hành & Tóm Tắt Chi Phí
        pOrd.frame(.singleRow, x: midX, y: 506, w: fullW, h: 50, radius: 14)
        pOrd.icon("shield.fill", x: pad + 24, y: 506, size: 18, tone: .green)
        pOrd.badge("Bảo hành tự động 30 ngày", x: pad + 130, y: 506, w: 174, h: 20, style: .plainText, tone: .neutral)
        pOrd.frame(.switchToggle, x: cw - pad - 36, y: 506, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pOrd.frame(.sunkenPanel, x: midX, y: 576, w: fullW, h: 64, radius: 14)
        pOrd.badge("Tổng thanh toán", x: pad + 68, y: 562, w: 118, h: 18, style: .plainText, tone: .muted)
        pOrd.badge("18.000đ", x: cw - pad - 52, y: 562, w: 86, h: 24, style: .plainText, tone: .cyan)
        pOrd.badge("Chiết khấu CTV VIP -15%", x: pad + 92, y: 590, w: 164, h: 18, style: .softPill, tone: .green)

        pOrd.badge("Thanh toán & Chạy Đơn · 18.000đ", x: midX, y: 654, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sv_sh_confirm")
        addServiceDock(pOrd, active: 1)

        // =====================================================================
        // 3. QUẢN LÝ ĐƠN HÀNG (CUỘN DỌC 790pt · 6 CHIP LỌC VUỐT NGANG!)
        // =====================================================================
        let pHist = PageCraft(
            id: "sv_history", name: "Đơn Hàng",
            contentHeight: 790, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Đơn hàng của tôi", x: pad + 78, y: 22, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm mã đơn #ORD, link...")

        let svFilters = ["Tất cả", "Đang chạy", "Chờ duyệt", "Hoàn thành", "Tạm dừng", "Hoàn tiền"]
        for (i, f) in svFilters.enumerated() {
            let fx = pad + 48.0 + Double(i) * 98.0
            pHist.badge(f, x: fx, y: 116, w: 90, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(f)", altTone: .cyan, hScroll: "sv_hist_filters")
        }

        // Đơn 1 Đang Chạy (Có Progress Live)
        pHist.frame(.heroCard, x: midX, y: 214, w: fullW, h: 134, radius: 16, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.icon("arrow.triangle.2.circlepath", x: pad + 24, y: 170, size: 17, tone: .cyan, motion: .spin)
        pHist.badge("#ORD-9824 · Follow TikTok", x: pad + 132, y: 170, w: 182, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.badge("Đang chạy", x: cw - pad - 54, y: 170, w: 86, h: 22, style: .dotPill, tone: .cyan, motion: .pulse)
        pHist.frame(.progressThin, x: midX, y: 210, w: fullW - 28, h: 12, motion: .progressRun)
        pHist.badge("680 / 1.000 · SV3", x: pad + 76, y: 250, w: 130, h: 18, style: .plainText, tone: .muted)
        pHist.badge("Xem Log", x: cw - pad - 122, y: 250, w: 72, h: 26, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_logs")
        pHist.badge("Tạm dừng", x: cw - pad - 44, y: 250, w: 74, h: 26, style: .softPill, tone: .amber, tap: .toggleState, altText: "Chạy tiếp", altTone: .green)

        // 4 Đơn Tiếp Theo
        let svOrders: [(String, String, String, String, StudioSemanticTone)] = [
            ("checkmark.seal.fill", "#ORD-9821 · Like Bài Viết FB", "500/500 · 7.500đ", "Hoàn thành", .green),
            ("arrow.triangle.2.circlepath", "#ORD-9819 · Mem Telegram", "200/500 · 17.500đ", "Đang chạy", .cyan),
            ("checkmark.seal.fill", "#ORD-9815 · View Video IG", "10K/10K · 80.000đ", "Hoàn thành", .green),
            ("xmark.circle.fill", "#ORD-9808 · Mắt Live FB", "0/200 · Hoàn 12.000đ", "Hoàn tiền", .red)
        ]
        for (i, o) in svOrders.enumerated() {
            let oy = 336.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: oy, w: fullW, h: 72, radius: 14, tap: .openSheet, targetPage: "sv_sh_detail")
            pHist.icon(o.0, x: pad + 33, y: oy, size: 20, tone: o.4)
            pHist.badge(o.1, x: pad + 150, y: oy - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
            pHist.badge(o.2, x: pad + 138, y: oy + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHist.badge(o.3, x: cw - pad - 50, y: oy, w: 82, h: 22, style: .softPill, tone: o.4)
        }
        addServiceDock(pHist, active: 2)

        // =====================================================================
        // 4. NẠP TIỀN VIETQR TỰ ĐỘNG (CUỘN DỌC 740pt + MỆNH GIÁ VUỐT NGANG!)
        // =====================================================================
        let pTop = PageCraft(
            id: "sv_topup", name: "Nạp Tiền QR",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pTop, title: "Nạp tiền tự động", rightBadge: "Auto 10s")

        let topChips = ["50K", "100K", "200K", "500K", "1TR", "2TR"]
        for (i, tc) in topChips.enumerated() {
            let tx = pad + 42.0 + Double(i) * 82.0
            pTop.badge(tc, x: tx, y: 82, w: 72, h: 28, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(tc)", altTone: .green, hScroll: "sv_topup_amts")
        }

        pTop.frame(.receiptCard, x: midX, y: 266, w: fullW, h: 312, radius: 18)
        pTop.badge("MB Bank · VietQR 24/7", x: midX, y: 132, w: 180, h: 22, style: .plainText, tone: .cyan)
        pTop.frame(.qrMiniBox, x: midX, y: 224, w: 140, h: 140)
        pTop.badge("Nội dung CK: NAPPRO8824", x: midX, y: 334, w: 208, h: 26, style: .softPill, tone: .amber, tap: .showToast, toast: "Đã sao chép NAPPRO8824 ✓")
        pTop.badge("Sao chép STK", x: pad + 78, y: 382, w: 112, h: 32, style: .outlinePill, tone: .cyan, tap: .showToast, toast: "Đã sao chép STK MB Bank ✓")
        pTop.badge("Tôi đã chuyển", x: cw - pad - 78, y: 382, w: 118, h: 32, style: .solidPill, tone: .accent, tap: .showToast, toast: "Hệ thống đang kiểm tra giao dịch...")

        pTop.badge("Lịch sử nạp gần đây", x: pad + 78, y: 454, w: 150, h: 20, style: .plainText, tone: .neutral)
        pTop.frame(.richRow, x: midX, y: 508, w: fullW, h: 66, radius: 14)
        pTop.icon("creditcard.fill", x: pad + 32, y: 508, size: 20, tone: .green)
        pTop.badge("MB Bank · Auto VietQR", x: pad + 144, y: 496, w: 162, h: 19, style: .plainText, tone: .neutral)
        pTop.badge("25/12 · Thành công", x: pad + 132, y: 520, w: 138, h: 16, style: .plainText, tone: .muted)
        pTop.badge("+500.000đ", x: cw - pad - 50, y: 508, w: 86, h: 22, style: .softPill, tone: .green)

        pTop.frame(.richRow, x: midX, y: 586, w: fullW, h: 66, radius: 14)
        pTop.icon("creditcard.fill", x: pad + 32, y: 586, size: 20, tone: .cyan)
        pTop.badge("Vietcombank · Auto", x: pad + 138, y: 574, w: 150, h: 19, style: .plainText, tone: .neutral)
        pTop.badge("22/12 · Thành công", x: pad + 132, y: 598, w: 138, h: 16, style: .plainText, tone: .muted)
        pTop.badge("+200.000đ", x: cw - pad - 50, y: 586, w: 86, h: 22, style: .softPill, tone: .green)

        addServiceDock(pTop, active: 0)

        // =====================================================================
        // 5. BẢNG GIÁ & CẤP BẬC VIP
        // =====================================================================
        let pPrice = PageCraft(
            id: "sv_pricing", name: "Bảng Giá VIP",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pPrice, title: "Bảng giá & Cấp bậc")

        pPrice.frame(.heroCard, x: midX, y: 132, w: fullW, h: 122, radius: 16)
        pPrice.icon("crown.fill", x: pad + 26, y: 94, size: 22, tone: .amber)
        pPrice.badge("Hạng CTV VIP · Giảm 15%", x: pad + 136, y: 94, w: 184, h: 22, style: .plainText, tone: .amber)
        pPrice.frame(.progressThin, x: midX, y: 134, w: fullW - 28, h: 12, motion: .progressRun)
        pPrice.badge("Nạp thêm 2.15M lên Đại Lý (-25%)", x: pad + 126, y: 166, w: 224, h: 18, style: .plainText, tone: .muted)

        let prices: [(String, String, String, StudioSemanticTone)] = [
            ("hand.thumbsup.fill", "Facebook Like Bài Viết", "15đ / lượt", .accent),
            ("play.circle.fill", "TikTok View Video Nhanh", "8đ / lượt", .cyan),
            ("person.2.fill", "TikTok Follow Thật", "38đ / lượt", .red),
            ("paperplane.fill", "Telegram Member Kênh", "35đ / lượt", .cyan),
            ("heart.fill", "Instagram Follow VIP", "42đ / lượt", .purple)
        ]
        for (i, pr) in prices.enumerated() {
            let py = 242.0 + Double(i) * 74.0
            pPrice.frame(.singleRow, x: midX, y: py, w: fullW, h: 62, radius: 14, tap: .navigatePage, targetPage: "sv_order")
            pPrice.icon(pr.0, x: pad + 24, y: py, size: 20, tone: pr.3)
            pPrice.badge(pr.1, x: pad + 132, y: py, w: 178, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sv_order")
            pPrice.badge(pr.2, x: cw - pad - 54, y: py, w: 88, h: 24, style: .softPill, tone: pr.3)
        }
        addServiceDock(pPrice, active: 0)

        // =====================================================================
        // 6. NHẬT KÝ CHẠY LIVE (EXECUTION LOGS)
        // =====================================================================
        let pLogs = PageCraft(id: "sv_logs", name: "Nhật Ký Live", builtHeight: ch, topBleed: true, bottomBleed: true)
        addServiceTopBar(pLogs, title: "Nhật ký chạy Live", rightBadge: "LIVE")

        pLogs.frame(.heroCard, x: midX, y: 116, w: fullW, h: 92, radius: 16)
        pLogs.badge("#ORD-9824 · Follow TikTok", x: pad + 114, y: 94, w: 196, h: 20, style: .plainText, tone: .neutral)
        pLogs.badge("68%", x: cw - pad - 34, y: 94, w: 46, h: 22, style: .softPill, tone: .cyan)
        pLogs.frame(.progressThin, x: midX, y: 132, w: fullW - 28, h: 12, motion: .progressRun)

        pLogs.frame(.sunkenPanel, x: midX, y: 314, w: fullW, h: 268, radius: 16)
        let logLines: [(String, StudioSemanticTone)] = [
            ("[13:30:02] Khởi tạo phiên #ORD-9824", .muted),
            ("[13:30:04] Kết nối SV3 · Ping 22ms ✓", .green),
            ("[13:30:09] Bắt đầu chạy · Delay 5 giây", .cyan),
            ("[13:30:15] Hoàn tất đợt 1: +220 follow", .green),
            ("[13:30:22] Hoàn tất đợt 2: +460 follow", .green),
            ("[13:30:28] Đang chạy đợt 3 · 680/1000", .amber)
        ]
        for (i, ll) in logLines.enumerated() {
            pLogs.badge(ll.0, x: midX, y: 208.0 + Double(i) * 38.0, w: fullW - 24, h: 20, style: .plainText, tone: ll.1)
        }

        let halfW = (fullW - 10) / 2.0
        pLogs.badge("Tạm dừng", x: pad + halfW / 2, y: dockY - 62, w: halfW, h: 44, style: .outlinePill, tone: .amber, tap: .toggleState, altText: "Chạy tiếp", altTone: .green, pin: .bottom)
        pLogs.badge("Sao chép Log", x: cw - pad - halfW / 2, y: dockY - 62, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã sao chép nhật ký chạy ✓", pin: .bottom)
        addServiceDock(pLogs, active: 2)

        // =====================================================================
        // 7. THÔNG BÁO HỆ THỐNG
        // =====================================================================
        let pNoti = PageCraft(id: "sv_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        addServiceTopBar(pNoti, title: "Thông báo")

        let svNotis = [
            ("Đơn #ORD-9821 đã hoàn thành 100%", "Vừa xong · Đơn hàng", "sv_history"),
            ("Cộng +500.000đ qua MB Bank Auto", "18 phút trước · Nạp tiền", "sv_topup"),
            ("Mở mới SV3 TikTok siêu tốc 18đ", "Hôm nay · Hệ thống", "sv_pricing"),
            ("Phiên #ORD-9824 đạt tiến độ 68%", "Hôm nay · Log Live", "sv_logs")
        ]
        for (i, n) in svNotis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: n.2)
            pNoti.icon("bell.badge.fill", x: pad + 33, y: ny, size: 20, tone: i == 0 ? .green : .cyan)
            pNoti.badge(n.0, x: pad + 172, y: ny - 10, w: 214, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 146, y: ny + 14, w: 162, h: 16, style: .plainText, tone: .muted)
        }
        addServiceDock(pNoti, active: 0)

        // =====================================================================
        // 8. TÀI KHOẢN & API KEY
        // =====================================================================
        let pAcc = PageCraft(
            id: "sv_account", name: "Tài Khoản",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("ID #8824 · CTV VIP", x: pad + 130, y: 60, w: 132, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("VIP", x: cw - pad - 34, y: 44, w: 50, h: 24, style: .solidPill, tone: .amber, pin: .top)
        pAcc.badge("Đã xác thực", x: pad + 124, y: 84, w: 106, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        let accRows: [(String, String, StudioSemanticTone, String)] = [
            ("Lịch sử nạp tiền VietQR", "wallet.pass.fill", .green, "sv_topup"),
            ("Bảng giá & Cấp bậc VIP", "tag.fill", .amber, "sv_pricing"),
            ("Nhật ký chạy trực tiếp", "terminal.fill", .cyan, "sv_logs"),
            ("Hỗ trợ Telegram 24/7", "headphones", .accent, "sv_noti")
        ]
        for (i, r) in accRows.enumerated() {
            let ry = 154.0 + Double(i) * 64.0
            pAcc.frame(.singleRow, x: midX, y: ry, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: r.3)
            pAcc.icon(r.1, x: pad + 24, y: ry, size: 19, tone: r.2)
            pAcc.badge(r.0, x: pad + 136, y: ry, w: 178, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: r.3)
            pAcc.icon("chevron.right", x: cw - pad - 18, y: ry, size: 14, tone: .muted)
        }

        pAcc.frame(.singleRow, x: midX, y: 410, w: fullW, h: 54, radius: 14)
        pAcc.icon("key.fill", x: pad + 24, y: 410, size: 19, tone: .amber)
        pAcc.badge("API Key: sk_live_••••88", x: pad + 134, y: 410, w: 174, h: 20, style: .plainText, tone: .cyan, tap: .toggleState, altText: "API Key: Đã sao chép ✓", altTone: .green)
        pAcc.icon("doc.on.doc.fill", x: cw - pad - 20, y: 410, size: 18, tone: .muted, tap: .showToast, toast: "Đã sao chép API Key ✓")

        pAcc.frame(.singleRow, x: midX, y: 474, w: fullW, h: 54, radius: 14)
        pAcc.icon("bell.badge.fill", x: pad + 24, y: 474, size: 19, tone: .cyan)
        pAcc.badge("Báo khi đơn hoàn thành", x: pad + 132, y: 474, w: 172, h: 20, style: .plainText, tone: .neutral)
        pAcc.frame(.switchToggle, x: cw - pad - 36, y: 474, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pAcc.badge("Đăng xuất", x: midX, y: 556, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sv_home", altText: "Đăng xuất Dịch Vụ Pro?", toast: "Xác nhận kết thúc phiên đăng nhập hiện tại.")
        addServiceDock(pAcc, active: 3)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shSrv = PageCraft(id: "sv_sh_server", name: "Chọn Server", kind: .sheet, sheetHeight: 340)
        shSrv.badge("Chọn máy chủ chạy đơn", x: pad + 96, y: 34, w: 174, h: 22, style: .plainText, tone: .neutral)
        shSrv.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srvList: [(String, String, String, StudioSemanticTone)] = [
            ("bolt.fill", "SV3 · Nhanh · 18đ", "Online", .cyan),
            ("shield.fill", "SV5 · Bảo hành · 32đ", "Online", .green),
            ("crown.fill", "SV8 · VIP Thật · 45đ", "Online", .amber),
            ("pause.circle.fill", "SV1 · Giá rẻ · 12đ", "Bảo trì", .red)
        ]
        for (i, s) in srvList.enumerated() {
            let sy = 92.0 + Double(i) * 58.0
            shSrv.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.1)")
            shSrv.icon(s.0, x: pad + 24, y: sy, size: 18, tone: s.3)
            shSrv.badge(s.1, x: pad + 128, y: sy, w: 168, h: 20, style: .plainText, tone: .neutral, tap: .goBack)
            shSrv.badge(s.2, x: cw - pad - 46, y: sy, w: 72, h: 22, style: .dotPill, tone: i == 3 ? .amber : .green)
        }

        let shConf = PageCraft(id: "sv_sh_confirm", name: "Xác Nhận Đơn", kind: .sheet, sheetHeight: 330)
        shConf.badge("Xác nhận tạo đơn mới", x: pad + 92, y: 34, w: 170, h: 22, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 132, w: fullW, h: 120, radius: 14)
        shConf.badge("Dịch vụ: Follow TikTok · SV3", x: pad + 116, y: 98, w: 206, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Số lượng: 1.000 · Delay 5s", x: pad + 110, y: 130, w: 194, h: 18, style: .plainText, tone: .muted)
        shConf.badge("Tổng trừ ví: 18.000đ", x: pad + 96, y: 164, w: 168, h: 22, style: .plainText, tone: .cyan)
        shConf.badge("Xác nhận & Chạy Ngay", x: midX, y: 248, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_logs", toast: "Đã đẩy đơn #ORD-9825 vào hàng đợi ✓")

        let shDet = PageCraft(id: "sv_sh_detail", name: "Chi Tiết Đơn", kind: .sheet, sheetHeight: 360)
        shDet.badge("Chi tiết #ORD-9824", x: pad + 82, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shDet.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shDet.frame(.receiptCard, x: midX, y: 166, w: fullW, h: 186, radius: 16)
        shDet.badge("Đang chạy · 680/1.000", x: pad + 96, y: 106, w: 164, h: 24, style: .dotPill, tone: .cyan, motion: .pulse)
        shDet.badge("Bảo hành", x: cw - pad - 54, y: 106, w: 84, h: 24, style: .softPill, tone: .green)
        shDet.frame(.progressThin, x: midX, y: 194, w: fullW - 32, h: 12, motion: .progressRun)
        shDet.badge("SV3 · Delay 5s · 18.000đ", x: midX, y: 226, w: 206, h: 18, style: .plainText, tone: .muted)
        shDet.badge("Xem Log Live", x: pad + halfW / 2, y: 298, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_logs")
        shDet.badge("Hoàn tiền", x: cw - pad - halfW / 2, y: 298, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sv_history", altText: "Yêu cầu hoàn tiền?", toast: "Hệ thống sẽ hoàn số lượng chưa chạy về ví.")

        return [
            pHome.build(), pOrd.build(), pHist.build(), pTop.build(),
            pPrice.build(), pLogs.build(), pNoti.build(), pAcc.build(),
            shSrv.build(), shConf.build(), shDet.build()
        ]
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
    // C. GRAB XANH 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    private static func buildGrabApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addGrabDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "gr_home"),
                ("list.bullet.rectangle.fill", "Hoạt động", "gr_activity"),
                ("wallet.pass.fill", "Thanh toán", "gr_pay"),
                ("person.fill", "Tài khoản", "gr_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(
                    it.0, x: ix, y: dockY - 7, size: 20,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
                p.badge(
                    it.1, x: ix, y: dockY + 13, w: step - 4, h: 14,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addGrabTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ GRAB (CUỘN DỌC 1090pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "gr_home", name: "Grab · Trang Chủ",
            contentHeight: 1096, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Xanh Grab Ghim Cứng Trên Cùng
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 44) / 2, y: 27, w: fullW - 44, h: 36, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "gr_route", pin: .top, placeholder: "Bạn muốn đi đâu hôm nay?")
        pHome.icon("qrcode.viewfinder", x: cw - pad - 16, y: 27, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "gr_pay", pin: .top)

        // (B) Vùng Xanh Nối Liền Khối Xuống Thân (0 Kẽ Hở Khi Kéo Xuống!)
        pHome.frame(.headerBar, x: midX, y: 74, w: cw, h: 52, accent: true, radius: 20, border: .none)

        // Lưới 4×2 Dịch Vụ Grab Phẳng Trong Mảng Trắng Sạch
        pHome.frame(.tallContainer, x: midX, y: 170, w: fullW, h: 174, radius: 16, border: .thin, surface: .shadow)
        let svcW = (fullW - 12) / 4.0
        let grabSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("car.fill", "Ô tô", .green, "gr_route"),
                ("bicycle", "Xe máy", .green, "gr_route"),
                ("fork.knife", "Đồ ăn", .amber, "gr_food"),
                ("shippingbox.fill", "Giao hàng", .green, "gr_express")
            ],
            [
                ("bag.fill", "Đi chợ", .green, "gr_food"),
                ("wallet.pass.fill", "Thanh toán", .accent, "gr_pay"),
                ("tag.fill", "Ưu đãi", .red, "gr_sh_pay"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "gr_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 128.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = grabSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("gr_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Hai Thẻ Ví Grab & Điểm Thưởng
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.frame(.singleRow, x: pad + halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "gr_pay")
        pHome.icon("wallet.pass.fill", x: pad + 22, y: 294, size: 20, tone: .accent)
        pHome.badge("Ví Grab", x: pad + 78, y: 282, w: 72, h: 16, style: .plainText, tone: .muted)
        pHome.badge("1.250.000đ", x: pad + 90, y: 304, w: 98, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_pay")

        pHome.frame(.singleRow, x: cw - pad - halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "gr_account")
        pHome.icon("crown.fill", x: cw - pad - halfW + 22, y: 294, size: 20, tone: .amber)
        pHome.badge("Điểm thưởng", x: cw - pad - halfW + 90, y: 282, w: 92, h: 16, style: .plainText, tone: .muted)
        pHome.badge("2.450 điểm", x: cw - pad - halfW + 86, y: 304, w: 88, h: 20, style: .plainText, tone: .amber, tap: .navigatePage, targetPage: "gr_account")

        // (C) DẢI BANNER ƯU ĐÃI VUỐT NGANG (hScroll: "gr_home_banners")
        pHome.badge("Khám phá cùng Grab", x: pad + 78, y: 350, w: 154, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 420.0
        let grBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Giảm 25% GrabCar & Bike", "Áp dụng khung giờ cao điểm", "Ưu đãi", .accent, "gr_map"),
            ("GrabFood Freeship 0đ", "Đặt quán ngon gần bạn giao 15p", "Freeship", .green, "gr_food"),
            ("GrabExpress Siêu Tốc", "Giao nội thành chỉ từ 19.000đ", "Nhanh", .cyan, "gr_express")
        ]
        for (i, b) in grBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 106, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "gr_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 26, w: 72, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "gr_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "gr_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "gr_home_banners")
        }

        // (D) DẢI QUÁN NGON GRABFOOD VUỐT NGANG (hScroll: "gr_home_food")
        pHome.badge("Quán ngon gần bạn", x: pad + 72, y: 500, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 500, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "gr_food")

        let foodW = 168.0
        let foodY = 614.0
        let grFoods: [(String, String, String)] = [
            ("Phở Thìn 13 Lò Đúc", "4.9", "Freeship"),
            ("Highlands Coffee", "4.8", "Giảm 30K"),
            ("Bún Chả Hương Liên", "4.9", "Bán chạy")
        ]
        for (i, fd) in grFoods.enumerated() {
            let fx = pad + foodW / 2.0 + Double(i) * (foodW + 10.0)
            pHome.frame(.productCard, x: fx, y: foodY, w: foodW, h: 184, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_home_food")
            pHome.badge(fd.2, x: fx - foodW / 2.0 + 44, y: foodY - 72, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .green : .red, hScroll: "gr_home_food")
            pHome.badge(fd.0, x: fx, y: foodY + 38, w: foodW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_home_food")
            pHome.badge(fd.1, x: fx - 20, y: foodY + 66, w: 106, h: 20, style: .starRating, tone: .amber, hScroll: "gr_home_food")
        }

        // (E) ĐỊA ĐIỂM ĐÃ LƯU & ĐẶT XE NHANH
        pHome.badge("Đặt xe nhanh từ vị trí của bạn", x: pad + 112, y: 734, w: 222, h: 20, style: .plainText, tone: .neutral)

        pHome.frame(.singleRow, x: midX, y: 786, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
        pHome.icon("house.fill", x: pad + 24, y: 786, size: 20, tone: .accent)
        pHome.badge("Nhà riêng", x: pad + 92, y: 774, w: 86, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("128 Nguyễn Trãi, Thanh Xuân", x: pad + 148, y: 798, w: 196, h: 16, style: .plainText, tone: .muted)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 786, size: 14, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 854, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
        pHome.icon("building.2.fill", x: pad + 24, y: 854, size: 20, tone: .cyan)
        pHome.badge("Công ty", x: pad + 86, y: 842, w: 74, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("Keangnam Landmark 72", x: pad + 136, y: 866, w: 174, h: 16, style: .plainText, tone: .muted)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 854, size: 14, tone: .muted)

        // Bản Đồ Mini
        pHome.frame(.mapCanvas, x: midX, y: 974, w: fullW, h: 152, radius: 16, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("Đặt xe ngay", x: cw - pad - 60, y: 1024, w: 98, h: 30, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map")

        addGrabDock(pHome, active: 0)

        // =====================================================================
        // 2. CHỌN LỘ TRÌNH A → B (HARD-LOCKED)
        // =====================================================================
        let pRoute = PageCraft(id: "gr_route", name: "Chọn Điểm Đến", builtHeight: ch, topBleed: true, bottomBleed: false)
        addGrabTopBar(pRoute, title: "Chọn điểm đón & đến", rightIcon: "map.fill", rightPage: "gr_map")

        pRoute.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pRoute.badge("Vị trí hiện tại · Hoàn Kiếm", x: pad + 138, y: 100, w: 196, h: 20, style: .plainText, tone: .neutral)
        pRoute.frame(.inputField, x: pad + 168, y: 154, w: fullW - 96, h: 36, radius: 10, placeholder: "Nhập địa chỉ điểm đến...")
        pRoute.icon("arrow.up.arrow.down", x: cw - pad - 22, y: 128, size: 18, tone: .muted, tap: .showToast, toast: "Đã đảo điểm đón / đến")

        // Dải Địa Điểm Lưu Vuốt Ngang
        let savedChips = ["Nhà riêng", "Công ty", "Sân bay Nội Bài", "Hồ Gươm", "Vincom"]
        for (i, sc) in savedChips.enumerated() {
            let sx = pad + 56.0 + Double(i) * 116.0
            pRoute.badge(sc, x: sx, y: 214, w: 106, h: 28, style: i == 0 ? .softPill : .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "gr_map", hScroll: "gr_saved_chips")
        }

        let recents = [
            ("Keangnam Landmark 72", "Phạm Hùng, Nam Từ Liêm"),
            ("Aeon Mall Long Biên", "27 Cổ Linh, Long Biên"),
            ("Ga Hà Nội", "120 Lê Duẩn, Hoàn Kiếm")
        ]
        for (i, r) in recents.enumerated() {
            let ry = 278.0 + Double(i) * 68.0
            pRoute.frame(.singleRow, x: midX, y: ry, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
            pRoute.icon("mappin.and.ellipse", x: pad + 24, y: ry, size: 19, tone: .red)
            pRoute.badge(r.0, x: pad + 132, y: ry - 10, w: 180, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
            pRoute.badge(r.1, x: pad + 132, y: ry + 12, w: 180, h: 16, style: .plainText, tone: .muted)
            pRoute.icon("chevron.right", x: cw - pad - 16, y: ry, size: 14, tone: .muted)
        }

        pRoute.badge("Chọn trực tiếp trên bản đồ", x: midX, y: ch - 42, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map", pin: .bottom)

        // =====================================================================
        // 3. ĐẶT XE TRÊN BẢN ĐỒ (FULL-BLEED MAP + BOTTOM BOOKING PANEL!)
        // =====================================================================
        let pMap = PageCraft(id: "gr_map", name: "Đặt Xe Bản Đồ", builtHeight: ch, topBleed: false, bottomBleed: true)

        // Bản Đồ Tràn Kín Từ Đỉnh Tới Sau Bảng Chọn Xe (0 Kẽ Hở Mọi Cỡ iPhone!)
        let mapH = max(340.0, ch - 340.0)
        pMap.frame(.mapCanvas, x: midX, y: mapH / 2.0, w: cw, h: mapH, radius: 0, border: .none)
        pMap.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pMap.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pMap.badge("An toàn", x: cw - pad - 48, y: 34, w: 86, h: 28, style: .iconPill, tone: .cyan, symbol: "shield.fill", tap: .showToast, toast: "Trung tâm An toàn Grab", pin: .top)
        pMap.frame(.circleIcon, x: cw - pad - 20, y: ch - 404, w: 38, h: 38, border: .none, surface: .shadow, tap: .showToast, toast: "Định vị GPS chính xác", pin: .bottom)
        pMap.icon("scope", x: cw - pad - 20, y: ch - 404, size: 19, tone: .accent, tap: .showToast, toast: "Định vị GPS chính xác", pin: .bottom)

        // Bảng Chọn Xe Trắng Liền Khối Bên Dưới
        pMap.frame(.tallContainer, x: midX, y: ch - 190, w: cw, h: 380, radius: 22, border: .thin, surface: .flat, pin: .bottom)
        let vehicles: [(String, String, String, String, Bool)] = [
            ("car.fill", "GrabCar 4 chỗ", "4 phút · Tiêu chuẩn", "58.000đ", true),
            ("bicycle", "GrabBike", "2 phút · Tiết kiệm", "24.000đ", false),
            ("car.fill", "GrabCar 7 chỗ", "6 phút · Rộng rãi", "74.000đ", false)
        ]
        for (i, v) in vehicles.enumerated() {
            let vy = ch - 322.0 + Double(i) * 66.0
            pMap.frame(.singleRow, x: midX, y: vy, w: fullW, h: 56, accent: false, radius: 14, border: v.4 ? .bold : .thin, tap: .toggleState, toast: "Đã chọn \(v.1)", pin: .bottom)
            pMap.icon(v.0, x: pad + 24, y: vy, size: 22, tone: .green, pin: .bottom)
            pMap.badge(v.1, x: pad + 114, y: vy - 10, w: 132, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
            pMap.badge(v.2, x: pad + 118, y: vy + 12, w: 140, h: 15, style: .plainText, tone: .muted, pin: .bottom)
            pMap.badge(v.3, x: cw - pad - 48, y: vy, w: 78, h: 22, style: .plainText, tone: v.4 ? .accent : .neutral, pin: .bottom)
        }

        // Thanh Ví + Khuyến Mãi + Nút Đặt Xe Sát Đáy
        pMap.badge("Ví Grab", x: pad + 52, y: ch - 118, w: 88, h: 28, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)
        pMap.badge("Ưu đãi -15K", x: cw - pad - 58, y: ch - 118, w: 102, h: 28, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)
        pMap.badge("Đặt GrabCar · 58.000đ", x: midX, y: ch - 62, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver", pin: .bottom)

        // =====================================================================
        // 4. GRABFOOD ĐỒ ĂN (CUỘN DỌC 900pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pFood = PageCraft(
            id: "gr_food", name: "GrabFood",
            contentHeight: 900, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pFood.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pFood.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pFood.badge("Giao đến: 128 Nguyễn Trãi", x: midX, y: 22, w: 204, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pFood.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .openSheet, targetPage: "gr_sh_pay", pin: .top)
        pFood.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Bạn đang thèm món gì?")

        let foodCats = ["Tất cả", "Cơm · Phở", "Trà sữa", "Gà rán", "Ăn vặt", "Freeship"]
        for (i, fc) in foodCats.enumerated() {
            let fx = pad + 48.0 + Double(i) * 96.0
            pFood.badge(fc, x: fx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(fc)", altTone: .green, hScroll: "gr_food_cats")
        }

        // Quán Nổi Bật Vuốt Ngang
        pFood.badge("Quán đối tác Freeship", x: pad + 82, y: 158, w: 162, h: 20, style: .plainText, tone: .neutral)
        for (i, fd) in grFoods.enumerated() {
            let fx = pad + foodW / 2.0 + Double(i) * (foodW + 10.0)
            pFood.frame(.productCard, x: fx, y: 272, w: foodW, h: 184, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_food_deals")
            pFood.badge(fd.2, x: fx - foodW / 2.0 + 44, y: 200, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .green : .red, hScroll: "gr_food_deals")
            pFood.badge(fd.0, x: fx, y: 310, w: foodW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_food_deals")
            pFood.badge(fd.1, x: fx - 20, y: 338, w: 106, h: 20, style: .starRating, tone: .amber, hScroll: "gr_food_deals")
        }

        // Danh Sách Quán Dọc
        pFood.badge("Đề xuất quanh bạn", x: pad + 72, y: 394, w: 142, h: 20, style: .plainText, tone: .neutral)
        let foodRows = [
            ("Phở Thìn 13 Lò Đúc", "15 phút · 1.2 km · Freeship", "4.9"),
            ("Cơm Tấm Sài Gòn 88", "20 phút · 1.8 km · Giảm 25K", "4.8"),
            ("Trà Sữa Gong Cha", "12 phút · 0.9 km · Freeship", "4.9"),
            ("Lotteria Gà Rán", "22 phút · 2.1 km · Combo -35%", "4.7")
        ]
        for (i, fr) in foodRows.enumerated() {
            let ry = 456.0 + Double(i) * 92.0
            pFood.frame(.richRow, x: midX, y: ry, w: fullW, h: 78, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail")
            pFood.icon("fork.knife", x: pad + 35, y: ry, size: 22, tone: .amber)
            pFood.badge(fr.0, x: pad + 150, y: ry - 16, w: 168, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail")
            pFood.badge(fr.1, x: pad + 154, y: ry + 8, w: 176, h: 16, style: .plainText, tone: .muted)
            pFood.badge(fr.2, x: cw - pad - 56, y: ry - 14, w: 96, h: 20, style: .starRating, tone: .amber)
        }
        addGrabDock(pFood, active: 0)

        // =====================================================================
        // 5. CHI TIẾT QUÁN & CHỌN MÓN
        // =====================================================================
        let pFdDet = PageCraft(
            id: "gr_food_detail", name: "Chi Tiết Quán",
            contentHeight: 740, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pFdDet.frame(.media16x9, x: midX, y: 96, w: cw, h: 192, radius: 0, border: .none)
        pFdDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pFdDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pFdDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .toggleState, pin: .top)
        pFdDet.icon("heart", x: cw - pad - 20, y: 34, size: 19, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .top)

        pFdDet.frame(.heroCard, x: midX, y: 226, w: fullW, h: 98, radius: 16, surface: .shadow)
        pFdDet.badge("Phở Thìn 13 Lò Đúc", x: pad + 102, y: 202, w: 178, h: 22, style: .plainText, tone: .neutral)
        pFdDet.badge("Freeship", x: cw - pad - 48, y: 202, w: 74, h: 22, style: .softPill, tone: .green)
        pFdDet.badge("4.9", x: pad + 68, y: 242, w: 108, h: 22, style: .starRating, tone: .amber)
        pFdDet.badge("Giao 15 phút · 1.2 km", x: cw - pad - 82, y: 242, w: 142, h: 18, style: .plainText, tone: .muted)

        pFdDet.badge("Thực đơn bán chạy", x: pad + 72, y: 302, w: 142, h: 20, style: .plainText, tone: .neutral)
        let menuItems = [
            ("Phở Tái Lăn Đặc Biệt", "65.000đ"),
            ("Quẩy Nóng Giòn (Đĩa)", "10.000đ"),
            ("Trà Đá Chanh Tươi", "5.000đ")
        ]
        for (i, mi) in menuItems.enumerated() {
            let my = 362.0 + Double(i) * 86.0
            pFdDet.frame(.richRow, x: midX, y: my, w: fullW, h: 74, radius: 14)
            pFdDet.icon("fork.knife", x: pad + 34, y: my, size: 20, tone: .amber)
            pFdDet.badge(mi.0, x: pad + 146, y: my - 12, w: 158, h: 19, style: .plainText, tone: .neutral)
            pFdDet.badge(mi.1, x: pad + 108, y: my + 14, w: 82, h: 20, style: .plainText, tone: .accent)
            pFdDet.frame(.stepperBox, x: cw - pad - 50, y: my, w: 84, h: 30)
        }

        // Thanh Giỏ Hàng Ghim Đáy
        pFdDet.frame(.tabBarFlush, x: midX, y: ch - 34, w: cw, h: 68, radius: 0, border: .none, pin: .bottom)
        pFdDet.badge("Giỏ hàng · 75.000đ", x: midX, y: ch - 34, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)

        // =====================================================================
        // 6. GRABEXPRESS GIAO HÀNG
        // =====================================================================
        let pExp = PageCraft(id: "gr_express", name: "GrabExpress", builtHeight: ch, topBleed: true, bottomBleed: true)
        addGrabTopBar(pExp, title: "GrabExpress · Giao nhanh")

        pExp.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pExp.badge("Người gửi · 128 Nguyễn Trãi", x: pad + 142, y: 100, w: 202, h: 20, style: .plainText, tone: .neutral)
        pExp.badge("Người nhận · Duy Tân, Cầu Giấy", x: pad + 148, y: 156, w: 214, h: 20, style: .plainText, tone: .accent)

        let expTypes = ["Siêu tốc 30p", "Tiết kiệm 2h", "Tài liệu", "Đồ ăn", "Dễ vỡ"]
        for (i, et) in expTypes.enumerated() {
            let ex = pad + 56.0 + Double(i) * 114.0
            pExp.badge(et, x: ex, y: 216, w: 104, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(et)", altTone: .green, hScroll: "gr_exp_types")
        }

        pExp.frame(.singleRow, x: midX, y: 278, w: fullW, h: 52, radius: 14)
        pExp.icon("banknote.fill", x: pad + 24, y: 278, size: 19, tone: .green)
        pExp.badge("Thu hộ tiền mặt (COD)", x: pad + 124, y: 278, w: 162, h: 20, style: .plainText, tone: .neutral)
        pExp.frame(.switchToggle, x: cw - pad - 36, y: 278, w: 48, h: 26, accent: true, toggled: false, tap: .toggleState)

        pExp.frame(.singleRow, x: midX, y: 344, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "gr_sh_pay")
        pExp.icon("wallet.pass.fill", x: pad + 24, y: 344, size: 19, tone: .accent)
        pExp.badge("Thanh toán: Ví Grab", x: pad + 118, y: 344, w: 150, h: 20, style: .plainText, tone: .neutral)
        pExp.badge("32.000đ", x: cw - pad - 44, y: 344, w: 72, h: 22, style: .softPill, tone: .green)

        pExp.badge("Giao hàng ngay · 32.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver", pin: .bottom)
        addGrabDock(pExp, active: 0)

        // =====================================================================
        // 7. HOẠT ĐỘNG & LỊCH SỬ CHUYẾN
        // =====================================================================
        let pAct = PageCraft(
            id: "gr_activity", name: "Hoạt Động",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Hoạt động của tôi", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)

        let actFilters = ["Đang diễn ra", "Ô tô", "Xe máy", "Đồ ăn", "Giao hàng"]
        for (i, af) in actFilters.enumerated() {
            let ax = pad + 52.0 + Double(i) * 104.0
            pAct.badge(af, x: ax, y: 80, w: 96, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, tap: .toggleState, altText: "✓ \(af)", altTone: .green, hScroll: "gr_act_filters")
        }

        // Chuyến Đang Diễn Ra
        pAct.badge("Tài xế đang đến · 2 phút", x: pad + 92, y: 122, w: 178, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pAct.frame(.routeTrackCard, x: midX, y: 196, w: fullW, h: 108, radius: 16, tap: .openSheet, targetPage: "gr_sh_driver")
        pAct.badge("128 Nguyễn Trãi", x: pad + 110, y: 170, w: 138, h: 19, style: .plainText, tone: .neutral)
        pAct.badge("Keangnam Landmark 72", x: pad + 128, y: 222, w: 172, h: 19, style: .plainText, tone: .accent)
        pAct.badge("Chi tiết", x: cw - pad - 44, y: 196, w: 68, h: 26, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver")

        // Lịch Sử Đã Đi
        pAct.badge("Lịch sử gần đây", x: pad + 64, y: 278, w: 126, h: 20, style: .plainText, tone: .neutral)
        let pastTrips: [(String, String, String, String, StudioSemanticTone)] = [
            ("car.fill", "GrabCar · Aeon Mall", "24/12 · Hoàn tất", "62.000đ", .green),
            ("fork.knife", "GrabFood · Phở Thìn", "23/12 · Hoàn tất", "75.000đ", .amber),
            ("bicycle", "GrabBike · Hồ Gươm", "21/12 · Hoàn tất", "22.000đ", .green),
            ("shippingbox.fill", "GrabExpress · Cầu Giấy", "19/12 · Đã hủy", "0đ", .red)
        ]
        for (i, tr) in pastTrips.enumerated() {
            let ty = 338.0 + Double(i) * 82.0
            pAct.frame(.richRow, x: midX, y: ty, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "gr_sh_driver")
            pAct.icon(tr.0, x: pad + 33, y: ty, size: 20, tone: tr.4)
            pAct.badge(tr.1, x: pad + 144, y: ty - 12, w: 160, h: 19, style: .plainText, tone: .neutral)
            pAct.badge(tr.2, x: pad + 132, y: ty + 12, w: 136, h: 16, style: .plainText, tone: .muted)
            pAct.badge(tr.3, x: cw - pad - 46, y: ty, w: 74, h: 20, style: .plainText, tone: tr.4)
        }
        addGrabDock(pAct, active: 1)

        // =====================================================================
        // 8. THANH TOÁN / VÍ GRAB
        // =====================================================================
        let pPay = PageCraft(
            id: "gr_pay", name: "Thanh Toán",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pPay.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pPay.badge("Thanh toán", x: pad + 56, y: 27, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pPay.icon("qrcode.viewfinder", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Quét mã thanh toán GrabPay", pin: .top)

        pPay.frame(.headerBar, x: midX, y: 74, w: cw, h: 52, accent: true, radius: 20, border: .none)

        pPay.frame(.heroCard, x: midX, y: 138, w: fullW, h: 122, radius: 16, surface: .shadow)
        pPay.badge("Số dư Ví Grab", x: pad + 60, y: 102, w: 108, h: 18, style: .plainText, tone: .muted)
        let grBalId = pPay.badge("1.250.000đ", id: "gr_pay_bal", x: pad + 76, y: 134, w: 132, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pPay.icon("eye.fill", x: pad + 150, y: 134, size: 18, tone: .muted, tap: .toggleState, targetPiece: grBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pPay.badge("Nạp tiền", x: pad + 58, y: 174, w: 94, h: 28, style: .solidPill, tone: .accent, tap: .showToast, toast: "Mở nạp tiền Ví Grab")
        pPay.badge("Chuyển tiền", x: pad + 164, y: 174, w: 102, h: 28, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Chuyển tiền miễn phí")

        pPay.badge("Thẻ đã liên kết", x: pad + 60, y: 228, w: 118, h: 20, style: .plainText, tone: .neutral)
        pPay.frame(.bankCard, x: midX, y: 286, w: fullW, h: 82, radius: 16)
        pPay.badge("Visa •••• 4912", x: pad + 122, y: 272, w: 126, h: 20, style: .plainText, tone: .neutral)
        pPay.badge("Đã liên kết", x: pad + 114, y: 298, w: 102, h: 20, style: .iconPill, tone: .green, symbol: "checkmark.circle.fill")

        pPay.badge("Giao dịch Ví Grab", x: pad + 72, y: 356, w: 142, h: 20, style: .plainText, tone: .neutral)
        let payRows = [
            ("arrow.up.right", "GrabCar · 24/12", "-62.000đ", StudioSemanticTone.red),
            ("arrow.up.right", "GrabFood · 23/12", "-75.000đ", .red),
            ("arrow.down.left", "Nạp tiền từ Visa", "+500.000đ", .green)
        ]
        for (i, pr) in payRows.enumerated() {
            let py = 414.0 + Double(i) * 76.0
            pPay.frame(.richRow, x: midX, y: py, w: fullW, h: 64, radius: 14)
            pPay.icon(pr.0, x: pad + 30, y: py, size: 19, tone: pr.3)
            pPay.badge(pr.1, x: pad + 136, y: py, w: 152, h: 20, style: .plainText, tone: .neutral)
            pPay.badge(pr.2, x: cw - pad - 48, y: py, w: 82, h: 22, style: .plainText, tone: pr.3)
        }
        addGrabDock(pPay, active: 2)

        // =====================================================================
        // 9. TÀI KHOẢN GRAB
        // =====================================================================
        let pAcc = PageCraft(
            id: "gr_account", name: "Tài Khoản Grab",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 38, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Hạng Bạch Kim · 2.450đ", x: pad + 154, y: 66, w: 180, h: 18, style: .plainText, tone: .onColor, pin: .top)

        let grAccRows: [(String, String, StudioSemanticTone, String)] = [
            ("Ưu đãi của tôi", "tag.fill", .red, "gr_sh_pay"),
            ("Địa điểm đã lưu", "mappin.and.ellipse", .green, "gr_route"),
            ("Thanh toán & Thẻ", "creditcard.fill", .accent, "gr_pay"),
            ("Trung tâm An toàn", "shield.fill", .cyan, "gr_sh_driver"),
            ("Hỗ trợ khách hàng 24/7", "headphones", .accent, "gr_home"),
            ("Cài đặt ứng dụng", "gearshape.fill", .muted, "gr_home")
        ]
        for (i, r) in grAccRows.enumerated() {
            let ry = 152.0 + Double(i) * 62.0
            let isSheet = r.3.hasPrefix("gr_sh")
            pAcc.frame(.singleRow, x: midX, y: ry, w: fullW, h: 52, radius: 14, tap: isSheet ? .openSheet : .navigatePage, targetPage: r.3)
            pAcc.icon(r.1, x: pad + 24, y: ry, size: 19, tone: r.2)
            pAcc.badge(r.0, x: pad + 132, y: ry, w: 172, h: 20, style: .plainText, tone: .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: r.3)
            pAcc.icon("chevron.right", x: cw - pad - 18, y: ry, size: 14, tone: .muted)
        }
        pAcc.badge("Đăng xuất", x: midX, y: 556, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "gr_home", altText: "Đăng xuất Grab?", toast: "Xác nhận đăng xuất khỏi tài khoản Grab.")
        addGrabDock(pAcc, active: 3)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shDrv = PageCraft(id: "gr_sh_driver", name: "Tài Xế Grab", kind: .sheet, sheetHeight: 350)
        shDrv.badge("Tài xế đang đến · 2 phút", x: pad + 98, y: 36, w: 184, h: 26, style: .dotPill, tone: .green, tap: .toggleState, altText: "Đang di chuyển", altTone: .cyan, motion: .pulse)
        shDrv.icon("xmark", x: cw - pad - 16, y: 36, size: 18, tone: .muted, tap: .goBack)

        shDrv.frame(.singleRow, x: midX, y: 108, w: fullW, h: 74, radius: 16)
        shDrv.frame(.avatarSmall, x: pad + 32, y: 108, w: 46, h: 46)
        shDrv.badge("Nguyễn Văn Hùng", x: pad + 124, y: 94, w: 132, h: 20, style: .plainText, tone: .neutral)
        shDrv.badge("29E1-889.24 · ★ 4.9", x: pad + 126, y: 118, w: 136, h: 16, style: .plainText, tone: .muted)
        shDrv.icon("phone.fill", x: cw - pad - 56, y: 108, size: 21, tone: .green, tap: .showToast, toast: "Đang gọi tài xế...")
        shDrv.icon("bubble.left.fill", x: cw - pad - 22, y: 108, size: 21, tone: .accent, tap: .showToast, toast: "Mở nhắn tin tài xế")

        shDrv.badge("An toàn", x: pad + 56, y: 182, w: 94, h: 30, style: .iconPill, tone: .cyan, symbol: "shield.fill", tap: .showToast, toast: "Chia sẻ hành trình trực tiếp")
        shDrv.badge("58.000đ · Ví Grab", x: cw - pad - 74, y: 182, w: 130, h: 26, style: .softPill, tone: .green)

        shDrv.badge("Hủy chuyến", x: midX, y: 266, w: fullW - 6, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "gr_home", altText: "Hủy chuyến xe?", toast: "Xác nhận hủy chuyến GrabCar hiện tại.")

        let shPay = PageCraft(id: "gr_sh_pay", name: "Thanh Toán & Ưu Đãi", kind: .sheet, sheetHeight: 350)
        shPay.badge("Phương thức thanh toán", x: pad + 98, y: 34, w: 184, h: 22, style: .plainText, tone: .neutral)
        shPay.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shPay.frame(.singleRow, x: midX, y: 92, w: fullW, h: 48, radius: 14)
        shPay.icon("wallet.pass.fill", x: pad + 24, y: 92, size: 19, tone: .accent)
        shPay.badge("Ví Grab · 1.250.000đ", x: pad + 124, y: 92, w: 162, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("checkmark.circle.fill", x: cw - pad - 20, y: 92, size: 20, tone: .accent, tap: .toggleState, altSymbol: "circle", altTone: .muted)

        shPay.frame(.singleRow, x: midX, y: 148, w: fullW, h: 48, radius: 14)
        shPay.icon("banknote.fill", x: pad + 24, y: 148, size: 19, tone: .green)
        shPay.badge("Tiền mặt", x: pad + 82, y: 148, w: 78, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("circle", x: cw - pad - 20, y: 148, size: 20, tone: .muted, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .accent)

        shPay.frame(.voucherTicket, x: midX, y: 218, w: fullW, h: 68, radius: 14)
        shPay.badge("Giảm 15K chuyến GrabCar", x: pad + 174, y: 218, w: 174, h: 19, style: .plainText, tone: .neutral)
        shPay.badge("Dùng", x: cw - pad - 34, y: 218, w: 50, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green)

        shPay.badge("Xác nhận", x: midX, y: 292, w: fullW - 6, h: 44, style: .solidPill, tone: .accent, tap: .goBack)

        let shAll = PageCraft(id: "gr_sh_all", name: "Tất Cả Dịch Vụ", kind: .sheet, sheetHeight: 300)
        shAll.badge("Tất cả dịch vụ Grab", x: pad + 86, y: 34, w: 158, h: 22, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<2 {
            let sy = 104.0 + Double(r) * 90.0
            for c in 0..<4 {
                let it = grabSvcs[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "gr_sh_all" ? "gr_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("gr_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pRoute.build(), pMap.build(), pFood.build(), pFdDet.build(),
            pExp.build(), pAct.build(), pPay.build(), pAcc.build(),
            shDrv.build(), shPay.build(), shAll.build()
        ]
    }

    // =========================================================================
    // D. SHOPEE CAM 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    private static func buildShopeeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addShopeeDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "sh_home"),
                ("storefront.fill", "Mall", "sh_mall"),
                ("video.fill", "Live", "sh_live"),
                ("bell.fill", "Thông báo", "sh_noti"),
                ("person.fill", "Tôi", "sh_orders")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(
                    it.0, x: ix, y: dockY - 7, size: 20,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
                p.badge(
                    it.1, x: ix, y: dockY + 13, w: step - 2, h: 13,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addShopeeTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ SHOPEE (CUỘN DỌC 1190pt · 2 DẢI VUỐT NGANG + FLASH SALE LIVE!)
        // =====================================================================
        let pHome = PageCraft(
            id: "sh_home", name: "Shopee · Trang Chủ",
            contentHeight: 1196, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Cam Shopee Ghim Cứng (Tìm Kiếm + Camera + Giỏ Hàng 3 + Chat 5)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm kiếm Shopee...")
        pHome.icon("camera.fill", x: cw - pad - 96, y: 27, size: 16, tone: .muted, tap: .showToast, toast: "Tìm kiếm bằng hình ảnh", pin: .top)
        pHome.icon("cart.fill", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pHome.badge("3", x: cw - pad - 40, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)
        pHome.icon("bubble.right.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_noti", pin: .top)
        pHome.badge("5", x: cw - pad - 7, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Nền Cam Mở Rộng Liền Khối Xuống Thân (0 Kẽ Hở!)
        pHome.frame(.headerBar, x: midX, y: 80, w: cw, h: 66, accent: true, radius: 18, border: .none)

        // Dải Banner Chiến Dịch Vuốt Ngang (Chồng Nhẹ Lên Mép Cam)
        let banW = 304.0
        let banY = 122.0
        let shBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Siêu Sale 12.12 · Giảm 50%", "Voucher Freeship 0đ toàn sàn", "MALL", .red, "sh_mall"),
            ("Shopee Live · Deal Sốc 1K", "Săn mã giảm đến 100K trực tiếp", "LIVE", .accent, "sh_live"),
            ("Hoàn 15% Shopee Xu", "Thanh toán qua ví ShopeePay", "PAY", .amber, "sh_sh_voucher")
        ]
        for (i, b) in shBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 10.0)
            let isSheet = b.4.hasPrefix("sh_sh")
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 112, accent: i == 0, radius: 14, border: i == 0 ? .none : .thin, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "sh_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 40, y: banY - 28, w: 58, h: 20, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "sh_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "sh_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "sh_home_banners")
        }

        // Thanh ShopeePay · Quét Mã · Shopee Xu
        pHome.frame(.singleRow, x: midX, y: 214, w: fullW, h: 48, radius: 12, surface: .shadow)
        pHome.icon("qrcode.viewfinder", x: pad + 24, y: 214, size: 20, tone: .accent, tap: .showToast, toast: "Quét mã ShopeePay")
        pHome.badge("ShopeePay · 2.45M", x: pad + 116, y: 214, w: 134, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_checkout")
        pHome.badge("18.500 Xu", x: cw - pad - 54, y: 214, w: 84, h: 24, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "sh_sh_voucher")

        // Lưới 4×2 Lối Tắt Shopee (Phẳng Trong 1 Thẻ Trắng)
        pHome.frame(.tallContainer, x: midX, y: 334, w: fullW, h: 170, radius: 14, border: .thin, surface: .flat)
        let svcW = (fullW - 10) / 4.0
        let shSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bolt.fill", "Săn Sale", .amber, "sh_detail"),
                ("box.truck.fill", "Freeship", .green, "sh_sh_voucher"),
                ("ticket.fill", "Mã Giảm", .red, "sh_sh_voucher"),
                ("storefront.fill", "Shopee Mall", .red, "sh_mall")
            ],
            [
                ("video.fill", "Shopee Live", .red, "sh_live"),
                ("play.rectangle.fill", "Video", .accent, "sh_live"),
                ("iphone", "Nạp Thẻ", .green, "sh_checkout"),
                ("sparkles", "Săn Xu", .amber, "sh_orders")
            ]
        ]
        for r in 0..<2 {
            let ry = 294.0 + Double(r) * 74.0
            for c in 0..<4 {
                let it = shSvcs[r][c]
                let tx = pad + 5 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("sh_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 40, h: 40, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 19, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 20, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // (C) FLASH SALE + ĐỒNG HỒ ĐẾM NGƯỢC + DẢI SẢN PHẨM VUỐT NGANG!
        pHome.badge("FLASH SALE", x: pad + 54, y: 448, w: 98, h: 24, style: .solidPill, tone: .red)
        pHome.badge("01:24:59", x: pad + 152, y: 448, w: 84, h: 24, style: .countdown, tone: .red)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 448, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "sh_mall")

        let flW = 148.0
        let flY = 562.0
        let flashItems: [(String, String, String, String)] = [
            ("Sạc Nhanh 65W", "299.000đ", "599K", "-50%"),
            ("Tai Nghe Pro", "489.000đ", "890K", "-45%"),
            ("Quạt Tản Nhiệt", "199.000đ", "350K", "-43%"),
            ("Ốp MagSafe", "89.000đ", "199K", "-55%")
        ]
        for (i, fl) in flashItems.enumerated() {
            let fx = pad + flW / 2.0 + Double(i) * (flW + 8.0)
            pHome.frame(.productCard, x: fx, y: flY, w: flW, h: 184, radius: 12, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_home_flash")
            pHome.badge(fl.3, x: fx + flW / 2.0 - 30, y: flY - 72, w: 48, h: 20, style: .solidPill, tone: .amber, hScroll: "sh_home_flash")
            pHome.badge(fl.0, x: fx, y: flY + 26, w: flW - 10, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_home_flash")
            pHome.badge(fl.1, x: fx - 24, y: flY + 50, w: 82, h: 18, style: .plainText, tone: .accent, hScroll: "sh_home_flash")
            pHome.badge(fl.2, x: fx + 42, y: flY + 50, w: 48, h: 16, style: .strikePrice, tone: .muted, hScroll: "sh_home_flash")
            pHome.frame(.progressThin, x: fx, y: flY + 74, w: flW - 18, h: 10, motion: .progressRun, hScroll: "sh_home_flash")
        }

        // (D) GỢI Ý HÔM NAY (LƯỚI 2×2 SẢN PHẨM CHUẨN SHOPEE!)
        pHome.badge("GỢI Ý HÔM NAY", x: pad + 62, y: 686, w: 122, h: 20, style: .plainText, tone: .accent)
        let gap = 8.0
        let pw = (fullW - gap) / 2.0
        let gridItems: [(String, String, String, String)] = [
            ("Củ Sạc Anker 65W", "299.000đ", "MALL", "4.9"),
            ("Bàn Phím Cơ Mini", "549.000đ", "Yêu thích", "4.9"),
            ("Tai Nghe Chụp Tai", "390.000đ", "MALL", "4.8"),
            ("Giá Đỡ iPhone Nhôm", "119.000đ", "Yêu thích+", "5.0")
        ]
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 812.0 + Double(r) * 214.0
            let gi = gridItems[idx]
            pHome.frame(.productCard, x: px, y: py, w: pw, h: 204, radius: 12, tap: .navigatePage, targetPage: "sh_detail")
            pHome.badge(gi.2, x: px - pw / 2 + 40, y: py - 82, w: 68, h: 20, style: .solidPill, tone: idx % 2 == 0 ? .red : .accent)
            pHome.badge("Freeship", x: px + pw / 2 - 42, y: py - 82, w: 68, h: 18, style: .softPill, tone: .green)
            pHome.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pHome.badge(gi.1, x: px - pw / 2 + 48, y: py + 62, w: 86, h: 20, style: .plainText, tone: .accent)
            pHome.badge(gi.3, x: px + pw / 2 - 48, y: py + 84, w: 88, h: 18, style: .starRating, tone: .amber)
        }

        addShopeeDock(pHome, active: 0)

        // =====================================================================
        // 2. SHOPEE MALL (CHÍNH HÃNG 100% + THƯƠNG HIỆU VUỐT NGANG!)
        // =====================================================================
        let pMall = PageCraft(
            id: "sh_mall", name: "Shopee Mall",
            contentHeight: 840, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pMall.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pMall.badge("Shopee Mall", x: pad + 62, y: 22, w: 118, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMall.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pMall.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm thương hiệu chính hãng...")

        // 3 Cam Kết Mall
        pMall.frame(.singleRow, x: midX, y: 114, w: fullW, h: 38, radius: 10)
        pMall.badge("Chính hãng", x: pad + 56, y: 114, w: 96, h: 22, style: .iconPill, tone: .red, symbol: "checkmark.seal.fill")
        pMall.badge("Đổi trả 15 ngày", x: midX + 6, y: 114, w: 106, h: 20, style: .plainText, tone: .neutral)
        pMall.badge("Freeship", x: cw - pad - 42, y: 114, w: 72, h: 20, style: .softPill, tone: .green)

        // Thương Hiệu Chính Hãng Vuốt Ngang
        pMall.badge("Thương hiệu nổi bật", x: pad + 78, y: 158, w: 150, h: 20, style: .plainText, tone: .neutral)
        let brands = ["Apple Mall", "Anker VN", "Samsung", "Sony Store", "Nike Mall"]
        for (i, br) in brands.enumerated() {
            let bx = pad + 56.0 + Double(i) * 114.0
            pMall.frame(.bentoSquare, x: bx, y: 214, w: 104, h: 74, radius: 12, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_mall_brands")
            pMall.icon("storefront.fill", x: bx, y: 202, size: 20, tone: .red, hScroll: "sh_mall_brands")
            pMall.badge(br, x: bx, y: 232, w: 96, h: 17, style: .plainText, tone: .neutral, hScroll: "sh_mall_brands")
        }

        // Lưới Sản Phẩm Mall
        pMall.badge("Siêu phẩm chính hãng", x: pad + 82, y: 278, w: 162, h: 20, style: .plainText, tone: .red)
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 402.0 + Double(r) * 212.0
            let gi = gridItems[idx]
            pMall.frame(.productCard, x: px, y: py, w: pw, h: 200, radius: 12, tap: .navigatePage, targetPage: "sh_detail")
            pMall.badge("MALL", x: px - pw / 2 + 34, y: py - 80, w: 54, h: 20, style: .solidPill, tone: .red)
            pMall.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pMall.badge(gi.1, x: px - pw / 2 + 48, y: py + 62, w: 86, h: 20, style: .plainText, tone: .accent)
            pMall.badge(gi.3, x: px + pw / 2 - 48, y: py + 82, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addShopeeDock(pMall, active: 1)

        // =====================================================================
        // 3. SHOPEE LIVE (PHÒNG LIVE BÁN HÀNG TƯƠNG TÁC!)
        // =====================================================================
        let pLive = PageCraft(id: "sh_live", name: "Shopee Live", builtHeight: ch, topBleed: false, bottomBleed: true)
        pLive.frame(.tallContainer, x: midX, y: (ch - dockH) / 2.0, w: cw, h: ch - dockH, radius: 0, border: .none, surface: .sunken)

        pLive.frame(.singleRow, x: pad + 92, y: 34, w: 174, h: 38, radius: 19, pin: .top)
        pLive.badge("Anker Official", x: pad + 68, y: 34, w: 94, h: 18, style: .plainText, tone: .neutral, pin: .top)
        pLive.badge("Theo dõi", x: pad + 144, y: 34, w: 62, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green, pin: .top)
        pLive.badge("14.2K LIVE", x: cw - pad - 86, y: 34, w: 88, h: 24, style: .dotPill, tone: .red, motion: .pulse, pin: .top)
        pLive.icon("xmark.circle.fill", x: cw - pad - 20, y: 34, size: 24, tone: .muted, tap: .navigatePage, targetPage: "sh_home", pin: .top)

        // Thẻ Sản Phẩm Đang Ghim Trên Live
        pLive.frame(.richRow, x: midX, y: dockY - 178, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.badge("MALL", x: pad + 90, y: dockY - 196, w: 50, h: 18, style: .solidPill, tone: .red, pin: .bottom)
        pLive.badge("Củ Sạc Anker 65W", x: pad + 144, y: dockY - 176, w: 152, h: 18, style: .plainText, tone: .neutral, pin: .bottom)
        pLive.badge("299.000đ", x: pad + 106, y: dockY - 156, w: 80, h: 19, style: .plainText, tone: .accent, pin: .bottom)
        pLive.badge("Mua ngay", x: cw - pad - 48, y: dockY - 176, w: 78, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)

        pLive.badge("@linh: Săn được mã Freeship rùi!", x: pad + 114, y: dockY - 116, w: 214, h: 24, style: .softPill, tone: .neutral, pin: .bottom)

        pLive.frame(.inputField, x: pad + (fullW - 102) / 2, y: dockY - 64, w: fullW - 102, h: 40, radius: 20, pin: .bottom, placeholder: "Bình luận cùng Shop...")
        pLive.frame(.circleIcon, x: cw - pad - 68, y: dockY - 64, w: 40, h: 40, accent: true, border: .none, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.icon("bag.fill", x: cw - pad - 68, y: dockY - 64, size: 19, tone: .onColor, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.icon("heart", x: cw - pad - 22, y: dockY - 64, size: 26, tone: .red, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .bottom)
        addShopeeDock(pLive, active: 2)

        // =====================================================================
        // 4. CHI TIẾT SẢN PHẨM (CUỘN DỌC + THANH MUA HÀNG GHIM ĐÁY!)
        // =====================================================================
        let pDet = PageCraft(
            id: "sh_detail", name: "Chi Tiết SP",
            contentHeight: 830, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pDet.frame(.media16x9, x: midX, y: 128, w: cw, h: 256, radius: 0, border: .none)
        pDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 62, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .openSheet, targetPage: "sh_sh_share", pin: .top)
        pDet.icon("arrowshape.turn.up.right.fill", x: cw - pad - 62, y: 34, size: 17, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_share", pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pDet.icon("cart.fill", x: cw - pad - 20, y: 34, size: 18, tone: .accent, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pDet.badge("3", x: cw - pad - 8, y: 20, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Thẻ Giá & Tên Sản Phẩm
        pDet.frame(.heroCard, x: midX, y: 332, w: fullW, h: 132, radius: 14)
        pDet.badge("299.000đ", x: pad + 62, y: 290, w: 108, h: 28, style: .plainText, tone: .accent)
        pDet.badge("599.000đ", x: pad + 150, y: 290, w: 74, h: 20, style: .strikePrice, tone: .muted)
        pDet.badge("-50%", x: pad + 216, y: 290, w: 50, h: 22, style: .solidPill, tone: .red)
        pDet.icon("heart", x: cw - pad - 24, y: 290, size: 22, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thêm vào Yêu thích ❤️")
        pDet.badge("MALL", x: pad + 38, y: 326, w: 54, h: 20, style: .solidPill, tone: .red)
        pDet.badge("Củ Sạc Nhanh Anker GaN 65W", x: pad + 178, y: 326, w: 212, h: 20, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 368, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Đã bán 12.4k · Chính hãng", x: cw - pad - 92, y: 368, w: 162, h: 18, style: .plainText, tone: .muted)

        // Voucher + Phân Loại + Vận Chuyển
        pDet.frame(.singleRow, x: midX, y: 432, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "sh_sh_voucher")
        pDet.icon("ticket.fill", x: pad + 22, y: 432, size: 18, tone: .amber)
        pDet.badge("Voucher của Shop", x: pad + 106, y: 432, w: 126, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Giảm 30K", x: cw - pad - 68, y: 432, w: 78, h: 22, style: .softPill, tone: .red)
        pDet.icon("chevron.right", x: cw - pad - 16, y: 432, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 490, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.badge("Chọn Phân loại (Đen · Trắng)", x: pad + 114, y: 490, w: 202, h: 19, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.icon("chevron.right", x: cw - pad - 16, y: 490, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 548, w: fullW, h: 48, radius: 12)
        pDet.icon("box.truck.fill", x: pad + 22, y: 548, size: 18, tone: .green)
        pDet.badge("Freeship Xtra · Giao Nhanh 2h", x: pad + 144, y: 548, w: 198, h: 19, style: .plainText, tone: .green)

        // Thông Tin Shop
        pDet.frame(.singleRow, x: midX, y: 616, w: fullW, h: 66, radius: 14)
        pDet.frame(.avatarStory, x: pad + 32, y: 616, w: 44, h: 44)
        pDet.badge("Anker Official Store", x: pad + 132, y: 604, w: 146, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Shopee Mall · Online", x: pad + 128, y: 628, w: 138, h: 16, style: .plainText, tone: .green)
        pDet.badge("Theo dõi", x: cw - pad - 48, y: 616, w: 78, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã theo dõi", altTone: .green)

        // Đánh Giá
        pDet.frame(.singleRow, x: midX, y: 702, w: fullW, h: 78, radius: 14)
        pDet.badge("Đánh giá sản phẩm (3.2k)", x: pad + 98, y: 684, w: 176, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 716, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Giao hàng siêu nhanh, sạc mát!", x: cw - pad - 96, y: 716, w: 172, h: 17, style: .plainText, tone: .muted)

        // Thanh Mua Hàng Ghim Đáy Shopee (Chat · Thêm Giỏ · Mua Ngay)
        pDet.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pDet.icon("bubble.right.fill", x: pad + 24, y: ch - 30, size: 22, tone: .accent, tap: .showToast, toast: "Chat với Anker Official", pin: .bottom)
        pDet.badge("Thêm vào giỏ", x: midX - 18, y: ch - 30, w: 122, h: 38, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pDet.badge("Mua ngay", x: cw - pad - 60, y: ch - 30, w: 108, h: 38, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)

        // =====================================================================
        // 5. GIỎ HÀNG SHOPEE (CHECKBOX + STEPPER + THANH THANH TOÁN GHIM ĐÁY!)
        // =====================================================================
        let pCart = PageCraft(
            id: "sh_cart", name: "Giỏ Hàng",
            contentHeight: 680, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addShopeeTopBar(pCart, title: "Giỏ hàng (3)")

        let cartItems = [
            ("Anker Official", "Củ Sạc Nhanh 65W", "Phân loại: Đen", "299.000đ", true),
            ("Keychron Mall", "Bàn Phím Cơ Mini", "Phân loại: Trắng", "549.000đ", true),
            ("Baseus VN", "Cáp Type-C 100W", "Phân loại: 2 mét", "89.000đ", false)
        ]
        for (i, ci) in cartItems.enumerated() {
            let cy = 114.0 + Double(i) * 116.0
            pCart.frame(.heroCard, x: midX, y: cy, w: fullW, h: 104, radius: 14)
            pCart.icon(ci.4 ? "checkmark.square.fill" : "square", x: pad + 20, y: cy, size: 20, tone: ci.4 ? .accent : .muted, tap: .toggleState, altSymbol: ci.4 ? "square" : "checkmark.square.fill", altTone: .accent)
            pCart.badge("MALL", x: pad + 68, y: cy - 30, w: 50, h: 18, style: .solidPill, tone: .red)
            pCart.badge(ci.0, x: pad + 150, y: cy - 30, w: 104, h: 18, style: .plainText, tone: .muted)
            pCart.badge(ci.1, x: pad + 124, y: cy - 4, w: 164, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pCart.badge(ci.2, x: pad + 98, y: cy + 22, w: 112, h: 20, style: .softPill, tone: .muted, tap: .openSheet, targetPage: "sh_sh_variant")
            pCart.badge(ci.3, x: cw - pad - 48, y: cy - 12, w: 80, h: 20, style: .plainText, tone: .accent)
            pCart.frame(.stepperBox, x: cw - pad - 50, y: cy + 22, w: 84, h: 28)
        }

        pCart.frame(.voucherTicket, x: midX, y: 454, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "sh_sh_voucher")
        pCart.badge("Shopee Voucher · Freeship", x: pad + 174, y: 444, w: 180, h: 19, style: .plainText, tone: .neutral)
        pCart.badge("Chọn mã giảm -30K", x: pad + 154, y: 468, w: 142, h: 18, style: .softPill, tone: .amber)
        pCart.icon("chevron.right", x: cw - pad - 16, y: 454, size: 14, tone: .muted)

        // Thanh Chốt Giỏ Hàng Ghim Đáy
        pCart.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pCart.badge("Tổng: 848.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .accent, pin: .bottom)
        pCart.badge("Mua hàng (2)", x: cw - pad - 68, y: ch - 32, w: 122, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout", pin: .bottom)

        // =====================================================================
        // 6. THANH TOÁN & ĐẶT HÀNG
        // =====================================================================
        let pChk = PageCraft(
            id: "sh_checkout", name: "Thanh Toán",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addShopeeTopBar(pChk, title: "Thanh toán")

        pChk.frame(.singleRow, x: midX, y: 102, w: fullW, h: 70, radius: 14)
        pChk.icon("mappin.and.ellipse", x: pad + 22, y: 102, size: 20, tone: .red)
        pChk.badge("Huỳnh Nguyễn · 0988 ••• 686", x: pad + 148, y: 88, w: 206, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Cẩm Giàng, Hải Dương", x: pad + 124, y: 114, w: 158, h: 16, style: .plainText, tone: .muted)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 102, size: 14, tone: .muted)

        pChk.frame(.richRow, x: midX, y: 188, w: fullW, h: 78, radius: 14)
        pChk.badge("MALL", x: pad + 92, y: 168, w: 50, h: 18, style: .solidPill, tone: .red)
        pChk.badge("Củ Sạc Anker 65W × 2", x: pad + 146, y: 192, w: 164, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("598.000đ", x: cw - pad - 48, y: 192, w: 80, h: 20, style: .plainText, tone: .accent)

        pChk.frame(.singleRow, x: midX, y: 266, w: fullW, h: 52, radius: 14)
        pChk.icon("box.truck.fill", x: pad + 24, y: 266, size: 19, tone: .green)
        pChk.badge("Giao Hàng Nhanh", x: pad + 108, y: 266, w: 130, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Freeship 0đ", x: cw - pad - 54, y: 266, w: 88, h: 22, style: .softPill, tone: .green)

        pChk.frame(.singleRow, x: midX, y: 328, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "sh_sh_voucher")
        pChk.icon("ticket.fill", x: pad + 24, y: 328, size: 19, tone: .amber)
        pChk.badge("Shopee Voucher", x: pad + 104, y: 328, w: 122, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("-30.000đ", x: cw - pad - 56, y: 328, w: 74, h: 22, style: .softPill, tone: .red)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 328, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 392, w: fullW, h: 52, radius: 14)
        pChk.icon("wallet.pass.fill", x: pad + 24, y: 392, size: 19, tone: .accent)
        pChk.badge("Ví ShopeePay · 2.45M", x: pad + 124, y: 392, w: 162, h: 19, style: .plainText, tone: .neutral)
        pChk.icon("checkmark.circle.fill", x: cw - pad - 20, y: 392, size: 20, tone: .accent, tap: .toggleState, altSymbol: "circle", altTone: .muted)

        pChk.frame(.singleRow, x: midX, y: 454, w: fullW, h: 52, radius: 14)
        pChk.icon("banknote.fill", x: pad + 24, y: 454, size: 19, tone: .green)
        pChk.badge("Thanh toán khi nhận hàng (COD)", x: pad + 152, y: 454, w: 214, h: 18, style: .plainText, tone: .neutral)
        pChk.icon("circle", x: cw - pad - 20, y: 454, size: 20, tone: .muted, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .accent)

        pChk.frame(.sunkenPanel, x: midX, y: 552, w: fullW, h: 112, radius: 14)
        pChk.badge("Tổng tiền hàng", x: pad + 64, y: 520, w: 112, h: 18, style: .plainText, tone: .muted)
        pChk.badge("598.000đ", x: cw - pad - 48, y: 520, w: 80, h: 18, style: .plainText, tone: .neutral)
        pChk.badge("Voucher giảm giá", x: pad + 68, y: 550, w: 120, h: 18, style: .plainText, tone: .muted)
        pChk.badge("-30.000đ", x: cw - pad - 46, y: 550, w: 76, h: 18, style: .plainText, tone: .green)
        pChk.badge("Tổng thanh toán", x: pad + 68, y: 584, w: 122, h: 20, style: .plainText, tone: .neutral)
        pChk.badge("568.000đ", x: cw - pad - 50, y: 584, w: 86, h: 22, style: .plainText, tone: .accent)

        // Thanh Đặt Hàng Ghim Đáy
        pChk.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pChk.badge("Tổng: 568.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .accent, pin: .bottom)
        pChk.badge("Đặt hàng", x: cw - pad - 66, y: ch - 32, w: 118, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_order_done", toast: "Đặt hàng thành công ✓", pin: .bottom)

        // =====================================================================
        // 7. ĐẶT HÀNG THÀNH CÔNG
        // =====================================================================
        let pDone = PageCraft(id: "sh_order_done", name: "Đặt Thành Công", builtHeight: ch, topBleed: true, bottomBleed: false)
        pDone.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pDone.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pDone.badge("Đặt hàng thành công!", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pDone.frame(.receiptCard, x: midX, y: 254, w: fullW, h: 288, radius: 16)
        pDone.badge("568.000đ", x: midX, y: 152, w: 156, h: 30, style: .plainText, tone: .accent)
        pDone.badge("Freeship 0đ", x: midX, y: 184, w: 94, h: 22, style: .softPill, tone: .green)
        pDone.badge("Mã đơn hàng", x: pad + 58, y: 262, w: 98, h: 18, style: .plainText, tone: .muted)
        pDone.badge("SP26122589", x: cw - pad - 60, y: 262, w: 104, h: 20, style: .plainText, tone: .neutral)
        pDone.badge("Thanh toán", x: pad + 54, y: 298, w: 88, h: 18, style: .plainText, tone: .muted)
        pDone.badge("Ví ShopeePay", x: cw - pad - 62, y: 298, w: 108, h: 20, style: .plainText, tone: .accent)
        pDone.badge("Dự kiến giao", x: pad + 58, y: 334, w: 96, h: 18, style: .plainText, tone: .muted)
        pDone.badge("27/12/2026", x: cw - pad - 56, y: 334, w: 94, h: 20, style: .plainText, tone: .green)

        let halfW = (fullW - 10) / 2.0
        pDone.badge("Xem Đơn mua", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sh_orders", pin: .bottom)
        pDone.badge("Mua tiếp", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_home", pin: .bottom)

        // =====================================================================
        // 8. THÔNG BÁO SHOPEE
        // =====================================================================
        let pNoti = PageCraft(id: "sh_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNoti.badge("Thông báo", x: pad + 56, y: 27, w: 104, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNoti.icon("cart.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)

        let shNotis = [
            ("Đơn #SP26122589 đang giao đến bạn", "10 phút trước · Vận chuyển", "sh_orders"),
            ("Flash Sale 12H mở deal giảm 50%", "1 giờ trước · Khuyến mãi", "sh_home"),
            ("Tặng bạn 2 mã Freeship Xtra 0đ", "Hôm nay · Kho Voucher", "sh_sh_voucher"),
            ("Shopee Mall Sale Đồ Công Nghệ", "Hôm qua · Mall", "sh_mall")
        ]
        for (i, n) in shNotis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            let isSheet = n.2.hasPrefix("sh_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: act, targetPage: n.2)
            pNoti.icon("bell.fill", x: pad + 33, y: ny, size: 20, tone: i == 0 ? .green : .accent)
            pNoti.badge(n.0, x: pad + 172, y: ny - 10, w: 214, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 148, y: ny + 14, w: 168, h: 16, style: .plainText, tone: .muted)
        }
        addShopeeDock(pNoti, active: 3)

        // =====================================================================
        // 9. TÔI & ĐƠN MUA (CUỘN DỌC 800pt · HEADER CAM TRÀN VIỀN!)
        // =====================================================================
        let pOrd = PageCraft(
            id: "sh_orders", name: "Tôi · Đơn Mua",
            contentHeight: 800, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pOrd.frame(.headerBar, x: midX, y: 52, w: cw, h: 104, accent: true, radius: 18, border: .none, pin: .top)
        pOrd.frame(.avatarStory, x: pad + 34, y: 52, w: 54, h: 54, pin: .top)
        pOrd.badge("HUYNH NGUYEN", x: pad + 132, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pOrd.badge("Bạch Kim", x: pad + 106, y: 64, w: 74, h: 22, style: .solidPill, tone: .amber, pin: .top)
        pOrd.icon("cart.fill", x: cw - pad - 50, y: 40, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pOrd.icon("bubble.right.fill", x: cw - pad - 16, y: 40, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_noti", pin: .top)

        // 4 Trạng Thái Đơn Mua
        pOrd.frame(.mediumBanner, x: midX, y: 164, w: fullW, h: 88, radius: 14)
        let stItems: [(String, String, StudioSemanticTone)] = [
            ("doc.text.fill", "Chờ xác nhận", .amber),
            ("shippingbox.fill", "Chờ lấy hàng", .cyan),
            ("box.truck.fill", "Đang giao", .green),
            ("star.fill", "Đánh giá", .amber)
        ]
        for (i, st) in stItems.enumerated() {
            let sx = pad + 5 + svcW * (Double(i) + 0.5)
            pOrd.icon(st.0, x: sx, y: 152, size: 22, tone: st.2)
            pOrd.badge(st.1, x: sx, y: 182, w: svcW - 2, h: 14, style: .plainText, tone: .neutral)
        }

        // Thẻ Theo Dõi Đơn Đang Giao
        pOrd.frame(.heroCard, x: midX, y: 294, w: fullW, h: 142, radius: 14)
        pOrd.badge("Đang giao · #SP26122589", x: pad + 102, y: 248, w: 184, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pOrd.badge("Freeship", x: cw - pad - 46, y: 248, w: 74, h: 22, style: .softPill, tone: .green)
        pOrd.frame(.progressThin, x: midX, y: 290, w: fullW - 28, h: 12, motion: .progressRun)
        pOrd.badge("Đã nhận hàng", x: pad + 68, y: 334, w: 112, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Cảm ơn bạn đã xác nhận nhận hàng ✓")
        pOrd.badge("Hủy đơn", x: cw - pad - 52, y: 334, w: 82, h: 30, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sh_home", altText: "Hủy đơn hàng này?", toast: "Xác nhận gửi yêu cầu hủy đơn #SP26122589.")

        // Tiện Ích Của Tôi
        let shUtils: [(String, String, String, StudioSemanticTone, String)] = [
            ("wallet.pass.fill", "Ví ShopeePay", "2.450.000đ", .accent, "sh_checkout"),
            ("ticket.fill", "Kho Voucher", "12 mã mới", .amber, "sh_sh_voucher"),
            ("sparkles", "Shopee Xu", "18.500 Xu", .amber, "sh_home"),
            ("heart.fill", "Đã thích", "24 sản phẩm", .red, "sh_detail"),
            ("headphones", "Trung tâm Trợ giúp", "24/7", .green, "sh_noti")
        ]
        for (i, u) in shUtils.enumerated() {
            let uy = 414.0 + Double(i) * 62.0
            let isSheet = u.4.hasPrefix("sh_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pOrd.frame(.singleRow, x: midX, y: uy, w: fullW, h: 52, radius: 12, tap: act, targetPage: u.4)
            pOrd.icon(u.0, x: pad + 24, y: uy, size: 19, tone: u.3)
            pOrd.badge(u.1, x: pad + 112, y: uy, w: 136, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: u.4)
            pOrd.badge(u.2, x: cw - pad - 68, y: uy, w: 92, h: 18, style: .plainText, tone: .muted)
            pOrd.icon("chevron.right", x: cw - pad - 16, y: uy, size: 14, tone: .muted)
        }
        addShopeeDock(pOrd, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shVar = PageCraft(id: "sh_sh_variant", name: "Chọn Phân Loại", kind: .sheet, sheetHeight: 340)
        shVar.frame(.iconBoxLarge, x: pad + 34, y: 60, w: 56, h: 56, radius: 10)
        shVar.badge("299.000đ", x: pad + 114, y: 48, w: 94, h: 24, style: .plainText, tone: .accent)
        shVar.badge("Kho: 482 · Còn hàng", x: pad + 138, y: 74, w: 142, h: 18, style: .softPill, tone: .green)
        shVar.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shVar.badge("Màu sắc", x: pad + 42, y: 112, w: 74, h: 18, style: .plainText, tone: .muted)
        shVar.badge("Đen", x: pad + 44, y: 144, w: 68, h: 30, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓ Đen", altTone: .green)
        shVar.badge("Trắng", x: pad + 122, y: 144, w: 72, h: 30, style: .outlinePill, tone: .neutral, tap: .toggleState, altText: "✓ Trắng", altTone: .accent)
        shVar.badge("Xanh", x: pad + 202, y: 144, w: 72, h: 30, style: .outlinePill, tone: .neutral, tap: .toggleState, altText: "✓ Xanh", altTone: .accent)

        shVar.badge("Số lượng", x: pad + 46, y: 200, w: 80, h: 20, style: .plainText, tone: .neutral)
        shVar.frame(.stepperBox, x: cw - pad - 50, y: 200, w: 90, h: 32)

        shVar.badge("Thêm vào giỏ", x: pad + halfW / 2, y: 274, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sh_cart", toast: "Đã thêm vào giỏ hàng ✓")
        shVar.badge("Mua ngay", x: cw - pad - halfW / 2, y: 274, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout")

        let shVou = PageCraft(id: "sh_sh_voucher", name: "Shopee Voucher", kind: .sheet, sheetHeight: 350)
        shVou.badge("Chọn Shopee Voucher", x: pad + 90, y: 34, w: 168, h: 22, style: .plainText, tone: .neutral)
        shVou.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let shVous: [(String, String, StudioSemanticTone, Bool)] = [
            ("Freeship Xtra · Giảm 30K ship", "Freeship", .green, true),
            ("Giảm 30K đơn từ 199K", "Voucher", .red, false),
            ("Hoàn 15% Shopee Xu", "Hoàn Xu", .amber, false)
        ]
        for (i, v) in shVous.enumerated() {
            let vy = 98.0 + Double(i) * 74.0
            shVou.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 64, radius: 12)
            shVou.badge(v.0, x: pad + 174, y: vy - 10, w: 176, h: 18, style: .plainText, tone: .neutral)
            shVou.badge(v.1, x: pad + 124, y: vy + 14, w: 76, h: 18, style: .softPill, tone: v.2)
            shVou.icon(v.3 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: vy, size: 20, tone: v.3 ? .accent : .muted, tap: .toggleState, altSymbol: v.3 ? "circle" : "checkmark.circle.fill", altTone: .accent)
        }
        shVou.badge("Đồng ý", x: midX, y: 298, w: fullW - 6, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã áp dụng Shopee Voucher ✓")

        let shShare = PageCraft(id: "sh_sh_share", name: "Chia Sẻ SP", kind: .sheet, sheetHeight: 250)
        shShare.badge("Chia sẻ sản phẩm", x: pad + 78, y: 34, w: 146, h: 22, style: .plainText, tone: .neutral)
        shShare.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let shActs: [(String, String, StudioSemanticTone)] = [
            ("doc.on.doc.fill", "Sao chép link", .accent),
            ("paperplane.fill", "Gửi bạn bè", .cyan),
            ("bubble.right.fill", "Tin nhắn", .green),
            ("arrowshape.turn.up.right.fill", "Khác", .amber)
        ]
        let s4 = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let ax = pad + s4 * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: ax, y: 102, w: 46, h: 46, border: .none, surface: .sunken, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: ax, y: 102, size: 20, tone: a.2, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.badge(a.1, x: ax, y: 142, w: s4 - 2, h: 16, style: .plainText, tone: .neutral)
        }
        shShare.badge("Đóng", x: midX, y: 196, w: fullW - 10, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [
            pHome.build(), pMall.build(), pLive.build(), pDet.build(), pCart.build(),
            pChk.build(), pDone.build(), pNoti.build(), pOrd.build(),
            shVar.build(), shVou.build(), shShare.build()
        ]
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
