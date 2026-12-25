import SwiftUI

extension AppTemplateBuilder {
    static func buildAppleMusicApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addAMDock(_ p: PageCraft, active: Int, showMini: Bool = true) {
            if showMini {
                let mpY = dockY - 58.0
                p.frame(.miniPlayerBar, x: midX, y: mpY, w: fullW, h: 52, radius: 14, tap: .navigatePage, targetPage: "am_playing", pin: .bottom)
                p.badge("Starlight · Dolby Atmos", x: pad + 132, y: mpY - 8, w: 164, h: 17, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "am_playing", pin: .bottom)
                p.badge("Apple Music · Lossless", x: pad + 124, y: mpY + 10, w: 148, h: 14, style: .plainText, tone: .accent, pin: .bottom)
                p.icon("play.fill", x: cw - pad - 54, y: mpY, size: 18, tone: .onColor, tap: .toggleState, altSymbol: "pause.fill", altTone: .accent, pin: .bottom)
                p.icon("forward.fill", x: cw - pad - 22, y: mpY, size: 18, tone: .onColor, tap: .showToast, toast: "Next Track ⏭", pin: .bottom)
            }
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "am_home"),
                ("square.grid.2x2.fill", "New", "am_new"),
                ("dot.radiowaves.left.and.right", "Radio", "am_radio"),
                ("music.note.list", "Library", "am_lib"),
                ("magnifyingglass", "Search", "am_search")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "am_home", name: "Apple Music · Home", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Home", x: pad + 38, y: 27, w: 74, h: 28, style: .plainText, tone: .onColor, pin: .top)
        pHome.frame(.avatarStory, x: cw - pad - 18, y: 27, w: 34, h: 34, tap: .showPushBanner, targetPage: "am_playing", altText: "Apple Music · New Spatial Album", altTone: .red, toast: "Midnight Synth (Dolby Atmos) is now available in your Library!", pin: .top)

        pHome.badge("Top Picks for You", x: pad + 82, y: 80, w: 162, h: 22, style: .plainText, tone: .onColor)
        let cardW = 248.0
        let picks = [("Made for You", "Favorites Mix", "Updated every Tuesday"), ("Spatial Audio", "Dolby Atmos Hits", "Immersive 3D Sound"), ("New Release", "V-Pop Replay 2026", "Top Vietnamese Singles")]
        for (i, pk) in picks.enumerated() {
            let px = pad + cardW / 2.0 + Double(i) * (cardW + 12.0)
            pHome.badge(pk.0, x: px - cardW / 2.0 + 56, y: 112, w: 112, h: 15, style: .plainText, tone: .muted, hScroll: "am_picks")
            pHome.frame(.posterCard, x: px, y: 264, w: cardW, h: 272, accent: i == 0, radius: 16, tap: .navigatePage, targetPage: "am_playing", hScroll: "am_picks")
            pHome.badge(pk.1, x: px, y: 342, w: cardW - 24, h: 22, style: .plainText, tone: .onColor, hScroll: "am_picks")
            pHome.badge(pk.2, x: px, y: 368, w: cardW - 24, h: 15, style: .plainText, tone: .onColor, hScroll: "am_picks")
        }

        pHome.badge("Recently Played >", x: pad + 82, y: 432, w: 162, h: 22, style: .plainText, tone: .onColor)
        let recSq = 136.0
        let recs = ["Midnight Synth", "Chill Mix", "Acoustic VN", "Focus Beats"]
        for (i, r) in recs.enumerated() {
            let rx = pad + recSq / 2.0 + Double(i) * (recSq + 12.0)
            pHome.frame(.mediaSquare, x: rx, y: 524, w: recSq, h: recSq, accent: i == 0, radius: 12, tap: .navigatePage, targetPage: "am_playing", hScroll: "am_rec")
            pHome.badge(r, x: rx, y: 608, w: recSq, h: 16, style: .plainText, tone: .onColor, hScroll: "am_rec")
        }

        pHome.badge("Stations for You", x: pad + 72, y: 654, w: 144, h: 20, style: .plainText, tone: .onColor)
        pHome.frame(.richRow, x: midX, y: 716, w: fullW, h: 74, radius: 16, tap: .navigatePage, targetPage: "am_radio")
        pHome.icon("dot.radiowaves.left.and.right", x: pad + 28, y: 716, size: 22, tone: .accent, motion: .pulse)
        pHome.badge("Apple Music 1 · Live Radio", x: pad + 152, y: 704, w: 202, h: 19, style: .plainText, tone: .onColor)
        pHome.badge("Worldwide · Lossless 24-bit/192kHz", x: pad + 168, y: 728, w: 234, h: 15, style: .plainText, tone: .muted)
        addAMDock(pHome, active: 0)

