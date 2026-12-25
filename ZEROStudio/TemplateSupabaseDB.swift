import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // L. SUPABASE DATABASE CONSOLE 1-1 — 7 MÀN HÌNH + 3 BẢNG TRƯỢT (TABLES · SQL · AUTH · RLS!)
    // =========================================================================
    static func buildSupabaseDBApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addSBDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("cylinder.split.1x2.fill", "Overview", "sb_home"),
                ("tablecells.fill", "Tables", "sb_tables"),
                ("terminal.fill", "SQL", "sb_sql"),
                ("person.2.fill", "Auth", "sb_auth")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        func addSBTopBar(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 22, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let act: StudioTapActionType = rightPage.hasPrefix("sb_sh") ? .openSheet : (rightPage.isEmpty ? .none : .navigatePage)
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .accent, tap: act, targetPage: rightPage, pin: .top)
            }
        }

        // 1. PROJECT HEALTH OVERVIEW
        let pHome = PageCraft(id: "sb_home", name: "Supabase · DB", contentHeight: 1080, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("bolt.fill", x: pad + 14, y: 27, size: 18, tone: .accent, pin: .top)
        pHome.badge("admin-core-prod", x: pad + 92, y: 27, w: 138, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("Healthy", x: cw - pad - 88, y: 27, w: 78, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pHome.icon("key.fill", x: cw - pad - 18, y: 27, size: 18, tone: .amber, tap: .navigatePage, targetPage: "sb_api", pin: .top)

        // 3 Vòng Tài Nguyên Database
        pHome.frame(.heroCard, x: midX, y: 138, w: fullW, h: 132, radius: 14)
        pHome.badge("PostgreSQL 16 · ap-southeast-1 (Singapore)", x: pad + 146, y: 92, w: 272, h: 17, style: .plainText, tone: .muted)
        let sbGauges: [(String, String, String, StudioSemanticTone)] = [
            ("28", "28%", "DB 148MB", .accent),
            ("36", "36%", "Conn 18/50", .cyan),
            ("14", "14%", "CPU Load", .green)
        ]
        let gStep = fullW / 3.0
        for (i, g) in sbGauges.enumerated() {
            let gx = pad + gStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: gx, y: 146, w: 66, h: 66, placeholder: g.0)
            pHome.badge(g.1, x: gx, y: 146, w: 44, h: 17, style: .plainText, tone: g.3)
            pHome.badge(g.2, x: gx, y: 192, w: gStep - 6, h: 14, style: .plainText, tone: .muted)
        }

        // 4 Dịch Vụ Cốt Lõi Supabase (2×2 Bento)
        let svcs: [(String, String, String, StudioSemanticTone, String)] = [
            ("tablecells.fill", "Database", "12 Tables · RLS On", .accent, "sb_tables"),
            ("person.2.fill", "Auth Users", "48.920 Registered", .cyan, "sb_auth"),
            ("externaldrive.fill", "Storage", "3 Buckets · 2.4 GB", .amber, "sb_storage"),
            ("dot.radiowaves.left.and.right", "Realtime", "1.284 WS Active", .green, "sb_sql")
        ]
        for (idx, sv) in svcs.enumerated() {
            let r = idx / 2; let c = idx % 2
            let sx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let sy = 274.0 + Double(r) * 104.0
            pHome.frame(.bentoSquare, x: sx, y: sy, w: halfW, h: 94, radius: 14, tap: .navigatePage, targetPage: sv.4)
            pHome.icon(sv.0, x: sx - halfW / 2.0 + 24, y: sy - 22, size: 20, tone: sv.3, motion: idx == 3 ? .pulse : .none)
            pHome.badge("OK", x: sx + halfW / 2.0 - 28, y: sy - 22, w: 40, h: 18, style: .softPill, tone: .green)
            pHome.badge(sv.1, x: sx, y: sy + 8, w: halfW - 16, h: 20, style: .plainText, tone: .neutral)
            pHome.badge(sv.2, x: sx, y: sy + 30, w: halfW - 16, h: 15, style: .plainText, tone: .muted)
        }

        // Uptime 99.99% + Realtime Connections Chart
        pHome.badge("Database Uptime · 30d", x: pad + 82, y: 454, w: 162, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("99.99%", x: cw - pad - 42, y: 454, w: 68, h: 20, style: .softPill, tone: .green)
        pHome.frame(.uptimeBars, x: midX, y: 492, w: fullW, h: 40, radius: 10)

        pHome.badge("Realtime API Requests", x: pad + 82, y: 540, w: 162, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("Test TB DB", x: cw - pad - 46, y: 540, w: 84, h: 22, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "sb_backups", altText: "Supabase · Auto Backup Ready", altTone: .green, toast: "Point-in-Time Snapshot #2512 hoàn tất (148 MB · 0ms downtime)")
        pHome.frame(.metricChart, x: midX, y: 622, w: fullW, h: 120, radius: 12, motion: .pulse)

        // Lối tắt nhanh
        pHome.frame(.singleRow, x: midX, y: 724, w: fullW, h: 52, radius: 12, tap: .navigatePage, targetPage: "sb_api")
        pHome.icon("lock.shield.fill", x: pad + 24, y: 724, size: 19, tone: .green)
        pHome.badge("Row Level Security (RLS) · Active", x: pad + 150, y: 724, w: 220, h: 18, style: .plainText, tone: .neutral)
        pHome.icon("chevron.right", x: cw - pad - 16, y: 724, size: 13, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 786, w: fullW, h: 52, radius: 12, tap: .navigatePage, targetPage: "sb_backups")
        pHome.icon("clock.arrow.circlepath", x: pad + 24, y: 786, size: 19, tone: .cyan)
        pHome.badge("Daily Backups & PITR Recovery", x: pad + 144, y: 786, w: 210, h: 18, style: .plainText, tone: .neutral)
        pHome.icon("chevron.right", x: cw - pad - 16, y: 786, size: 13, tone: .muted)
        addSBDock(pHome, active: 0)

        // 2. TABLE EDITOR
        let pTab = PageCraft(id: "sb_tables", name: "Table Editor", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSBTopBar(pTab, title: "Table Editor", rightIcon: "plus.circle.fill", rightPage: "sb_sh_insert")
        let tbls = ["users (48.9K)", "sessions (1.2K)", "orders (12.4K)", "api_keys (142)"]
        for (i, tb) in tbls.enumerated() {
            pTab.badge(tb, x: pad + 62.0 + Double(i) * 124.0, y: 80, w: 116, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "sb_tbl_chips", radio: "sb_tbl_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        pTab.badge("public.users", x: pad + 56, y: 120, w: 106, h: 20, style: .plainText, tone: .neutral)
        pTab.badge("RLS Bật", x: cw - pad - 48, y: 120, w: 84, h: 22, style: .iconPill, tone: .green, symbol: "lock.shield.fill")

        let rows = [("48920 · minh@zero.vn", "role: vip_pro · online: true"), ("48919 · vy@zero.vn", "role: member · online: true"), ("48918 · bao@zero.vn", "role: vip · online: false"), ("48917 · spam@bot.io", "role: banned · online: false")]
        for (i, rw) in rows.enumerated() {
            let ry = 178.0 + Double(i) * 76.0
            pTab.frame(.richRow, x: midX, y: ry, w: fullW, h: 66, radius: 12, tap: .openSheet, targetPage: "sb_sh_user")
            pTab.badge(rw.0, x: pad + 112, y: ry - 11, w: 196, h: 18, style: .plainText, tone: .neutral)
            pTab.badge(rw.1, x: pad + 114, y: ry + 11, w: 200, h: 15, style: .plainText, tone: i == 3 ? .red : .accent)
        }
        pTab.badge("+ Insert Row", x: midX, y: 496, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sb_sh_insert")
        addSBDock(pTab, active: 1)

        // 3. SQL EDITOR (CODE BLOCK + RUN QUERY + SYNTAX ERROR SHAKE!)
        let pSql = PageCraft(id: "sb_sql", name: "SQL Editor", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSBTopBar(pSql, title: "SQL Editor", rightIcon: "doc.text.fill", rightPage: "sb_sh_query")
        let sqlBoxId = pSql.frame(.codeBlock, id: "sb_sql_box", x: midX, y: 176, w: fullW, h: 204, accent: true, radius: 12)
        let sqlLines: [(String, StudioSemanticTone)] = [
            ("SELECT id, email, role, is_online", .accent),
            ("FROM public.users", .cyan),
            ("WHERE is_online = true", .green),
            ("ORDER BY last_seen DESC", .neutral),
            ("LIMIT 50;", .amber)
        ]
        for (i, sl) in sqlLines.enumerated() {
            pSql.badge(sl.0, x: pad + 184, y: 98.0 + Double(i) * 34.0, w: fullW - 44, h: 17, style: .plainText, tone: sl.1)
        }
        pSql.badge("Test Syntax Err", x: pad + halfW / 2, y: 314, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: sqlBoxId, toast: "ERROR 42601: syntax error at line 3!")
        pSql.badge("▶ Run Query", x: cw - pad - halfW / 2, y: 314, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "sb_tables", altText: "Executing SQL on PostgreSQL 16...", toast: "Success · 50 rows returned in 11ms ✓")
        pSql.frame(.sunkenPanel, x: midX, y: 404, w: fullW, h: 96, radius: 12)
        pSql.badge("Last Result · 200 OK · 11ms", x: pad + 104, y: 378, w: 186, h: 18, style: .plainText, tone: .green)
        pSql.badge("Returned 50 rows from public.users (48,920 total)", x: pad + 154, y: 412, w: fullW - 28, h: 16, style: .plainText, tone: .muted)
        addSBDock(pSql, active: 2)

        // 4. AUTH USERS MANAGER
        let pAuth = PageCraft(id: "sb_auth", name: "Auth Users", contentHeight: 800, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAuth.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pAuth.badge("Auth Users (48.920)", x: pad + 88, y: 22, w: 172, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAuth.badge("1.284 Active", x: cw - pad - 58, y: 22, w: 102, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pAuth.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Search user by email or UUID...")
        let aUsers = [("minh.nguyen@zero.vn", "Apple Sign-In · Verified", "Active", StudioSemanticTone.green), ("thaovy.dev@gmail.com", "Email/Pass · Verified", "Active", .green), ("bot.spam@temp.io", "Rate limited · Banned", "Banned", .red)]
        for (i, au) in aUsers.enumerated() {
            let ay = 136.0 + Double(i) * 82.0
            pAuth.frame(.richRow, x: midX, y: ay, w: fullW, h: 70, radius: 12, tap: .openSheet, targetPage: "sb_sh_user")
            pAuth.icon("person.fill", x: pad + 24, y: ay, size: 19, tone: au.3)
            pAuth.badge(au.0, x: pad + 140, y: ay - 11, w: 196, h: 18, style: .plainText, tone: .neutral)
            pAuth.badge(au.1, x: pad + 132, y: ay + 11, w: 180, h: 15, style: .plainText, tone: .muted)
            pAuth.badge(au.2, x: cw - pad - 42, y: ay, w: 66, h: 22, style: .softPill, tone: au.3)
        }
        addSBDock(pAuth, active: 3)

        // 5. STORAGE · 6. API KEYS & RLS · 7. BACKUPS
        let pSto = PageCraft(id: "sb_storage", name: "Storage", builtHeight: ch, topBleed: true, bottomBleed: true)
        addSBTopBar(pSto, title: "Storage Buckets")
        let bkts = [("ipa-builds (Private)", "1.8 GB · 42 files"), ("user-avatars (Public)", "420 MB · 14.2K files"), ("db-exports (Private)", "180 MB · 12 files")]
        for (i, bk) in bkts.enumerated() {
            let by = 104.0 + Double(i) * 76.0
            pSto.frame(.richRow, x: midX, y: by, w: fullW, h: 64, radius: 12)
            pSto.icon("externaldrive.fill", x: pad + 24, y: by, size: 19, tone: .amber)
            pSto.badge(bk.0, x: pad + 128, y: by - 11, w: 186, h: 18, style: .plainText, tone: .neutral)
            pSto.badge(bk.1, x: pad + 116, y: by + 11, w: 162, h: 15, style: .plainText, tone: .muted)
        }
        addSBDock(pSto, active: 0)

        let pApi = PageCraft(id: "sb_api", name: "API & RLS", builtHeight: ch, topBleed: true, bottomBleed: true)
        addSBTopBar(pApi, title: "Project API Keys")
        pApi.frame(.heroCard, x: midX, y: 124, w: fullW, h: 104, radius: 14)
        pApi.badge("service_role (Secret)", x: pad + 88, y: 92, w: 158, h: 18, style: .plainText, tone: .red)
        let sbKeyId = pApi.badge("eyJhbGci••••••9xP2", id: "sb_srv_key", x: pad + 104, y: 126, w: 186, h: 20, style: .plainText, tone: .accent, tap: .toggleState, altText: "eyJhbGciOiJIUzI1NiJ9xP2", altTone: .green)
        pApi.icon("eye.fill", x: cw - pad - 56, y: 126, size: 19, tone: .muted, tap: .toggleState, targetPiece: sbKeyId, altSymbol: "eye.slash.fill", altTone: .muted)
        pApi.icon("doc.on.doc.fill", x: cw - pad - 22, y: 126, size: 18, tone: .accent, tap: .showToast, toast: "Copied service_role key ✓")
        pApi.frame(.singleRow, x: midX, y: 214, w: fullW, h: 54, radius: 12)
        pApi.badge("Enforce Row Level Security", x: pad + 118, y: 214, w: 212, h: 19, style: .plainText, tone: .neutral)
        pApi.frame(.switchToggle, x: cw - pad - 36, y: 214, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addSBDock(pApi, active: 0)

        let pBak = PageCraft(id: "sb_backups", name: "Backups PITR", builtHeight: ch, topBleed: true, bottomBleed: true)
        addSBTopBar(pBak, title: "Database Backups")
        pBak.frame(.richRow, x: midX, y: 108, w: fullW, h: 68, radius: 12)
        pBak.icon("checkmark.seal.fill", x: pad + 26, y: 108, size: 20, tone: .green)
        pBak.badge("Snapshot 25/12 · 03:00", x: pad + 132, y: 96, w: 184, h: 18, style: .plainText, tone: .neutral)
        pBak.badge("148 MB · PostgreSQL 16", x: pad + 128, y: 120, w: 176, h: 15, style: .plainText, tone: .muted)
        pBak.badge("Restore", x: cw - pad - 44, y: 108, w: 70, h: 26, style: .outlinePill, tone: .amber, tap: .openAlert, targetPage: "sb_home", altText: "Restore Snapshot 25/12?", toast: "Dữ liệu hiện tại sẽ được khôi phục về mốc 03:00 hôm nay.")
        pBak.badge("Test Lỗi Kết Nối Pool", x: midX, y: 194, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Max Connections Reached (50/50)", toast: "Pool kết nối PostgreSQL đã đầy. Bật Supavisor Transaction Mode để giải phóng!")
        addSBDock(pBak, active: 0)

        // 3 BẢNG TRƯỢT
        let shUser = PageCraft(id: "sb_sh_user", name: "Quản Lý Auth User", kind: .sheet, sheetHeight: 290)
        shUser.badge("minh.nguyen@zero.vn", x: pad + 104, y: 34, w: 194, h: 22, style: .plainText, tone: .neutral)
        shUser.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shUser.badge("Ban User (Khóa đăng nhập)", x: midX, y: 102, w: fullW, h: 42, style: .solidPill, tone: .red, tap: .goBack, toast: "User banned & sessions revoked ✓")
        shUser.badge("Send Magic Link", x: midX, y: 160, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .goBack, toast: "Magic login link sent ✓")
        shUser.badge("Close", x: midX, y: 216, w: fullW, h: 38, style: .outlinePill, tone: .neutral, tap: .goBack)

        let shIns = PageCraft(id: "sb_sh_insert", name: "Insert Row", kind: .sheet, sheetHeight: 280)
        shIns.badge("Insert into public.users", x: pad + 102, y: 34, w: 192, h: 22, style: .plainText, tone: .neutral)
        shIns.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shIns.frame(.inputField, x: midX, y: 102, w: fullW, h: 44, radius: 10, placeholder: "email (e.g. newuser@zero.vn)...")
        shIns.badge("Save Row", x: midX, y: 180, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .goBack, toast: "Inserted 1 row into public.users ✓")

        let shQry = PageCraft(id: "sb_sh_query", name: "Mẫu SQL Nhanh", kind: .sheet, sheetHeight: 270)
        shQry.badge("SQL Snippets", x: pad + 68, y: 34, w: 126, h: 22, style: .plainText, tone: .neutral)
        shQry.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shQry.badge("Count Online Users", x: midX, y: 98, w: fullW, h: 40, style: .softPill, tone: .accent, tap: .goBack, toast: "Loaded SQL: Count Online Users")
        shQry.badge("Top 50 VIP Accounts", x: midX, y: 152, w: fullW, h: 40, style: .softPill, tone: .cyan, tap: .goBack, toast: "Loaded SQL: Top 50 VIP")
        shQry.badge("Find Failed Auth Logs", x: midX, y: 206, w: fullW, h: 40, style: .softPill, tone: .amber, tap: .goBack, toast: "Loaded SQL: Failed Auth Logs")

        return [
            pHome.build(), pTab.build(), pSql.build(), pAuth.build(),
            pSto.build(), pApi.build(), pBak.build(),
            shUser.build(), shIns.build(), shQry.build()
        ]
    }
}
