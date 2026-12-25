import SwiftUI

extension AppTemplateBuilder {
    static func buildWiseApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addWiseDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "ws_home"),
                ("creditcard.fill", "Card", "ws_card"),
                ("paperplane.fill", "Send", "ws_send"),
                ("person.2.fill", "Recipients", "ws_recip")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "ws_home", name: "Wise · Home", contentHeight: 960, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 16, y: 27, w: 32, h: 32, pin: .top)
        pHome.badge("WISE", x: pad + 68, y: 27, w: 62, h: 22, style: .plainText, tone: .accent, pin: .top)
        pHome.badge("Earn 4.8% USD", x: cw - pad - 60, y: 27, w: 112, h: 24, style: .softPill, tone: .accent, tap: .showPushBanner, targetPage: "ws_send", altText: "Wise · Tỷ giá USD/VND đẹp nhất tuần!", altTone: .green, toast: "1 USD = 25,420 VND · Tỷ giá thực giữa thị trường 0% ẩn phí!", pin: .top)

        pHome.badge("Total balance (USD equiv.)", x: pad + 92, y: 78, w: 180, h: 16, style: .plainText, tone: .muted)
        let wsBalId = pHome.badge("$8,420.50", id: "ws_bal_val", x: pad + 82, y: 112, w: 162, h: 34, style: .plainText, tone: .onColor, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 170, y: 112, size: 18, tone: .muted, tap: .toggleState, targetPiece: wsBalId, altSymbol: "eye.slash.fill", altTone: .muted)

        let b3 = (fullW - 14) / 3.0
        pHome.badge("Send", x: pad + b3 / 2, y: 162, w: b3, h: 38, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "ws_send")
        pHome.badge("Add money", x: midX, y: 162, w: b3, h: 38, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "ws_sh_add")
        pHome.badge("Request", x: cw - pad - b3 / 2, y: 162, w: b3, h: 38, style: .softPill, tone: .accent, tap: .showToast, toast: "Copied Wise payment link ✓")

        let curW = 166.0
        let curs = [("🇺🇸 USD", "$4,250.00", "Routing ••8821"), ("🇪🇺 EUR", "€2,180.40", "IBAN BE••44"), ("🇬🇧 GBP", "£940.00", "Sort 23-14-70"), ("🇻🇳 VND", "42.500.000đ", "Local Napas")]
        for (i, c) in curs.enumerated() {
            let cx = pad + curW / 2.0 + Double(i) * (curW + 10.0)
            pHome.frame(.bentoSquare, x: cx, y: 266, w: curW, h: 122, accent: i == 0, radius: 18, tap: .navigatePage, targetPage: "ws_send", hScroll: "ws_curs")
            pHome.badge(c.0, x: cx - 32, y: 226, w: 86, h: 20, style: .plainText, tone: i == 0 ? .onColor : .accent, hScroll: "ws_curs")
            pHome.badge(c.1, x: cx, y: 268, w: curW - 16, h: 22, style: .plainText, tone: .onColor, hScroll: "ws_curs")
            pHome.badge(c.2, x: cx, y: 300, w: curW - 16, h: 14, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "ws_curs")
        }

        pHome.badge("Mid-market rate · Live", x: pad + 82, y: 358, w: 162, h: 18, style: .plainText, tone: .muted)
        pHome.frame(.sparklineChart, x: midX, y: 428, w: fullW, h: 102, accent: true, radius: 16, tap: .navigatePage, targetPage: "ws_send")
        pHome.badge("1 USD = 25,420 VND", x: pad + 102, y: 398, w: 176, h: 20, style: .softPill, tone: .accent)

        pHome.badge("Transactions", x: pad + 56, y: 508, w: 112, h: 20, style: .plainText, tone: .onColor)
        let txs = [("To Vietcombank VN", "Arrived in 8 seconds", "-$500.00"), ("From Stripe Payout", "USD Account · 0% fee", "+$2,400.00"), ("Apple Store SG", "Wise Virtual Card", "-$99.00")]
        for (i, t) in txs.enumerated() {
            let ty = 566.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 66, radius: 14, tap: .openSheet, targetPage: "ws_sh_rate")
            pHome.badge(t.0, x: pad + 106, y: ty - 11, w: 174, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(t.1, x: pad + 104, y: ty + 11, w: 170, h: 15, style: .plainText, tone: .muted)
            pHome.badge(t.2, x: cw - pad - 48, y: ty, w: 82, h: 19, style: .plainText, tone: i == 1 ? .green : .onColor)
        }
        addWiseDock(pHome, active: 0)

        let pSend = PageCraft(id: "ws_send", name: "Send International", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSend.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSend.badge("Send Money Abroad", x: midX, y: 27, w: 176, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSend.frame(.swapPairBox, x: midX, y: 176, w: fullW, h: 196, accent: true, radius: 18)
        pSend.badge("You send · 🇺🇸 USD", x: pad + 88, y: 102, w: 160, h: 17, style: .plainText, tone: .muted)
        let wsAmtId = pSend.frame(.inputField, id: "ws_amt_in", x: midX, y: 134, w: fullW - 28, h: 38, radius: 10, placeholder: "Amount in USD (e.g. 1,000)...")
        pSend.badge("Recipient gets · 🇻🇳 VND", x: pad + 102, y: 204, w: 188, h: 17, style: .plainText, tone: .muted)
        pSend.badge("25,318,000 VND", x: pad + 102, y: 238, w: 188, h: 26, style: .plainText, tone: .accent)
        pSend.badge("Guaranteed Rate · Fee $3.95 · Arrives in seconds", x: midX, y: 306, w: fullW, h: 24, style: .softPill, tone: .accent)
        pSend.badge("Test Empty", x: pad + halfW / 2, y: 368, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: wsAmtId, toast: "Enter an amount to convert!")
        pSend.badge("Continue & Send", x: cw - pad - halfW / 2, y: 368, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ws_home", altText: "Sending via Wise Fast Rail...", toast: "25,318,000 VND sent to Vietcombank ✓")
        addWiseDock(pSend, active: 2)

        let pCard = PageCraft(id: "ws_card", name: "Wise Card", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCard.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCard.badge("Wise Debit Card", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pCard.frame(.bankCard, x: midX, y: 164, w: fullW, h: 184, accent: true, radius: 18)
        pCard.badge("WISE · DIGITAL VISA", x: pad + 92, y: 102, w: 164, h: 18, style: .plainText, tone: .onColor)
        pCard.frame(.singleRow, x: midX, y: 298, w: fullW, h: 54, radius: 14)
        pCard.badge("Freeze Digital Card", x: pad + 102, y: 298, w: 176, h: 18, style: .plainText, tone: .onColor)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 298, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)
        pCard.badge("Order Physical Card (Test Region)", x: midX, y: 372, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Physical Card Shipping Notice", toast: "Digital Wise Card is active now for Apple Pay. Physical card delivery takes 7 days.")
        addWiseDock(pCard, active: 1)

        let pRec = PageCraft(id: "ws_recip", name: "Recipients", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pRec.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pRec.badge("Recipients", x: pad + 56, y: 27, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pRec.frame(.richRow, x: midX, y: 102, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: "ws_send")
        pRec.badge("Huynh Nguyen · Vietcombank VN", x: pad + 148, y: 102, w: fullW - 44, h: 18, style: .plainText, tone: .onColor)
        addWiseDock(pRec, active: 3)

        let pTrk = PageCraft(id: "ws_track", name: "Track Transfer", builtHeight: ch, topBleed: true, bottomBleed: true)
        pTrk.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTrk.badge("Transfer Tracker", x: midX, y: 27, w: 158, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addWiseDock(pTrk, active: 0)

        let shAdd = PageCraft(id: "ws_sh_add", name: "Add Currency", kind: .sheet, sheetHeight: 260)
        shAdd.badge("Add Money to USD", x: pad + 92, y: 32, w: 172, h: 20, style: .plainText, tone: .onColor)
        shAdd.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shAdd.badge("Add $500 via Apple Pay", x: midX, y: 102, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ws_home", altText: "Depositing $500 USD...", toast: "Added $500.00 to USD Balance ✓")
        shAdd.badge("ACH Bank Transfer (Free)", x: midX, y: 162, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .goBack)

        let shRate = PageCraft(id: "ws_sh_rate", name: "Rate Breakdown", kind: .sheet, sheetHeight: 240)
        shRate.badge("Mid-Market FX Breakdown", x: pad + 114, y: 32, w: 214, h: 20, style: .plainText, tone: .accent)
        shRate.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shRate.badge("1 USD = 25,420 VND · 0% Markup", x: midX, y: 104, w: fullW, h: 40, style: .softPill, tone: .green, tap: .goBack)

        return [pHome.build(), pSend.build(), pCard.build(), pRec.build(), pTrk.build(), shAdd.build(), shRate.build()]
    }
}
