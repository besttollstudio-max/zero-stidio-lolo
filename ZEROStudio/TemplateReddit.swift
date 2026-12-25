import SwiftUI

extension AppTemplateBuilder {
    static func buildRedditApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addRedditDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "rd_home"),
                ("person.3.fill", "Communities", "rd_comm"),
                ("plus", "Create", "rd_sh_post"),
                ("bubble.right.fill", "Chat", "rd_inbox"),
                ("bell.fill", "Inbox", "rd_inbox")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                let isSh = it.2.hasPrefix("rd_sh")
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "rd_home", name: "Reddit · Home", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Home ▾", x: pad + 44, y: 27, w: 84, h: 24, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "rd_sh_sort", pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 54, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "rd_comm", pin: .top)
        pHome.frame(.avatarStory, x: cw - pad - 18, y: 27, w: 32, h: 32, tap: .showPushBanner, targetPage: "rd_inbox", altText: "Reddit · 1,000 Upvotes on r/swift!", altTone: .amber, toast: "Your post hit #1 Trending in r/iOSProgramming!", pin: .top)

        let rPosts: [(String, String, String, String, String, Bool)] = [
            ("r/iOSProgramming", "u/zerodev · 2h", "Built 55 1-to-1 SwiftUI app blueprints entirely on an iPhone!", "4.2k", "318", true),
            ("r/swift", "u/swift_pro · 5h", "Zero external dependencies + singlefile mode = 90s IPA builds", "1.8k", "142", false),
            ("r/UI_Design", "u/pixel_vn · 8h", "Comparing native curved dock FABs across Vietnamese wallets", "964", "88", false)
        ]
        for (i, rp) in rPosts.enumerated() {
            let py = 198.0 + Double(i) * 268.0
            pHome.frame(.heroCard, x: midX, y: py, w: fullW, h: 252, radius: 16, tap: .navigatePage, targetPage: "rd_thread")
            pHome.badge(rp.0, x: pad + 78, y: py - 98, w: 136, h: 17, style: .plainText, tone: .accent)
            pHome.badge(rp.1, x: pad + 184, y: py - 98, w: 94, h: 14, style: .plainText, tone: .muted)
            pHome.badge("Join", x: cw - pad - 38, y: py - 98, w: 56, h: 22, style: .solidPill, tone: .cyan, tap: .toggleState, altText: "Joined", altTone: .green)
            pHome.badge(rp.2, x: midX, y: py - 58, w: fullW - 24, h: 38, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "rd_thread")
            pHome.frame(.media16x9, x: midX, y: py + 24, w: fullW - 24, h: 108, radius: 12)
            let by = py + 100.0
            pHome.badge("⬆ \(rp.3) ⬇", x: pad + 56, y: by, w: 96, h: 28, style: .softPill, tone: .accent, tap: .toggleState, altText: "⬆ Upvoted!", altTone: .amber)
            pHome.badge(rp.4, x: pad + 148, y: by, w: 72, h: 28, style: .iconPill, tone: .neutral, symbol: "bubble.left.fill", tap: .navigatePage, targetPage: "rd_thread")
            pHome.badge("Share", x: cw - pad - 52, y: by, w: 80, h: 28, style: .iconPill, tone: .neutral, symbol: "arrowshape.turn.up.right.fill", tap: .showToast, toast: "Copied Reddit post link ✓")
        }
        addRedditDock(pHome, active: 0)

        let pThr = PageCraft(id: "rd_thread", name: "Thread Comments", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pThr.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pThr.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pThr.badge("r/iOSProgramming", x: midX, y: 27, w: 162, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pThr.frame(.heroCard, x: midX, y: 122, w: fullW, h: 112, radius: 14)
        pThr.badge("Built 55 1-to-1 SwiftUI apps on an iPhone!", x: midX, y: 102, w: fullW - 24, h: 20, style: .plainText, tone: .onColor)
        pThr.badge("⬆ 4.2k · 318 Comments", x: pad + 92, y: 148, w: 164, h: 22, style: .softPill, tone: .accent)
        pThr.frame(.branchLine, x: pad + 10, y: 244, w: 3, h: 82, accent: true)
        pThr.frame(.richRow, x: midX + 8, y: 232, w: fullW - 18, h: 64, radius: 12)
        pThr.badge("u/apple_fan · 420 pts", x: pad + 96, y: 218, w: 148, h: 15, style: .plainText, tone: .cyan)
        pThr.badge("Zero third-party libs is seriously impressive!", x: pad + 168, y: 242, w: fullW - 56, h: 17, style: .plainText, tone: .onColor)
        pThr.frame(.branchLine, x: pad + 26, y: 318, w: 3, h: 52)
        pThr.frame(.richRow, x: midX + 16, y: 316, w: fullW - 34, h: 56, radius: 12)
        pThr.badge("u/zerodev (OP): Thanks! Took 32 builds 🔥", x: pad + 168, y: 316, w: fullW - 64, h: 17, style: .plainText, tone: .accent)
        addRedditDock(pThr, active: 0)

        let pComm = PageCraft(id: "rd_comm", name: "Communities", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pComm.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pComm.badge("Communities", x: pad + 68, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let subs = [("r/iOSProgramming", "142K members"), ("r/swift", "118K members"), ("r/UI_Design", "284K members")]
        for (i, sb) in subs.enumerated() {
            let sy = 96.0 + Double(i) * 74.0
            pComm.frame(.richRow, x: midX, y: sy, w: fullW, h: 64, radius: 14, tap: .navigatePage, targetPage: "rd_thread")
            pComm.badge(sb.0, x: pad + 96, y: sy - 10, w: 168, h: 18, style: .plainText, tone: .onColor)
            pComm.badge(sb.1, x: pad + 82, y: sy + 12, w: 140, h: 15, style: .plainText, tone: .muted)
            pComm.badge("Joined", x: cw - pad - 44, y: sy, w: 68, h: 26, style: .outlinePill, tone: .green, tap: .toggleState, altText: "Join", altTone: .accent)
        }
        addRedditDock(pComm, active: 1)

        let pInb = PageCraft(id: "rd_inbox", name: "Inbox", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pInb.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pInb.badge("Inbox", x: pad + 38, y: 27, w: 72, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pInb.badge("Test Rate Limit Error", x: midX, y: 98, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "You're doing that too much", toast: "Reddit rate limit triggered. Please wait 5 minutes before posting again!")
        addRedditDock(pInb, active: 4)

        let pProf = PageCraft(id: "rd_profile", name: "Karma Profile", builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pProf.badge("u/zerodev · 14.2K Karma", x: midX, y: 27, w: 196, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addRedditDock(pProf, active: 0)

        let shPost = PageCraft(id: "rd_sh_post", name: "Create Post", kind: .sheet, sheetHeight: 300)
        shPost.badge("Post to r/iOSProgramming", x: pad + 114, y: 32, w: 214, h: 20, style: .plainText, tone: .accent)
        shPost.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let rdInId = shPost.frame(.inputField, id: "rd_post_in", x: midX, y: 102, w: fullW, h: 46, radius: 12, placeholder: "An interesting title...")
        shPost.badge("Test Empty", x: pad + halfW / 2, y: 184, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: rdInId, toast: "A title is required to post in r/iOSProgramming!")
        shPost.badge("Post", x: cw - pad - halfW / 2, y: 184, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "rd_home", altText: "Submitting post...", toast: "Posted to r/iOSProgramming ✓")

        let shSort = PageCraft(id: "rd_sh_sort", name: "Sort Feed", kind: .sheet, sheetHeight: 260)
        shSort.badge("Sort Posts By", x: pad + 72, y: 32, w: 132, h: 20, style: .plainText, tone: .onColor)
        shSort.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let sorts = ["Best", "Hot", "New"]
        for (i, s) in sorts.enumerated() {
            let sy = 90.0 + Double(i) * 50.0
            shSort.frame(.singleRow, x: midX, y: sy, w: fullW, h: 42, radius: 10, tap: .goBack, toast: "Sorted by \(s)")
            shSort.badge(s, x: pad + 54, y: sy, w: 86, h: 18, style: .plainText, tone: .onColor)
            shSort.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "rd_s_r", isDefault: i == 0)
        }

        return [pHome.build(), pThr.build(), pComm.build(), pInb.build(), pProf.build(), shPost.build(), shSort.build()]
    }
}
