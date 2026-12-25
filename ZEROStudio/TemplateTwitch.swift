import SwiftUI

extension AppTemplateBuilder {
    static func buildTwitchApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addTwitchDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("heart.fill", "Following", "tw_home"),
                ("square.grid.2x2.fill", "Browse", "tw_browse"),
                ("tv.fill", "Live", "tw_stream"),
                ("bell.fill", "Activity", "tw_act")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "tw_home", name: "Twitch · Following", contentHeight: 960, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 16, y: 27, w: 32, h: 32, pin: .top)
        pHome.badge("Following", x: pad + 82, y: 27, w: 96, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("airplayvideo", x: cw - pad - 54, y: 27, size: 19, tone: .onColor, tap: .showToast, toast: "Cast Twitch stream to TV", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .accent, tap: .showPushBanner, targetPage: "tw_stream", altText: "Twitch · MixiGaming is LIVE!", altTone: .purple, toast: "MixiGaming just went live playing GTA VI · 64.2K viewers!", pin: .top)

        pHome.badge("LIVE CHANNELS", x: pad + 56, y: 76, w: 112, h: 16, style: .plainText, tone: .muted)
        let streams: [(String, String, String, String)] = [
            ("MixiGaming", "GTA VI Online · Quẩy đêm cùng anh em!", "64.2K", "GTA VI"),
            ("ZERO_DevLive", "Coding 55 iOS 1-1 Apps in SwiftUI!", "12.8K", "Software & Dev"),
            ("Faker_T1", "KR Challenger SoloQ · Mid Lane", "82.4K", "League of Legends"),
            ("Shroud", "Valorant Radiant Grind · 240Hz", "29.1K", "VALORANT")
        ]
        for (i, st) in streams.enumerated() {
            let sy = 136.0 + Double(i) * 96.0
            pHome.frame(.richRow, x: midX, y: sy, w: fullW, h: 86, radius: 12, tap: .navigatePage, targetPage: "tw_stream")
            pHome.frame(.videoPlayer, x: pad + 64, y: sy, w: 110, h: 66, accent: i == 0, radius: 8)
            pHome.badge("● \(st.2)", x: pad + 38, y: sy + 20, w: 54, h: 16, style: .solidPill, tone: .red)
            pHome.badge(st.0, x: pad + 188, y: sy - 22, w: 132, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(st.1, x: pad + 216, y: sy, w: fullW - 138, h: 15, style: .plainText, tone: .muted)
            pHome.badge(st.3, x: pad + 178, y: sy + 22, w: 112, h: 19, style: .softPill, tone: .accent)
        }

        pHome.badge("RECOMMENDED FOR YOU", x: pad + 82, y: 536, w: 164, h: 16, style: .plainText, tone: .muted)
        pHome.frame(.videoPlayer, x: midX, y: 656, w: fullW, h: 196, accent: true, radius: 12, tap: .navigatePage, targetPage: "tw_stream")
        pHome.badge("LIVE · 64.2K", x: pad + 58, y: 580, w: 92, h: 22, style: .dotPill, tone: .red, motion: .pulse)
        pHome.badge("MixiGaming · GTA VI Online Night", x: pad + 132, y: 774, w: 256, h: 19, style: .plainText, tone: .onColor)
        addTwitchDock(pHome, active: 0)

        let pStr = PageCraft(id: "tw_stream", name: "Twitch Stream", builtHeight: ch, topBleed: true, bottomBleed: true)
        pStr.frame(.videoPlayer, x: midX, y: 108, w: cw, h: 216, accent: true, radius: 0, pin: .top)
        pStr.frame(.circleIcon, x: pad + 18, y: 26, w: 32, h: 32, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pStr.icon("chevron.down", x: pad + 18, y: 26, size: 15, tone: .onColor, tap: .goBack, pin: .top)
        pStr.badge("LIVE · 64.2K", x: cw - pad - 54, y: 26, w: 94, h: 22, style: .dotPill, tone: .red, motion: .pulse, pin: .top)

        pStr.frame(.singleRow, x: midX, y: 248, w: cw, h: 56, radius: 0, border: .none)
        pStr.frame(.avatarStory, x: pad + 20, y: 248, w: 38, h: 38)
        pStr.badge("MixiGaming", x: pad + 92, y: 239, w: 102, h: 18, style: .plainText, tone: .onColor)
        pStr.badge("GTA VI · 1080p60", x: pad + 96, y: 258, w: 112, h: 14, style: .plainText, tone: .accent)
        pStr.badge("Follow", x: cw - pad - 118, y: 248, w: 68, h: 30, style: .outlinePill, tone: .accent, tap: .toggleState, altText: "❤️", altTone: .red)
        pStr.badge("Sub ★", x: cw - pad - 40, y: 248, w: 72, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "tw_sh_sub")

        let chats: [(String, String, StudioSemanticTone)] = [
            ("[MOD] MinhAn:", "Anh em điểm danh buổi tối nào! PogChamp", .green),
            ("[VIP] ZeroDev:", "Stream nét 60fps căng đét luôn 🔥🔥", .purple),
            ("[SUB] ThaoVy:", "Tặng 500 Bits chúc anh live vui vẻ 💎", .cyan),
            ("HuyGamer99:", "Quả pha xử lý đỉnh quá trời ơi!!", .amber)
        ]
        for (i, cm) in chats.enumerated() {
            let cy = 304.0 + Double(i) * 44.0
            pStr.badge(cm.0, x: pad + 56, y: cy, w: 106, h: 17, style: .plainText, tone: cm.2)
            pStr.badge(cm.1, x: pad + 114 + (fullW - 114) / 2.0, y: cy, w: fullW - 114, h: 17, style: .plainText, tone: .onColor)
        }

        pStr.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        let twChatId = pStr.frame(.inputField, id: "tw_chat_in", x: pad + (fullW - 92) / 2.0, y: ch - 30, w: fullW - 92, h: 38, radius: 19, pin: .bottom, placeholder: "Send a message...")
        pStr.icon("gift.fill", x: cw - pad - 60, y: ch - 30, size: 20, tone: .cyan, tap: .openSheet, targetPage: "tw_sh_bits", pin: .bottom)
        pStr.icon("paperplane.fill", x: cw - pad - 18, y: ch - 30, size: 20, tone: .accent, tap: .triggerShakeError, targetPiece: twChatId, toast: "Slow mode active: Type a chat message first!", pin: .bottom)

        let pBrw = PageCraft(id: "tw_browse", name: "Browse Games", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pBrw.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pBrw.badge("Browse Categories", x: pad + 92, y: 27, w: 176, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let cats = [("Just Chatting", "342K viewers"), ("GTA VI", "288K viewers"), ("VALORANT", "164K viewers"), ("League of Legends", "195K viewers")]
        for (idx, ct) in cats.enumerated() {
            let r = idx / 2; let c = idx % 2
            let cx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let cy = 166.0 + Double(r) * 204.0
            pBrw.frame(.posterCard, x: cx, y: cy, w: halfW, h: 150, accent: idx == 0, radius: 12, tap: .navigatePage, targetPage: "tw_stream")
            pBrw.badge(ct.0, x: cx, y: cy + 90, w: halfW - 6, h: 17, style: .plainText, tone: .onColor)
            pBrw.badge(ct.1, x: cx, y: cy + 108, w: halfW - 6, h: 14, style: .plainText, tone: .accent)
        }
        addTwitchDock(pBrw, active: 1)

        let pAct = PageCraft(id: "tw_act", name: "Activity", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Notifications", x: pad + 68, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAct.frame(.richRow, x: midX, y: 102, w: fullW, h: 68, radius: 12, tap: .navigatePage, targetPage: "tw_stream")
        pAct.badge("MixiGaming is LIVE · 64.2K watching", x: pad + 158, y: 102, w: fullW - 36, h: 18, style: .plainText, tone: .onColor)
        addTwitchDock(pAct, active: 3)

        let pProf = PageCraft(id: "tw_prof", name: "Twitch Profile", builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pProf.badge("Twitch Account", x: midX, y: 27, w: 150, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addTwitchDock(pProf, active: 0)

        let shSub = PageCraft(id: "tw_sh_sub", name: "Subscribe Channel", kind: .sheet, sheetHeight: 300)
        shSub.badge("Subscribe to MixiGaming", x: pad + 108, y: 32, w: 206, h: 20, style: .plainText, tone: .accent)
        shSub.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shSub.badge("Ad-Free Viewing · 42 Custom Emotes · Sub Badge", x: midX, y: 94, w: fullW - 10, h: 26, style: .softPill, tone: .purple)
        shSub.badge("Tier 1 · $4.99/mo", x: pad + halfW / 2, y: 184, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "tw_stream", altText: "Activating Tier 1 Sub...", toast: "Subscribed to MixiGaming! Welcome 🎉")
        shSub.badge("Gift 5 Subs", x: cw - pad - halfW / 2, y: 184, w: halfW, h: 44, style: .outlinePill, tone: .cyan, tap: .showErrorAlert, altText: "Insufficient Twitch Balance", toast: "Add Apple Pay or credit card to gift 5 Tier 1 Subscriptions!")

        let shBits = PageCraft(id: "tw_sh_bits", name: "Cheer Bits", kind: .sheet, sheetHeight: 260)
        shBits.badge("Cheer with Bits 💎", x: pad + 88, y: 32, w: 164, h: 20, style: .plainText, tone: .cyan)
        shBits.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shBits.badge("Cheer 100 Bits", x: midX, y: 102, w: fullW, h: 42, style: .solidPill, tone: .cyan, tap: .goBack, toast: "Cheered 100 Bits in Chat 💎")
        shBits.badge("Cheer 500 Bits", x: midX, y: 158, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Cheered 500 Bits in Chat 💎")

        return [pHome.build(), pStr.build(), pBrw.build(), pAct.build(), pProf.build(), shSub.build(), shBits.build()]
    }
}
