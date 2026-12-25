import SwiftUI

extension AppTemplateBuilder {
    static func buildBlackCardApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addBCDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("creditcard.fill", "Black Card", "bc_home"),
                ("crown.fill", "Concierge", "bc_concierge"),
                ("sparkles", "Rewards", "bc_rewards"),
                ("lock.shield.fill", "Security", "bc_security")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .amber : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .amber : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "bc_home", name: "Black Card · VIP", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("CENTURION · BLACK", x: pad + 88, y: 27, w: 170, h: 20, style: .plainText, tone: .amber, pin: .top)
        pHome.icon("qrcode", x: cw - pad - 18, y: 27, size: 20, tone: .onColor, tap: .openSheet, targetPage: "bc_sh_lounge", pin: .top)

        pHome.frame(.bankCard, x: midX, y: 172, w: fullW, h: 204, accent: false, radius: 20, border: .bold)
        pHome.badge("CARBON TITANIUM", x: pad + 78, y: 98, w: 132, h: 16, style: .plainText, tone: .amber)
        pHome.badge("UNLIMITED", x: cw - pad - 54, y: 98, w: 84, h: 20, style: .outlinePill, tone: .amber)
        let bcNumId = pHome.badge("••••  ••••  ••••  9999", id: "bc_card_num", x: pad + 114, y: 178, w: 204, h: 22, style: .plainText, tone: .onColor, tap: .toggleState, altText: "4999  8820  7741  9999", altTone: .amber)
        pHome.icon("eye.fill", x: cw - pad - 24, y: 178, size: 19, tone: .muted, tap: .toggleState, targetPiece: bcNumId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("HUYNH NGUYEN · MEMBER SINCE 2024", x: pad + 132, y: 240, w: 244, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 356, w: halfW, h: 132, radius: 18, tap: .navigatePage, targetPage: "bc_security")
        pHome.frame(.ringGauge, x: pad + halfW / 2, y: 342, w: 68, h: 68, placeholder: "18")
        pHome.badge("18%", x: pad + halfW / 2, y: 342, w: 46, h: 16, style: .plainText, tone: .amber)
        pHome.badge("$18.4K / $100K", x: pad + halfW / 2, y: 398, w: halfW - 12, h: 16, style: .plainText, tone: .neutral)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 356, w: halfW, h: 132, radius: 18, tap: .navigatePage, targetPage: "bc_rewards")
        pHome.icon("crown.fill", x: cw - pad - halfW / 2, y: 326, size: 24, tone: .amber)
        pHome.badge("482,500 pts", x: cw - pad - halfW / 2, y: 362, w: halfW - 12, h: 22, style: .plainText, tone: .onColor)
        pHome.badge("Black Rewards", x: cw - pad - halfW / 2, y: 392, w: halfW - 12, h: 15, style: .plainText, tone: .muted)

        pHome.badge("24/7 Private Concierge", x: pad + 88, y: 452, w: 174, h: 19, style: .plainText, tone: .onColor)
        let conc: [(String, String, String)] = [
            ("airplane", "Lounge Pass", "bc_sh_lounge"),
            ("fork.knife", "Michelin", "bc_concierge"),
            ("crown.fill", "Private Jet", "bc_concierge"),
            ("shield.fill", "Card Lock", "bc_security")
        ]
        let qW = (fullW - 24) / 4.0
        for (i, c) in conc.enumerated() {
            let cx = pad + Double(i) * (qW + 8) + qW / 2.0
            let isSh = c.2.hasPrefix("bc_sh")
            pHome.frame(.shortcutTile, x: cx, y: 512, w: qW, h: 74, radius: 16, tap: isSh ? .openSheet : .navigatePage, targetPage: c.2)
            pHome.icon(c.0, x: cx, y: 500, size: 20, tone: .amber)
            pHome.badge(c.1, x: cx, y: 530, w: qW - 4, h: 14, style: .plainText, tone: .neutral)
        }

