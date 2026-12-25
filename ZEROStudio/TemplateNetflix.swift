import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // S. NETFLIX PHIM iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (HERO POSTER · TOP 10 · TẬP PHIM · PHỤ ĐỀ!)
    // =========================================================================
    static func buildNetflixApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addNetflixDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 3.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "nf_home"),
                ("flame.fill", "Mới & Hot", "nf_newhot"),
                ("person.fill", "Netflix của tôi", "nf_my")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 6, h: 14, style: .plainText, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ NETFLIX (HERO POSTER NỔI + NÚT PHÁT TRẮNG + TIẾP TỤC XEM + TOP 10!)
        // =====================================================================
        let pHome = PageCraft(
            id: "nf_home", name: "Netflix · Trang Chủ",
            contentHeight: 1180, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Cho Huỳnh Nguyên", x: pad + 82, y: 27, w: 162, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("airplayvideo", x: cw - pad - 54, y: 27, size: 19, tone: .onColor, tap: .showToast, toast: "Tìm TV Cast cùng Wi-Fi...", pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "nf_search", pin: .top)

        // Category Pills: Phim bộ | Phim lẻ | Danh mục
        pHome.badge("Phim bộ", x: pad + 42, y: 74, w: 76, h: 28, style: .outlinePill, tone: .neutral, altTone: .onColor, radio: "nf_cat_r", isDefault: false, altStyle: .solidPill)
        pHome.badge("Phim lẻ", x: pad + 126, y: 74, w: 76, h: 28, style: .outlinePill, tone: .neutral, altTone: .onColor, radio: "nf_cat_r", isDefault: false, altStyle: .solidPill)
        pHome.badge("Danh mục ▾", x: pad + 220, y: 74, w: 96, h: 28, style: .outlinePill, tone: .neutral, tap: .openSheet, targetPage: "nf_sh_profile")

        // Massive Featured Hero Poster Card (Đặc Sản Của Netflix iOS!)
        pHome.frame(.posterCard, x: midX, y: 278, w: fullW - 12, h: 356, accent: true, radius: 18, tap: .navigatePage, targetPage: "nf_detail")
        pHome.badge("N SERIES · TOP 1 HÔM NAY", x: midX, y: 128, w: 196, h: 22, style: .solidPill, tone: .red)
        pHome.badge("CYBER DYNASTY", x: midX, y: 318, w: fullW - 40, h: 30, style: .plainText, tone: .onColor)
        pHome.badge("Kịch tính · Viễn tưởng · Hành động · 4K HDR", x: midX, y: 350, w: fullW - 36, h: 16, style: .plainText, tone: .onColor)
        pHome.badge("▶ Phát", x: pad + 14 + (fullW - 42) / 4.0, y: 406, w: (fullW - 42) / 2.0, h: 42, style: .solidPill, tone: .onColor, tap: .navigatePage, targetPage: "nf_player")
        pHome.badge("+ Danh sách", x: cw - pad - 14 - (fullW - 42) / 4.0, y: 406, w: (fullW - 42) / 2.0, h: 42, style: .outlinePill, tone: .onColor, tap: .toggleState, altText: "✓ Đã lưu", altTone: .green, toast: "Đã thêm vào Danh sách của tôi ✓")

        // Tiếp Tục Xem (Poster + Thanh Tiến Độ Đỏ)
        pHome.badge("Tiếp tục xem cho bạn", x: pad + 88, y: 486, w: 174, h: 20, style: .plainText, tone: .neutral)
        let cwW = 122.0
        let contShows = [("Cyber Dynasty", "T1:Tập 4"), ("Squid Arena", "T2:Tập 6"), ("Dark Signal", "1h 12p"), ("Zero Point", "T1:Tập 2")]
        for (i, sh) in contShows.enumerated() {
            let sx = pad + cwW / 2.0 + Double(i) * (cwW + 10.0)
            pHome.frame(.posterCard, x: sx, y: 586, w: cwW, h: 164, accent: i == 0, radius: 10, tap: .navigatePage, targetPage: "nf_detail", hScroll: "nf_cont_watch")
            pHome.icon("play.circle.fill", x: sx, y: 578, size: 34, tone: .onColor, hScroll: "nf_cont_watch")
            pHome.frame(.progressThin, x: sx, y: 654, w: cwW - 14, h: 6, hScroll: "nf_cont_watch")
            pHome.badge(sh.1, x: sx, y: 684, w: cwW, h: 15, style: .plainText, tone: .muted, hScroll: "nf_cont_watch")
        }

        // Top 10 Tại Việt Nam Hôm Nay
        pHome.badge("Top 10 tại Việt Nam hôm nay", x: pad + 114, y: 726, w: 224, h: 20, style: .plainText, tone: .neutral)
        let topShows = [("TOP 1", "Cyber Dynasty"), ("TOP 2", "Squid Arena"), ("TOP 3", "Night Agent"), ("TOP 4", "One Piece")]
        for (i, ts) in topShows.enumerated() {
            let tx = pad + cwW / 2.0 + Double(i) * (cwW + 10.0)
            pHome.frame(.posterCard, x: tx, y: 834, w: cwW, h: 174, accent: i == 0, radius: 10, tap: .navigatePage, targetPage: "nf_detail", hScroll: "nf_top10")
            pHome.badge(ts.0, x: tx - cwW / 2.0 + 30, y: 766, w: 50, h: 20, style: .solidPill, tone: .red, hScroll: "nf_top10")
            pHome.badge(ts.1, x: tx, y: 902, w: cwW - 10, h: 17, style: .plainText, tone: .onColor, hScroll: "nf_top10")
        }

        pHome.badge("Sắp ra mắt · Bật nhắc tôi", x: pad + 104, y: 966, w: 204, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.richRow, x: midX, y: 1026, w: fullW, h: 72, radius: 12, tap: .navigatePage, targetPage: "nf_newhot")
        pHome.icon("bell.badge.fill", x: pad + 26, y: 1026, size: 20, tone: .red)
        pHome.badge("Stranger Worlds · Mùa Cuối", x: pad + 148, y: 1014, w: 196, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("Khởi chiếu 01/01/2027 · 4K HDR", x: pad + 150, y: 1038, w: 200, h: 15, style: .plainText, tone: .muted)
        addNetflixDock(pHome, active: 0)

        // =====================================================================
        // 2. CHI TIẾT PHIM (TRAILER 16:9 · MATCH 98% · PHÁT · TẢI VỀ · TẬP PHIM!)
        // =====================================================================
        let pDet = PageCraft(id: "nf_detail", name: "Chi Tiết Phim", contentHeight: 860, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDet.frame(.videoPlayer, x: midX, y: 108, w: cw, h: 216, accent: true, radius: 0, tap: .navigatePage, targetPage: "nf_player", pin: .top)
        pDet.frame(.circleIcon, x: pad + 18, y: 28, w: 34, h: 34, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 18, y: 28, size: 16, tone: .onColor, tap: .goBack, pin: .top)

        pDet.badge("CYBER DYNASTY", x: pad + 88, y: 242, w: 170, h: 24, style: .plainText, tone: .onColor)
        pDet.badge("98% Trùng khớp · 2026 · 16+ · 4K HDR", x: pad + 132, y: 268, w: 260, h: 16, style: .plainText, tone: .green)
        pDet.badge("▶ Phát Tập 4", x: midX, y: 312, w: fullW, h: 44, style: .solidPill, tone: .onColor, tap: .navigatePage, targetPage: "nf_player")
        pDet.badge("⬇ Tải xuống Tập 4 (HD)", x: midX, y: 366, w: fullW, h: 42, style: .softPill, tone: .neutral, tap: .showLoadingThen, targetPage: "nf_my", altText: "Đang tải Tập 4 xuống máy...", toast: "Đã tải xong Tập 4 (480 MB) ✓")

        let aStep = fullW / 3.0
        pDet.icon("plus", x: pad + aStep * 0.5, y: 422, size: 22, tone: .onColor, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green, toast: "Đã thêm vào Danh sách ✓")
        pDet.badge("Danh sách", x: pad + aStep * 0.5, y: 448, w: 84, h: 15, style: .plainText, tone: .muted)
        pDet.icon("hand.thumbsup", x: midX, y: 422, size: 22, tone: .onColor, tap: .toggleState, altSymbol: "hand.thumbsup.fill", altTone: .accent, toast: "Đã xếp hạng Yêu thích 👍")
        pDet.badge("Xếp hạng", x: midX, y: 448, w: 84, h: 15, style: .plainText, tone: .muted)
        pDet.icon("captions.bubble.fill", x: cw - pad - aStep * 0.5, y: 422, size: 22, tone: .onColor, tap: .openSheet, targetPage: "nf_sh_sub")
        pDet.badge("Phụ đề", x: cw - pad - aStep * 0.5, y: 448, w: 84, h: 15, style: .plainText, tone: .muted)

        pDet.badge("Tập phim · Mùa 1", x: pad + 72, y: 492, w: 140, h: 20, style: .plainText, tone: .onColor)
        let eps = [("1. Khởi Nguyên · 54p", "Đã xem 100%"), ("2. Bóng Đêm · 51p", "Đã xem 100%"), ("3. Giao Thức 0 · 58p", "Đang xem dở")]
        for (i, ep) in eps.enumerated() {
            let ey = 548.0 + Double(i) * 82.0
            pDet.frame(.richRow, x: midX, y: ey, w: fullW, h: 72, radius: 12, tap: .navigatePage, targetPage: "nf_player")
            pDet.frame(.videoPlayer, x: pad + 56, y: ey, w: 92, h: 52, accent: i == 2, radius: 8)
            pDet.badge(ep.0, x: pad + 186, y: ey - 10, w: 152, h: 18, style: .plainText, tone: .neutral)
            pDet.badge(ep.1, x: pad + 162, y: ey + 12, w: 104, h: 15, style: .plainText, tone: .muted)
            pDet.icon("arrow.down.circle.fill", x: cw - pad - 22, y: ey, size: 20, tone: .muted, tap: .showToast, toast: "Đang tải \(ep.0)...")
        }
        addNetflixDock(pDet, active: 0)

        // =====================================================================
        // 3. TRÌNH PHÁT PHIM · 4. MỚI & HOT · 5. TÌM KIẾM · 6. NETFLIX CỦA TÔI
        // =====================================================================
        let pPlay = PageCraft(id: "nf_player", name: "Trình Phát", builtHeight: ch, topBleed: false, bottomBleed: true)
        let stageH = max(720.0, ch + 180.0)
        pPlay.frame(.tallContainer, x: midX, y: stageH / 2.0 - 40.0, w: cw, h: stageH, radius: 0, border: .none, surface: .sunken)
        pPlay.icon("chevron.left", x: pad + 14, y: 28, size: 20, tone: .onColor, tap: .goBack, pin: .top)
        pPlay.badge("Cyber Dynasty · T1:Tập 4", x: midX, y: 28, w: 184, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pPlay.icon("gobackward.10", x: midX - 88, y: ch * 0.44, size: 32, tone: .onColor, tap: .showToast, toast: "Tua lùi 10 giây ⏪")
        pPlay.icon("pause.circle.fill", x: midX, y: ch * 0.44, size: 62, tone: .onColor, tap: .toggleState, altSymbol: "play.circle.fill", altTone: .red)
        pPlay.icon("goforward.10", x: midX + 88, y: ch * 0.44, size: 32, tone: .onColor, tap: .showToast, toast: "Tua tới 10 giây ⏩")
        pPlay.frame(.sliderThin, x: midX, y: ch - 118, w: fullW, h: 24, pin: .bottom)
        pPlay.badge("Tốc độ 1.0x", x: pad + 56, y: ch - 62, w: 104, h: 30, style: .softPill, tone: .onColor, tap: .toggleState, altText: "Tốc độ 1.5x", altTone: .amber, pin: .bottom)
        pPlay.badge("Phụ đề Việt", x: midX, y: ch - 62, w: 108, h: 30, style: .iconPill, tone: .onColor, symbol: "captions.bubble.fill", tap: .openSheet, targetPage: "nf_sh_sub", pin: .bottom)
        pPlay.badge("Tập tiếp >", x: cw - pad - 54, y: ch - 62, w: 98, h: 30, style: .solidPill, tone: .red, tap: .showToast, toast: "Chuyển sang Tập 5 ▶", pin: .bottom)

        let pNew = PageCraft(id: "nf_newhot", name: "Mới & Hot", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNew.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNew.badge("Mới & Hot", x: pad + 56, y: 27, w: 106, h: 24, style: .plainText, tone: .onColor, pin: .top)
        let nhTabs = ["🍿 Sắp ra mắt", "🔥 Mọi người đang xem", "🏆 Top 10"]
        for (i, nt) in nhTabs.enumerated() {
            pNew.badge(nt, x: pad + 72.0 + Double(i) * 144.0, y: 78, w: 136, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .onColor, hScroll: "nf_nh_tabs", radio: "nf_nh_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        pNew.frame(.videoPlayer, x: midX, y: 212, w: fullW, h: 196, accent: true, radius: 14, tap: .navigatePage, targetPage: "nf_detail")
        pNew.badge("Stranger Worlds · Mùa Cuối", x: pad + 114, y: 336, w: 222, h: 20, style: .plainText, tone: .onColor)
        pNew.badge("Nhắc tôi", x: cw - pad - 52, y: 336, w: 92, h: 30, style: .iconPill, tone: .onColor, symbol: "bell.fill", tap: .showPushBanner, targetPage: "nf_detail", altText: "Netflix · Đã bật nhắc lịch 🍿", altTone: .red, toast: "Sẽ thông báo ngay khi Stranger Worlds phát sóng!")
        addNetflixDock(pNew, active: 1)

        let pSrch = PageCraft(id: "nf_search", name: "Tìm Kiếm", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        let nfSrchId = pSrch.frame(.searchBar, id: "nf_srch_in", x: pad + 34 + (fullW - 34) / 2.0, y: 27, w: fullW - 34, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm phim bộ, phim lẻ, thể loại...")
        pSrch.badge("Thử từ khóa trống (Lắc lỗi)", x: midX, y: 84, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: nfSrchId, toast: "Nhập tên phim hoặc diễn viên để tìm kiếm!")
        addNetflixDock(pSrch, active: 0)

        let pMy = PageCraft(id: "nf_my", name: "Netflix Của Tôi", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pMy.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pMy.badge("Netflix của tôi", x: pad + 72, y: 27, w: 142, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMy.frame(.avatarLarge, x: midX, y: 108, w: 74, h: 74, tap: .openSheet, targetPage: "nf_sh_profile")
        pMy.badge("Huỳnh Nguyên ▾", x: midX, y: 162, w: 150, h: 22, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "nf_sh_profile")
        pMy.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 12, tap: .navigatePage, targetPage: "nf_detail")
        pMy.icon("arrow.down.circle.fill", x: pad + 24, y: 218, size: 20, tone: .accent)
        pMy.badge("Tệp tải xuống (2 tập · 920 MB)", x: pad + 148, y: 218, w: 216, h: 18, style: .plainText, tone: .neutral)
        pMy.badge("Kiểm tra gói Ultra HD 4K", x: midX, y: 292, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Đã đạt giới hạn 4 thiết bị", toast: "Tài khoản Netflix Ultra HD đang phát trên 4 màn hình. Ngắt bớt 1 thiết bị để tiếp tục!")
        addNetflixDock(pMy, active: 2)

        // 2 BẢNG TRƯỢT
        let shSub = PageCraft(id: "nf_sh_sub", name: "Âm Thanh & Phụ Đề", kind: .sheet, sheetHeight: 300)
        shSub.badge("Phụ đề & Âm thanh", x: pad + 88, y: 32, w: 166, h: 20, style: .plainText, tone: .neutral)
        shSub.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let subs = ["Tiếng Việt (Mặc định)", "English [CC]", "Tắt phụ đề"]
        for (i, sb) in subs.enumerated() {
            let sy = 92.0 + Double(i) * 54.0
            shSub.frame(.singleRow, x: midX, y: sy, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Phụ đề: \(sb)")
            shSub.badge(sb, x: pad + 114, y: sy, w: 196, h: 18, style: .plainText, tone: .neutral)
            shSub.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 19, tone: i == 0 ? .red : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .red, radio: "nf_sub_r", isDefault: i == 0)
        }

        let shProf = PageCraft(id: "nf_sh_profile", name: "Chuyển Hồ Sơ", kind: .sheet, sheetHeight: 270)
        shProf.badge("Chuyển hồ sơ xem phim", x: pad + 102, y: 32, w: 192, h: 20, style: .plainText, tone: .neutral)
        shProf.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let profs = ["Huỳnh Nguyên", "Gia Đình", "Trẻ Em"]
        let pStep = fullW / 3.0
        for (i, pf) in profs.enumerated() {
            let px = pad + pStep * (Double(i) + 0.5)
            shProf.frame(.mediaSquare, x: px, y: 118, w: 72, h: 72, accent: i == 0, radius: 12, tap: .goBack, toast: "Đã chuyển sang hồ sơ \(pf)")
            shProf.badge(pf, x: px, y: 174, w: pStep - 6, h: 16, style: .plainText, tone: i == 0 ? .onColor : .muted)
        }

        return [
            pHome.build(), pDet.build(), pPlay.build(), pNew.build(), pSrch.build(), pMy.build(),
            shSub.build(), shProf.build()
        ]
    }
}
