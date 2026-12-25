import SwiftUI

extension AppTemplateBuilder {
    static func buildCashApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addCADock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String)] = [
                ("building.columns.fill", "ca_bank"),
                ("creditcard.fill", "ca_card"),
                ("dollarsign.circle.fill", "ca_pay"),
                ("chart.line.uptrend.xyaxis", "ca_invest"),
                ("clock.arrow.circlepath", "ca_activity")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY, size: idx == 2 ? 25 : 20, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.1, pin: .bottom)
            }
        }

        let pPay = PageCraft(id: "ca_pay", name: "Cash App · Pay", builtHeight: ch, topBleed: false, bottomBleed: true)
        pPay.icon("qrcode.viewfinder", x: pad + 18, y: 28, size: 22, tone: .neutral, tap: .openSheet, targetPage: "ca_sh_qr", pin: .top)
        pPay.badge("$cashtag · $zero", x: midX, y: 28, w: 140, h: 26, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "ca_sh_qr", pin: .top)
        pPay.frame(.avatarStory, x: cw - pad - 18, y: 28, w: 34, h: 34, tap: .navigatePage, targetPage: "ca_bank", pin: .top)

        let caAmtId = "ca_pay_amt"
        pPay.badge("$250", id: caAmtId, x: midX, y: 122, w: 220, h: 58, style: .plainText, tone: .accent)
        let presets = [("$20", "$20"), ("$50", "$50"), ("$250", "$250"), ("$1,000", "$1,000")]
        let p4 = (fullW - 18) / 4.0
        for (i, pr) in presets.enumerated() {
            let px = pad + Double(i) * (p4 + 6) + p4 / 2.0
            pPay.badge(pr.0, x: px, y: 186, w: p4, h: 28, style: i == 2 ? .solidPill : .softPill, tone: .accent, targetPiece: caAmtId, radio: "ca_amt_r", isDefault: i == 2, altStyle: i == 2 ? .softPill : .solidPill, syncText: pr.1)
        }

        pPay.frame(.numPadGrid, x: midX, y: ch - 238, w: fullW, h: 224, radius: 16, tap: .openSheet, targetPage: "ca_sh_send", pin: .bottom)
        pPay.badge("Request", x: pad + halfW / 2, y: dockY - 58, w: halfW, h: 48, style: .softPill, tone: .neutral, tap: .openSheet, targetPage: "ca_sh_send", pin: .bottom)
        pPay.badge("Pay", x: cw - pad - halfW / 2, y: dockY - 58, w: halfW, h: 48, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "ca_sh_send", pin: .bottom)
        addCADock(pPay, active: 2)

        let pCard = PageCraft(id: "ca_card", name: "Cash Card", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pCard.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pCard.badge("Cash Card", x: pad + 56, y: 27, w: 112, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pCard.frame(.bankCard, x: midX, y: 168, w: fullW, h: 192, accent: true, radius: 20)
        pCard.badge("$zero · VISA", x: pad + 76, y: 102, w: 120, h: 22, style: .plainText, tone: .onColor)
        pCard.badge("•••• 4892  ·  12/29", x: pad + 106, y: 222, w: 184, h: 18, style: .plainText, tone: .onColor)
        pCard.frame(.singleRow, x: midX, y: 304, w: fullW, h: 54, radius: 14)
        pCard.icon("lock.fill", x: pad + 24, y: 304, size: 19, tone: .red)
        pCard.badge("Lock Cash Card", x: pad + 114, y: 304, w: 148, h: 18, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 304, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)
        pCard.badge("Add Boost · 10% Off Coffee Shop", x: midX, y: 378, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showToast, toast: "Boost activated: 10% off Instant ✓")
        addCADock(pCard, active: 1)

        let pBank = PageCraft(id: "ca_bank", name: "Money Balance", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pBank.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pBank.badge("Money", x: pad + 40, y: 27, w: 78, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pBank.frame(.heroCard, x: midX, y: 138, w: fullW, h: 148, radius: 20)
        pBank.badge("Cash balance", x: pad + 64, y: 88, w: 112, h: 16, style: .plainText, tone: .muted)
        pBank.badge("$4,820.50", x: pad + 88, y: 124, w: 164, h: 32, style: .plainText, tone: .neutral)
        pBank.badge("Add Cash", x: pad + halfW / 2, y: 176, w: halfW - 10, h: 38, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ca_bank", altText: "Adding $500 Instant...", toast: "Added $500.00 to Cash Balance ✓")
        pBank.badge("Cash Out", x: cw - pad - halfW / 2, y: 176, w: halfW - 10, h: 38, style: .softPill, tone: .neutral, tap: .showErrorAlert, altText: "Instant Deposit Limit", toast: "Instant cashout fee is 1.5%. Or choose Standard (Free, 1-3 days)!")
        addCADock(pBank, active: 0)

        let pInv = PageCraft(id: "ca_invest", name: "Stocks & BTC", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pInv.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pInv.badge("Bitcoin & Stocks", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pInv.frame(.sparklineChart, x: midX, y: 142, w: fullW, h: 146, accent: true, radius: 18)
        pInv.badge("Bitcoin · $96,420 (+3.4%)", x: pad + 114, y: 244, w: 214, h: 20, style: .plainText, tone: .neutral)
        addCADock(pInv, active: 3)

        let pAct = PageCraft(id: "ca_activity", name: "Activity", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pAct.badge("Activity", x: pad + 48, y: 27, w: 94, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pAct.badge("Test Push", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "ca_bank", altText: "Cash App · Received $250.00", altTone: .green, toast: "$alex sent you $250.00 for Dinner Split!", pin: .top)
        pAct.frame(.richRow, x: midX, y: 102, w: fullW, h: 68, radius: 16)
        pAct.badge("$alex · Received", x: pad + 92, y: 92, w: 158, h: 18, style: .plainText, tone: .neutral)
        pAct.badge("+$250.00", x: cw - pad - 48, y: 102, w: 82, h: 20, style: .plainText, tone: .green)
        addCADock(pAct, active: 4)

        let shSend = PageCraft(id: "ca_sh_send", name: "Send $250", kind: .sheet, sheetHeight: 300)
        shSend.badge("Send $250.00", x: midX, y: 32, w: 140, h: 22, style: .plainText, tone: .neutral)
        shSend.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let caToId = shSend.frame(.inputField, id: "ca_to_in", x: midX, y: 98, w: fullW, h: 44, radius: 14, placeholder: "To: $Cashtag, Phone, or Email")
        shSend.badge("Test Empty", x: pad + halfW / 2, y: 182, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: caToId, toast: "Enter recipient $Cashtag first!")
        shSend.badge("Pay $250 Now", x: cw - pad - halfW / 2, y: 182, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ca_activity", altText: "Sending $250.00 Instant...", toast: "Paid $250.00 successfully ✓")

        let shQr = PageCraft(id: "ca_sh_qr", name: "My $Cashtag QR", kind: .sheet, sheetHeight: 310)
        shQr.badge("$zero · Cash App QR", x: midX, y: 32, w: 178, h: 20, style: .plainText, tone: .neutral)
        shQr.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shQr.frame(.qrMiniBox, x: midX, y: 142, w: 156, h: 156)
        shQr.badge("Share $Cashtag", x: midX, y: 258, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Copied cash.app/$zero ✓")

        return [pPay.build(), pCard.build(), pBank.build(), pInv.build(), pAct.build(), shSend.build(), shQr.build()]
    }
}
