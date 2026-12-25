import SwiftUI

extension AppTemplateBuilder {
    static func buildFacebookApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addFBDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Bảng tin", "fb_home"),
                ("tv.fill", "Video", "fb_watch"),
                ("bag.fill", "Chợ", "fb_market"),
                ("bell.fill", "Thông báo", "fb_noti"),
                ("person.fill", "Menu", "fb_menu")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 3 && active != 3 {
                    p.badge("7", x: ix + 12, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .red, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "fb_home", name: "Facebook · Feed", contentHeight: 1120, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("facebook", x: pad + 56, y: 27, w: 116, h: 28, style: .plainText, tone: .accent, pin: .top)
        pHome.frame(.circleIcon, x: cw - pad - 96, y: 27, w: 34, h: 34, border: .none, surface: .sunken, tap: .openSheet, targetPage: "fb_sh_post", pin: .top)
        pHome.icon("plus", x: cw - pad - 96, y: 27, size: 17, tone: .neutral, tap: .openSheet, targetPage: "fb_sh_post", pin: .top)
        pHome.frame(.circleIcon, x: cw - pad - 56, y: 27, w: 34, h: 34, border: .none, surface: .sunken, tap: .showToast, toast: "Tìm kiếm bạn bè, nhóm...", pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 56, y: 27, size: 17, tone: .neutral, pin: .top)
        pHome.frame(.circleIcon, x: cw - pad - 16, y: 27, w: 34, h: 34, border: .none, surface: .sunken, tap: .showPushBanner, targetPage: "fb_noti", altText: "Messenger · Minh An vừa nhắn tin", altTone: .accent, toast: "Tối nay đi cafe test app mới không ông?", pin: .top)
        pHome.icon("bubble.right.fill", x: cw - pad - 16, y: 27, size: 17, tone: .neutral, pin: .top)

        pHome.frame(.singleRow, x: midX, y: 88, w: cw, h: 60, radius: 0, border: .none, tap: .openSheet, targetPage: "fb_sh_post")
        pHome.frame(.avatarSmall, x: pad + 20, y: 88, w: 40, h: 40)
        pHome.frame(.pillSingle, x: midX + 2, y: 88, w: fullW - 92, h: 36, border: .thin, surface: .flat, tap: .openSheet, targetPage: "fb_sh_post")
        pHome.badge("Bạn đang nghĩ gì?", x: pad + 114, y: 88, w: 132, h: 18, style: .plainText, tone: .muted)
        pHome.icon("photo.fill", x: cw - pad - 18, y: 88, size: 22, tone: .green, tap: .openSheet, targetPage: "fb_sh_post")

        let stW = 104.0
        let fbStories = ["Tạo tin", "Minh An", "Thảo Vy", "Quốc Bảo", "ZERO Page"]
        for (i, st) in fbStories.enumerated() {
            let sx = pad + stW / 2.0 + Double(i) * (stW + 8.0)
            pHome.frame(.posterCard, x: sx, y: 204, w: stW, h: 152, accent: i == 0, radius: 14, tap: .showToast, toast: i == 0 ? "Tạo tin 24h mới" : "Đang xem Tin của \(st)", hScroll: "fb_stories")
            pHome.frame(i == 0 ? .circleIcon : .avatarStory, x: sx - stW / 2.0 + 24, y: 152, w: 34, h: 34, accent: i == 0, hScroll: "fb_stories")
            if i == 0 {
                pHome.icon("plus", x: sx - stW / 2.0 + 24, y: 152, size: 17, tone: .onColor, hScroll: "fb_stories")
            }
            pHome.badge(st, x: sx, y: 262, w: stW - 10, h: 16, style: .plainText, tone: .onColor, hScroll: "fb_stories")
        }

        pHome.frame(.heroCard, x: midX, y: 484, w: cw, h: 382, radius: 0, border: .none)
        pHome.frame(.avatarStory, x: pad + 20, y: 322, w: 40, h: 40)
        pHome.badge("ZERO Studio Vietnam", x: pad + 128, y: 312, w: 160, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("15 phút · Công khai 🌐", x: pad + 114, y: 332, w: 132, h: 14, style: .plainText, tone: .muted)
        pHome.badge("Vừa dựng xong trọn bộ 55 mẫu app chuẩn 1-1 trên iPhone!", x: pad + 166, y: 368, w: fullW - 6, h: 18, style: .plainText, tone: .neutral)
        pHome.frame(.media16x9, x: midX, y: 484, w: cw, h: 192, radius: 0, border: .none)
        pHome.badge("👍❤️ 2,4K", x: pad + 48, y: 598, w: 92, h: 17, style: .plainText, tone: .muted)
        pHome.badge("142 bình luận · 38 chia sẻ", x: cw - pad - 88, y: 598, w: 174, h: 15, style: .plainText, tone: .muted)
        pHome.frame(.dividerLine, x: midX, y: 618, w: fullW, h: 4)

        let f3 = fullW / 3.0
        pHome.badge("Thích", x: pad + f3 * 0.5, y: 646, w: f3 - 8, h: 32, style: .iconPill, tone: .neutral, symbol: "hand.thumbsup", tap: .toggleState, altText: "Đã thích", altTone: .accent)
        pHome.badge("Bình luận", x: midX, y: 646, w: f3 - 8, h: 32, style: .iconPill, tone: .neutral, symbol: "bubble.left.fill", tap: .openSheet, targetPage: "fb_sh_cmt")
        pHome.badge("Chia sẻ", x: cw - pad - f3 * 0.5, y: 646, w: f3 - 8, h: 32, style: .iconPill, tone: .neutral, symbol: "arrowshape.turn.up.right.fill", tap: .showToast, toast: "Đã chia sẻ bài viết lên Bảng tin ✓")

        pHome.frame(.heroCard, x: midX, y: 856, w: cw, h: 324, radius: 0, border: .none)
        pHome.frame(.avatarSmall, x: pad + 20, y: 722, w: 38, h: 38)
        pHome.badge("Cộng Đồng iOS SwiftUI VN", x: pad + 138, y: 714, w: 184, h: 18, style: .plainText, tone: .neutral)
        pHome.badge("2 giờ · Nhóm công khai", x: pad + 114, y: 734, w: 136, h: 14, style: .plainText, tone: .muted)
        pHome.frame(.videoPlayer, x: midX, y: 868, w: cw, h: 204, accent: true, radius: 0, tap: .navigatePage, targetPage: "fb_watch")
        addFBDock(pHome, active: 0)

        let pWatch = PageCraft(id: "fb_watch", name: "Facebook Video", contentHeight: 760, builtHeight: ch, topBleed: false, bottomBleed: true)
        pWatch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pWatch.badge("Video", x: pad + 38, y: 27, w: 72, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pWatch.frame(.videoPlayer, x: midX, y: 176, w: cw, h: 212, accent: true, radius: 0)
        pWatch.badge("Review 55 mẫu app 1-1 trên ZERO STUDIO", x: pad + 158, y: 304, w: fullW - 12, h: 19, style: .plainText, tone: .neutral)
        pWatch.frame(.videoPlayer, x: midX, y: 446, w: cw, h: 204, accent: false, radius: 0)
        addFBDock(pWatch, active: 1)

        let pMkt = PageCraft(id: "fb_market", name: "Marketplace", contentHeight: 760, builtHeight: ch, topBleed: false, bottomBleed: true)
        pMkt.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pMkt.badge("Marketplace", x: pad + 68, y: 27, w: 132, h: 24, style: .plainText, tone: .neutral, pin: .top)
        let mItems = [("iPhone 16 Pro Max · 28TR", "Hà Nội"), ("MacBook M3 · 24TR", "Cầu Giấy"), ("AirPods Pro 2 · 4.2TR", "Đống Đa"), ("iPad Air M2 · 13.5TR", "Hoàn Kiếm")]
        for (idx, mi) in mItems.enumerated() {
            let r = idx / 2; let c = idx % 2
            let mx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let my = 166.0 + Double(r) * 204.0
            pMkt.frame(.mediaSquare, x: mx, y: my, w: halfW, h: 146, accent: idx == 0, radius: 12, tap: .showToast, toast: "Nhắn tin người bán: \(mi.0)")
            pMkt.badge(mi.0, x: mx, y: my + 88, w: halfW - 4, h: 17, style: .plainText, tone: .neutral)
            pMkt.badge(mi.1, x: mx, y: my + 106, w: halfW - 4, h: 14, style: .plainText, tone: .muted)
        }
        addFBDock(pMkt, active: 2)

        let pNoti = PageCraft(id: "fb_noti", name: "Thông Báo", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pNoti.badge("Thông báo", x: pad + 56, y: 27, w: 108, h: 24, style: .plainText, tone: .neutral, pin: .top)
        let fbNotis = [("Minh An đã nhắc đến bạn trong 1 bình luận", "5 phút trước"), ("Thảo Vy và 48 người khác đã thích bài viết", "24 phút trước"), ("Bạn có lời mời kết bạn mới từ Quốc Bảo", "1 giờ trước")]
        for (i, n) in fbNotis.enumerated() {
            let ny = 96.0 + Double(i) * 78.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 68, radius: 12, tap: .navigatePage, targetPage: "fb_home")
            pNoti.frame(.avatarStory, x: pad + 28, y: ny, w: 46, h: 46)
            pNoti.badge(n.0, x: pad + 174, y: ny - 11, w: fullW - 86, h: 17, style: .plainText, tone: .neutral)
            pNoti.badge(n.1, x: pad + 114, y: ny + 13, w: 126, h: 14, style: .plainText, tone: .accent)
        }
        addFBDock(pNoti, active: 3)

        let pMenu = PageCraft(id: "fb_menu", name: "Menu Facebook", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pMenu.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pMenu.badge("Menu", x: pad + 34, y: 27, w: 68, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pMenu.frame(.singleRow, x: midX, y: 92, w: fullW, h: 60, radius: 14)
        pMenu.frame(.avatarStory, x: pad + 28, y: 92, w: 42, h: 42)
        pMenu.badge("Huỳnh Nguyên · Xem trang cá nhân", x: pad + 162, y: 92, w: 222, h: 18, style: .plainText, tone: .neutral)
        pMenu.badge("Đăng xuất (Test cảnh báo)", x: midX, y: 172, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Bảo vệ tài khoản Facebook", toast: "Tài khoản đang bật bảo mật 2 lớp. Xác nhận đăng xuất khỏi iPhone này?")
        addFBDock(pMenu, active: 4)

        let shPost = PageCraft(id: "fb_sh_post", name: "Tạo Bài Viết", kind: .sheet, sheetHeight: 320)
        shPost.badge("Tạo bài viết", x: midX, y: 32, w: 120, h: 20, style: .plainText, tone: .neutral)
        shPost.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let fbInId = shPost.frame(.inputField, id: "fb_post_in", x: midX, y: 108, w: fullW, h: 68, radius: 14, placeholder: "Bạn đang nghĩ gì?")
        shPost.badge("Trống (Test lỗi)", x: pad + halfW / 2, y: 206, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: fbInId, toast: "Nhập nội dung hoặc chọn ảnh để đăng bài!")
        shPost.badge("Đăng Ngay", x: cw - pad - halfW / 2, y: 206, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "fb_home", altText: "Đang đăng lên Bảng tin...", toast: "Đã đăng bài viết thành công ✓")

        let shCmt = PageCraft(id: "fb_sh_cmt", name: "Bình Luận FB", kind: .sheet, sheetHeight: 280)
        shCmt.badge("Bình luận (142)", x: midX, y: 32, w: 140, h: 20, style: .plainText, tone: .neutral)
        shCmt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shCmt.frame(.singleRow, x: midX, y: 92, w: fullW, h: 52, radius: 14)
        shCmt.badge("Minh An: Đỉnh chóp luôn ông ơi 🔥", x: pad + 136, y: 92, w: fullW - 44, h: 18, style: .plainText, tone: .neutral)
        shCmt.frame(.inputField, x: midX, y: 196, w: fullW, h: 42, radius: 21, placeholder: "Viết bình luận công khai...")

        return [pHome.build(), pWatch.build(), pMkt.build(), pNoti.build(), pMenu.build(), shPost.build(), shCmt.build()]
    }
}
