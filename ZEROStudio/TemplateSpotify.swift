import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // R. SPOTIFY NHẠC iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (LƯỚI 2×4 MIX · MINI PLAYER · NOW PLAYING!)
    // =========================================================================
    static func buildSpotifyApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addSpotifyDock(_ p: PageCraft, active: Int, showMiniPlayer: Bool = true) {
            if showMiniPlayer {
                let mpY = dockY - 58.0
                p.frame(.miniPlayerBar, x: midX, y: mpY, w: fullW, h: 52, radius: 10, tap: .navigatePage, targetPage: "sp_playing", pin: .bottom)
                p.badge("Midnight Synth · Studio Mix", x: pad + 138, y: mpY - 9, w: 176, h: 17, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "sp_playing", pin: .bottom)
                p.badge("ZERO Beats · Lossless", x: pad + 114, y: mpY + 10, w: 128, h: 14, style: .plainText, tone: .green, pin: .bottom)
                p.icon("hifispeaker.fill", x: cw - pad - 58, y: mpY, size: 18, tone: .green, tap: .openSheet, targetPage: "sp_sh_devices", pin: .bottom)
                p.icon("pause.fill", x: cw - pad - 24, y: mpY, size: 19, tone: .onColor, tap: .toggleState, altSymbol: "play.fill", altTone: .accent, pin: .bottom)
            }
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "sp_home"),
                ("magnifyingglass", "Tìm kiếm", "sp_search"),
                ("music.note.list", "Thư viện", "sp_library"),
                ("crown.fill", "Premium", "sp_premium")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ SPOTIFY (AVATAR + FILTER PILLS + LƯỚI 2×4 MIX + ALBUM VUỐT NGANG + MINI PLAYER!)
        // =====================================================================
        let pHome = PageCraft(
            id: "sp_home", name: "Spotify · Home",
            contentHeight: 1080, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarSmall, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "sp_library", pin: .top)
        pHome.badge("Tất cả", x: pad + 76, y: 27, w: 68, h: 28, style: .solidPill, tone: .accent, pin: .top, radio: "sp_top_f", isDefault: true, altStyle: .softPill)
        pHome.badge("Âm nhạc", x: pad + 154, y: 27, w: 78, h: 28, style: .softPill, tone: .neutral, altTone: .accent, pin: .top, radio: "sp_top_f", isDefault: false, altStyle: .solidPill)
        pHome.badge("Podcast", x: pad + 240, y: 27, w: 78, h: 28, style: .softPill, tone: .neutral, altTone: .accent, pin: .top, radio: "sp_top_f", isDefault: false, altStyle: .solidPill)

        // Lưới 2×4 Compact Recent Mixes (Nhận Diện Số 1 Của Spotify iOS!)
        let mixes = [
            ("Bài hát đã thích", true), ("Daily Mix 1", false),
            ("V-Pop Chill 2026", false), ("Lo-Fi Coding", false),
            ("Top 50 Việt Nam", false), ("Synthwave Night", false),
            ("Deep Focus Mix", false), ("Release Radar", false)
        ]
        for (idx, mx) in mixes.enumerated() {
            let r = idx / 2; let c = idx % 2
            let rx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let ry = 94.0 + Double(r) * 60.0
            pHome.frame(.singleRow, x: rx, y: ry, w: halfW, h: 52, radius: 8, tap: .navigatePage, targetPage: "sp_playlist")
            pHome.frame(.mediaSquare, x: rx - halfW / 2.0 + 26, y: ry, w: 52, h: 52, accent: mx.1, radius: 6)
            pHome.badge(mx.0, x: rx + 26, y: ry, w: halfW - 60, h: 17, style: .plainText, tone: .neutral)
        }

        // Dành Riêng Cho Bạn (Album Vuốt Ngang .mediaSquare!)
        pHome.badge("Dành riêng cho Huỳnh Nguyên", x: pad + 114, y: 344, w: 224, h: 22, style: .plainText, tone: .neutral)
        let sqW = 142.0
        let albums = [("Daily Mix 1", "Sơn Tùng, Wren Evans"), ("Discover Weekly", "30 bài mới thứ Hai"), ("Chill Night", "Lo-Fi & Acoustic"), ("Top Hits VN", "Bảng xếp hạng hot")]
        for (i, al) in albums.enumerated() {
            let ax = pad + sqW / 2.0 + Double(i) * (sqW + 12.0)
            pHome.frame(.mediaSquare, x: ax, y: 440, w: sqW, h: sqW, accent: i == 0, radius: 10, tap: .navigatePage, targetPage: "sp_playlist", hScroll: "sp_made_for_you")
            pHome.badge(al.0, x: ax, y: 528, w: sqW, h: 18, style: .plainText, tone: .neutral, hScroll: "sp_made_for_you")
            pHome.badge(al.1, x: ax, y: 548, w: sqW, h: 15, style: .plainText, tone: .muted, hScroll: "sp_made_for_you")
        }

        // Mới Phát Hành & Podcast Hot
        pHome.badge("Mới phát hành hôm nay", x: pad + 92, y: 590, w: 184, h: 22, style: .plainText, tone: .neutral)
        pHome.frame(.heroCard, x: midX, y: 672, w: fullW, h: 118, radius: 14, tap: .navigatePage, targetPage: "sp_playing")
        pHome.frame(.mediaSquare, x: pad + 56, y: 672, w: 86, h: 86, accent: true, radius: 10)
        pHome.badge("Đĩa đơn mới · Lossless", x: pad + 178, y: 642, w: 148, h: 16, style: .plainText, tone: .accent)
        pHome.badge("Midnight Synth (Deluxe)", x: pad + 196, y: 668, w: 186, h: 20, style: .plainText, tone: .neutral)
        pHome.icon("play.circle.fill", x: cw - pad - 28, y: 702, size: 34, tone: .accent, tap: .navigatePage, targetPage: "sp_playing")

        pHome.badge("Nghe gần đây", x: pad + 56, y: 762, w: 112, h: 20, style: .plainText, tone: .neutral)
        for (i, al) in albums.enumerated() {
            let ax = pad + 60.0 + Double(i) * 130.0
            pHome.frame(.mediaSquare, x: ax, y: 842, w: 118, h: 118, accent: i == 1, radius: 8, tap: .navigatePage, targetPage: "sp_playing", hScroll: "sp_recent_sq")
            pHome.badge(al.0, x: ax, y: 916, w: 116, h: 16, style: .plainText, tone: .neutral, hScroll: "sp_recent_sq")
        }
        addSpotifyDock(pHome, active: 0)

        // =====================================================================
        // 2. NOW PLAYING FULL-SCREEN (COVER ART · SLIDER · SHUFFLE/PLAY/REPEAT · LYRICS!)
        // =====================================================================
        let pPlay = PageCraft(id: "sp_playing", name: "Đang Phát", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: false)
        pPlay.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pPlay.icon("chevron.down", x: pad + 14, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pPlay.badge("ĐANG PHÁT TỪ DAILY MIX 1", x: midX, y: 27, w: 200, h: 16, style: .plainText, tone: .muted, pin: .top)
        pPlay.icon("ellipsis", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .openSheet, targetPage: "sp_sh_queue", pin: .top)

        let artSz = min(296.0, fullW - 20.0)
        pPlay.frame(.mediaSquare, x: midX, y: 218, w: artSz, h: artSz, accent: true, radius: 16)
        pPlay.badge("Midnight Synth · Studio Mix", x: pad + 114, y: 396, w: 224, h: 24, style: .plainText, tone: .onColor)
        pPlay.badge("ZERO Beats · 2026", x: pad + 72, y: 422, w: 140, h: 17, style: .plainText, tone: .muted)
        pPlay.icon("heart", x: cw - pad - 20, y: 406, size: 24, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .accent, toast: "Đã lưu vào Bài hát đã thích 💚")

        pPlay.frame(.sliderThin, x: midX, y: 462, w: fullW, h: 24)
        pPlay.badge("01:42", x: pad + 24, y: 484, w: 46, h: 14, style: .plainText, tone: .muted)
        pPlay.badge("-01:58", x: cw - pad - 26, y: 484, w: 50, h: 14, style: .plainText, tone: .muted)

        pPlay.icon("shuffle", x: pad + 22, y: 534, size: 20, tone: .accent, tap: .toggleState, altTone: .muted, toast: "Đã bật/tắt Phát ngẫu nhiên")
        pPlay.icon("backward.fill", x: midX - 72, y: 534, size: 26, tone: .onColor, tap: .showToast, toast: "Bài trước ⏮")
        pPlay.icon("pause.circle.fill", x: midX, y: 534, size: 58, tone: .onColor, tap: .toggleState, altSymbol: "play.circle.fill", altTone: .accent)
        pPlay.icon("forward.fill", x: midX + 72, y: 534, size: 26, tone: .onColor, tap: .showToast, toast: "Bài tiếp theo ⏭")
        pPlay.icon("repeat", x: cw - pad - 22, y: 534, size: 20, tone: .muted, tap: .toggleState, altTone: .accent, toast: "Đã bật Lặp lại bài hát")

        pPlay.icon("hifispeaker.fill", x: pad + 22, y: 594, size: 19, tone: .accent, tap: .openSheet, targetPage: "sp_sh_devices")
        pPlay.badge("iPhone của bạn", x: pad + 88, y: 594, w: 108, h: 15, style: .plainText, tone: .accent, tap: .openSheet, targetPage: "sp_sh_devices")
        pPlay.icon("music.note.list", x: cw - pad - 22, y: 594, size: 20, tone: .onColor, tap: .openSheet, targetPage: "sp_sh_queue")

        // Thẻ Lyrics Nổi
        pPlay.frame(.heroCard, x: midX, y: 702, w: fullW, h: 148, accent: true, radius: 18)
        pPlay.badge("Lời bài hát", x: pad + 54, y: 652, w: 92, h: 18, style: .plainText, tone: .onColor)
        pPlay.badge("Ánh đèn neon rực sáng giữa đêm dài...", x: pad + 148, y: 696, w: fullW - 28, h: 20, style: .plainText, tone: .onColor)
        pPlay.badge("Giai điệu vang lên cùng nhịp đập 120Hz", x: pad + 148, y: 726, w: fullW - 28, h: 18, style: .plainText, tone: .onColor)

        // =====================================================================
        // 3. TÌM KIẾM · 4. THƯ VIỆN · 5. PLAYLIST CHI TIẾT · 6. SPOTIFY PREMIUM
        // =====================================================================
        let pSrch = PageCraft(id: "sp_search", name: "Tìm Kiếm", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.badge("Tìm kiếm", x: pad + 52, y: 22, w: 100, h: 24, style: .plainText, tone: .onColor, pin: .top)
        let spSrchId = pSrch.frame(.searchBar, id: "sp_srch_in", x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Bạn muốn nghe gì?")
        pSrch.badge("Duyệt tìm tất cả", x: pad + 68, y: 114, w: 132, h: 20, style: .plainText, tone: .neutral)
        let genres: [(String, StudioSemanticTone)] = [("V-Pop", .accent), ("Nhạc Trẻ", .red), ("Lo-Fi Chill", .cyan), ("EDM / Dance", .purple), ("Podcast", .amber), ("US-UK Top", .green)]
        for (idx, g) in genres.enumerated() {
            let r = idx / 2; let c = idx % 2
            let gx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let gy = 178.0 + Double(r) * 98.0
            pSrch.frame(.bentoSquare, x: gx, y: gy, w: halfW, h: 88, accent: idx == 0, radius: 12, tap: .navigatePage, targetPage: "sp_playlist")
            pSrch.badge(g.0, x: gx - 16, y: gy - 14, w: halfW - 36, h: 20, style: .plainText, tone: idx == 0 ? .onColor : g.1)
        }
        pSrch.badge("Tìm giọng nói (Test lỗi Mic)", x: midX, y: 492, w: fullW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: spSrchId, toast: "Chưa cấp quyền Micro cho Spotify!")
        addSpotifyDock(pSrch, active: 1)

        let pLib = PageCraft(id: "sp_library", name: "Thư Viện", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pLib.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pLib.badge("Thư viện", x: pad + 48, y: 27, w: 94, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pLib.icon("plus", x: cw - pad - 18, y: 27, size: 21, tone: .onColor, tap: .showPushBanner, targetPage: "sp_playlist", altText: "Spotify · Đã tạo Playlist mới", altTone: .green, toast: "Playlist #MyMix2026 đã sẵn sàng thêm bài hát!", pin: .top)
        let libTabs = ["Danh sách phát", "Nghệ sĩ", "Album", "Đã tải"]
        for (i, lt) in libTabs.enumerated() {
            pLib.badge(lt, x: pad + 56.0 + Double(i) * 110.0, y: 80, w: 102, h: 26, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "sp_lib_t", radio: "sp_lib_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let libRows = [("Bài hát đã thích", "Đã ghim · 342 bài hát"), ("Daily Mix 1", "Spotify · Cập nhật mỗi ngày"), ("Lo-Fi Coding 2026", "Playlist · 48 bài hát")]
        for (i, lr) in libRows.enumerated() {
            let ly = 148.0 + Double(i) * 76.0
            pLib.frame(.richRow, x: midX, y: ly, w: fullW, h: 66, radius: 12, tap: .navigatePage, targetPage: "sp_playlist")
            pLib.frame(.mediaSquare, x: pad + 32, y: ly, w: 48, h: 48, accent: i == 0, radius: 8)
            pLib.badge(lr.0, x: pad + 148, y: ly - 11, w: 182, h: 19, style: .plainText, tone: .neutral)
            pLib.badge(lr.1, x: pad + 150, y: ly + 11, w: 186, h: 15, style: .plainText, tone: .muted)
        }
        addSpotifyDock(pLib, active: 2)

        let pList = PageCraft(id: "sp_playlist", name: "Playlist Chi Tiết", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pList.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pList.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pList.badge("Daily Mix 1", x: midX, y: 27, w: 132, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pList.frame(.mediaSquare, x: midX, y: 154, w: 162, h: 162, accent: true, radius: 12)
        pList.badge("Daily Mix 1 · Dành cho bạn", x: pad + 114, y: 262, w: 220, h: 20, style: .plainText, tone: .neutral)
        pList.icon("arrow.down.circle.fill", x: pad + 24, y: 304, size: 24, tone: .accent, tap: .showLoadingThen, targetPage: "sp_playlist", altText: "Đang tải 30 bài nghe Offline...", toast: "Đã tải xong Playlist Offline ✓")
        pList.icon("shuffle", x: cw - pad - 76, y: 304, size: 22, tone: .accent, tap: .toggleState)
        pList.icon("play.circle.fill", x: cw - pad - 26, y: 304, size: 46, tone: .accent, tap: .navigatePage, targetPage: "sp_playing")
        let tracks = [("Midnight Synth", "ZERO Beats · 3:40"), ("Neon Horizon", "Lofi Girl · 2:58"), ("Rain in Hanoi", "Chill Collective · 4:12")]
        for (i, tr) in tracks.enumerated() {
            let ty = 374.0 + Double(i) * 66.0
            pList.frame(.singleRow, x: midX, y: ty, w: fullW, h: 56, radius: 10, tap: .navigatePage, targetPage: "sp_playing")
            pList.badge(tr.0, x: pad + 92, y: ty - 10, w: 164, h: 18, style: .plainText, tone: i == 0 ? .accent : .neutral)
            pList.badge(tr.1, x: pad + 96, y: ty + 11, w: 172, h: 15, style: .plainText, tone: .muted)
            pList.icon("ellipsis", x: cw - pad - 20, y: ty, size: 17, tone: .muted, tap: .openSheet, targetPage: "sp_sh_queue")
        }
        addSpotifyDock(pList, active: 0)

        let pPrem = PageCraft(id: "sp_premium", name: "Spotify Premium", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pPrem.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pPrem.badge("Spotify Premium", x: pad + 78, y: 27, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let spPlanBtnId = "sp_prem_cta"
        let plans = [("Individual · 59K/tháng", "Đăng ký Individual · 59K", true), ("Student · 29.5K/tháng", "Đăng ký Student · 29.5K", false), ("Family (6 TK) · 89K/tháng", "Đăng ký Family · 89K", false)]
        for (i, pl) in plans.enumerated() {
            let py = 114.0 + Double(i) * 86.0
            pPrem.frame(.richRow, x: midX, y: py, w: fullW, h: 74, radius: 14, border: pl.2 ? .bold : .thin, targetPiece: spPlanBtnId, radio: "sp_plan_r", isDefault: pl.2, syncText: pl.1)
            pPrem.badge(pl.0, x: pad + 124, y: py - 10, w: 224, h: 19, style: .plainText, tone: .neutral)
            pPrem.badge("Không quảng cáo · Tải Offline · Lossless", x: pad + 144, y: py + 12, w: 264, h: 15, style: .plainText, tone: .muted)
        }
        pPrem.badge("Đăng ký Individual · 59K", id: spPlanBtnId, x: midX, y: 384, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showErrorAlert, altText: "Chưa hỗ trợ thanh toán trong app", toast: "Vui lòng nâng cấp Spotify Premium qua trình duyệt hoặc ví MoMo/ZaloPay!")
        addSpotifyDock(pPrem, active: 3, showMiniPlayer: false)

        // 2 BẢNG TRƯỢT
        let shQ = PageCraft(id: "sp_sh_queue", name: "Hàng Đợi Phát", kind: .sheet, sheetHeight: 300)
        shQ.badge("Tiếp theo trong danh sách", x: pad + 108, y: 32, w: 204, h: 20, style: .plainText, tone: .neutral)
        shQ.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shQ.badge("1. Neon Horizon · 02:58", x: midX, y: 98, w: fullW, h: 42, style: .softPill, tone: .accent, tap: .goBack, toast: "Đang phát: Neon Horizon 🎵")
        shQ.badge("2. Rain in Hanoi · 04:12", x: midX, y: 154, w: fullW, h: 42, style: .softPill, tone: .neutral, tap: .goBack, toast: "Đang phát: Rain in Hanoi 🎵")
        shQ.badge("3. Tokyo Driftwave · 03:25", x: midX, y: 210, w: fullW, h: 42, style: .softPill, tone: .neutral, tap: .goBack, toast: "Đang phát: Tokyo Driftwave 🎵")

        let shDev = PageCraft(id: "sp_sh_devices", name: "Kết Nối Thiết Bị", kind: .sheet, sheetHeight: 280)
        shDev.badge("Spotify Connect", x: pad + 78, y: 32, w: 146, h: 20, style: .plainText, tone: .accent)
        shDev.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let devs = ["iPhone hiện tại (Đang phát)", "AirPods Pro 2 · Spatial Audio", "MacBook / Loa phòng khách"]
        for (i, d) in devs.enumerated() {
            let dy = 92.0 + Double(i) * 54.0
            shDev.frame(.singleRow, x: midX, y: dy, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Đã chuyển loa sang \(d)")
            shDev.icon("hifispeaker.fill", x: pad + 24, y: dy, size: 18, tone: i == 0 ? .accent : .muted)
            shDev.badge(d, x: pad + 150, y: dy, w: 218, h: 17, style: .plainText, tone: i == 0 ? .accent : .neutral)
            shDev.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: dy, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "sp_dev_r", isDefault: i == 0)
        }

        return [
            pHome.build(), pPlay.build(), pSrch.build(), pLib.build(), pList.build(), pPrem.build(),
            shQ.build(), shDev.build()
        ]
    }
}
