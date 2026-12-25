import SwiftUI

extension AppTemplateBuilder {
    static func buildNintendoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addNinDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("bag.fill", "eShop", "ns_home"),
                ("tag.fill", "Deals", "ns_deals"),
                ("clock.arrow.circlepath", "Activity", "ns_activity"),
                ("person.2.fill", "Online", "ns_online")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. NINTENDO SWITCH eSHOP (RED TOP BAR #E60012 · GOLD POINTS · FEATURED DEALS · RETRO N64!)
        let pHome = PageCraft(id: "ns_home", name: "Nintendo · eShop", contentHeight: 960, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Nintendo eShop", x: pad + 78, y: 27, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("🪙 840 Gold", x: cw - pad - 54, y: 27, w: 96, h: 24, style: .solidPill, tone: .onColor, tap: .showPushBanner, targetPage: "ns_deals", altText: "Nintendo · Mario Kart Sale -33%!", altTone: .red, toast: "Wishlist game 'Mario Kart 8 Deluxe' is now 33% off on eShop!", pin: .top)

        let nsSrchId = pHome.frame(.searchBar, id: "ns_srch_in", x: midX, y: 80, w: fullW, h: 38, placeholder: "Search Mario, Zelda, Pokémon, Switch 2...")

        // Featured Joy-Con Split Banner
        pHome.frame(.mediumBanner, x: midX, y: 174, w: fullW, h: 128, accent: true, radius: 18, tap: .openSheet, targetPage: "ns_sh_buy")
        pHome.badge("SWITCH EXCLUSIVE", x: pad + 78, y: 132, w: 132, h: 20, style: .solidPill, tone: .onColor)
        pHome.badge("Zelda: Tears of the Kingdom", x: pad + 138, y: 168, w: 256, h: 22, style: .plainText, tone: .onColor)
        pHome.badge("Download to Switch · $59.99", x: pad + 114, y: 198, w: 204, h: 16, style: .plainText, tone: .onColor)

        // 2x2 Featured Switch Games Grid with Red Sale Pills
        pHome.badge("Best Sellers & Great Deals", x: pad + 98, y: 266, w: 194, h: 19, style: .plainText, tone: .neutral)
        let nsGames = [("Mario Kart 8", "$39.99", "-33%"), ("Pokémon Legends", "$59.99", "NEW"), ("Super Mario Wonder", "$44.99", "-25%"), ("Animal Crossing", "$49.99", "HOT")]
        for (idx, g) in nsGames.enumerated() {
            let r = idx / 2; let c = idx % 2
            let gx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let gy = 368.0 + Double(r) * 198.0
            pHome.frame(.mediaSquare, x: gx, y: gy, w: halfW, h: 140, accent: idx == 0, radius: 16, tap: .openSheet, targetPage: "ns_sh_buy")
            pHome.badge(g.2, x: gx - halfW / 2 + 30, y: gy - 50, w: 48, h: 20, style: .solidPill, tone: idx == 1 ? .cyan : .red)
            pHome.badge(g.0, x: gx, y: gy + 84, w: halfW - 6, h: 17, style: .plainText, tone: .neutral)
            pHome.badge(g.1, x: gx, y: gy + 102, w: halfW - 6, h: 15, style: .plainText, tone: .accent)
        }
        pHome.badge("Test Empty Search", x: midX, y: 716, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: nsSrchId, toast: "Type a Nintendo title to search eShop!")
        addNinDock(pHome, active: 0)

        let pDeals = PageCraft(id: "ns_deals", name: "eShop Deals", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDeals.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Great Deals · Up to -70%", x: pad + 106, y: 27, w: 206, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.richRow, x: midX, y: 102, w: fullW, h: 72, radius: 16, tap: .openSheet, targetPage: "ns_sh_buy")
        pDeals.badge("Mario Kart 8 Deluxe · -33%", x: pad + 126, y: 90, w: 214, h: 19, style: .plainText, tone: .neutral)
        pDeals.badge("$39.99 · Ends in 2 days", x: pad + 106, y: 114, w: 176, h: 15, style: .plainText, tone: .accent)
        addNinDock(pDeals, active: 1)

        let pAct = PageCraft(id: "ns_activity", name: "Play Activity", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Switch Play Activity", x: pad + 92, y: 27, w: 178, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAct.frame(.metricChart, x: midX, y: 148, w: fullW, h: 146, radius: 16)
        pAct.badge("Zelda: 145 hrs  ·  Mario Kart: 82 hrs", x: midX, y: 254, w: fullW, h: 20, style: .softPill, tone: .cyan)
        addNinDock(pAct, active: 2)

        let pOnl = PageCraft(id: "ns_online", name: "Switch Online", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pOnl.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pOnl.badge("Nintendo Switch Online", x: pad + 106, y: 27, w: 204, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pOnl.badge("Test Region Lock Notice", x: midX, y: 104, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "eShop Region Mismatch", toast: "Tài khoản Nintendo đang ở khu vực US. Đổi vùng sang JP/VN trong Nintendo Account để nạp mã vùng tương ứng!")
        addNinDock(pOnl, active: 3)

        let shBuy = PageCraft(id: "ns_sh_buy", name: "Buy eShop Game", kind: .sheet, sheetHeight: 260)
        shBuy.badge("Proceed to Purchase", x: pad + 92, y: 32, w: 174, h: 20, style: .plainText, tone: .neutral)
        shBuy.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shBuy.badge("Use 840 Gold Points (-$8.40)", x: midX, y: 98, w: fullW, h: 36, style: .softPill, tone: .amber)
        shBuy.badge("Buy & Download to Switch", x: midX, y: 168, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ns_activity", altText: "Sending download to Switch...", toast: "Downloading on your Nintendo Switch ✓")

        return [pHome.build(), pDeals.build(), pAct.build(), pOnl.build(), shBuy.build()]
    }
}