        pHome.badge("Recent Charges", x: pad + 62, y: 582, w: 120, h: 19, style: .plainText, tone: .onColor)
        let charges = [("Four Seasons Resort", "5x Travel Points · Today", "$4,280.00"), ("Emirates First Class", "Lounge Included · 23/12", "$8,950.00")]
        for (i, chg) in charges.enumerated() {
            let cy = 638.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: cy, w: fullW, h: 66, radius: 16)
            pHome.badge(chg.0, x: pad + 106, y: cy - 11, w: 174, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(chg.1, x: pad + 112, y: cy + 11, w: 186, h: 15, style: .plainText, tone: .amber)
            pHome.badge(chg.2, x: cw - pad - 50, y: cy, w: 86, h: 19, style: .plainText, tone: .onColor)
        }
        addBCDock(pHome, active: 0)

        let pCon = PageCraft(id: "bc_concierge", name: "VIP Concierge", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCon.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCon.badge("24/7 Concierge Desk", x: pad + 92, y: 27, w: 178, h: 20, style: .plainText, tone: .amber, pin: .top)
        pCon.badge("Test Alert", x: cw - pad - 44, y: 27, w: 80, h: 24, style: .solidPill, tone: .amber, tap: .showPushBanner, targetPage: "bc_home", altText: "Black Concierge · Table Confirmed", altTone: .amber, toast: "Private VIP table for 4 reserved at Capella Michelin tonight at 20:00!", pin: .top)
        let bcReqId = pCon.frame(.inputField, id: "bc_req_in", x: midX, y: 102, w: fullW, h: 48, radius: 14, placeholder: "Request jet charter, dining, VIP tickets...")
        pCon.badge("Test Empty", x: pad + halfW / 2, y: 174, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: bcReqId, toast: "Enter your Concierge request details!")
        pCon.badge("Assign Butler", x: cw - pad - halfW / 2, y: 174, w: halfW, h: 42, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "bc_home", altText: "Connecting Dedicated Butler...", toast: "Dedicated Concierge assigned (< 1 min) ✓")
        addBCDock(pCon, active: 1)

        let pRew = PageCraft(id: "bc_rewards", name: "Black Rewards", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pRew.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRew.badge("482,500 Points", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .amber, pin: .top)
        pRew.badge("Redeem Private Jet Upgrade", x: midX, y: 102, w: fullW, h: 46, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "bc_home", altText: "Redeeming 150,000 pts...", toast: "First Class Upgrade Voucher issued ✓")
        addBCDock(pRew, active: 2)

        let pSec = PageCraft(id: "bc_security", name: "Card Security", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSec.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSec.badge("Carbon Card Security", x: pad + 98, y: 27, w: 190, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSec.frame(.singleRow, x: midX, y: 102, w: fullW, h: 54, radius: 14)
        pSec.badge("International Spending", x: pad + 106, y: 102, w: 184, h: 18, style: .plainText, tone: .onColor)
        pSec.frame(.switchToggle, x: cw - pad - 36, y: 102, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        pSec.badge("Request $250K Limit Increase", x: midX, y: 178, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Private Banker Review Required", toast: "Limits above $100,000 require direct Private RM biometric approval!")
        addBCDock(pSec, active: 3)

        let pStmt = PageCraft(id: "bc_stmt", name: "Statements", builtHeight: ch, topBleed: true, bottomBleed: true)
        pStmt.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pStmt.badge("Statements", x: midX, y: 27, w: 132, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addBCDock(pStmt, active: 0)

        let shLng = PageCraft(id: "bc_sh_lounge", name: "Airport Lounge Pass", kind: .sheet, sheetHeight: 320)
        shLng.badge("Centurion Lounge Pass", x: pad + 102, y: 32, w: 192, h: 20, style: .plainText, tone: .amber)
        shLng.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shLng.frame(.qrMiniBox, x: midX, y: 142, w: 152, h: 152)
        shLng.badge("VIP Access · +2 Complimentary Guests", x: midX, y: 254, w: fullW, h: 36, style: .softPill, tone: .amber, tap: .goBack)

        let shPay = PageCraft(id: "bc_sh_pay", name: "Pay Statement", kind: .sheet, sheetHeight: 240)
        shPay.badge("Pay Carbon Statement", x: midX, y: 32, w: 184, h: 20, style: .plainText, tone: .onColor)
        shPay.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shPay.badge("Pay Full Balance · $18,400", x: midX, y: 112, w: fullW, h: 44, style: .solidPill, tone: .amber, tap: .goBack, toast: "Statement paid in full ✓")

        return [pHome.build(), pCon.build(), pRew.build(), pSec.build(), pStmt.build(), shLng.build(), shPay.build()]
    }
}
