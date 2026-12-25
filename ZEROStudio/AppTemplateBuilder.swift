import SwiftUI

// MARK: - Complete End-to-End Interactive Multi-Page App Builder (Covers ALL 100 Famous Styles!)

final class PageCraft {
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
        altText: String = "",
        altTone: StudioSemanticTone? = nil,
        toast: String = "",
        hidden: Bool = false,
        motion: StudioMotionEffect = .none,
        pin: StudioPinMode = .none,
        hScroll: String = "",
        placeholder: String = "",
        radio: String = "",
        isDefault: Bool = false,
        syncText: String = ""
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
            altText: altText, altTone: altTone, actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll,
            radioGroup: radio, isDefaultSelected: isDefault, syncText: syncText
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
        altText: String = "",
        altSymbol: String = "",
        altTone: StudioSemanticTone? = nil,
        toast: String = "",
        hidden: Bool = false,
        motion: StudioMotionEffect = .none,
        pin: StudioPinMode = .none,
        hScroll: String = "",
        radio: String = "",
        isDefault: Bool = false,
        syncText: String = ""
    ) -> String {
        zTop += 1
        let pid = id ?? "i_\(self.id)_\(zTop)"
        pieces.append(CanvasPiece(
            id: pid, pieceType: .icon, kind: .iconBoxSmall,
            x: x, y: y, width: size, height: size, zIndex: zTop,
            iconSymbol: symbol, semanticTone: tone,
            tapAction: tap, targetPageId: targetPage, targetPieceId: targetPiece,
            altText: altText, altSymbol: altSymbol, altTone: altTone, actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll,
            radioGroup: radio, isDefaultSelected: isDefault, syncText: syncText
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
        hScroll: String = "",
        radio: String = "",
        isDefault: Bool = false,
        altStyle: StudioBadgeStyle? = nil,
        syncText: String = ""
    ) -> String {
        zTop += 1
        let pid = id ?? "b_\(self.id)_\(zTop)"
        pieces.append(CanvasPiece(
            id: pid, pieceType: .badge, kind: .pillSingle,
            x: x, y: y, width: w, height: h, zIndex: zTop,
            iconSymbol: symbol, badgeText: text, badgeStyle: style, semanticTone: tone,
            tapAction: tap, targetPageId: targetPage, targetPieceId: targetPiece,
            altText: altText, altTone: altTone, actionToast: toast, isHiddenByDefault: hidden,
            motionEffect: motion, pinMode: pin, hScrollGroup: hScroll,
            radioGroup: radio, isDefaultSelected: isDefault, altStyle: altStyle, syncText: syncText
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

        // === ĐỢT 2 (v2.11): 4 APP KẾ TIẾP CHUẨN 1-1 TRÀN VIỀN ===
        case "lazada_blue":
            return buildLazadaApp(theme: theme, cw: cw, ch: ch)

        case "tiki_sky":
            return buildTikiApp(theme: theme, cw: cw, ch: ch)

        case "zalopay_blue":
            return buildZaloPayApp(theme: theme, cw: cw, ch: ch)

        case "vnpay_qr":
            return buildVNPayApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 3 (v2.13): HOÀN THIỆN 15/15 APP NHÓM DỊCH VỤ (NGÂN HÀNG · STRIPE · BE) ===
        case "bank_vip":
            return buildBankVIPApp(theme: theme, cw: cw, ch: ch)

        case "techcombank":
            return buildTechcombankApp(theme: theme, cw: cw, ch: ch)

        case "mb_royal":
            return buildMBBankApp(theme: theme, cw: cw, ch: ch)

        case "tpbank_purple":
            return buildTPBankApp(theme: theme, cw: cw, ch: ch)

        case "vcb_emerald":
            return buildVCBApp(theme: theme, cw: cw, ch: ch)

        case "stripe_clean":
            return buildStripeApp(theme: theme, cw: cw, ch: ch)

        case "be_yellow":
            return buildBeApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 5 (v2.17): CỤM 6 APP MXH & GIẢI TRÍ CHUẨN 1-1 TRÀN VIỀN ===
        case "tiktok_live":
            return buildTikTokLiveApp(theme: theme, cw: cw, ch: ch)

        case "telegram_night":
            return buildTelegramApp(theme: theme, cw: cw, ch: ch)

        case "discord_dark":
            return buildDiscordApp(theme: theme, cw: cw, ch: ch)

        case "spotify_dark":
            return buildSpotifyApp(theme: theme, cw: cw, ch: ch)

        case "netflix_cine":
            return buildNetflixApp(theme: theme, cw: cw, ch: ch)

        case "youtube_dark":
            return buildYouTubeApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 8 (v2.20): 14/14 PHONG CÁCH ADMIN SERVER ĐỘC LẬP (0 TRÙNG BỐ CỤC + KHO 120 BẢO MẬT!) ===
        case "zero_admin":
            return buildAdminZeroDarkApp(theme: theme, cw: cw, ch: ch)

        case "minimal":
            return buildAdminMinimalApp(theme: theme, cw: cw, ch: ch)

        case "amoled":
            return buildAdminAmoledApp(theme: theme, cw: cw, ch: ch)

        case "titanium":
            return buildAdminTitaniumApp(theme: theme, cw: cw, ch: ch)

        case "monochrome":
            return buildAdminMonoApp(theme: theme, cw: cw, ch: ch)

        case "hacker":
            return buildAdminHackerApp(theme: theme, cw: cw, ch: ch)

        case "linear":
            return buildAdminLinearApp(theme: theme, cw: cw, ch: ch)

        case "crimson":
            return buildAdminCrimsonApp(theme: theme, cw: cw, ch: ch)

        case "nord":
            return buildAdminNordApp(theme: theme, cw: cw, ch: ch)

        case "dracula":
            return buildAdminDraculaApp(theme: theme, cw: cw, ch: ch)

        case "github_dark":
            return buildAdminGitHubApp(theme: theme, cw: cw, ch: ch)

        case "vercel_black":
            return buildAdminVercelApp(theme: theme, cw: cw, ch: ch)

        case "vscode_dark":
            return buildAdminVSCodeApp(theme: theme, cw: cw, ch: ch)

        case "supabase_db":
            return buildAdminSupabaseApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 7 (v2.19): +22 APP CHUẨN 1-1 (TỔNG 55 APP ĐỘC LẬP PHỦ SẠCH 7 NHÓM!) ===
        case "cashapp_neon":
            return buildCashApp(theme: theme, cw: cw, ch: ch)

        case "wise_lime":
            return buildWiseApp(theme: theme, cw: cw, ch: ch)

        case "black_card":
            return buildBlackCardApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 6 (v2.18): CỤM 6 APP CRYPTO · SÀN GIAO DỊCH · VÍ WEB3 CHUẨN 1-1 ===
        case "binance_gold", "bybit_amber":
            return buildBinanceApp(theme: theme, cw: cw, ch: ch)

        case "okx_black":
            return buildOKXApp(theme: theme, cw: cw, ch: ch)

        case "tradingview", "bloomberg_pro":
            return buildTradingViewApp(theme: theme, cw: cw, ch: ch)

        case "metamask_fox", "trust_wallet":
            return buildMetaMaskApp(theme: theme, cw: cw, ch: ch)

        case "phantom_sol", "tonkeeper":
            return buildPhantomApp(theme: theme, cw: cw, ch: ch)

        case "coinbase_blue", "robinhood_neo":
            return buildCoinbaseApp(theme: theme, cw: cw, ch: ch)

        case "instagram_rose":
            return buildInstagramApp(theme: theme, cw: cw, ch: ch)

        case "facebook_blue":
            return buildFacebookApp(theme: theme, cw: cw, ch: ch)

        case "threads_x":
            return buildThreadsXApp(theme: theme, cw: cw, ch: ch)

        case "zalo_clean":
            return buildZaloApp(theme: theme, cw: cw, ch: ch)

        case "whatsapp_dark":
            return buildWhatsApp(theme: theme, cw: cw, ch: ch)

        case "pinterest_red":
            return buildPinterestApp(theme: theme, cw: cw, ch: ch)

        case "reddit_orange":
            return buildRedditApp(theme: theme, cw: cw, ch: ch)

        case "apple_music":
            return buildAppleMusicApp(theme: theme, cw: cw, ch: ch)

        case "twitch_purple":
            return buildTwitchApp(theme: theme, cw: cw, ch: ch)

        case "playstation":
            return buildPlayStationApp(theme: theme, cw: cw, ch: ch)

        case "xbox_green":
            return buildXboxApp(theme: theme, cw: cw, ch: ch)

        case "nintendo_red":
            return buildNintendoApp(theme: theme, cw: cw, ch: ch)

        case "esports_rgb", "razer_toxic", "rog_crimson", "synthwave", "gameboy_8bit":
            return buildEsportsApp(theme: theme, cw: cw, ch: ch)

        case "duolingo_fun":
            return buildDuolingoApp(theme: theme, cw: cw, ch: ch)

        case "notion_paper":
            return buildNotionApp(theme: theme, cw: cw, ch: ch)

        case "health_med":
            return buildHealthMedApp(theme: theme, cw: cw, ch: ch)

        case "kindle_sepia", "zen_paper", "milk_cream":
            return buildKindleApp(theme: theme, cw: cw, ch: ch)

        case "apple_light", "pearl_white", "sky_breeze", "pastel_peach", "pastel_lavender", "pastel_mint", "sakura_bloom":
            return buildAppleStoreApp(theme: theme, cw: cw, ch: ch)

        case "liquid_glass", "glass", "gold", "cyber", "royal", "emerald_vip", "deep_ocean", "platinum_lux", "ruby_velvet", "sapphire_night", "rose_gold", "aurora_borealis", "obsidian_violet":
            return buildLiquidGlassApp(theme: theme, cw: cw, ch: ch)

        // === ĐỢT 8 (v2.20): HOÀN TẤT 100/100 KIỂU (8 APP NGHỆ THUẬT & ĐỜI SỐNG CUỐI!) ===
        case "espresso":
            return buildCafeOrderApp(theme: theme, cw: cw, ch: ch)

        case "forest_dark":
            return buildFocusEcoApp(theme: theme, cw: cw, ch: ch)

        case "sunset":
            return buildTravelSunsetApp(theme: theme, cw: cw, ch: ch)

        case "tet_lunar":
            return buildTetLunarApp(theme: theme, cw: cw, ch: ch)

        case "neumorph_soft", "clay_3d":
            return buildWidget3DApp(theme: theme, cw: cw, ch: ch)

        case "blueprint_cad":
            return buildBlueprintCADApp(theme: theme, cw: cw, ch: ch)

        case "brutal":
            return buildBrutalistApp(theme: theme, cw: cw, ch: ch)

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
