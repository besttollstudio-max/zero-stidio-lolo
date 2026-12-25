import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // T. YOUTUBE DARK iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (FEED 16:9 · WATCH · SHORTS · KÊNH ĐK!)
    // =========================================================================
    static func buildYouTubeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addYTDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "yt_home"),
                ("play.rectangle.fill", "Shorts", "yt_shorts"),
                ("plus", "", "yt_watch"),
                ("bell.fill", "Kênh ĐK", "yt_subs"),
                ("person.fill", "Bạn", "yt_you")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.frame(.circleIcon, x: midX, y: dockY, w: 38, h: 38, border: .thin, surface: .sunken, tap: .showToast, toast: "Tạo Video / Phát Trực Tiếp", pin: .bottom)
                    p.icon("plus", x: midX, y: dockY, size: 19, tone: .onColor, tap: .showToast, toast: "Tạo Video / Phát Trực Tiếp", pin: .bottom)
                } else {
                    p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                    p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                }
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ YOUTUBE (HEADER ĐỎ + TOPIC CHIPS + VIDEO FEED 16:9 + SHORTS SHELF!)
        // =====================================================================
        let pHome = PageCraft(
            id: "yt_home", name: "YouTube · Home",
            contentHeight: 1180, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("▶", x: pad + 18, y: 27, w: 32, h: 22, style: .solidPill, tone: .red, pin: .top)
        pHome.badge("YouTube", x: pad + 78, y: 27, w: 86, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("airplayvideo", x: cw - pad - 88, y: 27, size: 19, tone: .onColor, tap: .showToast, toast: "Phát lên Smart TV...", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 52, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "yt_watch", altText: "YouTube · ZERO Studio vừa đăng video", altTone: .red, toast: "Dựng 27 App chuẩn 1-1 trên iPhone không cần Mac!", pin: .top)
        pHome.badge("5", x: cw - pad - 44, y: 17, w: 16, h: 16, style: .counterDot, tone: .red, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 16, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "yt_search", pin: .top)

        // Topic Filter Chips Vuốt Ngang
        let topics = ["Tất cả", "Âm nhạc", "Trò chơi", "Trực tiếp", "Lập trình", "Đã xem"]
        for (i, tp) in topics.enumerated() {
            pHome.badge(tp, x: pad + 44.0 + Double(i) * 88.0, y: 78, w: 80, h: 28, style: i == 0 ? .solidPill : .softPill, tone: i == 0 ? .onColor : .neutral, hScroll: "yt_topics", radio: "yt_top_r", isDefault: i == 0, altStyle: i == 0 ? .softPill : .solidPill)
        }

        // Video Card #1 Full-Width 16:9
        pHome.frame(.videoPlayer, x: midX, y: 210, w: cw, h: 204, accent: true, radius: 0, tap: .navigatePage, targetPage: "yt_watch")
        pHome.badge("14:28", x: cw - pad - 24, y: 294, w: 46, h: 18, style: .solidPill, tone: .neutral)
        pHome.frame(.avatarStory, x: pad + 20, y: 342, w: 38, h: 38, tap: .navigatePage, targetPage: "yt_watch")
        pHome.badge("Dựng App iOS 120Hz Ngay Trên iPhone!", x: pad + 172, y: 332, w: fullW - 80, h: 19, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "yt_watch")
        pHome.badge("ZERO Studio · 148N lượt xem · 2 giờ trước", x: pad + 174, y: 354, w: fullW - 76, h: 15, style: .plainText, tone: .muted)
        pHome.icon("ellipsis", x: cw - pad - 12, y: 340, size: 16, tone: .muted, tap: .openSheet, targetPage: "yt_sh_quality")

        // Shorts Shelf (Vuốt Ngang Thẻ Dọc!)
        pHome.icon("play.rectangle.fill", x: pad + 16, y: 404, size: 20, tone: .red)
        pHome.badge("Shorts", x: pad + 58, y: 404, w: 68, h: 22, style: .plainText, tone: .onColor)
        let shW = 136.0
        let shorts = [("1 chạm đúc IPA", "420N lượt xem"), ("405 Nhãn động", "285N lượt xem"), ("VNPay 1-1 siêu nét", "192N lượt xem")]
        for (i, sh) in shorts.enumerated() {
            let sx = pad + shW / 2.0 + Double(i) * (shW + 10.0)
            pHome.frame(.posterCard, x: sx, y: 526, w: shW, h: 204, accent: i == 0, radius: 12, tap: .navigatePage, targetPage: "yt_shorts", hScroll: "yt_home_shorts")
            pHome.badge(sh.0, x: sx, y: 590, w: shW - 12, h: 17, style: .plainText, tone: .onColor, hScroll: "yt_home_shorts")
            pHome.badge(sh.1, x: sx, y: 612, w: shW - 12, h: 14, style: .plainText, tone: .onColor, hScroll: "yt_home_shorts")
        }

        // Video Card #2 Full-Width 16:9
        pHome.frame(.videoPlayer, x: midX, y: 766, w: cw, h: 204, accent: false, radius: 0, tap: .navigatePage, targetPage: "yt_watch")
        pHome.badge("LIVE", x: cw - pad - 24, y: 850, w: 46, h: 18, style: .solidPill, tone: .red)
        pHome.frame(.avatarSmall, x: pad + 20, y: 898, w: 38, h: 38)
        pHome.badge("Lo-Fi Beats to Build SwiftUI Apps 24/7", x: pad + 172, y: 888, w: fullW - 80, h: 19, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "yt_watch")
        pHome.badge("ZERO Music · 12N đang xem trực tiếp", x: pad + 164, y: 910, w: fullW - 96, h: 15, style: .plainText, tone: .muted)
        addYTDock(pHome, active: 0)

        // =====================================================================
        // 2. XEM VIDEO (WATCH SCREEN: PLAYER GHIM TRÊN · ĐĂNG KÝ · LIKE/DISLIKE · COMMENTS!)
        // =====================================================================
        let pWatch = PageCraft(id: "yt_watch", name: "Xem Video", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        pWatch.frame(.videoPlayer, x: midX, y: 108, w: cw, h: 216, accent: true, radius: 0, pin: .top)
        pWatch.frame(.circleIcon, x: pad + 18, y: 26, w: 32, h: 32, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pWatch.icon("chevron.down", x: pad + 18, y: 26, size: 15, tone: .onColor, tap: .goBack, pin: .top)
        pWatch.icon("gearshape.fill", x: cw - pad - 18, y: 26, size: 18, tone: .onColor, tap: .openSheet, targetPage: "yt_sh_quality", pin: .top)

        pWatch.badge("Dựng App iOS 120Hz Ngay Trên iPhone!", x: pad + 158, y: 244, w: fullW - 12, h: 22, style: .plainText, tone: .onColor)
        pWatch.badge("148N lượt xem · 2 giờ trước · #zerostudio", x: pad + 132, y: 270, w: 260, h: 15, style: .plainText, tone: .muted)

        // Channel Row + Nút Đăng Ký Toggle
        pWatch.frame(.avatarStory, x: pad + 20, y: 312, w: 38, h: 38)
        pWatch.badge("ZERO Studio", x: pad + 96, y: 303, w: 102, h: 18, style: .plainText, tone: .onColor)
        pWatch.badge("1.24Tr người ĐK", x: pad + 104, y: 322, w: 118, h: 14, style: .plainText, tone: .muted)
        pWatch.badge("Đăng ký", x: cw - pad - 48, y: 312, w: 88, h: 32, style: .solidPill, tone: .onColor, tap: .toggleState, altText: "Đã ĐK 🔔", altTone: .neutral, toast: "Đã đăng ký kênh ZERO Studio 🔔")

        // Dải Nút Hành Động Vuốt Ngang (Like · Dislike · Chia sẻ · Tải xuống · Lưu)
        pWatch.badge("👍 18N", x: pad + 46, y: 364, w: 84, h: 32, style: .softPill, tone: .neutral, tap: .toggleState, altText: "👍 18N+1", altTone: .accent, hScroll: "yt_w_acts")
        pWatch.badge("👎", x: pad + 122, y: 364, w: 48, h: 32, style: .softPill, tone: .neutral, tap: .toggleState, altText: "👎 ✓", altTone: .red, hScroll: "yt_w_acts")
        pWatch.badge("Chia sẻ", x: pad + 198, y: 364, w: 88, h: 32, style: .iconPill, tone: .neutral, symbol: "arrowshape.turn.up.right.fill", tap: .showToast, toast: "Đã sao chép link YouTube ✓", hScroll: "yt_w_acts")
        pWatch.badge("Tải xuống", x: pad + 302, y: 364, w: 102, h: 32, style: .iconPill, tone: .neutral, symbol: "arrow.down.circle.fill", tap: .showLoadingThen, targetPage: "yt_you", altText: "Đang tải Video 1080p...", toast: "Đã lưu video Offline ✓", hScroll: "yt_w_acts")
        pWatch.badge("4K HDR", x: pad + 404, y: 364, w: 82, h: 32, style: .outlinePill, tone: .amber, tap: .openSheet, targetPage: "yt_sh_quality", hScroll: "yt_w_acts")

        // Khung Bình Luận Preview -> Mở Bảng Bình Luận
        pWatch.frame(.richRow, x: midX, y: 432, w: fullW, h: 72, radius: 14, tap: .openSheet, targetPage: "yt_sh_comments")
        pWatch.badge("Bình luận · 1.4K", x: pad + 72, y: 414, w: 130, h: 17, style: .plainText, tone: .onColor)
        pWatch.badge("@minh: Giao diện YouTube Dark chuẩn 1-1 thật!", x: pad + 158, y: 444, w: fullW - 28, h: 16, style: .plainText, tone: .muted)

        // Video Tiếp Theo
        pWatch.badge("Video tiếp theo", x: pad + 62, y: 494, w: 120, h: 18, style: .plainText, tone: .neutral)
        pWatch.frame(.videoPlayer, x: midX, y: 604, w: fullW, h: 184, accent: false, radius: 12, tap: .showToast, toast: "Đang chuyển sang video tiếp theo ▶")
        addYTDock(pWatch, active: 0)

        // =====================================================================
        // 3. YOUTUBE SHORTS · 4. KÊNH ĐĂNG KÝ · 5. TÌM KIẾM · 6. BẠN (LIBRARY)
        // =====================================================================
        let pShorts = PageCraft(id: "yt_shorts", name: "YouTube Shorts", builtHeight: ch, topBleed: false, bottomBleed: true)
        let stageH = max(720.0, ch + 180.0)
        pShorts.frame(.tallContainer, x: midX, y: stageH / 2.0 - 40.0, w: cw, h: stageH, radius: 0, border: .none, surface: .sunken)
        pShorts.badge("Shorts", x: pad + 40, y: 28, w: 72, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pShorts.icon("magnifyingglass", x: cw - pad - 18, y: 28, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "yt_search", pin: .top)
        let srX = cw - pad - 24
        pShorts.icon("hand.thumbsup", x: srX, y: ch - 304, size: 28, tone: .onColor, tap: .toggleState, altSymbol: "hand.thumbsup.fill", altTone: .accent, pin: .bottom)
        pShorts.badge("42N", x: srX, y: ch - 280, w: 46, h: 15, style: .plainText, tone: .onColor, pin: .bottom)
        pShorts.icon("hand.thumbsdown", x: srX, y: ch - 242, size: 26, tone: .onColor, tap: .toggleState, altSymbol: "hand.thumbsdown.fill", altTone: .red, pin: .bottom)
        pShorts.icon("bubble.left.fill", x: srX, y: ch - 194, size: 26, tone: .onColor, tap: .openSheet, targetPage: "yt_sh_comments", pin: .bottom)
        pShorts.badge("1.8N", x: srX, y: ch - 170, w: 46, h: 15, style: .plainText, tone: .onColor, pin: .bottom)
        pShorts.icon("arrowshape.turn.up.right.fill", x: srX, y: ch - 132, size: 26, tone: .onColor, tap: .showToast, toast: "Đã chia sẻ Shorts ✓", pin: .bottom)
        pShorts.badge("@ZEROStudio", x: pad + 62, y: ch - 134, w: 118, h: 20, style: .plainText, tone: .onColor, pin: .bottom)
        pShorts.badge("Đăng ký", x: pad + 162, y: ch - 134, w: 78, h: 26, style: .solidPill, tone: .onColor, tap: .toggleState, altText: "Đã ĐK", altTone: .neutral, pin: .bottom)
        pShorts.badge("405 Nhãn Động 60fps trên ZERO STUDIO! 🔥", x: pad + 132, y: ch - 96, w: 256, h: 18, style: .plainText, tone: .onColor, pin: .bottom)
        addYTDock(pShorts, active: 1)

        let pSubs = PageCraft(id: "yt_subs", name: "Kênh Đăng Ký", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSubs.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSubs.badge("Kênh đăng ký", x: pad + 68, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let chs = ["ZERO Studio", "Apple Dev", "Fireship", "MKBHD", "VTV24"]
        for (i, chn) in chs.enumerated() {
            let cx = pad + 32.0 + Double(i) * 74.0
            pSubs.frame(i < 2 ? .avatarStory : .avatarSmall, x: cx, y: 92, w: 48, h: 48, tap: .navigatePage, targetPage: "yt_watch", hScroll: "yt_sub_ch")
            pSubs.badge(chn, x: cx, y: 128, w: 68, h: 14, style: .plainText, tone: .neutral, hScroll: "yt_sub_ch")
        }
        pSubs.frame(.videoPlayer, x: midX, y: 252, w: cw, h: 200, accent: true, radius: 0, tap: .navigatePage, targetPage: "yt_watch")
        pSubs.badge("Review Trọn Bộ 27 App Chuẩn 1-1!", x: pad + 146, y: 374, w: fullW - 24, h: 19, style: .plainText, tone: .onColor)
        addYTDock(pSubs, active: 3)

        let pSrch = PageCraft(id: "yt_search", name: "Tìm Kiếm", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSrch.frame(.searchBar, x: pad + 34 + (fullW - 34) / 2.0, y: 27, w: fullW - 34, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm kiếm trên YouTube...")
        addYTDock(pSrch, active: 0)

        let pYou = PageCraft(id: "yt_you", name: "Bạn · Thư Viện", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pYou.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 18, border: .none, pin: .top)
        pYou.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pYou.badge("Huỳnh Nguyên", x: pad + 132, y: 40, w: 146, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pYou.badge("@zerostudio · Xem kênh >", x: pad + 154, y: 66, w: 186, h: 16, style: .plainText, tone: .muted, pin: .top)
        pYou.frame(.singleRow, x: midX, y: 150, w: fullW, h: 52, radius: 12, tap: .navigatePage, targetPage: "yt_watch")
        pYou.icon("clock.arrow.circlepath", x: pad + 24, y: 150, size: 19, tone: .onColor)
        pYou.badge("Video đã xem (Lịch sử)", x: pad + 132, y: 150, w: 180, h: 18, style: .plainText, tone: .neutral)
        pYou.frame(.singleRow, x: midX, y: 212, w: fullW, h: 52, radius: 12, tap: .showErrorAlert, altText: "Cần YouTube Premium để tải 4K", toast: "Tải video chất lượng 4K HDR yêu cầu gói YouTube Premium. Nâng cấp ngay?")
        pYou.icon("arrow.down.circle.fill", x: pad + 24, y: 212, size: 19, tone: .green)
        pYou.badge("Nội dung tải xuống (2 video)", x: pad + 144, y: 212, w: 206, h: 18, style: .plainText, tone: .neutral)
        addYTDock(pYou, active: 4)

        // 2 BẢNG TRƯỢT
        let shCmt = PageCraft(id: "yt_sh_comments", name: "Bình Luận Video", kind: .sheet, sheetHeight: 350)
        shCmt.badge("Bình luận · 1.4K", x: pad + 78, y: 32, w: 146, h: 20, style: .plainText, tone: .onColor)
        shCmt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shCmt.frame(.singleRow, x: midX, y: 90, w: fullW, h: 54, radius: 12)
        shCmt.badge("@minh: Giao diện YouTube Dark chuẩn 1-1!", x: pad + 148, y: 90, w: fullW - 44, h: 18, style: .plainText, tone: .neutral)
        shCmt.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 12)
        shCmt.badge("@vy: Đúc IPA 1 chạm siêu mượt luôn 🔥", x: pad + 144, y: 154, w: fullW - 44, h: 18, style: .plainText, tone: .neutral)
        let ytCmtInId = shCmt.frame(.inputField, id: "yt_cmt_in", x: pad + (fullW - 84) / 2, y: 284, w: fullW - 84, h: 42, radius: 21, placeholder: "Viết bình luận...")
        shCmt.badge("Gửi", x: cw - pad - 36, y: 284, w: 68, h: 36, style: .solidPill, tone: .red, tap: .triggerShakeError, targetPiece: ytCmtInId, toast: "Nhập nội dung bình luận trước khi gửi!")

        let shQual = PageCraft(id: "yt_sh_quality", name: "Chất Lượng Video", kind: .sheet, sheetHeight: 300)
        shQual.badge("Chất lượng phát", x: pad + 78, y: 32, w: 146, h: 20, style: .plainText, tone: .onColor)
        shQual.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let quals = ["2160p60 4K HDR (Premium)", "1080p60 HD (Khuyên dùng)", "720p Tiết kiệm 4G"]
        for (i, q) in quals.enumerated() {
            let qy = 92.0 + Double(i) * 54.0
            shQual.frame(.singleRow, x: midX, y: qy, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Chất lượng: \(q)")
            shQual.badge(q, x: pad + 132, y: qy, w: 230, h: 17, style: .plainText, tone: .neutral)
            shQual.icon(i == 1 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: qy, size: 19, tone: i == 1 ? .red : .muted, altSymbol: i == 1 ? "circle" : "checkmark.circle.fill", altTone: i == 1 ? .muted : .red, radio: "yt_q_r", isDefault: i == 1)
        }

        return [
            pHome.build(), pWatch.build(), pShorts.build(), pSubs.build(), pSrch.build(), pYou.build(),
            shCmt.build(), shQual.build()
        ]
    }
}
