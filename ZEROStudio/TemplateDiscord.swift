import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // Q. DISCORD iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (CỘT SERVER TRÁI · KÊNH # · PHÒNG VOICE · NITRO!)
    // =========================================================================
    static func buildDiscordApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addDiscordDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Servers", "dc_home"),
                ("bubble.right.fill", "Messages", "dc_dm"),
                ("bell.fill", "Alerts", "dc_noti"),
                ("person.fill", "You", "dc_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 2 && active != 2 {
                    p.badge("6", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .red, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // =====================================================================
        // 1. SERVERS & CHANNELS (CỘT ICON SERVER TRÁI + DANH SÁCH KÊNH # & VOICE PHẢI 1-1!)
        // =====================================================================
        let pHome = PageCraft(
            id: "dc_home", name: "Discord · Servers",
            contentHeight: 780, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        let railW = 64.0
        let panelLeft = railW + 6.0
        let panelW = cw - panelLeft - 10.0
        let panelMidX = panelLeft + panelW / 2.0

        // Cột Trái: Dãy Icon Server Đặc Trưng Của Discord Mobile!
        pHome.frame(.sunkenPanel, x: railW / 2.0, y: 380, w: railW, h: 760, radius: 0, border: .none)
        let srvIcons: [(String, StudioSemanticTone, Bool)] = [
            ("sparkles", .accent, true),
            ("gamecontroller.fill", .green, false),
            ("flame.fill", .red, false),
            ("crown.fill", .amber, false),
            ("plus", .green, false)
        ]
        for (i, sv) in srvIcons.enumerated() {
            let sy = 44.0 + Double(i) * 62.0
            if sv.2 {
                pHome.frame(.branchLine, x: 4, y: sy, w: 6, h: 32, accent: true)
            }
            pHome.frame(sv.2 ? .iconBoxSmall : .circleIcon, x: railW / 2.0, y: sy, w: 46, h: 46, accent: sv.2, radius: sv.2 ? 15 : 23, border: .none, tap: i == 4 ? .openSheet : .showToast, targetPage: i == 4 ? "dc_sh_nitro" : "", toast: i == 4 ? "" : "Đang xem Server #\(i + 1)")
            pHome.icon(sv.0, x: railW / 2.0, y: sy, size: 20, tone: sv.2 ? .onColor : sv.1)
        }

        // Khối Phải: Bảng Kênh Server (Bo Góc Tròn Trái Giống Hệt Discord iOS!)
        pHome.frame(.tallContainer, x: panelMidX, y: 380, w: panelW, h: 740, radius: 18)
        pHome.badge("ZERO Community", x: panelLeft + 88, y: 36, w: 162, h: 22, style: .plainText, tone: .onColor)
        pHome.icon("person.2.fill", x: cw - 30, y: 36, size: 18, tone: .muted, tap: .openSheet, targetPage: "dc_sh_members")
        pHome.badge("248 Online · Level 3 Boost", x: panelLeft + 98, y: 60, w: 184, h: 15, style: .plainText, tone: .green)
        pHome.frame(.searchBar, x: panelMidX, y: 94, w: panelW - 18, h: 34, placeholder: "Tìm kênh, tin nhắn...")

        // Nhóm TEXT CHANNELS (#)
        pHome.badge("TEXT CHANNELS", x: panelLeft + 62, y: 132, w: 114, h: 15, style: .plainText, tone: .muted)
        let textChs: [(String, String, Bool)] = [
            ("megaphone.fill", "thông-báo", true),
            ("number", "chat-chung", true),
            ("number", "khoe-app-ios", false),
            ("number", "hỗ-trợ-kỹ-thuật", false)
        ]
        for (i, chItem) in textChs.enumerated() {
            let cy = 168.0 + Double(i) * 46.0
            pHome.frame(.singleRow, x: panelMidX, y: cy, w: panelW - 16, h: 38, accent: i == 1, radius: 10, border: .none, tap: .navigatePage, targetPage: "dc_chat")
            pHome.icon(chItem.0, x: panelLeft + 24, y: cy, size: 15, tone: i == 1 ? .onColor : .muted)
            pHome.badge(chItem.1, x: panelLeft + 104, y: cy, w: 136, h: 18, style: .plainText, tone: i == 1 ? .onColor : (chItem.2 ? .neutral : .muted))
            if chItem.2 && i != 1 {
                pHome.badge("3", x: cw - 32, y: cy, w: 18, h: 18, style: .counterDot, tone: .red)
            }
        }

        // Nhóm VOICE CHANNELS (🔊)
        pHome.badge("VOICE CHANNELS", x: panelLeft + 66, y: 368, w: 122, h: 15, style: .plainText, tone: .muted)
        let voiceChs = [("Phòng Đàm Đạo", "4 đang nói"), ("Live Stream Code", "12 đang xem")]
        for (i, vc) in voiceChs.enumerated() {
            let vy = 410.0 + Double(i) * 64.0
            pHome.frame(.richRow, x: panelMidX, y: vy, w: panelW - 16, h: 54, radius: 12, tap: .navigatePage, targetPage: "dc_voice")
            pHome.icon("speaker.wave.2.fill", x: panelLeft + 26, y: vy, size: 17, tone: .green)
            pHome.badge(vc.0, x: panelLeft + 114, y: vy - 9, w: 152, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(vc.1, x: panelLeft + 92, y: vy + 11, w: 108, h: 14, style: .plainText, tone: .green)
        }
        pHome.badge("Nâng Cấp Nitro Boost", x: panelMidX, y: 556, w: panelW - 18, h: 40, style: .solidPill, tone: .purple, tap: .openSheet, targetPage: "dc_sh_nitro")
        addDiscordDock(pHome, active: 0)

        // =====================================================================
        // 2. PHÒNG CHAT #chat-chung (ROLE COLORS + REACTIONS + SHAKE EMPTY SEND!)
        // =====================================================================
        let pChat = PageCraft(id: "dc_chat", name: "#chat-chung", builtHeight: ch, topBleed: true, bottomBleed: true)
        pChat.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChat.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pChat.badge("# chat-chung", x: midX - 24, y: 27, w: 132, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pChat.icon("person.2.fill", x: cw - pad - 18, y: 27, size: 19, tone: .muted, tap: .openSheet, targetPage: "dc_sh_members", pin: .top)

        let dcMsgs: [(String, String, String, StudioSemanticTone)] = [
            ("Admin · ZERO", "Mọi người vào test cụm 6 app MXH mới nhé!", "Hôm nay 17:40", .red),
            ("MinhAn_Dev", "Cột server Discord làm giống hệt iOS thật luôn 🔥", "Hôm nay 17:42", .cyan),
            ("ZERO Bot", "Build v2.17 · 0 Errors · 405 Badges Loaded ✓", "APP · 17:44", .green)
        ]
        for (i, m) in dcMsgs.enumerated() {
            let my = 112.0 + Double(i) * 102.0
            pChat.frame(.avatarStory, x: pad + 24, y: my - 12, w: 40, h: 40)
            pChat.badge(m.0, x: pad + 106, y: my - 22, w: 114, h: 17, style: .plainText, tone: m.3)
            pChat.badge(m.2, x: cw - pad - 54, y: my - 22, w: 94, h: 14, style: .plainText, tone: .muted)
            pChat.frame(.chatBubble, x: pad + 50 + (fullW - 50) / 2.0, y: my + 12, w: fullW - 50, h: 46, accent: false, radius: 12)
            pChat.badge(m.1, x: pad + 50 + (fullW - 50) / 2.0, y: my + 12, w: fullW - 70, h: 17, style: .plainText, tone: .neutral)
        }
        pChat.badge("🔥 18", x: pad + 82, y: 378, w: 62, h: 24, style: .softPill, tone: .amber, tap: .toggleState, altText: "🔥 19", altTone: .accent)
        pChat.badge("🚀 12", x: pad + 152, y: 378, w: 62, h: 24, style: .softPill, tone: .accent, tap: .toggleState, altText: "🚀 13", altTone: .green)

        pChat.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pChat.icon("plus.circle.fill", x: pad + 18, y: ch - 30, size: 22, tone: .muted, tap: .openSheet, targetPage: "dc_sh_nitro", pin: .bottom)
        let dcInId = pChat.frame(.inputField, id: "dc_msg_in", x: midX - 4, y: ch - 30, w: fullW - 92, h: 38, radius: 19, pin: .bottom, placeholder: "Message #chat-chung...")
        pChat.icon("paperplane.fill", x: cw - pad - 18, y: ch - 30, size: 21, tone: .accent, tap: .triggerShakeError, targetPiece: dcInId, toast: "Nhập tin nhắn trước khi gửi vào #chat-chung!", pin: .bottom)

        // =====================================================================
        // 3. PHÒNG VOICE STAGE (4 Ô PARTICIPANTS + VIỀN XANH ĐANG NÓI + MUTE/DEAFEN/LEAVE!)
        // =====================================================================
        let pVoice = PageCraft(id: "dc_voice", name: "Phòng Voice", builtHeight: ch, topBleed: true, bottomBleed: true)
        pVoice.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pVoice.icon("chevron.down", x: pad + 14, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pVoice.badge("🔊 Phòng Đàm Đạo", x: midX, y: 27, w: 162, h: 20, style: .plainText, tone: .green, pin: .top)
        let speakers = [("Huỳnh Nguyên", true), ("Minh An", true), ("Thảo Vy", false), ("Quốc Bảo", false)]
        for (idx, sp) in speakers.enumerated() {
            let r = idx / 2; let c = idx % 2
            let vx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let vy = 152.0 + Double(r) * 144.0
            pVoice.frame(.bentoSquare, x: vx, y: vy, w: halfW, h: 132, radius: 16, border: sp.1 ? .bold : .thin)
            pVoice.frame(sp.1 ? .avatarStory : .avatarSmall, x: vx, y: vy - 16, w: 58, h: 58)
            pVoice.badge(sp.0, x: vx, y: vy + 34, w: halfW - 14, h: 18, style: .plainText, tone: .neutral)
            if sp.1 {
                pVoice.icon("waveform", x: vx + halfW / 2.0 - 20, y: vy - 44, size: 15, tone: .green, motion: .pulse)
            }
        }
        let vcBtns: [(String, StudioSemanticTone, String, StudioTapActionType)] = [
            ("mic.fill", .onColor, "mic.slash.fill", .toggleState),
            ("headphones", .onColor, "speaker.slash.fill", .toggleState),
            ("video.fill", .onColor, "video.fill", .toggleState),
            ("xmark.circle.fill", .red, "", .goBack)
        ]
        let vStep = fullW / 4.0
        for (i, vb) in vcBtns.enumerated() {
            let bx = pad + vStep * (Double(i) + 0.5)
            pVoice.frame(.circleIcon, x: bx, y: ch - 72, w: 54, h: 54, tap: vb.3, toast: i == 3 ? "Đã rời phòng Voice" : "Đã chuyển trạng thái Voice", pin: .bottom)
            pVoice.icon(vb.0, x: bx, y: ch - 72, size: 22, tone: vb.1, tap: vb.3, altSymbol: vb.2, altTone: .red, pin: .bottom)
        }

        // =====================================================================
        // 4. MESSAGES DM · 5. ALERTS · 6. PROFILE NITRO
        // =====================================================================
        let pDm = PageCraft(id: "dc_dm", name: "Tin Nhắn DM", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDm.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDm.badge("Messages", x: pad + 56, y: 27, w: 106, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDm.frame(.searchBar, x: midX, y: 80, w: fullW, h: 36, placeholder: "Tìm bạn bè, nhóm DM...")
        let dms = [("MinhAn_Dev", "Đang chơi · Xcode Cloud"), ("Thảo Vy", "Vào phòng voice nghe nhạc đê!"), ("ZERO Bot", "Server Boost Level 3 Active")]
        for (i, d) in dms.enumerated() {
            let dy = 148.0 + Double(i) * 76.0
            pDm.frame(.richRow, x: midX, y: dy, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: "dc_chat")
            pDm.frame(.avatarStory, x: pad + 28, y: dy, w: 42, h: 42)
            pDm.badge(d.0, x: pad + 124, y: dy - 11, w: 148, h: 19, style: .plainText, tone: .neutral)
            pDm.badge(d.1, x: pad + 150, y: dy + 11, w: 200, h: 15, style: .plainText, tone: .muted)
        }
        addDiscordDock(pDm, active: 1)

        let pNoti = PageCraft(id: "dc_noti", name: "Thông Báo", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNoti.badge("Notifications", x: pad + 72, y: 27, w: 138, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNoti.badge("Test Mention", x: cw - pad - 54, y: 27, w: 98, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "dc_chat", altText: "Discord · @MinhAn nhắc đến bạn", altTone: .accent, toast: "#chat-chung: @HuynhNguyen vào duyệt bản v2.17 với!", pin: .top)
        pNoti.frame(.richRow, x: midX, y: 102, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "dc_chat")
        pNoti.badge("@everyone · Ra mắt v2.17 MXH!", x: pad + 144, y: 90, w: 244, h: 19, style: .plainText, tone: .neutral)
        pNoti.badge("#thông-báo · 12 phút trước", x: pad + 112, y: 114, w: 180, h: 15, style: .plainText, tone: .muted)
        addDiscordDock(pNoti, active: 2)

        let pProf = PageCraft(id: "dc_profile", name: "Hồ Sơ Nitro", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 18, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 36, y: 56, w: 58, h: 58, pin: .top)
        pProf.badge("Huỳnh Nguyên", x: pad + 136, y: 38, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Nitro · Boost 2026", x: pad + 142, y: 66, w: 146, h: 22, style: .solidPill, tone: .purple, pin: .top)
        pProf.badge("Online", x: pad + 52, y: 140, w: 84, h: 28, style: .dotPill, tone: .green, radio: "dc_st_r", isDefault: true)
        pProf.badge("Idle", x: pad + 146, y: 140, w: 72, h: 28, style: .dotPill, tone: .amber, radio: "dc_st_r", isDefault: false)
        pProf.badge("DND", x: pad + 228, y: 140, w: 72, h: 28, style: .dotPill, tone: .red, radio: "dc_st_r", isDefault: false)
        pProf.badge("Nâng Cấp Nitro · 119K/tháng", x: midX, y: 210, w: fullW, h: 44, style: .solidPill, tone: .purple, tap: .openSheet, targetPage: "dc_sh_nitro")
        addDiscordDock(pProf, active: 3)

        // 2 BẢNG TRƯỢT
        let shMem = PageCraft(id: "dc_sh_members", name: "Thành Viên", kind: .sheet, sheetHeight: 300)
        shMem.badge("Members · Online (248)", x: pad + 102, y: 32, w: 194, h: 20, style: .plainText, tone: .neutral)
        shMem.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let mems = [("Huỳnh Nguyên · Founder", StudioSemanticTone.red), ("MinhAn_Dev · Moderator", .cyan), ("ZERO Bot · App", .green)]
        for (i, m) in mems.enumerated() {
            let my = 92.0 + Double(i) * 56.0
            shMem.frame(.singleRow, x: midX, y: my, w: fullW, h: 48, radius: 12, tap: .goBack)
            shMem.icon("circle.fill", x: pad + 22, y: my, size: 9, tone: .green)
            shMem.badge(m.0, x: pad + 136, y: my, w: 212, h: 18, style: .plainText, tone: m.1)
        }

        let shNitro = PageCraft(id: "dc_sh_nitro", name: "Discord Nitro", kind: .sheet, sheetHeight: 310)
        shNitro.badge("Discord Nitro Boost", x: pad + 88, y: 32, w: 164, h: 22, style: .plainText, tone: .purple)
        shNitro.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shNitro.badge("Stream 4K 60fps · Emoji động · 500MB Upload", x: midX, y: 92, w: fullW - 12, h: 28, style: .softPill, tone: .purple)
        shNitro.badge("Thử Lỗi Thanh Toán", x: pad + halfW / 2, y: 178, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Thanh toán Nitro bị từ chối", toast: "Thẻ thanh toán chưa bật giao dịch quốc tế. Vui lòng kiểm tra lại!")
        shNitro.badge("Đăng Ký Nitro", x: cw - pad - halfW / 2, y: 178, w: halfW, h: 42, style: .solidPill, tone: .purple, tap: .showLoadingThen, targetPage: "dc_profile", altText: "Đang kích hoạt Nitro Boost...", toast: "Chào mừng thành viên Discord Nitro 🎉")

        return [
            pHome.build(), pChat.build(), pVoice.build(), pDm.build(), pNoti.build(), pProf.build(),
            shMem.build(), shNitro.build()
        ]
    }
}
