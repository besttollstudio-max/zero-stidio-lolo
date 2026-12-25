import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // Z. COINBASE iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (PORTFOLIO SPARKLINE · KEYPAD MUA/BÁN!)
    // =========================================================================
    static func buildCoinbaseApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addCBDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "cb_home"),
                ("wallet.pass.fill", "My Assets", "cb_assets"),
                ("arrow.left.arrow.right", "Trade", "cb_trade"),
                ("sparkles", "Earn", "cb_earn")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. COINBASE HOME (PORTFOLIO SPARKLINE + INTERACTIVE 1H/1D/1W/1M/1Y + 4 BLUE CIRCLES!)
        let pHome = PageCraft(id: "cb_home", name: "Coinbase · Home", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 44) / 2.0, y: 27, w: fullW - 44, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Search Bitcoin, ETH, Base...")
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "cb_detail", altText: "Coinbase · Bitcoin up +3.45% today", altTone: .green, toast: "BTC reached $96,420. Tap to view chart or buy instantly.", pin: .top)

        let cbRetId = "cb_port_ret"
        pHome.badge("Your balance", x: pad + 56, y: 78, w: 106, h: 16, style: .plainText, tone: .muted)
        let cbBalId = pHome.badge("$64,210.80", id: "cb_bal_val", x: pad + 92, y: 112, w: 176, h: 34, style: .plainText, tone: .onColor, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 188, y: 112, size: 18, tone: .muted, tap: .toggleState, targetPiece: cbBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("▲ $2,140.50 (3.45%) Today", id: cbRetId, x: pad + 114, y: 146, w: 222, h: 18, style: .plainText, tone: .green)

        pHome.frame(.sparklineChart, x: midX, y: 224, w: fullW, h: 116, accent: true, radius: 14, tap: .navigatePage, targetPage: "cb_detail")

        let cbTfs = [("1H", "▲ $218.40 (0.34%) 1H"), ("1D", "▲ $2,140.50 (3.45%) Today"), ("1W", "▲ $5,890.00 (10.1%) 1W"), ("1M", "▲ $12,410.00 (23.9%) 1M"), ("1Y", "▲ $34,800.00 (118%) 1Y")]
        let tfStep = fullW / 5.0
        for (i, tf) in cbTfs.enumerated() {
            let tx = pad + tfStep * (Double(i) + 0.5)
            pHome.badge(tf.0, x: tx, y: 306, w: tfStep - 8, h: 26, style: i == 1 ? .solidPill : .plainText, tone: .accent, targetPiece: cbRetId, radio: "cb_tf_r", isDefault: i == 1, altStyle: i == 1 ? .plainText : .solidPill, syncText: tf.1)
        }

        // 4 Nút Tròn Xanh Coinbase (Buy · Sell · Transfer · Receive)
        let qStep = fullW / 4.0
        let cbActs: [(String, String, String)] = [
            ("plus.circle.fill", "Buy", "cb_trade"),
            ("arrow.down.circle.fill", "Sell", "cb_trade"),
            ("arrow.left.arrow.right", "Transfer", "cb_sh_pay"),
            ("qrcode", "Receive", "cb_sh_pay")
        ]
        for (i, a) in cbActs.enumerated() {
            let ax = pad + qStep * (Double(i) + 0.5)
            let isSh = a.2.hasPrefix("cb_sh")
            pHome.frame(.circleIcon, x: ax, y: 368, w: 48, h: 48, accent: true, border: .none, tap: isSh ? .openSheet : .navigatePage, targetPage: a.2)
            pHome.icon(a.0, x: ax, y: 368, size: 21, tone: .onColor)
            pHome.badge(a.1, x: ax, y: 406, w: qStep - 4, h: 15, style: .plainText, tone: .neutral)
        }

        pHome.badge("Watchlist", x: pad + 48, y: 446, w: 92, h: 20, style: .plainText, tone: .onColor)
        let cbCoins = [("Bitcoin", "BTC", "$96,420.50", "+3.45%", true), ("Ethereum", "ETH", "$3,482.10", "+2.18%", true), ("Solana", "SOL", "$218.65", "-1.24%", false), ("USD Coin", "USDC · 4.7% APY", "$1.00", "+0.00%", true)]
        for (i, c) in cbCoins.enumerated() {
            let cy = 504.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: cy, w: fullW, h: 68, radius: 16, tap: .navigatePage, targetPage: "cb_detail")
            pHome.frame(.circleIcon, x: pad + 28, y: cy, w: 42, h: 42, border: .none, surface: .sunken)
            pHome.icon("bitcoinsign.circle.fill", x: pad + 28, y: cy, size: 20, tone: i == 0 ? .amber : .accent)
            pHome.badge(c.0, x: pad + 114, y: cy - 11, w: 120, h: 19, style: .plainText, tone: .onColor)
            pHome.badge(c.1, x: pad + 116, y: cy + 11, w: 126, h: 15, style: .plainText, tone: .muted)
            pHome.badge(c.2, x: cw - pad - 54, y: cy - 11, w: 92, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(c.3, x: cw - pad - 44, y: cy + 11, w: 72, h: 16, style: .plainText, tone: c.4 ? .green : .red)
        }
        addCBDock(pHome, active: 0)

        // 2. BUY CRYPTO WITH REAL NUMPAD (.numPadGrid + PRESET AMOUNTS!)
        let pTrade = PageCraft(id: "cb_trade", name: "Buy Bitcoin", builtHeight: ch, topBleed: true, bottomBleed: true)
        pTrade.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTrade.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pTrade.badge("Buy Bitcoin (BTC)", x: midX, y: 27, w: 168, h: 20, style: .plainText, tone: .onColor, pin: .top)

        let cbAmtId = "cb_buy_amt"
        pTrade.badge("$500", id: cbAmtId, x: midX, y: 106, w: 184, h: 46, style: .plainText, tone: .onColor)
        pTrade.badge("≈ 0.00518 BTC · Coinbase One 0% fee", x: midX, y: 146, w: 256, h: 17, style: .plainText, tone: .accent)

        let presets = [("$50", "$50"), ("$100", "$100"), ("$500", "$500"), ("$1,000", "$1,000")]
        let p4 = (fullW - 18) / 4.0
        for (i, pr) in presets.enumerated() {
            let px = pad + Double(i) * (p4 + 6) + p4 / 2.0
            pTrade.badge(pr.0, x: px, y: 192, w: p4, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: cbAmtId, radio: "cb_amt_r", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: pr.1)
        }
        pTrade.frame(.singleRow, x: midX, y: 248, w: fullW, h: 48, radius: 14, tap: .openSheet, targetPage: "cb_sh_pay")
        pTrade.icon("creditcard.fill", x: pad + 24, y: 248, size: 19, tone: .accent)
        pTrade.badge("Apple Pay · Instant Buy", x: pad + 132, y: 248, w: 182, h: 18, style: .plainText, tone: .onColor)
        pTrade.icon("chevron.right", x: cw - pad - 16, y: 248, size: 13, tone: .muted)

        pTrade.frame(.numPadGrid, x: midX, y: ch - 196, w: fullW, h: 210, radius: 14, tap: .openSheet, targetPage: "cb_sh_preview", pin: .bottom)
        pTrade.badge("Review Order", x: midX, y: dockY - 52, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "cb_sh_preview", pin: .bottom)
        addCBDock(pTrade, active: 2)

        // 3. ASSET DETAIL · 4. MY ASSETS · 5. EARN STAKING · 6. TRANSACTIONS
        let pDet = PageCraft(id: "cb_detail", name: "Bitcoin Detail", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDet.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pDet.badge("Bitcoin (BTC)", x: midX, y: 27, w: 146, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pDet.badge("$96,420.50", x: pad + 88, y: 92, w: 168, h: 30, style: .plainText, tone: .onColor)
        pDet.badge("▲ +3.45% today", x: pad + 72, y: 122, w: 136, h: 17, style: .plainText, tone: .green)
        pDet.frame(.sparklineChart, x: midX, y: 222, w: fullW, h: 164, accent: true, radius: 14)
        pDet.badge("Buy BTC", x: pad + halfW / 2, y: 348, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "cb_trade")
        pDet.badge("Sell BTC", x: cw - pad - halfW / 2, y: 348, w: halfW, h: 44, style: .outlinePill, tone: .onColor, tap: .navigatePage, targetPage: "cb_trade")
        addCBDock(pDet, active: 0)

        let pAss = PageCraft(id: "cb_assets", name: "My Assets", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAss.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAss.badge("My Assets · $64,210", x: pad + 96, y: 27, w: 184, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAss.frame(.heroCard, x: midX, y: 126, w: fullW, h: 108, radius: 16)
        pAss.badge("Cash (USD): $8,420.00", x: pad + 106, y: 102, w: 196, h: 20, style: .plainText, tone: .onColor)
        pAss.badge("Cash out (Test Limit)", x: pad + 98, y: 146, w: 176, h: 32, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Daily Withdrawal Limit Reached", toast: "Instant cashout limit is $10,000/day. Verify ID to increase to $50,000!")
        addCBDock(pAss, active: 1)

        let pEarn = PageCraft(id: "cb_earn", name: "Coinbase Earn", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pEarn.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pEarn.badge("Earn & Staking", x: pad + 78, y: 27, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let cbPromId = pEarn.frame(.inputField, id: "cb_promo_in", x: midX, y: 92, w: fullW, h: 42, radius: 12, placeholder: "Enter Coinbase referral / promo code...")
        pEarn.badge("Test Invalid Code", x: pad + halfW / 2, y: 150, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: cbPromId, toast: "Invalid or expired Coinbase promo code!")
        pEarn.badge("Stake ETH (3.8% APY)", x: cw - pad - halfW / 2, y: 150, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "cb_assets", altText: "Activating ETH Staking...", toast: "ETH Staking active · Earning 3.8% APY ✓")
        addCBDock(pEarn, active: 3)

        let pTx = PageCraft(id: "cb_tx", name: "Transactions", builtHeight: ch, topBleed: true, bottomBleed: true)
        pTx.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTx.badge("Transactions", x: midX, y: 27, w: 140, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addCBDock(pTx, active: 1)

        // 2 BẢNG TRƯỢT
        let shPrev = PageCraft(id: "cb_sh_preview", name: "Order Preview", kind: .sheet, sheetHeight: 300)
        shPrev.badge("Order Preview · Buy BTC", x: pad + 108, y: 32, w: 204, h: 20, style: .plainText, tone: .onColor)
        shPrev.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shPrev.badge("0.00518 BTC · Total $500.00 (0% Fee)", x: midX, y: 102, w: fullW - 12, h: 28, style: .softPill, tone: .green)
        shPrev.badge("Buy Now · $500.00", x: midX, y: 206, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "cb_home", altText: "Processing via Apple Pay...", toast: "Bought 0.00518 BTC successfully ✓")

        let shPay = PageCraft(id: "cb_sh_pay", name: "Payment Method", kind: .sheet, sheetHeight: 280)
        shPay.badge("Select Payment Method", x: pad + 102, y: 32, w: 196, h: 20, style: .plainText, tone: .onColor)
        shPay.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let pays = ["Apple Pay · Instant", "Chase Checking •••• 6789", "USD Cash Balance ($8,420)"]
        for (i, pm) in pays.enumerated() {
            let py = 90.0 + Double(i) * 54.0
            shPay.frame(.singleRow, x: midX, y: py, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Selected: \(pm)")
            shPay.badge(pm, x: pad + 122, y: py, w: 212, h: 17, style: .plainText, tone: .onColor)
            shPay.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: py, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "cb_pm_r", isDefault: i == 0)
        }

        return [
            pHome.build(), pTrade.build(), pDet.build(), pAss.build(), pEarn.build(), pTx.build(),
            shPrev.build(), shPay.build()
        ]
    }
}
