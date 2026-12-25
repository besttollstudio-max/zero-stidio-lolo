import SwiftUI

extension AppTemplateBuilder {
    static func buildPlayStationApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addPSDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("gamecontroller.fill", "Play", "ps_home"),
                ("flame.fill", "Explore", "ps_explore"),
                ("bag.fill", "PS Store", "ps_store"),
                ("square.grid.2x2.fill", "Library", "ps_lib"),
                ("magnifyingglass", "Search", "ps_search")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "ps_home", name: "PlayStation · Play", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .openSheet, targetPage: "ps_sh_party", pin: .top)
        pHome.badge("ZeroGamer_VN", x: pad + 102, y: 20, w: 124, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("● Online · PS5 Pro", x: pad + 102, y: 38, w: 124, h: 14, style: .plainText, tone: .green, pin: .top)
        pHome.icon("headphones", x: cw - pad - 54, y: 27, size: 19, tone: .cyan, tap: .openSheet, targetPage: "ps_sh_party", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "ps_home", altText: "PSN · Unlocked Platinum Trophy 🏆", altTone: .amber, toast: "You earned 'Be Greater. Together.' in Marvel's Spider-Man 2!", pin: .top)

        pHome.frame(.heroCard, x: midX, y: 112, w: fullW, h: 86, radius: 16, tap: .openSheet, targetPage: "ps_sh_trophy")
        pHome.icon("trophy.fill", x: pad + 28, y: 112, size: 26, tone: .amber)
        pHome.badge("Level 342 · 84% to 343", x: pad + 132, y: 94, w: 174, h: 18, style: .plainText, tone: .onColor)
        pHome.badge("🏆 14 Plat  ·  🥇 88  ·  🥈 246  ·  🥉 612", x: pad + 178, y: 120, w: fullW - 68, h: 15, style: .plainText, tone: .cyan)
        pHome.frame(.progressThin, x: midX + 20, y: 142, w: fullW - 70, h: 6)

        pHome.badge("Recently Played on PS5", x: pad + 88, y: 182, w: 176, h: 19, style: .plainText, tone: .onColor)
        pHome.frame(.posterCard, x: midX, y: 318, w: fullW, h: 236, accent: true, radius: 18, tap: .navigatePage, targetPage: "ps_lib")
        pHome.badge("PS5 PRO ENHANCED", x: pad + 78, y: 224, w: 136, h: 20, style: .solidPill, tone: .accent)
        pHome.badge("Spider-Man 2 · 84%", x: pad + 106, y: 332, w: 186, h: 24, style: .plainText, tone: .onColor)
        pHome.badge("42h played · 38/42 Trophies unlocked", x: pad + 148, y: 360, w: 268, h: 15, style: .plainText, tone: .onColor)
        pHome.badge("▶ Play on Console", x: midX, y: 404, w: fullW - 28, h: 40, style: .solidPill, tone: .onColor, tap: .showLoadingThen, targetPage: "ps_lib", altText: "Waking up PS5 Pro Console...", toast: "Launched Spider-Man 2 on PS5 Pro ✓")

        pHome.badge("Friends Online (6)", x: pad + 72, y: 468, w: 144, h: 19, style: .plainText, tone: .onColor)
        let frs = [("Minh_PS5", "GTA VI"), ("Vy_Pro", "Astro Bot"), ("Bao_T1", "FC 26"), ("Nam_Dev", "Elden Ring")]
        for (i, f) in frs.enumerated() {
            let fx = pad + 56.0 + Double(i) * 116.0
            pHome.frame(.bentoSquare, x: fx, y: 540, w: 108, h: 98, radius: 14, tap: .openSheet, targetPage: "ps_sh_party", hScroll: "ps_friends")
            pHome.frame(.avatarStory, x: fx, y: 518, w: 38, h: 38, hScroll: "ps_friends")
            pHome.badge(f.0, x: fx, y: 552, w: 96, h: 16, style: .plainText, tone: .onColor, hScroll: "ps_friends")
            pHome.badge(f.1, x: fx, y: 572, w: 96, h: 14, style: .plainText, tone: .cyan, hScroll: "ps_friends")
        }

        pHome.frame(.richRow, x: midX, y: 656, w: fullW, h: 74, radius: 16, tap: .navigatePage, targetPage: "ps_store")
        pHome.icon("crown.fill", x: pad + 26, y: 656, size: 22, tone: .amber)
        pHome.badge("PlayStation Plus Extra", x: pad + 138, y: 644, w: 184, h: 19, style: .plainText, tone: .amber)
        pHome.badge("3 Free Monthly Games Ready to Claim", x: pad + 168, y: 668, w: 244, h: 15, style: .plainText, tone: .muted)
        addPSDock(pHome, active: 0)

        let pStore = PageCraft(id: "ps_store", name: "PS Store", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pStore.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pStore.badge("PlayStation Store", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let games = [("GTA VI · Pre-Order", "$69.99"), ("Astro Bot · GOTY", "$49.99"), ("Ghost of Yotei", "$69.99"), ("God of War · -50%", "$29.99")]
        for (idx, g) in games.enumerated() {
            let r = idx / 2; let c = idx % 2
            let gx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let gy = 166.0 + Double(r) * 204.0
            pStore.frame(.posterCard, x: gx, y: gy, w: halfW, h: 148, accent: idx == 0, radius: 14, tap: .showLoadingThen, targetPage: "ps_lib", altText: "Adding to PS5 Download Queue...", toast: "Queued \(g.0) to PS5 Pro ✓")
            pStore.badge(g.0, x: gx, y: gy + 90, w: halfW - 6, h: 17, style: .plainText, tone: .onColor)
            pStore.badge(g.1, x: gx, y: gy + 108, w: halfW - 6, h: 15, style: .plainText, tone: .cyan)
        }
        addPSDock(pStore, active: 2)

        let pLib = PageCraft(id: "ps_lib", name: "Game Library", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pLib.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pLib.badge("Game Library (48)", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pLib.badge("PS5 SSD Storage · 780 / 825 GB", x: midX, y: 82, w: fullW, h: 28, style: .softPill, tone: .amber)
        pLib.badge("Download 140 GB Game (Test Full SSD)", x: midX, y: 134, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "PS5 Console Storage Full", toast: "Cần giải phóng thêm 95 GB trên SSD PS5 Pro để tải game từ xa!")
        addPSDock(pLib, active: 3)

        let pExp = PageCraft(id: "ps_explore", name: "Explore PSN", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pExp.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pExp.badge("Official News", x: pad + 68, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pExp.frame(.videoPlayer, x: midX, y: 176, w: fullW, h: 196, accent: true, radius: 14)
        pExp.badge("State of Play 2026 · Official Trailer", x: pad + 148, y: 298, w: fullW - 24, h: 19, style: .plainText, tone: .onColor)
        addPSDock(pExp, active: 1)

        let pSrch = PageCraft(id: "ps_search", name: "Search PSN", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        let psSId = pSrch.frame(.searchBar, id: "ps_srch_in", x: midX, y: 27, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Search PS5 Games, Players, Add-ons...")
        pSrch.badge("Test Empty Search", x: midX, y: 84, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: psSId, toast: "Enter game title or PSN ID to search!")
        addPSDock(pSrch, active: 4)

        let shParty = PageCraft(id: "ps_sh_party", name: "Party Voice Chat", kind: .sheet, sheetHeight: 270)
        shParty.badge("PS5 Party Voice · 3 Online", x: pad + 114, y: 32, w: 214, h: 20, style: .plainText, tone: .cyan)
        shParty.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shParty.badge("Join Party Voice Chat", x: midX, y: 106, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .goBack, toast: "Joined PS5 Party Voice ✓")
        shParty.badge("Mute Mic", x: midX, y: 164, w: fullW, h: 40, style: .outlinePill, tone: .amber, tap: .toggleState, altText: "Mic Muted 🔇", altTone: .red)

        let shTr = PageCraft(id: "ps_sh_trophy", name: "Trophy Showcase", kind: .sheet, sheetHeight: 250)
        shTr.badge("Platinum Trophies (14)", x: pad + 102, y: 32, w: 194, h: 20, style: .plainText, tone: .amber)
        shTr.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shTr.badge("🏆 Spider-Man 2 · Ultra Rare 4.2%", x: midX, y: 104, w: fullW, h: 42, style: .softPill, tone: .cyan, tap: .goBack)

        return [pHome.build(), pStore.build(), pLib.build(), pExp.build(), pSrch.build(), shParty.build(), shTr.build()]
    }
}
