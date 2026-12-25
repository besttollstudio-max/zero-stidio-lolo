import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // N. STRIPE BILLING & DASHBOARD 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildStripeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addStripeDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "st_home"),
                ("dollarsign.circle.fill", "Payments", "st_payments"),
                ("person.2.fill", "Customers", "st_customers"),
                ("gearshape.fill", "More", "st_settings")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 20, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        func addStripeTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                let isSheet = rightPage.hasPrefix("st_sh")
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : (isSheet ? .openSheet : .navigatePage), targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. STRIPE HOME DASHBOARD (GROSS VOLUME · MRR · PAYOUTS · LIVE FEED!)
        // =====================================================================
        let pHome = PageCraft(
            id: "st_home", name: "Stripe · Home",
            contentHeight: 1050, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("ZERO Studio LLC", x: pad + 72, y: 27, w: 138, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("LIVE", x: pad + 174, y: 27, w: 56, h: 20, style: .dotPill, tone: .green, tap: .toggleState, altText: "TEST", altTone: .amber, motion: .pulse, pin: .top)
        pHome.icon("slider.horizontal.3", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .openSheet, targetPage: "st_sh_filter", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "st_noti", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Indigo Top Extension (0px Gap!)
        pHome.frame(.headerBar, x: midX, y: 80, w: cw, h: 66, accent: true, radius: 20, border: .none)

        // Hero Gross Volume Card (Synced Eye Toggle!)
        pHome.frame(.heroCard, x: midX, y: 152, w: fullW, h: 132, radius: 14, border: .thin, surface: .shadow)
        let stRangeId = pHome.badge("Gross volume · Today", id: "st_home_range", x: pad + 82, y: 108, w: 152, h: 18, style: .plainText, tone: .muted)
        pHome.badge("+18.4%", x: cw - pad - 44, y: 108, w: 66, h: 22, style: .softPill, tone: .green)
        let stVolId = pHome.badge("$14,820.50", id: "st_home_vol", x: pad + 76, y: 144, w: 138, h: 30, style: .plainText, tone: .neutral, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 154, y: 144, size: 18, tone: .muted, tap: .toggleState, targetPiece: stVolId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("Available: $9,410.00", x: pad + 78, y: 186, w: 142, h: 20, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "st_payouts")
        pHome.badge("Instant Payout", x: cw - pad - 66, y: 186, w: 112, h: 26, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "st_sh_payout")

        // 4 Quick SaaS Actions
        let qStep = fullW / 4.0
        pHome.frame(.mediumBanner, x: midX, y: 274, w: fullW, h: 86, radius: 14)
        let stActs: [(String, String, StudioSemanticTone, String)] = [
            ("link", "Pay Link", .accent, "st_sh_link"),
            ("doc.text.fill", "Invoices", .cyan, "st_links"),
            ("building.columns.fill", "Payouts", .green, "st_payouts"),
            ("terminal.fill", "API / Dev", .neutral, "st_devs")
        ]
        for (i, a) in stActs.enumerated() {
            let ax = pad + qStep * (Double(i) + 0.5)
            let isSheet = a.3.hasPrefix("st_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pHome.frame(.circleIcon, x: ax, y: 262, w: 40, h: 40, border: .none, surface: .sunken, tap: act, targetPage: a.3)
            pHome.icon(a.0, x: ax, y: 262, size: 19, tone: a.2, tap: act, targetPage: a.3)
            pHome.badge(a.1, x: ax, y: 294, w: qStep - 4, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: a.3)
        }

        // Horizontal SaaS KPI Strip (MRR · Active Subs · Success Rate · Radar)
        pHome.badge("Key SaaS Metrics", x: pad + 68, y: 344, w: 132, h: 20, style: .plainText, tone: .neutral)
        let kpiW = 152.0
        let kpiY = 406.0
        let kpis: [(String, String, String, StudioSemanticTone)] = [
            ("MRR", "$48,250", "+12.4%", .green),
            ("Active Subs", "1,284", "+42 new", .accent),
            ("Success Rate", "99.4%", "Radar OK", .green),
            ("Disputes", "0 open", "0.00%", .cyan)
        ]
        for (i, k) in kpis.enumerated() {
            let kx = pad + kpiW / 2.0 + Double(i) * (kpiW + 10.0)
            pHome.frame(.bentoSquare, x: kx, y: kpiY, w: kpiW, h: 88, radius: 14, tap: .navigatePage, targetPage: "st_payments", hScroll: "st_home_kpis")
            pHome.badge(k.0, x: kx, y: kpiY - 22, w: kpiW - 14, h: 17, style: .plainText, tone: .muted, hScroll: "st_home_kpis")
            pHome.badge(k.1, x: kx, y: kpiY + 4, w: kpiW - 14, h: 22, style: .plainText, tone: .neutral, hScroll: "st_home_kpis")
            pHome.badge(k.2, x: kx, y: kpiY + 28, w: 78, h: 18, style: .softPill, tone: k.3, hScroll: "st_home_kpis")
        }

        // Payout Progress Card
        pHome.frame(.heroCard, x: midX, y: 522, w: fullW, h: 98, radius: 14, tap: .navigatePage, targetPage: "st_payouts")
        pHome.badge("Next Automatic Payout", x: pad + 88, y: 494, w: 162, h: 18, style: .plainText, tone: .muted)
        pHome.badge("In Transit", x: cw - pad - 48, y: 494, w: 78, h: 20, style: .softPill, tone: .accent)
        pHome.badge("$9,410.00 → Chase •••• 6789", x: pad + 114, y: 524, w: 214, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.progressThin, x: midX, y: 552, w: fullW - 28, h: 10, motion: .progressRun)

        // Recent Payments Feed
        pHome.badge("Recent Payments", x: pad + 68, y: 600, w: 134, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("View all", x: cw - pad - 34, y: 600, w: 64, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "st_payments")

        let payFeed: [(String, String, String, String, StudioSemanticTone)] = [
            ("checkmark.seal.fill", "$99.00 · Pro Annual Plan", "alex@acme.io · Visa 4242", "Succeeded", .green),
            ("checkmark.seal.fill", "$29.00 · Starter Monthly", "sara@studio.dev · Apple Pay", "Succeeded", .green),
            ("clock.fill", "$299.00 · Enterprise Seat", "ops@cloud.co · Mastercard", "Pending", .amber),
            ("arrow.counterclockwise", "$49.00 · Refund Issued", "mike@test.io · Visa 1881", "Refunded", .red)
        ]
        for (i, pf) in payFeed.enumerated() {
            let py = 660.0 + Double(i) * 82.0
            pHome.frame(.richRow, x: midX, y: py, w: fullW, h: 70, radius: 12, tap: .navigatePage, targetPage: "st_pay_detail")
            pHome.icon(pf.0, x: pad + 32, y: py, size: 20, tone: pf.4)
            pHome.badge(pf.1, x: pad + 150, y: py - 12, w: 176, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "st_pay_detail")
            pHome.badge(pf.2, x: pad + 150, y: py + 12, w: 176, h: 16, style: .plainText, tone: .muted)
            pHome.badge(pf.3, x: cw - pad - 48, y: py, w: 78, h: 22, style: .softPill, tone: pf.4)
        }
        addStripeDock(pHome, active: 0)

        // =====================================================================
        // 2. PAYMENTS FEED & 3. PAYMENT DETAIL (RECEIPT + REFUND)
        // =====================================================================
        let pPay = PageCraft(
            id: "st_payments", name: "Payments",
            contentHeight: 760, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pPay.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pPay.badge("Payments", x: pad + 52, y: 22, w: 96, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pPay.icon("plus.circle.fill", x: cw - pad - 16, y: 22, size: 21, tone: .onColor, tap: .openSheet, targetPage: "st_sh_link", pin: .top)
        pPay.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Search pi_3Q..., email, last4...")

        let pFilters = ["All", "Succeeded", "Pending", "Refunded", "Disputed"]
        for (i, pf) in pFilters.enumerated() {
            let fx = pad + 48.0 + Double(i) * 96.0
            pPay.badge(pf, x: fx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "st_pay_flt", radio: "st_pay_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        for (i, pf) in payFeed.enumerated() {
            let py = 186.0 + Double(i) * 84.0
            pPay.frame(.richRow, x: midX, y: py, w: fullW, h: 72, radius: 12, tap: .navigatePage, targetPage: "st_pay_detail")
            pPay.icon(pf.0, x: pad + 32, y: py, size: 20, tone: pf.4)
            pPay.badge(pf.1, x: pad + 150, y: py - 12, w: 176, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "st_pay_detail")
            pPay.badge(pf.2, x: pad + 150, y: py + 12, w: 176, h: 16, style: .plainText, tone: .muted)
            pPay.badge(pf.3, x: cw - pad - 48, y: py, w: 78, h: 22, style: .softPill, tone: pf.4)
        }
        addStripeDock(pPay, active: 1)

        let pDet = PageCraft(id: "st_pay_detail", name: "Payment Detail", builtHeight: ch, topBleed: true, bottomBleed: false)
        addStripeTopBar(pDet, title: "Payment Detail")
        pDet.frame(.receiptCard, x: midX, y: 236, w: fullW, h: 312, radius: 16)
        pDet.badge("$99.00 USD", x: midX, y: 122, w: 168, h: 30, style: .plainText, tone: .neutral)
        pDet.badge("Succeeded · Radar 4/100", x: midX, y: 156, w: 186, h: 24, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")
        pDet.badge("Customer", x: pad + 52, y: 236, w: 86, h: 18, style: .plainText, tone: .muted)
        pDet.badge("alex@acme.io", x: cw - pad - 68, y: 236, w: 118, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Payment method", x: pad + 68, y: 274, w: 118, h: 18, style: .plainText, tone: .muted)
        pDet.badge("Visa •••• 4242", x: cw - pad - 66, y: 274, w: 112, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Stripe Fee", x: pad + 52, y: 312, w: 86, h: 18, style: .plainText, tone: .muted)
        pDet.badge("-$3.17 · Net $95.83", x: cw - pad - 82, y: 312, w: 146, h: 19, style: .plainText, tone: .green)
        pDet.badge("PaymentIntent", x: pad + 62, y: 350, w: 106, h: 18, style: .plainText, tone: .muted)
        pDet.badge("pi_3Q9xK2L8", x: cw - pad - 64, y: 350, w: 108, h: 19, style: .plainText, tone: .accent)
        pDet.badge("Simulate Card Declined", x: midX, y: 426, w: 186, h: 32, style: .softPill, tone: .red, tap: .showErrorAlert, targetPage: "st_devs", altText: "Card Declined · Radar Blocked", toast: "insufficient_funds — Issuer declined card ending in 0002 (Risk 82/100).", syncText: "View Logs")

        let halfW = (fullW - 10) / 2.0
        pDet.badge("Send Receipt", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Receipt emailed to alex@acme.io ✓", pin: .bottom)
        pDet.badge("Refund", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .red, tap: .openAlert, targetPage: "st_payments", altText: "Issue full $99.00 refund?", toast: "Refund will settle in 5–10 business days.", pin: .bottom)

        // =====================================================================
        // 4. CUSTOMERS & 5. PAYMENT LINKS & 6. PAYOUTS & 7. DEVELOPERS & 8. ALERTS & 9. SETTINGS
        // =====================================================================
        let pCust = PageCraft(id: "st_customers", name: "Customers", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCust.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pCust.badge("Customers (1,284)", x: pad + 88, y: 22, w: 168, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pCust.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Search customers, subscriptions...")

        let cFilters = ["All", "Active", "Trialing", "Past Due"]
        for (i, cf) in cFilters.enumerated() {
            let cx = pad + 48.0 + Double(i) * 96.0
            pCust.badge(cf, x: cx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "st_cust_flt", radio: "st_cust_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let custs: [(String, String, String, StudioSemanticTone)] = [
            ("Alex Rivera · Acme Corp", "Pro Annual · $99/mo", "Active", .green),
            ("Sara Chen · Studio Dev", "Starter · $29/mo", "Active", .green),
            ("CloudOps Inc.", "Enterprise · $299/mo", "Trialing", .cyan),
            ("Mike Ross · Beta LLC", "Pro Monthly · Retry", "Past Due", .red)
        ]
        for (i, cu) in custs.enumerated() {
            let cy = 186.0 + Double(i) * 82.0
            pCust.frame(.richRow, x: midX, y: cy, w: fullW, h: 70, radius: 12, tap: .navigatePage, targetPage: "st_pay_detail")
            pCust.frame(.avatarSmall, x: pad + 32, y: cy, w: 38, h: 38)
            pCust.badge(cu.0, x: pad + 150, y: cy - 12, w: 176, h: 19, style: .plainText, tone: .neutral)
            pCust.badge(cu.1, x: pad + 136, y: cy + 12, w: 148, h: 16, style: .plainText, tone: .muted)
            pCust.badge(cu.2, x: cw - pad - 44, y: cy, w: 72, h: 22, style: .softPill, tone: cu.3)
        }
        addStripeDock(pCust, active: 2)

        let pLinks = PageCraft(id: "st_links", name: "Payment Links", builtHeight: ch, topBleed: true, bottomBleed: true)
        addStripeTopBar(pLinks, title: "Payment Links & Invoices", rightIcon: "plus.circle.fill", rightPage: "st_sh_link")
        let links = [("Pro Plan · $99/yr", "buy.stripe.com/pro99 · 42 paid"), ("Consulting · $299", "buy.stripe.com/con299 · 18 paid"), ("Starter · $29/mo", "buy.stripe.com/st29 · 96 paid")]
        for (i, lk) in links.enumerated() {
            let ly = 104.0 + Double(i) * 84.0
            pLinks.frame(.richRow, x: midX, y: ly, w: fullW, h: 72, radius: 12, tap: .showToast, toast: "Copied \(lk.1.split(separator: " ").first ?? "") ✓")
            pLinks.icon("link", x: pad + 32, y: ly, size: 20, tone: .accent)
            pLinks.badge(lk.0, x: pad + 146, y: ly - 12, w: 170, h: 19, style: .plainText, tone: .neutral)
            pLinks.badge(lk.1, x: pad + 162, y: ly + 12, w: 202, h: 16, style: .plainText, tone: .muted)
            pLinks.icon("doc.on.doc.fill", x: cw - pad - 20, y: ly, size: 18, tone: .accent)
        }
        pLinks.badge("+ Create Payment Link", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "st_sh_link", pin: .bottom)
        addStripeDock(pLinks, active: 0)

        let pOut = PageCraft(id: "st_payouts", name: "Balance & Payouts", builtHeight: ch, topBleed: true, bottomBleed: true)
        addStripeTopBar(pOut, title: "Balance & Payouts")
        pOut.frame(.heroCard, x: midX, y: 138, w: fullW, h: 128, radius: 14)
        pOut.badge("Available to pay out", x: pad + 82, y: 98, w: 148, h: 18, style: .plainText, tone: .muted)
        pOut.badge("$9,410.00", x: pad + 78, y: 134, w: 140, h: 28, style: .plainText, tone: .neutral)
        pOut.badge("Pending: $3,210.00 · Chase •••• 6789", x: pad + 132, y: 172, w: 242, h: 18, style: .plainText, tone: .muted)
        pOut.badge("Instant Payout Now", x: midX, y: 238, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "st_sh_payout")

        pOut.frame(.richRow, x: midX, y: 318, w: fullW, h: 68, radius: 12)
        pOut.icon("arrow.up.right", x: pad + 30, y: 318, size: 19, tone: .green)
        pOut.badge("Payout · Chase Bank", x: pad + 142, y: 306, w: 160, h: 19, style: .plainText, tone: .neutral)
        pOut.badge("Dec 23 · Paid", x: pad + 114, y: 330, w: 104, h: 16, style: .plainText, tone: .green)
        pOut.badge("$8,120.00", x: cw - pad - 48, y: 318, w: 84, h: 20, style: .plainText, tone: .neutral)
        addStripeDock(pOut, active: 0)

        let pDev = PageCraft(id: "st_devs", name: "Developers API", builtHeight: ch, topBleed: true, bottomBleed: true)
        addStripeTopBar(pDev, title: "Developers · Webhooks")
        pDev.frame(.singleRow, x: midX, y: 98, w: fullW, h: 54, radius: 12, tap: .showToast, toast: "Copied pk_live_51Q... ✓")
        pDev.icon("key.fill", x: pad + 24, y: 98, size: 19, tone: .amber)
        pDev.badge("pk_live_51Q9x••••88K", x: pad + 132, y: 98, w: 174, h: 19, style: .plainText, tone: .neutral)
        pDev.icon("doc.on.doc.fill", x: cw - pad - 20, y: 98, size: 18, tone: .accent)

        pDev.frame(.singleRow, x: midX, y: 162, w: fullW, h: 54, radius: 12)
        pDev.icon("network", x: pad + 24, y: 162, size: 19, tone: .cyan)
        pDev.badge("api.zero.app/stripe/hook", x: pad + 138, y: 162, w: 184, h: 18, style: .plainText, tone: .neutral)
        pDev.badge("200 OK", x: cw - pad - 42, y: 162, w: 64, h: 22, style: .softPill, tone: .green)

        pDev.frame(.sunkenPanel, x: midX, y: 306, w: fullW, h: 200, radius: 14)
        pDev.badge("200 OK · checkout.session.completed", x: midX, y: 236, w: fullW - 24, h: 20, style: .plainText, tone: .green)
        pDev.badge("200 OK · invoice.payment_succeeded", x: midX, y: 274, w: fullW - 24, h: 20, style: .plainText, tone: .green)
        pDev.badge("200 OK · payout.paid ($8,120.00)", x: midX, y: 312, w: fullW - 24, h: 20, style: .plainText, tone: .cyan)
        pDev.badge("200 OK · customer.subscription.created", x: midX, y: 350, w: fullW - 24, h: 20, style: .plainText, tone: .accent)
        addStripeDock(pDev, active: 3)

        let pNoti = PageCraft(id: "st_noti", name: "Activity Alerts", builtHeight: ch, topBleed: true, bottomBleed: true)
        addStripeTopBar(pNoti, title: "Activity & Alerts")
        pNoti.badge("Simulate New Payment Push", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "st_pay_detail", altText: "New Payment · $99.00 USD", altTone: .green, toast: "alex@acme.io paid Pro Annual Plan via Visa •••• 4242", pin: .bottom)
        let sNotis = [("New $99.00 payment from Alex", "2m ago · Visa 4242"), ("Payout $8,120.00 arrived at Chase", "Yesterday · Payouts"), ("Webhook delivery 100% healthy", "Today · Developers")]
        for (i, n) in sNotis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 12, tap: .navigatePage, targetPage: "st_pay_detail")
            pNoti.icon("bell.badge.fill", x: pad + 32, y: ny, size: 19, tone: .accent)
            pNoti.badge(n.0, x: pad + 166, y: ny - 10, w: 206, h: 19, style: .plainText, tone: .neutral)
            pNoti.badge(n.1, x: pad + 142, y: ny + 14, w: 160, h: 16, style: .plainText, tone: .muted)
        }
        addStripeDock(pNoti, active: 0)

        let pSet = PageCraft(id: "st_settings", name: "Settings", contentHeight: 720, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 52, w: cw, h: 104, accent: true, radius: 18, border: .none, pin: .top)
        pSet.frame(.avatarStory, x: pad + 34, y: 52, w: 54, h: 54, pin: .top)
        pSet.badge("ZERO Studio LLC", x: pad + 140, y: 36, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pSet.badge("Stripe Verified · Live Mode", x: pad + 162, y: 64, w: 196, h: 18, style: .plainText, tone: .onColor, pin: .top)

        pSet.frame(.singleRow, x: midX, y: 150, w: fullW, h: 54, radius: 12)
        pSet.badge("Test Mode (Sandbox)", x: pad + 92, y: 150, w: 154, h: 19, style: .plainText, tone: .neutral)
        pSet.frame(.switchToggle, x: cw - pad - 36, y: 150, w: 48, h: 26, accent: true, toggled: false, tap: .toggleState)

        pSet.frame(.singleRow, x: midX, y: 214, w: fullW, h: 54, radius: 12, tap: .navigatePage, targetPage: "st_devs")
        pSet.icon("terminal.fill", x: pad + 24, y: 214, size: 19, tone: .accent)
        pSet.badge("Developers · API & Webhooks", x: pad + 144, y: 214, w: 196, h: 19, style: .plainText, tone: .neutral)
        pSet.icon("chevron.right", x: cw - pad - 16, y: 214, size: 14, tone: .muted)

        pSet.frame(.singleRow, x: midX, y: 278, w: fullW, h: 54, radius: 12, tap: .navigatePage, targetPage: "st_payouts")
        pSet.icon("building.columns.fill", x: pad + 24, y: 278, size: 19, tone: .green)
        pSet.badge("Bank Accounts & Payouts", x: pad + 136, y: 278, w: 180, h: 19, style: .plainText, tone: .neutral)
        pSet.icon("chevron.right", x: cw - pad - 16, y: 278, size: 14, tone: .muted)

        pSet.badge("Sign out", x: midX, y: 368, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "st_home", altText: "Sign out of Stripe?", toast: "Confirm ending dashboard session.")
        addStripeDock(pSet, active: 3)

        // 3 BẢNG TRƯỢT
        let shLink = PageCraft(id: "st_sh_link", name: "Create Payment Link", kind: .sheet, sheetHeight: 340)
        shLink.badge("Create Payment Link", x: pad + 88, y: 34, w: 164, h: 22, style: .plainText, tone: .neutral)
        shLink.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let stLinkCtaId = "st_link_cta"
        let presets = [("$9", "Create $9.00 Link"), ("$29", "Create $29.00 Link"), ("$99", "Create $99.00 Link"), ("$299", "Create $299.00 Link")]
        for (i, pr) in presets.enumerated() {
            let px = pad + 42.0 + Double(i) * 86.0
            shLink.badge(pr.0, x: px, y: 94, w: 74, h: 32, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: stLinkCtaId, radio: "st_link_price", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: pr.1)
        }
        let stLinkInId = shLink.frame(.inputField, id: "st_link_input", x: midX, y: 158, w: fullW, h: 44, radius: 10, placeholder: "Product or subscription name...")
        shLink.badge("Test Invalid", x: pad + 62, y: 210, w: 112, h: 26, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: stLinkInId, toast: "Invalid product name or currency mismatch!")
        shLink.badge("Create $99.00 Link", id: stLinkCtaId, x: midX, y: 264, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "st_links", toast: "Payment Link created & copied ✓")

        let shPayout = PageCraft(id: "st_sh_payout", name: "Instant Payout", kind: .sheet, sheetHeight: 310)
        shPayout.badge("Confirm Instant Payout", x: pad + 94, y: 34, w: 178, h: 22, style: .plainText, tone: .neutral)
        shPayout.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shPayout.frame(.sunkenPanel, x: midX, y: 124, w: fullW, h: 108, radius: 14)
        shPayout.badge("Amount: $9,410.00 USD", x: pad + 102, y: 98, w: 184, h: 22, style: .plainText, tone: .neutral)
        shPayout.badge("Destination: Chase Bank •••• 6789", x: pad + 128, y: 130, w: 236, h: 18, style: .plainText, tone: .muted)
        shPayout.badge("Arrives in 30 minutes · 1% fee", x: pad + 118, y: 158, w: 214, h: 17, style: .plainText, tone: .green)
        shPayout.badge("Send $9,410.00 Now", x: midX, y: 238, w: fullW - 6, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "st_payouts", altText: "Initiating Instant Payout...", toast: "Instant Payout $9,410.00 sent to Chase ✓")

        let shFlt = PageCraft(id: "st_sh_filter", name: "Date Range", kind: .sheet, sheetHeight: 280)
        shFlt.badge("Select Date Range", x: pad + 82, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shFlt.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let ranges = [("Today", "Gross volume · Today"), ("Last 7 Days", "Gross volume · 7D"), ("Last 30 Days", "Gross volume · 30D"), ("This Year", "Gross volume · YTD")]
        for (i, rg) in ranges.enumerated() {
            let ry = 90.0 + Double(i) * 44.0
            shFlt.frame(.singleRow, x: midX, y: ry, w: fullW, h: 38, radius: 10, tap: .goBack, targetPiece: stRangeId, toast: "Range: \(rg.0)", syncText: rg.1)
            shFlt.badge(rg.0, x: pad + 68, y: ry, w: 112, h: 19, style: .plainText, tone: .neutral)
            shFlt.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: ry, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "st_date_r", isDefault: i == 0)
        }

        return [
            pHome.build(), pPay.build(), pDet.build(), pCust.build(), pLinks.build(),
            pOut.build(), pDev.build(), pNoti.build(), pSet.build(),
            shLink.build(), shPayout.build(), shFlt.build()
        ]
    }
}
