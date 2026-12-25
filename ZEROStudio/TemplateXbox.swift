import SwiftUI

extension AppTemplateBuilder {
    static func buildXboxApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addXboxDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("gamecontroller.fill", "Game Pass", "xb_home"),
                ("icloud.fill", "Cloud", "xb_cloud"),
                ("trophy.fill", "Gamerscore", "xb_score"),
                ("person.2.fill", "Social", "xb_social")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .green : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .green : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. XBOX GAME PASS ULTIMATE HUB (GAMERSCORE + CLOUD PLAY BANNER + DAY-ONE RELEASES!)
        let pHome = PageCraft(id: "xb_home", name: "Xbox · Game Pass", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("XBOX", x: pad + 34, y: 27, w: 66, h: 24, style: .plainText, tone: .green, pin: .top)
        pHome.badge("ULTIMATE", x: pad + 114, y: 27, w: 80, h: 20, style: .solidPill, tone: .accent, pin: .top)
        pHome.badge("48,920 G", x: cw - pad - 88, y: 27, w: 82, h: 22, style: .softPill, tone: .green, tap: .navigatePage, targetPage: "xb_score", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "xb_score", altText: "Xbox · Achievement Unlocked! +100G", altTone: .green, toast: "Forza Horizon 6: Won Midnight Drift Championship!", pin: .top)

        // Cloud Gaming Hero Card (Xbox Signature Feature!)
        pHome.frame(.mediumBanner, x: midX, y: 144, w: fullW, h: 146, accent: true, radius: 16, tap: .navigatePage, targetPage: "xb_cloud")
        pHome.badge("CLOUD GAMING · BETA", x: pad + 88, y: 94, w: 156, h: 20, style: .solidPill, tone: .green)
        pHome.badge("Chơi Game AAA Không Cần Tải", x: pad + 144, y: 132, w: 264, h: 22, style: .plainText, tone: .onColor)
        pHome.badge("Forza · Halo · Call of Duty · 60fps trên iPhone", x: pad + 158, y: 158, w: 292, h: 15, style: .plainText, tone: .onColor)
        pHome.badge("▶ Play with Cloud", x: pad + 88, y: 192, w: 152, h: 30, style: .solidPill, tone: .onColor, tap: .showLoadingThen, targetPage: "xb_cloud", altText: "Connecting Xbox Cloud Blade...", toast: "Cloud Stream ready at 1080p60 ✓")

        // Day One Releases Horizontal Posters
        pHome.badge("Day One on Game Pass", x: pad + 88, y: 246, w: 174, h: 19, style: .plainText, tone: .onColor)
        let pW = 142.0
        let xbGames = [("Forza Horizon 6", "Cloud · X|S"), ("DOOM: Dark Ages", "Day One"), ("Fable 2026", "RPG · Cloud"), ("Halo Infinite", "Multiplayer")]
        for (i, g) in xbGames.enumerated() {
            let gx = pad + pW / 2.0 + Double(i) * (pW + 10.0)
            pHome.frame(.posterCard, x: gx, y: 356, w: pW, h: 176, accent: i == 0, radius: 12, tap: .openSheet, targetPage: "xb_sh_remote", hScroll: "xb_day1")
            pHome.badge(g.0, x: gx, y: 408, w: pW - 12, h: 17, style: .plainText, tone: .onColor, hScroll: "xb_day1")
            pHome.badge(g.1, x: gx, y: 430, w: pW - 12, h: 14, style: .plainText, tone: .green, hScroll: "xb_day1")
        }

        // Xbox Series X Remote Console Status
        pHome.badge("My Console · Xbox Series X", x: pad + 104, y: 478, w: 204, h: 19, style: .plainText, tone: .onColor)
        pHome.frame(.richRow, x: midX, y: 540, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "xb_sh_remote")
        pHome.icon("gamecontroller.fill", x: pad + 26, y: 540, size: 22, tone: .green)
        pHome.badge("Xbox Series X · Standby Ready", x: pad + 158, y: 528, w: 214, h: 18, style: .plainText, tone: .onColor)
        pHome.badge("Quick Resume: 4 games · 512 GB free", x: pad + 168, y: 552, w: 234, h: 15, style: .plainText, tone: .muted)
        pHome.badge("Remote", x: cw - pad - 40, y: 540, w: 64, h: 28, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "xb_sh_remote")

        // Quests & Rewards Points
        pHome.badge("Game Pass Quests · +500 pts", x: pad + 114, y: 610, w: 220, h: 19, style: .plainText, tone: .onColor)
        pHome.frame(.singleRow, x: midX, y: 662, w: fullW, h: 56, radius: 12, tap: .showToast, toast: "Claimed +100 Microsoft Rewards pts ✓")
        pHome.badge("Play any Game Pass title (1/1)", x: pad + 132, y: 662, w: 224, h: 17, style: .plainText, tone: .onColor)
        pHome.badge("Claim", x: cw - pad - 38, y: 662, w: 62, h: 28, style: .solidPill, tone: .green)
        addXboxDock(pHome, active: 0)

        // 2. CLOUD GAMING · 3. GAMERSCORE ACHIEVEMENTS · 4. SOCIAL
        let pCld = PageCraft(id: "xb_cloud", name: "Cloud Gaming", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCld.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCld.badge("Xbox Cloud Gaming", x: pad + 88, y: 27, w: 170, h: 22, style: .plainText, tone: .green, pin: .top)
        pCld.frame(.videoPlayer, x: midX, y: 174, w: fullW, h: 196, accent: true, radius: 14)
        pCld.badge("Test No Controller Error", x: midX, y: 306, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Bluetooth Controller Not Detected", toast: "Kết nối tay cầm Xbox Wireless qua Bluetooth hoặc bật Touch Controls để chơi Cloud!")
        addXboxDock(pCld, active: 1)

        let pScr = PageCraft(id: "xb_score", name: "Gamerscore", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pScr.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScr.badge("48,920 Gamerscore", x: pad + 92, y: 27, w: 178, h: 22, style: .plainText, tone: .green, pin: .top)
        pScr.frame(.heroCard, x: midX, y: 138, w: fullW, h: 120, radius: 14)
        pScr.badge("Monthly Leaderboard · #1", x: pad + 114, y: 106, w: 204, h: 19, style: .plainText, tone: .amber)
        pScr.frame(.progressThin, x: midX, y: 158, w: fullW - 28, h: 10, motion: .progressRun)
        addXboxDock(pScr, active: 2)

        let pSoc = PageCraft(id: "xb_social", name: "Xbox Social", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSoc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSoc.badge("Xbox Friends", x: pad + 68, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let xbSId = pSoc.frame(.searchBar, id: "xb_find_in", x: midX, y: 82, w: fullW, h: 36, placeholder: "Find Gamertag (e.g. MasterChief#117)...")
        pSoc.badge("Test Empty Tag", x: midX, y: 136, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: xbSId, toast: "Enter a Gamertag to invite to Party!")
        addXboxDock(pSoc, active: 3)

        let shRem = PageCraft(id: "xb_sh_remote", name: "Xbox Remote Play", kind: .sheet, sheetHeight: 260)
        shRem.badge("Xbox Series X · Remote Play", x: pad + 114, y: 32, w: 218, h: 20, style: .plainText, tone: .green)
        shRem.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shRem.badge("Start Remote Play on iPhone", x: midX, y: 104, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "xb_cloud", altText: "Connecting to Xbox Series X...", toast: "Remote Play streaming 1080p60 ✓")
        shRem.badge("Install to Console", x: midX, y: 164, w: fullW, h: 42, style: .outlinePill, tone: .green, tap: .goBack, toast: "Download started on Series X ✓")

        return [pHome.build(), pCld.build(), pScr.build(), pSoc.build(), shRem.build()]
    }
}