        let pPlay = PageCraft(id: "am_playing", name: "Now Playing", builtHeight: ch, topBleed: true, bottomBleed: false)
        pPlay.icon("chevron.down", x: midX, y: 24, size: 19, tone: .muted, tap: .goBack, pin: .top)
        pPlay.frame(.mediaSquare, x: midX, y: 192, w: 264, h: 264, accent: true, radius: 18)
        pPlay.badge("Starlight (Spatial Audio)", x: pad + 114, y: 358, w: 218, h: 24, style: .plainText, tone: .onColor)
        pPlay.badge("ZERO Beats · Lossless", x: pad + 92, y: 384, w: 174, h: 17, style: .plainText, tone: .accent)
        pPlay.icon("star", x: cw - pad - 20, y: 368, size: 22, tone: .muted, tap: .toggleState, altSymbol: "star.fill", altTone: .accent)
        pPlay.frame(.sliderThin, x: midX, y: 424, w: fullW, h: 22)
        pPlay.badge("DOLBY ATMOS · LOSSLESS", x: midX, y: 454, w: 174, h: 20, style: .softPill, tone: .muted)
        pPlay.icon("backward.fill", x: midX - 78, y: 506, size: 28, tone: .onColor, tap: .showToast, toast: "Previous Track ⏮")
        pPlay.icon("pause.fill", x: midX, y: 506, size: 42, tone: .onColor, tap: .toggleState, altSymbol: "play.fill", altTone: .accent)
        pPlay.icon("forward.fill", x: midX + 78, y: 506, size: 28, tone: .onColor, tap: .showToast, toast: "Next Track ⏭")
        pPlay.icon("captions.bubble.fill", x: pad + 42, y: ch - 44, size: 22, tone: .accent, tap: .openSheet, targetPage: "am_sh_lyrics", pin: .bottom)
        pPlay.icon("airplayvideo", x: midX, y: ch - 44, size: 22, tone: .onColor, tap: .openSheet, targetPage: "am_sh_airplay", pin: .bottom)
        pPlay.icon("music.note.list", x: cw - pad - 42, y: ch - 44, size: 22, tone: .onColor, tap: .openSheet, targetPage: "am_sh_lyrics", pin: .bottom)

        let pNew = PageCraft(id: "am_new", name: "New Music", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNew.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNew.badge("New", x: pad + 34, y: 27, w: 66, h: 26, style: .plainText, tone: .onColor, pin: .top)
        pNew.frame(.posterCard, x: midX, y: 176, w: fullW, h: 210, accent: true, radius: 16, tap: .navigatePage, targetPage: "am_playing")
        pNew.badge("Top 100: Vietnam", x: pad + 92, y: 244, w: 164, h: 22, style: .plainText, tone: .onColor)
        addAMDock(pNew, active: 1)

        let pRad = PageCraft(id: "am_radio", name: "Apple Radio", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pRad.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRad.badge("Radio", x: pad + 40, y: 27, w: 78, h: 26, style: .plainText, tone: .onColor, pin: .top)
        pRad.frame(.heroCard, x: midX, y: 152, w: fullW, h: 156, accent: true, radius: 16, tap: .showLoadingThen, targetPage: "am_playing", altText: "Tuning Apple Music 1...", toast: "Streaming Apple Music 1 Live ✓")
        pRad.badge("LIVE · Apple Music 1", x: pad + 88, y: 102, w: 156, h: 22, style: .dotPill, tone: .onColor, motion: .pulse)
        addAMDock(pRad, active: 2)

        let pLib = PageCraft(id: "am_lib", name: "Library", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pLib.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pLib.badge("Library", x: pad + 48, y: 27, w: 92, h: 26, style: .plainText, tone: .onColor, pin: .top)
        pLib.badge("Sync iCloud Music (Test lỗi)", x: midX, y: 102, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Apple Music Subscription Expired", toast: "Gia hạn Apple Music 65.000đ/tháng để đồng bộ thư viện Lossless!")
        addAMDock(pLib, active: 3)

        let pSrch = PageCraft(id: "am_search", name: "Search Music", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.badge("Search", x: pad + 48, y: 22, w: 92, h: 24, style: .plainText, tone: .onColor, pin: .top)
        let amSId = pSrch.frame(.searchBar, id: "am_srch_in", x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Artists, Songs, Lyrics, and More")
        pSrch.badge("Test Empty Search", x: midX, y: 118, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: amSId, toast: "Enter song title or lyrics to search!")
        addAMDock(pSrch, active: 4)

        let shLyr = PageCraft(id: "am_sh_lyrics", name: "Time-Synced Lyrics", kind: .sheet, sheetHeight: 300)
        shLyr.badge("Apple Music Sing · Lyrics", x: pad + 106, y: 32, w: 200, h: 20, style: .plainText, tone: .accent)
        shLyr.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shLyr.badge("Floating through the midnight glow...", x: midX, y: 106, w: fullW - 12, h: 24, style: .plainText, tone: .onColor)
        shLyr.badge("Every heartbeat synced in Spatial 3D", x: midX, y: 150, w: fullW - 12, h: 20, style: .plainText, tone: .muted)
        shLyr.badge("Close", x: midX, y: 228, w: fullW, h: 40, style: .softPill, tone: .accent, tap: .goBack)

        let shAir = PageCraft(id: "am_sh_airplay", name: "AirPlay Audio", kind: .sheet, sheetHeight: 260)
        shAir.badge("AirPlay & Bluetooth", x: pad + 92, y: 32, w: 172, h: 20, style: .plainText, tone: .onColor)
        shAir.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shAir.badge("iPhone · Spatial Head Tracking ✓", x: midX, y: 102, w: fullW, h: 44, style: .softPill, tone: .accent, tap: .goBack)
        shAir.badge("HomePod mini · Living Room", x: midX, y: 160, w: fullW, h: 44, style: .outlinePill, tone: .neutral, tap: .goBack, toast: "Connected AirPlay to HomePod ✓")

        return [pHome.build(), pPlay.build(), pNew.build(), pRad.build(), pLib.build(), pSrch.build(), shLyr.build(), shAir.build()]
    }
}
