import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // K. VERCEL CLOUD 1-1 — 7 MÀN HÌNH + 3 BẢNG TRƯỢT (ĐEN TUYỀN · DEPLOY · ANALYTICS · WAF!)
    // =========================================================================
    static func buildVercelBlackApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addVercelDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("square.grid.2x2.fill", "Projects", "vc_home"),
                ("bolt.fill", "Deploys", "vc_deploys"),
                ("chart.bar.fill", "Analytics", "vc_analytics"),
                ("shield.fill", "Firewall", "vc_firewall")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        func addVercelTopBar(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 22, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let act: StudioTapActionType = rightPage.hasPrefix("vc_sh") ? .openSheet : (rightPage.isEmpty ? .none : .navigatePage)
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .onColor, tap: act, targetPage: rightPage, pin: .top)
            }
        }

        // 1. PROJECTS OVERVIEW (ĐEN TUYỀN CHUẨN VERCEL!)
        let pHome = PageCraft(id: "vc_home", name: "Vercel · Projects", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("▲ zero-team", x: pad + 62, y: 27, w: 118, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("PRO", x: pad + 148, y: 27, w: 46, h: 20, style: .outlinePill, tone: .accent, pin: .top)
        pHome.icon("key.fill", x: cw - pad - 50, y: 27, size: 18, tone: .muted, tap: .navigatePage, targetPage: "vc_env", pin: .top)
        pHome.icon("plus.circle.fill", x: cw - pad - 16, y: 27, size: 20, tone: .accent, tap: .openSheet, targetPage: "vc_sh_deploy", pin: .top)

        pHome.frame(.searchBar, x: midX, y: 80, w: fullW, h: 38, border: .thin, surface: .flat, placeholder: "Search Projects & Domains...")

        // Thẻ Production chính
        pHome.frame(.heroCard, x: midX, y: 198, w: fullW, h: 170, radius: 12, tap: .navigatePage, targetPage: "vc_logs")
        pHome.badge("admin-core-web", x: pad + 82, y: 136, w: 146, h: 22, style: .plainText, tone: .neutral)
        pHome.badge("Ready", x: cw - pad - 44, y: 136, w: 72, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pHome.badge("admin-core.vercel.app ↗", x: pad + 104, y: 164, w: 194, h: 17, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "vc_domains")
        pHome.badge("main · a4f92c1 · 38s build", x: pad + 108, y: 192, w: 200, h: 16, style: .plainText, tone: .muted)
        pHome.frame(.dividerLine, x: midX, y: 218, w: fullW - 24, h: 4)
        pHome.badge("Build Logs", x: pad + 62, y: 250, w: 96, h: 30, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "vc_logs")
        pHome.badge("Rollback", x: midX, y: 250, w: 88, h: 30, style: .outlinePill, tone: .amber, tap: .openSheet, targetPage: "vc_sh_rollback")
        pHome.badge("Redeploy", x: cw - pad - 54, y: 250, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vc_sh_deploy")

        // 3 Ô Realtime KPI
        let kGap = 8.0; let kW = (fullW - kGap * 2) / 3.0
        let vcKpis: [(String, String, StudioSemanticTone, String)] = [
            ("842", "Online Now", .green, "vc_analytics"),
            ("14.2K", "Req / hr", .cyan, "vc_analytics"),
            ("0.02%", "Error Rate", .accent, "vc_firewall")
        ]
        for (i, k) in vcKpis.enumerated() {
            let kx = pad + Double(i) * (kW + kGap) + kW / 2.0
            pHome.frame(.kpiThirdTile, x: kx, y: 334, w: kW, h: 70, radius: 10, tap: .navigatePage, targetPage: k.3)
            pHome.badge(k.0, x: kx, y: 322, w: kW - 10, h: 24, style: .plainText, tone: k.2)
            pHome.badge(k.1, x: kx, y: 348, w: kW - 10, h: 15, style: .plainText, tone: .muted)
        }

        // Edge Network Uptime
        pHome.badge("Edge Network Status", x: pad + 78, y: 396, w: 154, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("100% Global", x: cw - pad - 52, y: 396, w: 98, h: 20, style: .softPill, tone: .green)
        pHome.frame(.uptimeBars, x: midX, y: 436, w: fullW, h: 40, radius: 10)

        // Biểu Đồ Realtime Requests
        pHome.badge("Edge Requests · 24h", x: pad + 78, y: 484, w: 154, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.metricChart, x: midX, y: 562, w: fullW, h: 120, radius: 12, tap: .navigatePage, targetPage: "vc_analytics", motion: .pulse)

        // Other Projects
        pHome.badge("Other Projects", x: pad + 60, y: 652, w: 118, h: 19, style: .plainText, tone: .neutral)
        let projs = [("zero-docs-site", "docs.zerostudio.vn · Ready", "2h ago", StudioSemanticTone.green), ("api-gateway-edge", "api.zerostudio.vn · Ready", "1d ago", .green), ("staging-preview", "staging.vercel.app · Building", "Just now", .amber)]
        for (i, pr) in projs.enumerated() {
            let py = 710.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: py, w: fullW, h: 68, radius: 12, tap: .navigatePage, targetPage: "vc_deploys")
            pHome.icon("circle.fill", x: pad + 22, y: py, size: 9, tone: pr.3, motion: i == 2 ? .pulse : .none)
            pHome.badge(pr.0, x: pad + 114, y: py - 11, w: 152, h: 19, style: .plainText, tone: .neutral)
            pHome.badge(pr.1, x: pad + 136, y: py + 11, w: 196, h: 15, style: .plainText, tone: .muted)
            pHome.badge(pr.2, x: cw - pad - 42, y: py, w: 66, h: 17, style: .plainText, tone: .muted)
        }
        addVercelDock(pHome, active: 0)

        // 2. DEPLOYMENTS
        let pDep = PageCraft(id: "vc_deploys", name: "Deployments", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pDep, title: "Deployments", rightIcon: "arrow.counterclockwise", rightPage: "vc_sh_rollback")
        pDep.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 38, placeholder: "All|Production|Preview")
        let deps = [("a4f92c1 · Production", "Ready · 38s · 2m ago", "Current", StudioSemanticTone.green), ("9c2b81e · Preview", "Ready · 41s · 3h ago", "Preview", .cyan), ("7e1a04d · Production", "Error · Exit code 1", "Failed", .red)]
        for (i, d) in deps.enumerated() {
            let dy = 156.0 + Double(i) * 84.0
            pDep.frame(.richRow, x: midX, y: dy, w: fullW, h: 72, radius: 12, tap: i == 2 ? .showErrorAlert : .navigatePage, targetPage: "vc_logs", altText: "Build Error · Missing ENV", toast: "Thiếu biến DATABASE_URL khi build production. Vào Env Vars để bổ sung!")
            pDep.icon(i == 2 ? "xmark.circle.fill" : "checkmark.circle.fill", x: pad + 24, y: dy, size: 19, tone: d.3)
            pDep.badge(d.0, x: pad + 132, y: dy - 12, w: 178, h: 19, style: .plainText, tone: .neutral)
            pDep.badge(d.1, x: pad + 128, y: dy + 12, w: 170, h: 15, style: .plainText, tone: .muted)
            pDep.badge(d.2, x: cw - pad - 44, y: dy, w: 70, h: 22, style: .softPill, tone: d.3)
        }
        addVercelDock(pDep, active: 1)

        // 3. BUILD & RUNTIME LOGS
        let pLogs = PageCraft(id: "vc_logs", name: "Runtime Logs", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pLogs, title: "Build & Runtime Logs")
        pLogs.frame(.codeBlock, x: midX, y: 198, w: fullW, h: 244, accent: true, radius: 12)
        let vLogs: [(String, StudioSemanticTone)] = [
            ("GET /api/status 200 · 14ms · sin1", .green),
            ("POST /api/users 201 · 28ms · sin1", .cyan),
            ("EDGE Cache HIT /assets/app.js", .neutral),
            ("GET /api/metrics 200 · 19ms · hkg1", .green),
            ("WARN Rate limit 80% IP 14.161.*", .amber),
            ("POST /api/webhook 200 · 11ms", .green)
        ]
        for (i, vl) in vLogs.enumerated() {
            pLogs.badge(vl.0, x: pad + 184, y: 100.0 + Double(i) * 34.0, w: fullW - 44, h: 17, style: .plainText, tone: vl.1)
        }
        pLogs.badge("Instant Rollback", x: pad + halfW / 2, y: 364, w: halfW, h: 42, style: .outlinePill, tone: .amber, tap: .openSheet, targetPage: "vc_sh_rollback")
        pLogs.badge("Redeploy Now", x: cw - pad - halfW / 2, y: 364, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "vc_home", altText: "Building on Vercel Edge...", toast: "Production deployment Ready ✓")
        addVercelDock(pLogs, active: 1)

        // 4. ANALYTICS & SPEED INSIGHTS
        let pAna = PageCraft(id: "vc_analytics", name: "Web Analytics", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pAna, title: "Web Analytics")
        let vcVisId = "vc_vis_val"
        let vrgs = [("24H", "14.2K Visitors"), ("7D", "96.4K Visitors"), ("30D", "412K Visitors")]
        for (i, r) in vrgs.enumerated() {
            pAna.badge(r.0, x: pad + 42.0 + Double(i) * 86.0, y: 80, w: 74, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vcVisId, radio: "vc_ana_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill, syncText: r.1)
        }
        pAna.frame(.heroCard, x: midX, y: 214, w: fullW, h: 204, radius: 12)
        pAna.badge("14.2K Visitors", id: vcVisId, x: pad + 82, y: 136, w: 148, h: 24, style: .plainText, tone: .neutral)
        pAna.badge("RES 98/100", x: cw - pad - 54, y: 136, w: 92, h: 22, style: .softPill, tone: .green)
        pAna.frame(.metricChart, x: midX, y: 238, w: fullW - 24, h: 118, radius: 10, motion: .pulse)
        pAna.frame(.singleRow, x: midX, y: 364, w: fullW, h: 52, radius: 12)
        pAna.badge("Vietnam (VN)", x: pad + 72, y: 364, w: 124, h: 19, style: .plainText, tone: .neutral)
        pAna.badge("74% · 10.5K", x: cw - pad - 58, y: 364, w: 96, h: 20, style: .softPill, tone: .cyan)
        pAna.frame(.singleRow, x: midX, y: 426, w: fullW, h: 52, radius: 12)
        pAna.badge("Singapore (SG)", x: pad + 78, y: 426, w: 136, h: 19, style: .plainText, tone: .neutral)
        pAna.badge("18% · 2.5K", x: cw - pad - 58, y: 426, w: 96, h: 20, style: .softPill, tone: .green)
        addVercelDock(pAna, active: 2)

        // 5. EDGE FIREWALL · 6. DOMAINS · 7. ENV VARS
        let pFw = PageCraft(id: "vc_firewall", name: "Edge Firewall", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pFw, title: "Edge Firewall & WAF")
        pFw.badge("Test Cảnh Báo DDoS", x: midX, y: 86, w: fullW, h: 38, style: .solidPill, tone: .red, tap: .showPushBanner, targetPage: "vc_firewall", altText: "Vercel WAF · Mitigated Spike", altTone: .red, toast: "Edge Firewall đã tự động chặn 1.840 requests/phút từ botnet!")
        let fwRows = [("Attack Challenge Mode", false), ("DDoS Auto Mitigation", true), ("Rate Limit (100 req/10s)", true)]
        for (i, fw) in fwRows.enumerated() {
            let fy = 154.0 + Double(i) * 64.0
            pFw.frame(.singleRow, x: midX, y: fy, w: fullW, h: 54, radius: 12)
            pFw.badge(fw.0, x: pad + 114, y: fy, w: 204, h: 19, style: .plainText, tone: .neutral)
            pFw.frame(.switchToggle, x: cw - pad - 36, y: fy, w: 48, h: 26, accent: fw.1, toggled: fw.1, tap: .toggleState)
        }
        pFw.badge("Quản lý Domains & SSL", x: midX, y: 374, w: fullW, h: 42, style: .outlinePill, tone: .cyan, tap: .navigatePage, targetPage: "vc_domains")
        addVercelDock(pFw, active: 3)

        let pDom = PageCraft(id: "vc_domains", name: "Domains SSL", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pDom, title: "Domains & SSL")
        let doms = ["admin-core.vercel.app", "api.zerostudio.vn", "app.zerostudio.vn"]
        for (i, dm) in doms.enumerated() {
            let dy = 102.0 + Double(i) * 68.0
            pDom.frame(.singleRow, x: midX, y: dy, w: fullW, h: 56, radius: 12)
            pDom.icon("globe", x: pad + 24, y: dy, size: 19, tone: .cyan)
            pDom.badge(dm, x: pad + 130, y: dy, w: 178, h: 18, style: .plainText, tone: .neutral)
            pDom.badge("Valid SSL", x: cw - pad - 48, y: dy, w: 78, h: 22, style: .softPill, tone: .green)
        }
        addVercelDock(pDom, active: 0)

        let pEnv = PageCraft(id: "vc_env", name: "Env Variables", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVercelTopBar(pEnv, title: "Environment Variables", rightIcon: "plus.circle.fill", rightPage: "vc_sh_add_env")
        let vcKeyId = pEnv.badge("postgres://••••••sslmode", id: "vc_db_val", x: pad + 132, y: 120, w: 194, h: 17, style: .plainText, tone: .muted, tap: .toggleState, altText: "postgres://neon-sg/prod", altTone: .green)
        pEnv.frame(.richRow, x: midX, y: 108, w: fullW, h: 66, radius: 12)
        pEnv.badge("DATABASE_URL", x: pad + 92, y: 94, w: 132, h: 18, style: .plainText, tone: .accent)
        pEnv.icon("eye.fill", x: cw - pad - 24, y: 108, size: 18, tone: .muted, tap: .toggleState, targetPiece: vcKeyId, altSymbol: "eye.slash.fill", altTone: .muted)
        pEnv.badge("+ Thêm Biến Mới", x: midX, y: 194, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vc_sh_add_env")
        addVercelDock(pEnv, active: 0)

        // 3 BẢNG TRƯỢT
        let shRoll = PageCraft(id: "vc_sh_rollback", name: "Instant Rollback", kind: .sheet, sheetHeight: 300)
        shRoll.badge("Instant Rollback", x: pad + 78, y: 34, w: 146, h: 22, style: .plainText, tone: .amber)
        shRoll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let prevVers = ["9c2b81e · 3h ago (Stable)", "6a1d44b · Yesterday"]
        for (i, pv) in prevVers.enumerated() {
            let py = 96.0 + Double(i) * 56.0
            shRoll.frame(.singleRow, x: midX, y: py, w: fullW, h: 48, radius: 12)
            shRoll.badge(pv, x: pad + 114, y: py, w: 196, h: 18, style: .plainText, tone: .neutral)
            shRoll.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: py, size: 19, tone: i == 0 ? .green : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .green, radio: "vc_rb_r", isDefault: i == 0)
        }
        shRoll.badge("Rollback Ngay (0s Downtime)", x: midX, y: 230, w: fullW, h: 44, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "vc_home", altText: "Switching Edge Route...", toast: "Rolled back to 9c2b81e ✓")

        let shEnv = PageCraft(id: "vc_sh_add_env", name: "Thêm Biến Env", kind: .sheet, sheetHeight: 300)
        shEnv.badge("Add Environment Variable", x: pad + 106, y: 34, w: 204, h: 22, style: .plainText, tone: .neutral)
        shEnv.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let vcEnvInId = shEnv.frame(.inputField, id: "vc_env_key_in", x: midX, y: 102, w: fullW, h: 44, radius: 10, placeholder: "KEY_NAME (e.g. API_SECRET)...")
        shEnv.badge("Test Key sai", x: pad + halfW / 2, y: 182, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: vcEnvInId, toast: "Invalid variable name format!")
        shEnv.badge("Save & Redeploy", x: cw - pad - halfW / 2, y: 182, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .goBack, toast: "Saved Env Variable ✓")

        let shDep = PageCraft(id: "vc_sh_deploy", name: "Deploy Nhanh", kind: .sheet, sheetHeight: 260)
        shDep.badge("Trigger Production Deploy", x: pad + 106, y: 34, w: 204, h: 22, style: .plainText, tone: .neutral)
        shDep.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shDep.badge("Deploy main (Use Cache)", x: midX, y: 108, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "vc_deploys", altText: "Deploying to Vercel Edge...", toast: "Deployment Ready in 28s ✓")
        shDep.badge("Rebuild Without Cache", x: midX, y: 168, w: fullW, h: 42, style: .outlinePill, tone: .amber, tap: .showLoadingThen, targetPage: "vc_deploys", altText: "Clean rebuilding...", toast: "Clean build Ready ✓")

        return [
            pHome.build(), pDep.build(), pLogs.build(), pAna.build(),
            pFw.build(), pDom.build(), pEnv.build(),
            shRoll.build(), shEnv.build(), shDep.build()
        ]
    }
}
