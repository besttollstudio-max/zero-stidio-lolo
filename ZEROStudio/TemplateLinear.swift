import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // N. LINEAR OPS & ISSUE TRACKER 1-1 — 7 MÀN HÌNH + 2 BẢNG TRƯỢT (CYCLE · ISSUES · INBOX · ROADMAP!)
    // =========================================================================
    static func buildLinearApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addLinearDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("checklist", "Issues", "ln_home"),
                ("tray.full.fill", "Inbox", "ln_inbox"),
                ("chart.line.uptrend.xyaxis", "Cycle", "ln_cycle"),
                ("folder.fill", "Projects", "ln_projects")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 1 && active != 1 {
                    p.badge("2", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .accent, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. MY ISSUES & ACTIVE CYCLE (CHUẨN LINEAR MIDNIGHT INDIGO!)
        let pHome = PageCraft(id: "ln_home", name: "Linear · Issues", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("ZERO Workspace", x: pad + 72, y: 27, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 52, y: 27, size: 18, tone: .muted, tap: .navigatePage, targetPage: "ln_search", pin: .top)
        pHome.icon("plus.circle.fill", x: cw - pad - 16, y: 27, size: 21, tone: .accent, tap: .openSheet, targetPage: "ln_sh_create", pin: .top)

        // Active Cycle Card
        pHome.frame(.heroCard, x: midX, y: 138, w: fullW, h: 136, radius: 16, tap: .navigatePage, targetPage: "ln_cycle")
        pHome.badge("Active Cycle 24", x: pad + 74, y: 92, w: 136, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("74% Done", x: cw - pad - 48, y: 92, w: 80, h: 22, style: .softPill, tone: .accent)
        pHome.frame(.progressThin, x: midX, y: 126, w: fullW - 28, h: 10, motion: .progressRun)
        pHome.badge("34 Done · 8 In Progress · 2 Urgent", x: pad + 132, y: 158, w: 248, h: 17, style: .plainText, tone: .muted)
        pHome.badge("Ends in 3 days", x: pad + 64, y: 184, w: 112, h: 20, style: .softPill, tone: .cyan)

        // Velocity Sparkline
        pHome.badge("Cycle Velocity", x: pad + 62, y: 234, w: 120, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.metricChart, x: midX, y: 312, w: fullW, h: 116, radius: 14, tap: .navigatePage, targetPage: "ln_cycle", motion: .pulse)

        // My Issues Grouped
        pHome.badge("In Progress (3)", x: pad + 64, y: 398, w: 126, h: 19, style: .plainText, tone: .amber)
        let inProg: [(String, String, String, StudioSemanticTone)] = [
            ("ZER-148 · ServerCat Live Telemetry", "Urgent · Backend", "Urgent", .red),
            ("ZER-146 · GitHub 6x Parallel Push", "High · ZERO Deploy", "High", .amber),
            ("ZER-142 · VNPay 1-1 Curved Dock", "Medium · iOS UI", "iOS", .accent)
        ]
        for (i, isItem) in inProg.enumerated() {
            let iy = 456.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: iy, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "ln_detail")
            pHome.icon("circle.fill", x: pad + 22, y: iy, size: 9, tone: .amber, motion: i == 0 ? .pulse : .none)
            pHome.badge(isItem.0, x: pad + 156, y: iy - 11, w: 228, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(isItem.1, x: pad + 114, y: iy + 11, w: 146, h: 15, style: .plainText, tone: .muted)
            pHome.badge(isItem.2, x: cw - pad - 38, y: iy, w: 58, h: 22, style: .softPill, tone: isItem.3)
        }

        pHome.badge("Todo (2)", x: pad + 44, y: 698, w: 84, h: 19, style: .plainText, tone: .muted)
        let todos = [("ZER-151 · TikTok & Telegram Templates", "v2.16 · Social"), ("ZER-152 · Auto Export AI Manifest", "v8.1 · Tooling")]
        for (i, td) in todos.enumerated() {
            let ty = 754.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: "ln_detail")
            pHome.icon("circle", x: pad + 22, y: ty, size: 15, tone: .muted)
            pHome.badge(td.0, x: pad + 160, y: ty - 11, w: 242, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(td.1, x: pad + 106, y: ty + 11, w: 132, h: 15, style: .plainText, tone: .muted)
        }
        addLinearDock(pHome, active: 0)

        // 2. INBOX · 3. CYCLE · 4. PROJECTS · 5. ISSUE DETAIL · 6. SEARCH · 7. SETTINGS
        let pInb = PageCraft(id: "ln_inbox", name: "Inbox", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pInb.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pInb.badge("Inbox (2)", x: pad + 52, y: 27, w: 96, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pInb.badge("Test Push", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "ln_detail", altText: "Linear · Assigned ZER-148", altTone: .accent, toast: "Bạn vừa được giao task khẩn: ServerCat Live Telemetry (Urgent)", pin: .top)
        let iRows = [("Assigned ZER-148 to you", "Urgent · 4m ago", StudioSemanticTone.red), ("ZER-142 marked Done by @admin", "Cycle 24 · 28m ago", .green), ("Comment on ZER-146", "6x Parallel push looks clean!", .accent)]
        for (i, r) in iRows.enumerated() {
            let ry = 104.0 + Double(i) * 82.0
            pInb.frame(.richRow, x: midX, y: ry, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "ln_detail")
            pInb.icon("circle.fill", x: pad + 20, y: ry, size: 8, tone: r.2)
            pInb.badge(r.0, x: pad + 148, y: ry - 11, w: 220, h: 18, style: .plainText, tone: .neutral)
            pInb.badge(r.1, x: pad + 138, y: ry + 11, w: 200, h: 15, style: .plainText, tone: .muted)
        }
        addLinearDock(pInb, active: 1)

        let pCyc = PageCraft(id: "ln_cycle", name: "Active Cycle", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCyc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCyc.badge("Cycle Velocity", x: pad + 72, y: 27, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let cycValId = "ln_cyc_val"
        let cycs = [("Cycle 24", "74% · 34/46 pts"), ("Cycle 23", "96% · 48/50 pts"), ("Cycle 22", "92% · 44/48 pts")]
        for (i, c) in cycs.enumerated() {
            pCyc.badge(c.0, x: pad + 52.0 + Double(i) * 104.0, y: 80, w: 94, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, targetPiece: cycValId, radio: "ln_cyc_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill, syncText: c.1)
        }
        pCyc.badge("74% · 34/46 pts", id: cycValId, x: pad + 88, y: 124, w: 162, h: 22, style: .plainText, tone: .accent)
        pCyc.frame(.metricChart, x: midX, y: 214, w: fullW, h: 136, radius: 14, motion: .pulse)
        pCyc.badge("Daily Shipping Streak", x: pad + 82, y: 312, w: 160, h: 19, style: .plainText, tone: .neutral)
        pCyc.frame(.uptimeBars, x: midX, y: 352, w: fullW, h: 42, radius: 12)
        addLinearDock(pCyc, active: 2)

        let pProj = PageCraft(id: "ln_projects", name: "Projects", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProj.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pProj.badge("Roadmap & Projects", x: pad + 92, y: 27, w: 178, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let projs = [("ZERO Studio v2.15 · Admin 1-1", "82% · On Track", StudioSemanticTone.green), ("ZERO Deploy v8 · Turbo IPA", "100% · Shipped", .cyan), ("Admin Core API v4", "64% · In Progress", .amber)]
        for (i, pr) in projs.enumerated() {
            let py = 114.0 + Double(i) * 108.0
            pProj.frame(.heroCard, x: midX, y: py, w: fullW, h: 94, radius: 14, tap: .navigatePage, targetPage: "ln_home")
            pProj.badge(pr.0, x: pad + 138, y: py - 22, w: 256, h: 19, style: .plainText, tone: .neutral)
            pProj.badge(pr.1, x: pad + 78, y: py + 4, w: 136, h: 19, style: .softPill, tone: pr.2)
            pProj.frame(.progressThin, x: midX, y: py + 30, w: fullW - 28, h: 8, motion: .progressRun)
        }
        addLinearDock(pProj, active: 3)

        let pDet = PageCraft(id: "ln_detail", name: "Issue Detail", builtHeight: ch, topBleed: true, bottomBleed: true)
        pDet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDet.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pDet.badge("ZER-148", x: midX, y: 27, w: 100, h: 20, style: .plainText, tone: .accent, pin: .top)
        pDet.frame(.heroCard, x: midX, y: 150, w: fullW, h: 158, radius: 16)
        pDet.badge("ServerCat Live Telemetry Dashboard", x: pad + 146, y: 98, w: 272, h: 20, style: .plainText, tone: .neutral)
        pDet.badge("In Progress", x: pad + 62, y: 134, w: 102, h: 24, style: .dotPill, tone: .amber, tap: .openSheet, targetPage: "ln_sh_status")
        pDet.badge("Urgent", x: pad + 154, y: 134, w: 68, h: 24, style: .solidPill, tone: .red)
        pDet.badge("Thêm biểu đồ Online, CPU/RAM và Uptime 30d.", x: pad + 154, y: 184, w: fullW - 28, h: 16, style: .plainText, tone: .muted)
        pDet.badge("Báo Blocker", x: pad + halfW / 2, y: 276, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Issue Blocked by Dependency", toast: "ZER-148 đang chờ API /realtime hoàn tất trên Production!")
        pDet.badge("Mark as Done", x: cw - pad - halfW / 2, y: 276, w: halfW, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "ln_home", altText: "Updating Cycle 24...", toast: "ZER-148 moved to Done ✓")
        addLinearDock(pDet, active: 0)

        let pSrch = PageCraft(id: "ln_search", name: "Search Issues", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSrch.badge("Search Issues", x: midX, y: 27, w: 140, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSrch.frame(.searchBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Search ZER-148, Urgent, Backend...")
        addLinearDock(pSrch, active: 0)

        let pSet = PageCraft(id: "ln_settings", name: "Workspace", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSet.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSet.badge("Workspace", x: midX, y: 27, w: 120, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addLinearDock(pSet, active: 0)

        // 2 BẢNG TRƯỢT
        let shCreate = PageCraft(id: "ln_sh_create", name: "Create Issue", kind: .sheet, sheetHeight: 300)
        shCreate.badge("New Issue · ZERO", x: pad + 82, y: 34, w: 154, h: 22, style: .plainText, tone: .neutral)
        shCreate.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let lnInId = shCreate.frame(.inputField, id: "ln_issue_in", x: midX, y: 98, w: fullW, h: 44, radius: 12, placeholder: "Issue title...")
        shCreate.badge("Bỏ trống (Test lỗi)", x: pad + halfW / 2, y: 176, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: lnInId, toast: "Issue title is required!")
        shCreate.badge("Create Issue", x: cw - pad - halfW / 2, y: 176, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ln_home", altText: "Creating ZER-153...", toast: "Created ZER-153 in Cycle 24 ✓")

        let shStat = PageCraft(id: "ln_sh_status", name: "Change Status", kind: .sheet, sheetHeight: 290)
        shStat.badge("Change Issue Status", x: pad + 92, y: 34, w: 172, h: 22, style: .plainText, tone: .neutral)
        shStat.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let stats = ["Todo", "In Progress", "Done"]
        for (i, st) in stats.enumerated() {
            let sy = 96.0 + Double(i) * 54.0
            shStat.frame(.singleRow, x: midX, y: sy, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Status -> \(st)")
            shStat.badge(st, x: pad + 72, y: sy, w: 120, h: 18, style: .plainText, tone: .neutral)
            shStat.icon(i == 1 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 19, tone: i == 1 ? .amber : .muted, altSymbol: i == 1 ? "circle" : "checkmark.circle.fill", altTone: i == 1 ? .muted : .amber, radio: "ln_st_r", isDefault: i == 1)
        }

        return [
            pHome.build(), pInb.build(), pCyc.build(), pProj.build(),
            pDet.build(), pSrch.build(), pSet.build(),
            shCreate.build(), shStat.build()
        ]
    }
}
