import SwiftUI

extension AppTemplateBuilder {
    static func buildThreadsXApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addXDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String)] = [
                ("house.fill", "x_home"),
                ("magnifyingglass", "x_explore"),
                ("plus.circle.fill", "x_sh_compose"),
                ("bell.fill", "x_noti"),
                ("person.fill", "x_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                let isSh = it.1.hasPrefix("x_sh")
                p.icon(it.0, x: ix, y: dockY, size: idx == 2 ? 24 : 21, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.1, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "x_home", name: "Threads / X", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("For you", x: midX - 58, y: 27, w: 94, h: 24, style: .plainText, tone: .onColor, altTone: .muted, pin: .top, radio: "x_top_r", isDefault: true)
        pHome.badge("Following", x: midX + 58, y: 27, w: 98, h: 24, style: .plainText, tone: .muted, altTone: .onColor, pin: .top, radio: "x_top_r", isDefault: false)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 19, tone: .cyan, tap: .showPushBanner, targetPage: "x_noti", altText: "X · @appledev vừa Repost bài bạn", altTone: .cyan, toast: "Bài viết về ZERO Studio đang đạt 42.8K lượt hiển thị!", pin: .top)

        let posts: [(String, String, String, String, String, String)] = [
            ("zerostudio", "2m", "Vừa build xong 55 mẫu app chuẩn 1-1 trên iPhone không cần Mac. Mượt 120Hz!", "142", "84", "2.4K"),
            ("swiftui_vn", "18m", "Mẹo tối ưu GitHub Actions: singlefile + -Onone giúp build IPA nhanh gấp đôi 🚀", "48", "31", "890"),
            ("indie_builder", "1h", "Có ai dùng bộ 405 nhãn động 60fps ghép chéo giữa các app chưa? Quá cháy 🔥", "64", "22", "1.2K"),
            ("tech_daily", "3h", "iOS 16+ SwiftUI thuần 0 thư viện ngoài nhẹ và ổn định nhất cho sideload.", "91", "55", "3.1K")
        ]
        for (i, ps) in posts.enumerated() {
            let py = 132.0 + Double(i) * 188.0
            pHome.frame(.avatarStory, x: pad + 20, y: py - 38, w: 40, h: 40, tap: .navigatePage, targetPage: "x_thread")
            pHome.frame(.branchLine, x: pad + 20, y: py + 12, w: 3, h: 54)
            pHome.badge(ps.0, x: pad + 92, y: py - 46, w: 98, h: 18, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "x_thread")
            pHome.icon("checkmark.seal.fill", x: pad + 148, y: py - 46, size: 14, tone: .cyan)
            pHome.badge("· \(ps.1)", x: pad + 178, y: py - 46, w: 42, h: 15, style: .plainText, tone: .muted)
            pHome.badge(ps.2, x: pad + 52 + (fullW - 52) / 2.0, y: py - 10, w: fullW - 56, h: 44, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "x_thread")

            let actY = py + 38.0
            pHome.icon("bubble.left.fill", x: pad + 62, y: actY, size: 16, tone: .muted, tap: .openSheet, targetPage: "x_sh_compose")
            pHome.badge(ps.3, x: pad + 88, y: actY, w: 34, h: 15, style: .plainText, tone: .muted)
            pHome.icon("arrow.2.squarepath", x: pad + 132, y: actY, size: 16, tone: .muted, tap: .toggleState, altTone: .green, toast: "Đã Repost 🔁")
            pHome.badge(ps.4, x: pad + 158, y: actY, w: 34, h: 15, style: .plainText, tone: .muted)
            pHome.icon("heart", x: pad + 202, y: actY, size: 16, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
            pHome.badge(ps.5, x: pad + 230, y: actY, w: 40, h: 15, style: .plainText, tone: .muted)
            pHome.icon("arrowshape.turn.up.right.fill", x: cw - pad - 18, y: actY, size: 15, tone: .muted, tap: .showToast, toast: "Đã sao chép link bài đăng ✓")
            pHome.frame(.dividerLine, x: midX, y: py + 68, w: cw, h: 4)
        }
        addXDock(pHome, active: 0)

        let pThr = PageCraft(id: "x_thread", name: "Chi Tiết Thread", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pThr.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pThr.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pThr.badge("Post", x: midX, y: 27, w: 80, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pThr.frame(.heroCard, x: midX, y: 146, w: fullW, h: 148, radius: 16)
        pThr.badge("@zerostudio · Verified", x: pad + 104, y: 96, w: 176, h: 18, style: .plainText, tone: .cyan)
        pThr.badge("55 App chuẩn 1-1 · 0 lỗi build · 120Hz!", x: midX, y: 138, w: fullW - 28, h: 22, style: .plainText, tone: .onColor)
        pThr.badge("42.8K Views · 2.4K Likes · 84 Reposts", x: pad + 132, y: 184, w: 244, h: 15, style: .plainText, tone: .muted)
        pThr.badge("Trả lời bài viết", x: midX, y: 256, w: fullW, h: 42, style: .solidPill, tone: .onColor, tap: .openSheet, targetPage: "x_sh_compose")
        addXDock(pThr, active: 0)

        let pExp = PageCraft(id: "x_explore", name: "Xu Hướng", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pExp.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pExp.frame(.searchBar, x: midX, y: 27, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Search X / Threads...")
        let trends = [("#ZEROStudio", "14.2K posts · Trending in Vietnam"), ("#SwiftUI2026", "8.6K posts · Technology"), ("#iOSBuilder", "5.1K posts · Programming")]
        for (i, t) in trends.enumerated() {
            let ty = 96.0 + Double(i) * 74.0
            pExp.frame(.richRow, x: midX, y: ty, w: fullW, h: 64, radius: 12, tap: .navigatePage, targetPage: "x_thread")
            pExp.badge(t.0, x: pad + 78, y: ty - 11, w: 136, h: 19, style: .plainText, tone: .onColor)
            pExp.badge(t.1, x: pad + 132, y: ty + 11, w: 240, h: 15, style: .plainText, tone: .muted)
        }
        addXDock(pExp, active: 1)

        let pNoti = PageCraft(id: "x_noti", name: "Hoạt Động", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNoti.badge("Activity", x: pad + 48, y: 27, w: 92, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNoti.frame(.segmentedBar, x: midX, y: 80, w: fullW, h: 36, placeholder: "All|Replies|Mentions")
        pNoti.frame(.richRow, x: midX, y: 148, w: fullW, h: 66, radius: 12, tap: .navigatePage, targetPage: "x_thread")
        pNoti.badge("@appledev đã đăng lại bài viết của bạn", x: pad + 148, y: 148, w: fullW - 36, h: 18, style: .plainText, tone: .onColor)
        addXDock(pNoti, active: 3)

        let pProf = PageCraft(id: "x_profile", name: "Hồ Sơ X", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pProf.badge("@zerostudio", x: pad + 62, y: 27, w: 118, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.frame(.avatarLarge, x: cw - pad - 38, y: 102, w: 68, h: 68)
        pProf.badge("ZERO Studio", x: pad + 68, y: 86, w: 132, h: 24, style: .plainText, tone: .onColor)
        pProf.badge("24.8K Followers · iOS Builder", x: pad + 106, y: 116, w: 204, h: 16, style: .plainText, tone: .muted)
        pProf.badge("X Premium Blue", x: midX, y: 176, w: fullW, h: 42, style: .outlinePill, tone: .cyan, tap: .showErrorAlert, altText: "Giới hạn 280 ký tự bản Thường", toast: "Nâng cấp X Premium để đăng bài dài 25.000 ký tự và bật tích xanh chính chủ!")
        addXDock(pProf, active: 4)

        let shComp = PageCraft(id: "x_sh_compose", name: "Soạn Thread Mới", kind: .sheet, sheetHeight: 300)
        shComp.badge("New Thread", x: midX, y: 32, w: 120, h: 20, style: .plainText, tone: .onColor)
        shComp.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let xInId = shComp.frame(.inputField, id: "x_comp_in", x: midX, y: 102, w: fullW, h: 64, radius: 14, placeholder: "What's happening? (Tối đa 280 ký tự)")
        shComp.badge("Test Trống", x: pad + halfW / 2, y: 200, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: xInId, toast: "Nhập nội dung trước khi đăng Thread!")
        shComp.badge("Post", x: cw - pad - halfW / 2, y: 200, w: halfW, h: 42, style: .solidPill, tone: .onColor, tap: .showLoadingThen, targetPage: "x_home", altText: "Publishing Thread...", toast: "Posted to timeline ✓")

        let shOpt = PageCraft(id: "x_sh_opt", name: "Tùy Chọn", kind: .sheet, sheetHeight: 220)
        shOpt.badge("Tùy chọn bài viết", x: midX, y: 32, w: 148, h: 20, style: .plainText, tone: .onColor)
        shOpt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shOpt.badge("Sao chép liên kết", x: midX, y: 112, w: fullW, h: 42, style: .softPill, tone: .onColor, tap: .goBack, toast: "Đã sao chép link ✓")

        return [pHome.build(), pThr.build(), pExp.build(), pNoti.build(), pProf.build(), shComp.build(), shOpt.build()]
    }
}
