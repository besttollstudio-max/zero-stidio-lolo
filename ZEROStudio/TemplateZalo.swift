import SwiftUI

extension AppTemplateBuilder {
    static func buildZaloApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addZaloDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("bubble.right.fill", "Tin nhắn", "zl_chats"),
                ("person.2.fill", "Danh bạ", "zl_contacts"),
                ("square.grid.2x2.fill", "Khám phá", "zl_discover"),
                ("clock.arrow.circlepath", "Nhật ký", "zl_timeline"),
                ("person.fill", "Cá nhân", "zl_me")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 0 && active != 0 {
                    p.badge("5", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .red, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pChats = PageCraft(id: "zl_chats", name: "Zalo · Tin Nhắn", contentHeight: 900, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pChats.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChats.frame(.searchBar, x: pad + (fullW - 76) / 2.0, y: 27, w: fullW - 76, h: 34, border: .none, surface: .flat, pin: .top, placeholder: "Tìm kiếm bạn bè, tin nhắn...")
        pChats.icon("qrcode.viewfinder", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Quét mã QR kết bạn / đăng nhập Zalo PC", pin: .top)
        pChats.icon("plus", x: cw - pad - 16, y: 27, size: 22, tone: .onColor, tap: .openSheet, targetPage: "zl_sh_plus", pin: .top)

        pChats.frame(.segmentedBar, x: midX, y: 78, w: fullW, h: 36, placeholder: "Ưu tiên|Khác (3)")

        let zlList: [(String, String, String, String, String, StudioSemanticTone)] = [
            ("icloud.fill", "Cloud của tôi", "ZERO_STUDIO_v2.19.zip · 480 KB", "17:45", "", .accent),
            ("person.3.fill", "Nhóm Gia Đình ❤️", "Mẹ: Cuối tuần về ăn cơm nha con", "17:10", "3", .green),
            ("person.fill", "Minh An", "Gửi mình file IPA mới đúc với!", "16:40", "2", .cyan),
            ("checkmark.seal.fill", "ZaloPay Official (OA)", "Hoàn tiền 25.000đ khi quét VietQR", "14:20", "", .accent),
            ("person.fill", "Thảo Vy", "[Hình ảnh] Giao diện Zalo đẹp quá!", "Hôm qua", "", .amber),
            ("person.3.fill", "Team Dev iOS VN", "Ai lên Xcode 16.2 chưa anh em?", "24/12", "", .purple)
        ]
        for (i, c) in zlList.enumerated() {
            let cy = 142.0 + Double(i) * 78.0
            pChats.frame(.richRow, x: midX, y: cy, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "zl_room")
            pChats.frame(.circleIcon, x: pad + 28, y: cy, w: 46, h: 46, accent: i == 0, border: .none, surface: .sunken)
            pChats.icon(c.0, x: pad + 28, y: cy, size: 21, tone: i == 0 ? .onColor : c.5)
            pChats.badge(c.1, x: pad + 142, y: cy - 12, w: 164, h: 19, style: .plainText, tone: .neutral)
            pChats.badge(c.2, x: pad + 160, y: cy + 12, w: 200, h: 15, style: .plainText, tone: .muted)
            pChats.badge(c.3, x: cw - pad - 34, y: cy - 13, w: 56, h: 14, style: .plainText, tone: .muted)
            if !c.4.isEmpty {
                pChats.badge(c.4, x: cw - pad - 24, y: cy + 12, w: 20, h: 18, style: .counterDot, tone: .red)
            }
        }
        addZaloDock(pChats, active: 0)

        let pRoom = PageCraft(id: "zl_room", name: "Phòng Chat Zalo", builtHeight: ch, topBleed: true, bottomBleed: true)
        pRoom.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRoom.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pRoom.badge("Minh An", x: pad + 82, y: 19, w: 112, h: 19, style: .plainText, tone: .onColor, pin: .top)
        pRoom.badge("Truy cập 2 phút trước", x: pad + 106, y: 38, w: 158, h: 14, style: .plainText, tone: .onColor, pin: .top)
        pRoom.icon("phone.fill", x: cw - pad - 54, y: 27, size: 19, tone: .onColor, tap: .showToast, toast: "Đang gọi thoại Zalo...", pin: .top)
        pRoom.icon("video.fill", x: cw - pad - 18, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Đang gọi Video Call Zalo...", pin: .top)

        pRoom.frame(.chatBubble, x: pad + 120, y: 112, w: 236, h: 58, accent: false, radius: 14)
        pRoom.badge("Gửi mình file IPA v2.19 mới đúc với!", x: pad + 120, y: 112, w: 214, h: 18, style: .plainText, tone: .neutral)
        pRoom.frame(.chatBubble, x: cw - pad - 120, y: 194, w: 236, h: 64, accent: true, radius: 14)
        pRoom.badge("Đang gửi qua Cloud của tôi nè 🚀", x: cw - pad - 120, y: 188, w: 214, h: 18, style: .plainText, tone: .onColor)
        pRoom.badge("Đã xem · 17:44", x: cw - pad - 56, y: 212, w: 94, h: 14, style: .plainText, tone: .onColor)

        pRoom.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pRoom.icon("face.smiling.fill", x: pad + 18, y: ch - 30, size: 22, tone: .amber, tap: .showToast, toast: "Mở kho Sticker Zalo 😄", pin: .bottom)
        let zlMsgId = pRoom.frame(.inputField, id: "zl_msg_in", x: midX - 6, y: ch - 30, w: fullW - 96, h: 38, radius: 19, pin: .bottom, placeholder: "Tin nhắn...")
        pRoom.icon("paperplane.fill", x: cw - pad - 18, y: ch - 30, size: 21, tone: .accent, tap: .triggerShakeError, targetPiece: zlMsgId, toast: "Nhập nội dung tin nhắn trước khi gửi!", pin: .bottom)

        let pDisc = PageCraft(id: "zl_discover", name: "Khám Phá Zalo", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDisc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDisc.badge("Khám phá", x: pad + 56, y: 27, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let minis = [("ZaloPay", "Ví thanh toán", StudioSemanticTone.accent), ("Zalo Video", "Giải trí ngắn", .red), ("Mini Apps", "Đặt đồ, vé xe", .green), ("Tìm Quanh Đây", "Kết bạn mới", .cyan)]
        for (idx, m) in minis.enumerated() {
            let r = idx / 2; let c = idx % 2
            let mx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let my = 122.0 + Double(r) * 102.0
            pDisc.frame(.bentoSquare, x: mx, y: my, w: halfW, h: 90, radius: 14, tap: .showLoadingThen, targetPage: "zl_chats", altText: "Đang mở Mini App \(m.0)...", toast: "Đã tải xong \(m.0) ✓")
            pDisc.badge(m.0, x: mx, y: my - 10, w: halfW - 14, h: 20, style: .plainText, tone: m.2)
            pDisc.badge(m.1, x: mx, y: my + 16, w: halfW - 14, h: 15, style: .plainText, tone: .muted)
        }
        addZaloDock(pDisc, active: 2)

        let pTime = PageCraft(id: "zl_timeline", name: "Nhật Ký Zalo", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTime.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTime.badge("Nhật ký", x: pad + 48, y: 27, w: 92, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pTime.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "zl_timeline", altText: "Zalo · Thảo Vy vừa bình luận Nhật ký", altTone: .accent, toast: "Thảo Vy: Bộ giao diện Zalo Sáng chuẩn 1-1 quá!", pin: .top)
        pTime.frame(.heroCard, x: midX, y: 234, w: fullW, h: 292, radius: 16)
        pTime.badge("Thảo Vy · 20 phút trước", x: pad + 106, y: 112, w: 184, h: 18, style: .plainText, tone: .neutral)
        pTime.frame(.media16x9, x: midX, y: 224, w: fullW - 24, h: 168, radius: 12)
        pTime.badge("Thích (48)", x: pad + 64, y: 344, w: 96, h: 28, style: .iconPill, tone: .red, symbol: "heart.fill", tap: .toggleState, altText: "Đã thích (49)", altTone: .red)
        pTime.badge("Bình luận (12)", x: pad + 184, y: 344, w: 116, h: 28, style: .iconPill, tone: .neutral, symbol: "bubble.left.fill", tap: .openSheet, targetPage: "zl_sh_cloud")
        addZaloDock(pTime, active: 3)

        let pCon = PageCraft(id: "zl_contacts", name: "Danh Bạ Zalo", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCon.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCon.badge("Danh bạ", x: pad + 52, y: 27, w: 98, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pCon.frame(.segmentedBar, x: midX, y: 80, w: fullW, h: 36, placeholder: "Bạn bè|Nhóm|OA")
        pCon.frame(.singleRow, x: midX, y: 142, w: fullW, h: 52, radius: 12, tap: .navigatePage, targetPage: "zl_room")
        pCon.badge("Minh An · Đang hoạt động", x: pad + 124, y: 142, w: 204, h: 18, style: .plainText, tone: .neutral)
        addZaloDock(pCon, active: 1)

        let pMe = PageCraft(id: "zl_me", name: "Cá Nhân Zalo", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pMe.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pMe.badge("Cá nhân", x: pad + 48, y: 27, w: 94, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMe.frame(.singleRow, x: midX, y: 96, w: fullW, h: 64, radius: 14, tap: .openSheet, targetPage: "zl_sh_cloud")
        pMe.icon("icloud.fill", x: pad + 26, y: 96, size: 22, tone: .accent)
        pMe.badge("zCloud · Dung lượng 100 GB", x: pad + 152, y: 96, w: 214, h: 18, style: .plainText, tone: .neutral)
        pMe.badge("Sao lưu tin nhắn (Test lỗi đầy)", x: midX, y: 176, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Dung lượng Cloud miễn phí đã đầy", toast: "Cloud của tôi đã dùng 500/500 MB. Nâng cấp zCloud để lưu ảnh gốc HD!")
        addZaloDock(pMe, active: 4)

        let shPlus = PageCraft(id: "zl_sh_plus", name: "Tiện Ích Nhanh", kind: .sheet, sheetHeight: 270)
        shPlus.badge("Tạo nhanh trên Zalo", x: pad + 88, y: 32, w: 166, h: 20, style: .plainText, tone: .neutral)
        shPlus.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shPlus.badge("Thêm bạn mới bằng SĐT / QR", x: midX, y: 96, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã mở tìm kiếm SĐT Zalo ✓")
        shPlus.badge("Tạo nhóm chat mới", x: midX, y: 152, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "zl_room")
        shPlus.badge("Mở Cloud của tôi", x: midX, y: 208, w: fullW, h: 40, style: .softPill, tone: .cyan, tap: .openSheet, targetPage: "zl_sh_cloud")

        let shCloud = PageCraft(id: "zl_sh_cloud", name: "Cloud Của Tôi", kind: .sheet, sheetHeight: 250)
        shCloud.badge("Cloud của tôi · zCloud", x: pad + 98, y: 32, w: 184, h: 20, style: .plainText, tone: .accent)
        shCloud.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shCloud.badge("ZERO_STUDIO_v2.19_ready.zip (480 KB)", x: midX, y: 102, w: fullW, h: 42, style: .softPill, tone: .accent, tap: .goBack, toast: "Đã tải file từ Cloud của tôi ✓")
        shCloud.badge("Đóng", x: midX, y: 166, w: fullW, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pChats.build(), pRoom.build(), pDisc.build(), pTime.build(), pCon.build(), pMe.build(), shPlus.build(), shCloud.build()]
    }
}
