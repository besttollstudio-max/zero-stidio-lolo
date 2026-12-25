import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // P. TELEGRAM ĐÊM iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (STORIES · FOLDERS · BUBBLES · CHANNEL!)
    // =========================================================================
    static func buildTelegramApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addTeleDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("person.2.fill", "Danh bạ", "tg_contacts"),
                ("phone.fill", "Cuộc gọi", "tg_call"),
                ("bubble.right.fill", "Đoạn chat", "tg_chats"),
                ("gearshape.fill", "Cài đặt", "tg_settings")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 2 && active != 2 {
                    p.badge("14", x: ix + 14, y: dockY - 14, w: 20, h: 16, style: .counterDot, tone: .accent, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // =====================================================================
        // 1. DANH SÁCH ĐOẠN CHAT (STORIES TRÒN + FOLDERS VUỐT NGANG + PINNED CHATS!)
        // =====================================================================
        let pChats = PageCraft(
            id: "tg_chats", name: "Telegram · Chats",
            contentHeight: 920, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pChats.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pChats.badge("Sửa", x: pad + 20, y: 22, w: 42, h: 20, style: .plainText, tone: .accent, tap: .showToast, toast: "Chọn đoạn chat để ghim hoặc lưu trữ", pin: .top)
        pChats.badge("Đoạn chat", x: midX, y: 22, w: 112, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pChats.icon("square.and.pencil", x: cw - pad - 18, y: 22, size: 19, tone: .accent, tap: .openSheet, targetPage: "tg_sh_new", pin: .top)
        pChats.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm kiếm tin nhắn, kênh, @username...")

        // Dải Stories Telegram Vuốt Ngang
        let stories = ["Tin của tôi", "ZERO Core", "Minh An", "Thảo Vy", "Dev Team", "VIP News"]
        for (i, st) in stories.enumerated() {
            let sx = pad + 32.0 + Double(i) * 70.0
            pChats.frame(i == 0 ? .avatarSmall : .avatarStory, x: sx, y: 120, w: 48, h: 48, tap: .showPushBanner, targetPage: "tg_room", altText: "Telegram · Story mới từ \(st)", altTone: .accent, toast: "Chạm để trả lời nhanh trong phòng chat", hScroll: "tg_stories")
            pChats.badge(st, x: sx, y: 156, w: 66, h: 15, style: .plainText, tone: i == 0 ? .muted : .neutral, hScroll: "tg_stories")
        }

        // Dải Chat Folders Chuẩn Telegram
        let folders = ["Tất cả", "Chưa đọc (14)", "Nhóm", "Kênh", "Bot AI"]
        for (i, fl) in folders.enumerated() {
            pChats.badge(fl, x: pad + 54.0 + Double(i) * 108.0, y: 192, w: 100, h: 26, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tg_folders", radio: "tg_folder_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let chats: [(String, String, String, String, Bool, String)] = [
            ("ZERO STUDIO Channel", "🚀 Ra mắt bản v2.17 với 6 app MXH 1-1!", "17:42", "8", true, "tg_channel"),
            ("Nhóm Admin Core", "Minh An: Đã bật WAF chống DDoS ✓", "17:30", "5", true, "tg_room"),
            ("ZERO Deploy Bot", "✓ Build ZEROStudio.ipa thành công (1m 36s)", "16:55", "1", false, "tg_room"),
            ("Thảo Vy", "Gửi mình file .txt xuất từ Deploy nha!", "15:18", "", false, "tg_room"),
            ("Tin Nhắn Đã Lưu", "project.yml · backup_v2.17.zip", "Hôm qua", "", false, "tg_room"),
            ("Cộng Đồng iOS VN", "Ai test xong VNPay 1-1 chưa?", "24/12", "", false, "tg_room")
        ]
        for (i, chItem) in chats.enumerated() {
            let cy = 252.0 + Double(i) * 80.0
            pChats.frame(.richRow, x: midX, y: cy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: chItem.5)
            pChats.frame(i < 2 ? .avatarStory : .avatarSmall, x: pad + 30, y: cy, w: 46, h: 46)
            pChats.badge(chItem.0, x: pad + 148, y: cy - 13, w: 174, h: 19, style: .plainText, tone: .neutral)
            pChats.badge(chItem.1, x: pad + 162, y: cy + 12, w: 204, h: 15, style: .plainText, tone: .muted)
            pChats.badge(chItem.2, x: cw - pad - 34, y: cy - 14, w: 56, h: 14, style: .plainText, tone: .muted)
            if !chItem.3.isEmpty {
                pChats.badge(chItem.3, x: cw - pad - 24, y: cy + 12, w: 24, h: 20, style: .counterDot, tone: .accent)
            } else if chItem.4 {
                pChats.icon("pin.fill", x: cw - pad - 22, y: cy + 12, size: 13, tone: .muted)
            }
        }
        addTeleDock(pChats, active: 2)

        // =====================================================================
        // 2. PHÒNG CHAT TELEGRAM (BONG BÓNG TIN NHẮN THẬT + ĐÍNH KÈM + SHAKE LỖI!)
        // =====================================================================
        let pRoom = PageCraft(id: "tg_room", name: "Phòng Chat", builtHeight: ch, topBleed: true, bottomBleed: true)
        pRoom.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRoom.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .accent, tap: .goBack, pin: .top)
        pRoom.badge("Nhóm Admin Core", x: midX - 8, y: 19, w: 158, h: 19, style: .plainText, tone: .onColor, pin: .top)
        pRoom.badge("128 thành viên · 24 online", x: midX - 8, y: 38, w: 176, h: 14, style: .plainText, tone: .accent, pin: .top)
        pRoom.icon("phone.fill", x: cw - pad - 18, y: 27, size: 19, tone: .accent, tap: .navigatePage, targetPage: "tg_call", pin: .top)

        // Pinned Message Bar
        pRoom.frame(.singleRow, x: midX, y: 74, w: fullW, h: 36, radius: 10, tap: .navigatePage, targetPage: "tg_channel")
        pRoom.icon("pin.fill", x: pad + 20, y: 74, size: 13, tone: .accent)
        pRoom.badge("Ghim: Đã cập nhật gói ZERO_STUDIO v2.17", x: pad + 158, y: 74, w: 248, h: 16, style: .plainText, tone: .neutral)

        // Incoming & Outgoing Chat Bubbles (.chatBubble!)
        pRoom.frame(.chatBubble, x: pad + 122, y: 142, w: 244, h: 66, accent: false, radius: 16)
        pRoom.badge("Minh An", x: pad + 42, y: 122, w: 72, h: 15, style: .plainText, tone: .cyan)
        pRoom.badge("Bản v2.17 đúc IPA mất có 1p30s!", x: pad + 118, y: 146, w: 222, h: 18, style: .plainText, tone: .neutral)
        pRoom.badge("🔥 12   ❤️ 8", x: pad + 56, y: 186, w: 96, h: 22, style: .softPill, tone: .accent, tap: .toggleState, altText: "🔥 13   ❤️ 8", altTone: .amber)

        pRoom.frame(.chatBubble, x: cw - pad - 118, y: 248, w: 236, h: 62, accent: true, radius: 16)
        pRoom.badge("Quá mượt! Đang test Telegram 1-1 🚀", x: cw - pad - 118, y: 242, w: 214, h: 18, style: .plainText, tone: .onColor)
        pRoom.badge("17:41 ✓✓", x: cw - pad - 44, y: 264, w: 68, h: 14, style: .plainText, tone: .accent)

        pRoom.frame(.chatBubble, x: pad + 126, y: 334, w: 252, h: 66, accent: false, radius: 16)
        pRoom.badge("ZERO Deploy Bot", x: pad + 64, y: 314, w: 118, h: 15, style: .plainText, tone: .green)
        pRoom.badge("Artifact ZEROStudio.ipa sẵn sàng tải ✓", x: pad + 126, y: 340, w: 232, h: 18, style: .plainText, tone: .green)

        // Bottom Compose Bar
        pRoom.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pRoom.icon("paperclip", x: pad + 16, y: ch - 30, size: 20, tone: .muted, tap: .openSheet, targetPage: "tg_sh_attach", pin: .bottom)
        let tgMsgInId = pRoom.frame(.inputField, id: "tg_msg_in", x: midX - 4, y: ch - 30, w: fullW - 88, h: 38, radius: 19, pin: .bottom, placeholder: "Nhắn tin...")
        pRoom.icon("paperplane.fill", x: cw - pad - 18, y: ch - 30, size: 21, tone: .accent, tap: .triggerShakeError, targetPiece: tgMsgInId, toast: "Gõ nội dung tin nhắn trước khi gửi!", pin: .bottom)

        // =====================================================================
        // 3. KÊNH CHANNEL BROADCAST · 4. DANH BẠ · 5. CUỘC GỌI · 6. CÀI ĐẶT PREMIUM
        // =====================================================================
        let pChan = PageCraft(id: "tg_channel", name: "Kênh Channel", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pChan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .accent, tap: .goBack, pin: .top)
        pChan.badge("ZERO STUDIO Channel", x: midX, y: 19, w: 178, h: 19, style: .plainText, tone: .onColor, pin: .top)
        pChan.badge("42.8K người đăng ký", x: midX, y: 38, w: 156, h: 14, style: .plainText, tone: .muted, pin: .top)
        pChan.frame(.heroCard, x: midX, y: 172, w: fullW, h: 196, radius: 16)
        pChan.badge("🚀 ZERO STUDIO v2.17 CHÍNH THỨC", x: pad + 148, y: 100, w: 266, h: 20, style: .plainText, tone: .accent)
        pChan.badge("Bổ sung trọn cụm 6 app MXH & Giải Trí 1-1", x: pad + 152, y: 132, w: 274, h: 17, style: .plainText, tone: .neutral)
        pChan.badge("TikTok · Tele · Discord · Spotify · Netflix · YT", x: pad + 158, y: 158, w: 294, h: 15, style: .plainText, tone: .muted)
        pChan.badge("🔥 4.2K", x: pad + 56, y: 202, w: 84, h: 26, style: .softPill, tone: .amber, tap: .toggleState, altText: "🔥 4.2K+1", altTone: .red)
        pChan.badge("❤️ 1.8K", x: pad + 150, y: 202, w: 84, h: 26, style: .softPill, tone: .red, tap: .toggleState, altText: "❤️ 1.8K+1", altTone: .green)
        pChan.badge("Tải Gói .zip", x: midX, y: 244, w: fullW - 28, h: 36, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "tg_chats", altText: "Đang tải tệp đính kèm...", toast: "Đã lưu ZERO_STUDIO_v2.17.zip ✓")
        pChan.badge("Tắt thông báo Kênh", x: midX, y: ch - 30, w: fullW, h: 40, style: .outlinePill, tone: .accent, tap: .toggleState, altText: "Bật thông báo Kênh", altTone: .green, pin: .bottom)

        let pCon = PageCraft(id: "tg_contacts", name: "Danh Bạ", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCon.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCon.badge("Danh bạ", x: midX, y: 27, w: 100, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let friends = [("Minh An", "đang trực tuyến"), ("Thảo Vy", "trực tuyến 3 phút trước"), ("Quốc Bảo", "đang trực tuyến"), ("Đức Anh", "trực tuyến hôm nay")]
        for (i, f) in friends.enumerated() {
            let fy = 96.0 + Double(i) * 72.0
            pCon.frame(.richRow, x: midX, y: fy, w: fullW, h: 62, radius: 14, tap: .navigatePage, targetPage: "tg_room")
            pCon.frame(.avatarSmall, x: pad + 28, y: fy, w: 42, h: 42)
            pCon.badge(f.0, x: pad + 106, y: fy - 10, w: 112, h: 19, style: .plainText, tone: .neutral)
            pCon.badge(f.1, x: pad + 132, y: fy + 11, w: 164, h: 15, style: .plainText, tone: f.1.contains("đang") ? .accent : .muted)
        }
        addTeleDock(pCon, active: 0)

        let pCall = PageCraft(id: "tg_call", name: "Cuộc Gọi", builtHeight: ch, topBleed: true, bottomBleed: true)
        pCall.badge("🔐 Mã hóa đầu cuối · 01:42", x: midX, y: 42, w: 204, h: 24, style: .softPill, tone: .green, pin: .top)
        pCall.frame(.avatarLarge, x: midX, y: 186, w: 108, h: 108)
        pCall.badge("Minh An", x: midX, y: 266, w: 132, h: 26, style: .plainText, tone: .onColor)
        pCall.badge("Đang kết nối Telegram Voice HD", x: midX, y: 298, w: 224, h: 17, style: .plainText, tone: .accent)
        pCall.frame(.circleIcon, x: midX - 96, y: ch - 116, w: 56, h: 56, tap: .toggleState, toast: "Bật/tắt Micro", pin: .bottom)
        pCall.icon("mic.fill", x: midX - 96, y: ch - 116, size: 22, tone: .onColor, tap: .toggleState, altSymbol: "mic.slash.fill", altTone: .amber, pin: .bottom)
        pCall.frame(.circleIcon, x: midX, y: ch - 116, w: 56, h: 56, tap: .toggleState, toast: "Bật/tắt Loa ngoài", pin: .bottom)
        pCall.icon("speaker.wave.2.fill", x: midX, y: ch - 116, size: 22, tone: .accent, tap: .toggleState, altSymbol: "speaker.slash.fill", altTone: .muted, pin: .bottom)
        pCall.frame(.circleIcon, x: midX + 96, y: ch - 116, w: 56, h: 56, accent: false, tap: .navigatePage, targetPage: "tg_chats", toast: "Đã kết thúc cuộc gọi", pin: .bottom)
        pCall.icon("xmark.circle.fill", x: midX + 96, y: ch - 116, size: 32, tone: .red, tap: .navigatePage, targetPage: "tg_chats", pin: .bottom)

        let pSet = PageCraft(id: "tg_settings", name: "Cài Đặt", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 18, border: .none, pin: .top)
        pSet.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pSet.badge("Huỳnh Nguyên", x: pad + 132, y: 38, w: 146, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pSet.badge("+84 988 ••• 686 · @zerostudio", x: pad + 168, y: 64, w: 214, h: 16, style: .plainText, tone: .accent, pin: .top)
        pSet.badge("Telegram Premium ★", x: midX, y: 144, w: fullW, h: 46, style: .solidPill, tone: .purple, tap: .showErrorAlert, altText: "Chưa liên kết Apple Pay", toast: "Vui lòng thêm thẻ thanh toán trong App Store để nâng cấp Telegram Premium!")
        let tgSetRows = [("Tin nhắn đã lưu", "bookmark.fill", StudioSemanticTone.accent), ("Thiết bị đang đăng nhập (2)", "lock.fill", .green), ("Thư mục đoạn chat (5)", "folder.fill", .cyan), ("Thông báo & Âm thanh", "bell.fill", .red)]
        for (i, r) in tgSetRows.enumerated() {
            let ry = 212.0 + Double(i) * 62.0
            pSet.frame(.singleRow, x: midX, y: ry, w: fullW, h: 52, radius: 12)
            pSet.icon(r.1, x: pad + 24, y: ry, size: 19, tone: r.2)
            pSet.badge(r.0, x: pad + 148, y: ry, w: 214, h: 18, style: .plainText, tone: .neutral)
            pSet.icon("chevron.right", x: cw - pad - 16, y: ry, size: 13, tone: .muted)
        }
        addTeleDock(pSet, active: 3)

        // 2 BẢNG TRƯỢT
        let shAtt = PageCraft(id: "tg_sh_attach", name: "Đính Kèm Media", kind: .sheet, sheetHeight: 270)
        shAtt.badge("Gửi tệp & phương tiện", x: midX, y: 32, w: 174, h: 20, style: .plainText, tone: .neutral)
        shAtt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let atts = [("photo.fill", "Thư viện", StudioSemanticTone.accent), ("folder.fill", "Tệp .zip", .cyan), ("waveform", "Ghi âm", .green), ("star.fill", "Bình chọn", .amber)]
        let aStep = fullW / 4.0
        for (i, a) in atts.enumerated() {
            let ax = pad + aStep * (Double(i) + 0.5)
            shAtt.frame(.circleIcon, x: ax, y: 112, w: 52, h: 52, tap: .goBack, toast: "Đã gửi \(a.1) vào phòng chat ✓")
            shAtt.icon(a.0, x: ax, y: 112, size: 22, tone: a.2)
            shAtt.badge(a.1, x: ax, y: 156, w: aStep - 4, h: 16, style: .plainText, tone: .neutral)
        }
        shAtt.badge("Đóng", x: midX, y: 216, w: fullW, h: 38, style: .outlinePill, tone: .neutral, tap: .goBack)

        let shNew = PageCraft(id: "tg_sh_new", name: "Tạo Nhóm / Kênh", kind: .sheet, sheetHeight: 290)
        shNew.badge("Tin nhắn mới", x: pad + 64, y: 32, w: 120, h: 20, style: .plainText, tone: .neutral)
        shNew.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shNew.frame(.inputField, x: midX, y: 92, w: fullW, h: 42, radius: 12, placeholder: "Tên nhóm hoặc kênh mới...")
        shNew.badge("Tạo Nhóm Chat", x: pad + halfW / 2, y: 166, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "tg_room", toast: "Đã tạo nhóm mới ✓")
        shNew.badge("Tạo Kênh Channel", x: cw - pad - halfW / 2, y: 166, w: halfW, h: 42, style: .outlinePill, tone: .cyan, tap: .navigatePage, targetPage: "tg_channel", toast: "Đã tạo kênh mới ✓")

        return [
            pChats.build(), pRoom.build(), pChan.build(), pCon.build(), pCall.build(), pSet.build(),
            shAtt.build(), shNew.build()
        ]
    }
}
