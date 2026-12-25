import SwiftUI

extension AppTemplateBuilder {
    static func buildWhatsApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addWADock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("dot.radiowaves.left.and.right", "Updates", "wa_updates"),
                ("phone.fill", "Calls", "wa_calls"),
                ("person.3.fill", "Groups", "wa_comm"),
                ("bubble.right.fill", "Chats", "wa_chats"),
                ("gearshape.fill", "Settings", "wa_settings")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 3 && active != 3 {
                    p.badge("6", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .accent, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pChats = PageCraft(id: "wa_chats", name: "WhatsApp · Chats", contentHeight: 900, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pChats.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pChats.badge("Chats", x: pad + 38, y: 22, w: 76, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pChats.icon("camera.fill", x: cw - pad - 54, y: 22, size: 19, tone: .onColor, tap: .showToast, toast: "Camera gửi ảnh nhanh WhatsApp", pin: .top)
        pChats.frame(.circleIcon, x: cw - pad - 16, y: 22, w: 28, h: 28, accent: true, border: .none, tap: .openSheet, targetPage: "wa_sh_new", pin: .top)
        pChats.icon("plus", x: cw - pad - 16, y: 22, size: 15, tone: .onColor, tap: .openSheet, targetPage: "wa_sh_new", pin: .top)
        pChats.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Ask Meta AI or Search...")

        let filters = ["All", "Unread (6)", "Favorites", "Groups"]
        for (i, fl) in filters.enumerated() {
            pChats.badge(fl, x: pad + 44.0 + Double(i) * 90.0, y: 112, w: 82, h: 26, style: i == 0 ? .solidPill : .softPill, tone: i == 0 ? .accent : .neutral, hScroll: "wa_flts", radio: "wa_flt_r", isDefault: i == 0, altStyle: i == 0 ? .softPill : .solidPill)
        }

        pChats.frame(.singleRow, x: midX, y: 156, w: fullW, h: 40, radius: 10, tap: .showToast, toast: "3 đoạn chat đã lưu trữ")
        pChats.icon("folder.fill", x: pad + 24, y: 156, size: 16, tone: .muted)
        pChats.badge("Archived", x: pad + 82, y: 156, w: 88, h: 17, style: .plainText, tone: .neutral)
        pChats.badge("3", x: cw - pad - 20, y: 156, w: 24, h: 16, style: .plainText, tone: .accent)

        let waList: [(String, String, String, String)] = [
            ("Alex Rivera", "✓✓ Awesome! Just shipped v2.19", "17:48", "2"),
            ("ZERO Dev Team", "Sarah: Build passed on iOS 16 ✓", "17:12", "4"),
            ("Mom ❤️", "Call me when you get home", "15:40", ""),
            ("Global Suppliers", "Invoice #9821 attached (PDF)", "13:15", ""),
            ("David Chen", "Voice message (0:24)", "Yesterday", "")
        ]
        for (i, w) in waList.enumerated() {
            let wy = 222.0 + Double(i) * 78.0
            pChats.frame(.richRow, x: midX, y: wy, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "wa_room")
            pChats.frame(i < 2 ? .avatarStory : .avatarSmall, x: pad + 28, y: wy, w: 46, h: 46)
            pChats.badge(w.0, x: pad + 132, y: wy - 12, w: 152, h: 19, style: .plainText, tone: .onColor)
            pChats.badge(w.1, x: pad + 158, y: wy + 12, w: 204, h: 15, style: .plainText, tone: i == 0 ? .cyan : .muted)
            pChats.badge(w.2, x: cw - pad - 34, y: wy - 13, w: 58, h: 14, style: .plainText, tone: !w.3.isEmpty ? .accent : .muted)
            if !w.3.isEmpty {
                pChats.badge(w.3, x: cw - pad - 22, y: wy + 12, w: 20, h: 18, style: .counterDot, tone: .accent)
            }
        }
        addWADock(pChats, active: 3)

        let pRoom = PageCraft(id: "wa_room", name: "WhatsApp Chat", builtHeight: ch, topBleed: true, bottomBleed: true)
        pRoom.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRoom.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .accent, tap: .goBack, pin: .top)
        pRoom.badge("Alex Rivera", x: pad + 92, y: 19, w: 126, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pRoom.badge("online", x: pad + 62, y: 38, w: 66, h: 14, style: .plainText, tone: .accent, pin: .top)
        pRoom.icon("video.fill", x: cw - pad - 54, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "wa_calls", pin: .top)
        pRoom.icon("phone.fill", x: cw - pad - 18, y: 27, size: 18, tone: .onColor, tap: .navigatePage, targetPage: "wa_calls", pin: .top)

        pRoom.badge("🔒 Messages are end-to-end encrypted", x: midX, y: 76, w: 248, h: 24, style: .softPill, tone: .amber)
        pRoom.frame(.chatBubble, x: pad + 116, y: 138, w: 228, h: 58, accent: false, radius: 14)
        pRoom.badge("Did the new v2.19 IPA build clean?", x: pad + 116, y: 138, w: 208, h: 17, style: .plainText, tone: .onColor)
        pRoom.frame(.chatBubble, x: cw - pad - 120, y: 218, w: 236, h: 64, accent: true, radius: 14)
        pRoom.badge("Yes! 55 apps 1-1 & 0 build errors 🚀", x: cw - pad - 120, y: 212, w: 214, h: 17, style: .plainText, tone: .onColor)
        pRoom.badge("17:48 ✓✓", x: cw - pad - 44, y: 234, w: 68, h: 14, style: .plainText, tone: .cyan)

        pRoom.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pRoom.icon("plus", x: pad + 16, y: ch - 30, size: 20, tone: .accent, tap: .openSheet, targetPage: "wa_sh_att", pin: .bottom)
        let waInId = pRoom.frame(.inputField, id: "wa_msg_in", x: midX - 4, y: ch - 30, w: fullW - 92, h: 38, radius: 19, pin: .bottom, placeholder: "Message...")
        pRoom.icon("paperplane.fill", x: cw - pad - 18, y: ch - 30, size: 20, tone: .accent, tap: .triggerShakeError, targetPiece: waInId, toast: "Type a message before sending!", pin: .bottom)

        let pUpd = PageCraft(id: "wa_updates", name: "Updates & Status", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pUpd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pUpd.badge("Updates", x: pad + 48, y: 27, w: 94, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pUpd.badge("Test Push", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "wa_room", altText: "WhatsApp · Alex Rivera", altTone: .green, toast: "Awesome! Just tested v2.19 on iPhone 16 Pro!", pin: .top)
        let sts = ["My Status", "Alex", "Sarah", "David", "ZERO"]
        for (i, s) in sts.enumerated() {
            let sx = pad + 34.0 + Double(i) * 74.0
            pUpd.frame(i == 0 ? .avatarSmall : .avatarStory, x: sx, y: 98, w: 54, h: 54, tap: .showToast, toast: "Viewing Status: \(s)", hScroll: "wa_st")
            pUpd.badge(s, x: sx, y: 136, w: 66, h: 14, style: .plainText, tone: .neutral, hScroll: "wa_st")
        }
        pUpd.badge("Channels", x: pad + 48, y: 174, w: 92, h: 20, style: .plainText, tone: .onColor)
        pUpd.frame(.richRow, x: midX, y: 230, w: fullW, h: 66, radius: 14, tap: .showToast, toast: "Following WhatsApp Channel ✓")
        pUpd.badge("ZERO Studio Official · 128K followers", x: pad + 148, y: 230, w: fullW - 44, h: 18, style: .plainText, tone: .onColor)
        addWADock(pUpd, active: 0)

        let pComm = PageCraft(id: "wa_comm", name: "Communities", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pComm.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pComm.badge("Communities", x: pad + 72, y: 27, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pComm.frame(.richRow, x: midX, y: 102, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "wa_room")
        pComm.badge("iOS Developers Global (4 groups)", x: pad + 148, y: 102, w: fullW - 44, h: 18, style: .plainText, tone: .onColor)
        addWADock(pComm, active: 2)

        let pCalls = PageCraft(id: "wa_calls", name: "Calls", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCalls.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCalls.badge("Calls", x: pad + 34, y: 27, w: 68, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pCalls.frame(.richRow, x: midX, y: 102, w: fullW, h: 66, radius: 14, tap: .showLoadingThen, targetPage: "wa_room", altText: "Connecting E2E Call...", toast: "Encrypted WhatsApp Call connected ✓")
        pCalls.badge("Alex Rivera · Outgoing HD Call", x: pad + 132, y: 102, w: 224, h: 18, style: .plainText, tone: .onColor)
        addWADock(pCalls, active: 1)

        let pSet = PageCraft(id: "wa_settings", name: "Settings", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSet.badge("Settings", x: pad + 48, y: 27, w: 94, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pSet.badge("Backup iCloud (Test lỗi mạng)", x: midX, y: 102, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "iCloud Drive Storage Full", toast: "Không đủ dung lượng iCloud để sao lưu 1.8 GB lịch sử trò chuyện WhatsApp!")
        addWADock(pSet, active: 4)

        let shNew = PageCraft(id: "wa_sh_new", name: "New Chat", kind: .sheet, sheetHeight: 250)
        shNew.badge("New Chat", x: midX, y: 32, w: 108, h: 20, style: .plainText, tone: .onColor)
        shNew.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shNew.badge("New Group", x: midX, y: 98, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "wa_room")
        shNew.badge("New Contact", x: midX, y: 154, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .goBack, toast: "Opened Contact Form ✓")

        let shAtt = PageCraft(id: "wa_sh_att", name: "Attach Media", kind: .sheet, sheetHeight: 240)
        shAtt.badge("Share to Chat", x: midX, y: 32, w: 132, h: 20, style: .plainText, tone: .onColor)
        shAtt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shAtt.badge("Photos & Videos", x: midX, y: 98, w: fullW, h: 42, style: .softPill, tone: .accent, tap: .goBack, toast: "Sent photo ✓")
        shAtt.badge("Document (.zip / .pdf)", x: midX, y: 154, w: fullW, h: 42, style: .softPill, tone: .cyan, tap: .goBack, toast: "Sent document ✓")

        return [pChats.build(), pRoom.build(), pUpd.build(), pComm.build(), pCalls.build(), pSet.build(), shNew.build(), shAtt.build()]
    }
}
