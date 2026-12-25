import SwiftUI

extension AppTemplateBuilder {
    static func buildInstagramApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addIGDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String)] = [
                ("house.fill", "ig_home"),
                ("magnifyingglass", "ig_explore"),
                ("plus.circle.fill", "ig_sh_post"),
                ("play.rectangle.fill", "ig_reels"),
                ("person.fill", "ig_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                let isSh = it.1.hasPrefix("ig_sh")
                p.icon(it.0, x: ix, y: dockY, size: idx == 2 ? 24 : 21, tone: active == idx ? .neutral : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.1, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "ig_home", name: "Instagram · Feed", contentHeight: 1120, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("Instagram", x: pad + 56, y: 27, w: 112, h: 26, style: .plainText, tone: .neutral, pin: .top)
        pHome.icon("heart", x: cw - pad - 54, y: 27, size: 22, tone: .neutral, tap: .showPushBanner, targetPage: "ig_home", altText: "Instagram · @linh.ui đã thích ảnh ❤️", altTone: .red, toast: "Bài viết của bạn vừa đạt 1,284 lượt thích!", pin: .top)
        pHome.icon("paperplane.fill", x: cw - pad - 18, y: 27, size: 21, tone: .neutral, tap: .navigatePage, targetPage: "ig_dm", pin: .top)
        pHome.badge("4", x: cw - pad - 8, y: 17, w: 16, h: 16, style: .counterDot, tone: .red, pin: .top)

        let stories = ["Tin của bạn", "minh.an", "thao.vy", "zero.ui", "nam.dev", "linh.art"]
        for (i, st) in stories.enumerated() {
            let sx = pad + 34.0 + Double(i) * 76.0
            pHome.frame(i == 0 ? .avatarSmall : .avatarStory, x: sx, y: 92, w: 58, h: 58, tap: .showToast, toast: "Đang xem Story của @\(st)", hScroll: "ig_stories")
            pHome.badge(st, x: sx, y: 132, w: 70, h: 15, style: .plainText, tone: i == 0 ? .muted : .neutral, hScroll: "ig_stories")
        }
        pHome.frame(.dividerLine, x: midX, y: 150, w: cw, h: 4)

        pHome.frame(.avatarStory, x: pad + 18, y: 178, w: 34, h: 34, tap: .navigatePage, targetPage: "ig_profile")
        pHome.badge("zero.studio", x: pad + 84, y: 172, w: 92, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "ig_profile")
        pHome.badge("Hà Nội, Việt Nam", x: pad + 92, y: 189, w: 108, h: 14, style: .plainText, tone: .muted)
        pHome.icon("ellipsis", x: cw - pad - 14, y: 178, size: 17, tone: .neutral, tap: .openSheet, targetPage: "ig_sh_cmt")

        pHome.frame(.mediaSquare, x: midX, y: 376, w: cw, h: 346, accent: true, radius: 0, tap: .toggleState, toast: "Đã thả tim đôi chạm ❤️")
        pHome.badge("1 / 4", x: cw - pad - 24, y: 224, w: 46, h: 20, style: .solidPill, tone: .neutral)

        pHome.icon("heart", x: pad + 16, y: 572, size: 24, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thích bài viết ❤️")
        pHome.icon("bubble.left.fill", x: pad + 54, y: 572, size: 22, tone: .neutral, tap: .openSheet, targetPage: "ig_sh_cmt")
        pHome.icon("paperplane.fill", x: pad + 92, y: 572, size: 21, tone: .neutral, tap: .navigatePage, targetPage: "ig_dm")
        pHome.frame(.pagerDots, x: midX, y: 572, w: 56, h: 10, accent: false)
        pHome.icon("bookmark", x: cw - pad - 16, y: 572, size: 22, tone: .neutral, tap: .toggleState, altSymbol: "bookmark.fill", altTone: .neutral, toast: "Đã lưu vào Bộ sưu tập ✓")

        pHome.badge("12.480 lượt thích", x: pad + 64, y: 602, w: 128, h: 18, style: .plainText, tone: .neutral)
        pHome.badge("zero.studio  Ra mắt 55 app chuẩn 1-1 trên iOS ✨", x: pad + 158, y: 626, w: fullW - 6, h: 17, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả 248 bình luận", x: pad + 88, y: 648, w: 174, h: 15, style: .plainText, tone: .muted, tap: .openSheet, targetPage: "ig_sh_cmt")

        pHome.frame(.dividerLine, x: midX, y: 672, w: cw, h: 4)
        pHome.frame(.avatarStory, x: pad + 18, y: 700, w: 34, h: 34)
        pHome.badge("thao.vy", x: pad + 72, y: 700, w: 72, h: 18, style: .plainText, tone: .neutral)
        pHome.frame(.mediaSquare, x: midX, y: 888, w: cw, h: 332, accent: false, radius: 0, tap: .navigatePage, targetPage: "ig_reels")
        addIGDock(pHome, active: 0)

        let pExp = PageCraft(id: "ig_explore", name: "Khám Phá", contentHeight: 780, builtHeight: ch, topBleed: false, bottomBleed: true)
        pExp.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pExp.frame(.searchBar, x: midX, y: 27, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm kiếm ảnh, Reels, địa điểm...")
        let g3 = (cw - 4.0) / 3.0
        for idx in 0..<9 {
            let r = idx / 3; let c = idx % 3
            let gx = Double(c) * (g3 + 2.0) + g3 / 2.0
            let gy = 122.0 + Double(r) * (g3 + 2.0)
            pExp.frame(.mediaSquare, x: gx, y: gy, w: g3, h: g3, accent: idx % 4 == 0, radius: 0, tap: .navigatePage, targetPage: "ig_reels")
        }
        addIGDock(pExp, active: 1)

        let pReels = PageCraft(id: "ig_reels", name: "Reels", builtHeight: ch, topBleed: false, bottomBleed: true)
        let stH = max(720.0, ch + 180.0)
        pReels.frame(.tallContainer, x: midX, y: stH / 2.0 - 40.0, w: cw, h: stH, radius: 0, border: .none, surface: .sunken)
        pReels.badge("Reels", x: pad + 36, y: 28, w: 68, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pReels.icon("camera.fill", x: cw - pad - 18, y: 28, size: 21, tone: .onColor, tap: .openSheet, targetPage: "ig_sh_post", pin: .top)
        let rX = cw - pad - 24
        pReels.icon("heart", x: rX, y: ch - 252, size: 28, tone: .onColor, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .bottom)
        pReels.badge("48.2K", x: rX, y: ch - 228, w: 50, h: 15, style: .plainText, tone: .onColor, pin: .bottom)
        pReels.icon("bubble.left.fill", x: rX, y: ch - 184, size: 26, tone: .onColor, tap: .openSheet, targetPage: "ig_sh_cmt", pin: .bottom)
        pReels.icon("paperplane.fill", x: rX, y: ch - 134, size: 24, tone: .onColor, tap: .navigatePage, targetPage: "ig_dm", pin: .bottom)
        pReels.badge("@zero.studio", x: pad + 62, y: ch - 126, w: 118, h: 20, style: .plainText, tone: .onColor, pin: .bottom)
        pReels.badge("Theo dõi", x: pad + 162, y: ch - 126, w: 76, h: 26, style: .outlinePill, tone: .onColor, tap: .toggleState, altText: "Đang TD", altTone: .green, pin: .bottom)
        addIGDock(pReels, active: 3)

        let pDm = PageCraft(id: "ig_dm", name: "Tin Nhắn DM", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pDm.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pDm.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pDm.badge("zero.studio", x: midX, y: 27, w: 120, h: 22, style: .plainText, tone: .neutral, pin: .top)
        let dms = [("minh.an", "Đã gửi 1 Reels · 2p"), ("thao.vy", "Ảnh nét căng luôn! · 15p"), ("linh.art", "Đã thả tim tin nhắn · 1g")]
        for (i, d) in dms.enumerated() {
            let dy = 96.0 + Double(i) * 74.0
            pDm.frame(.richRow, x: midX, y: dy, w: fullW, h: 64, radius: 14, tap: .showToast, toast: "Đang mở chat với @\(d.0)")
            pDm.frame(.avatarStory, x: pad + 28, y: dy, w: 46, h: 46)
            pDm.badge(d.0, x: pad + 114, y: dy - 11, w: 120, h: 18, style: .plainText, tone: .neutral)
            pDm.badge(d.1, x: pad + 146, y: dy + 11, w: 184, h: 15, style: .plainText, tone: .muted)
            pDm.icon("camera.fill", x: cw - pad - 20, y: dy, size: 19, tone: .muted)
        }
        addIGDock(pDm, active: 0)

        let pProf = PageCraft(id: "ig_profile", name: "Trang Cá Nhân", contentHeight: 820, builtHeight: ch, topBleed: false, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pProf.badge("zero.studio ▾", x: pad + 72, y: 27, w: 138, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pProf.icon("plus.circle.fill", x: cw - pad - 18, y: 27, size: 21, tone: .neutral, tap: .openSheet, targetPage: "ig_sh_post", pin: .top)

        pProf.frame(.avatarLarge, x: pad + 44, y: 106, w: 76, h: 76)
        pProf.badge("142", x: pad + 132, y: 94, w: 54, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("Bài viết", x: pad + 132, y: 116, w: 58, h: 14, style: .plainText, tone: .muted)
        pProf.badge("84.2K", x: pad + 210, y: 94, w: 68, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("Follower", x: pad + 210, y: 116, w: 66, h: 14, style: .plainText, tone: .muted)
        pProf.badge("128", x: cw - pad - 34, y: 94, w: 54, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("Đang TD", x: cw - pad - 34, y: 116, w: 62, h: 14, style: .plainText, tone: .muted)

        pProf.badge("Chỉnh sửa trang cá nhân", x: pad + halfW / 2, y: 176, w: halfW, h: 34, style: .softPill, tone: .neutral, tap: .showErrorAlert, altText: "Xác minh Meta Verified", toast: "Bật tích xanh Instagram cần xác thực giấy tờ tùy thân và thanh toán định kỳ!")
        pProf.badge("Chia sẻ trang", x: cw - pad - halfW / 2, y: 176, w: halfW, h: 34, style: .softPill, tone: .neutral, tap: .showToast, toast: "Đã sao chép link instagram.com/zero.studio ✓")
        pProf.frame(.segmentedBar, x: midX, y: 224, w: fullW, h: 36, placeholder: "Lưới Ảnh|Reels|Gắn thẻ")
        for idx in 0..<6 {
            let r = idx / 3; let c = idx % 3
            let gx = Double(c) * (g3 + 2.0) + g3 / 2.0
            let gy = 314.0 + Double(r) * (g3 + 2.0)
            pProf.frame(.mediaSquare, x: gx, y: gy, w: g3, h: g3, accent: idx == 0, radius: 0, tap: .navigatePage, targetPage: "ig_home")
        }
        addIGDock(pProf, active: 4)

        let shCmt = PageCraft(id: "ig_sh_cmt", name: "Bình Luận Ảnh", kind: .sheet, sheetHeight: 330)
        shCmt.badge("Bình luận (248)", x: midX, y: 32, w: 140, h: 20, style: .plainText, tone: .neutral)
        shCmt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shCmt.frame(.singleRow, x: midX, y: 88, w: fullW, h: 52, radius: 12)
        shCmt.badge("linh.ui: Màu sắc sạch đẹp như app gốc!", x: pad + 148, y: 88, w: fullW - 44, h: 17, style: .plainText, tone: .neutral)
        let igCmtId = shCmt.frame(.inputField, id: "ig_cmt_in", x: pad + (fullW - 80) / 2, y: 262, w: fullW - 80, h: 40, radius: 20, placeholder: "Bình luận với vai trò zero.studio...")
        shCmt.badge("Đăng", x: cw - pad - 34, y: 262, w: 64, h: 34, style: .solidPill, tone: .accent, tap: .triggerShakeError, targetPiece: igCmtId, toast: "Nhập nội dung bình luận trước khi đăng!")

        let shPost = PageCraft(id: "ig_sh_post", name: "Đăng Bài Mới", kind: .sheet, sheetHeight: 280)
        shPost.badge("Tạo nội dung mới", x: midX, y: 32, w: 152, h: 20, style: .plainText, tone: .neutral)
        shPost.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shPost.badge("Đăng Ảnh / Bài viết", x: midX, y: 98, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ig_home", altText: "Đang tải ảnh lên Instagram...", toast: "Đã đăng bài viết mới ✓")
        shPost.badge("Quay Thước phim Reels", x: midX, y: 154, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "ig_reels")
        shPost.badge("Thêm Tin Story 24h", x: midX, y: 210, w: fullW, h: 40, style: .softPill, tone: .neutral, tap: .goBack, toast: "Đã mở camera Story ✓")

        return [pHome.build(), pExp.build(), pReels.build(), pDm.build(), pProf.build(), shCmt.build(), shPost.build()]
    }
}
