import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // I. ADMIN SERVER PRO 1-1 — 10 MÀN HÌNH + 3 BẢNG TRƯỢT (ONLINE · TỔNG USER · CPU/RAM · UPTIME · TERMINAL!)
    // =========================================================================
    static func buildAdminDarkApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addAdminDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("waveform.path.ecg", "Tổng quan", "adm_home"),
                ("server.rack", "Server", "adm_servers"),
                ("person.2.fill", "Tài khoản", "adm_users"),
                ("terminal.fill", "Terminal", "adm_terminal")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(
                    it.0, x: ix, y: dockY - 7, size: 19,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
                p.badge(
                    it.1, x: ix, y: dockY + 13, w: step - 4, h: 14,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addAdminTopBar(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let act: StudioTapActionType = rightPage.hasPrefix("adm_sh") ? .openSheet : (rightPage.isEmpty ? .none : .navigatePage)
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .accent, tap: act, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TỔNG QUAN SERVER & REALTIME ONLINE (CHUẨN SERVERCAT + FIREBASE!)
        // =====================================================================
        let pHome = PageCraft(
            id: "adm_home", name: "Tổng Quan Server",
            contentHeight: 1230, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Thanh Đầu Trang Cứng
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("circle.fill", x: pad + 12, y: 27, size: 9, tone: .green, motion: .pulse, pin: .top)
        pHome.badge("ADMIN CORE", x: pad + 72, y: 27, w: 112, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("LIVE", x: pad + 152, y: 27, w: 54, h: 20, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pHome.icon("gearshape.fill", x: cw - pad - 50, y: 27, size: 19, tone: .muted, tap: .navigatePage, targetPage: "adm_settings", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .amber, tap: .navigatePage, targetPage: "adm_alerts", pin: .top)
        pHome.badge("4", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Thẻ Số Người Đang Online Thời Gian Thực + Biểu Đồ Cột Live!
        pHome.frame(.heroCard, x: midX, y: 170, w: fullW, h: 204, radius: 16, border: .thin, surface: .flat, tap: .navigatePage, targetPage: "adm_analytics")
        pHome.badge("Đang Online", x: pad + 62, y: 88, w: 102, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pHome.badge("+14.2% hôm nay", x: cw - pad - 72, y: 88, w: 116, h: 22, style: .softPill, tone: .cyan)
        let admOnlineId = pHome.badge("1.284", id: "adm_online_val", x: pad + 56, y: 124, w: 96, h: 32, style: .plainText, tone: .neutral, tap: .toggleState, altText: "••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 114, y: 124, size: 18, tone: .muted, tap: .toggleState, targetPiece: admOnlineId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("người đang truy cập", x: pad + 210, y: 128, w: 150, h: 17, style: .plainText, tone: .muted)
        pHome.frame(.metricChart, x: midX, y: 206, w: fullW - 24, h: 104, radius: 12, motion: .pulse)

        // (C) 3 Ô Chỉ Số KPI Rời: Tổng Tài Khoản · Đăng Ký Mới · Ping TB
        let kGap = 8.0
        let kW = (fullW - kGap * 2) / 3.0
        let kpis: [(String, String, StudioSemanticTone, String)] = [
            ("48.920", "Tổng User", .accent, "adm_users"),
            ("+342", "ĐK hôm nay", .green, "adm_users"),
            ("18ms", "Ping SG", .cyan, "adm_servers")
        ]
        for (i, k) in kpis.enumerated() {
            let kx = pad + Double(i) * (kW + kGap) + kW / 2.0
            pHome.frame(.kpiThirdTile, x: kx, y: 322, w: kW, h: 72, radius: 14, tap: .navigatePage, targetPage: k.3)
            pHome.badge(k.0, x: kx, y: 309, w: kW - 10, h: 24, style: .plainText, tone: k.2)
            pHome.badge(k.1, x: kx, y: 336, w: kW - 10, h: 15, style: .plainText, tone: .muted)
        }

        // (D) Tài Nguyên Cụm Server: 3 Vòng Tròn % CPU · RAM · Ổ Cứng (Chuẩn ServerCat!)
        pHome.badge("Tài nguyên cụm Server", x: pad + 82, y: 382, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Chi tiết", x: cw - pad - 34, y: 382, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "adm_servers")

        pHome.frame(.heroCard, x: midX, y: 462, w: fullW, h: 128, radius: 16, tap: .navigatePage, targetPage: "adm_servers")
        let gauges: [(String, String, String, StudioSemanticTone)] = [
            ("24", "24%", "CPU 8 vCore", .accent),
            ("62", "62%", "RAM 16 GB", .amber),
            ("48", "48%", "SSD NVMe", .green)
        ]
        let gStep = fullW / 3.0
        for (i, g) in gauges.enumerated() {
            let gx = pad + gStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: gx, y: 448, w: 72, h: 72, placeholder: g.0)
            pHome.badge(g.1, x: gx, y: 448, w: 46, h: 18, style: .plainText, tone: g.3)
            pHome.badge(g.2, x: gx, y: 504, w: gStep - 6, h: 15, style: .plainText, tone: .muted)
        }

        // (E) Trạng Thái Uptime 30 Ngày (22 Vạch Xanh/Vàng Chuẩn Better Stack!)
        pHome.badge("Trạng thái hệ thống", x: pad + 76, y: 554, w: 150, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Uptime 99.98%", x: cw - pad - 58, y: 554, w: 112, h: 22, style: .softPill, tone: .green)
        pHome.frame(.uptimeBars, x: midX, y: 594, w: fullW, h: 42, radius: 12, tap: .navigatePage, targetPage: "adm_servers")

        // (F) Dải Lối Tắt Quản Trị Nhanh Vuốt Ngang (hScroll!)
        let quickOps: [(String, String, StudioSemanticTone, String)] = [
            ("bolt.fill", "Restart", .amber, "adm_sh_action"),
            ("shield.fill", "Tường lửa", .green, "adm_security"),
            ("cylinder.split.1x2.fill", "Neon DB", .cyan, "adm_db"),
            ("icloud.and.arrow.up.fill", "Deploy", .accent, "adm_deploy"),
            ("wrench.and.screwdriver.fill", "Bảo trì", .red, "adm_sh_maint")
        ]
        for (i, qo) in quickOps.enumerated() {
            let qx = pad + 44.0 + Double(i) * 86.0
            let isSh = qo.3.hasPrefix("adm_sh")
            pHome.frame(.shortcutTile, x: qx, y: 668, w: 78, h: 72, radius: 14, tap: isSh ? .openSheet : .navigatePage, targetPage: qo.3, hScroll: "adm_quick_ops")
            pHome.icon(qo.0, x: qx, y: 656, size: 20, tone: qo.2, hScroll: "adm_quick_ops")
            pHome.badge(qo.1, x: qx, y: 686, w: 72, h: 15, style: .plainText, tone: .neutral, hScroll: "adm_quick_ops")
        }

        // (G) Công Tắc Điều Khiển Nhanh (Bảo Trì & Tường Lửa WAF Bấm Gạt Thật!)
        pHome.badge("Điều khiển nhanh", x: pad + 68, y: 734, w: 134, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.singleRow, x: midX, y: 778, w: fullW, h: 54, radius: 14)
        pHome.icon("wrench.and.screwdriver.fill", x: pad + 26, y: 778, size: 19, tone: .amber)
        pHome.badge("Chế độ Bảo trì Server", x: pad + 132, y: 778, w: 170, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 778, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState, toast: "Đã đổi trạng thái Chế độ Bảo trì")

        pHome.frame(.singleRow, x: midX, y: 842, w: fullW, h: 54, radius: 14)
        pHome.icon("checkmark.shield.fill", x: pad + 26, y: 842, size: 19, tone: .green)
        pHome.badge("Tường lửa chống DDoS", x: pad + 132, y: 842, w: 174, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 842, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState, toast: "Đã cập nhật Tường lửa WAF")

        // (H) Thử Thông Báo Đẩy & Cảnh Báo Hệ Thống
        pHome.badge("Sự kiện gần đây", x: pad + 64, y: 904, w: 126, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Test TB Đẩy", x: cw - pad - 48, y: 904, w: 92, h: 24, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "adm_alerts", altText: "ADMIN CORE · +50 User Online", altTone: .green, toast: "Lưu lượng tăng đột biến lên 1.334 người online · CPU ổn định 26%")

        let homeEvents: [(String, String, String, String, StudioSemanticTone, String)] = [
            ("person.badge.plus", "minh.nguyen@gmail.com vừa ĐK", "Vừa xong · iOS App v2.15", "Mới", .green, "adm_users"),
            ("exclamationmark.triangle.fill", "worker-queue-02 RAM đạt 84%", "6 phút trước · Singapore", "Cảnh báo", .amber, "adm_servers"),
            ("checkmark.seal.fill", "Sao lưu Neon DB tự động xong", "03:00 hôm nay · 148 MB", "OK", .cyan, "adm_db")
        ]
        for (i, ev) in homeEvents.enumerated() {
            let ey = 964.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: ey, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: ev.5)
            pHome.icon(ev.0, x: pad + 26, y: ey, size: 19, tone: ev.4)
            pHome.badge(ev.1, x: pad + 152, y: ey - 11, w: 204, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(ev.2, x: pad + 132, y: ey + 11, w: 164, h: 15, style: .plainText, tone: .muted)
            pHome.badge(ev.3, x: cw - pad - 42, y: ey, w: 68, h: 22, style: .softPill, tone: ev.4)
        }

        addAdminDock(pHome, active: 0)

        // =====================================================================
        // 2. CỤM SERVER & NODES (TRẠNG THÁI · PING · RESTART · LỖI QUÁ TẢI!)
        // =====================================================================
        let pSrv = PageCraft(
            id: "adm_servers", name: "Cụm Server",
            contentHeight: 840, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addAdminTopBar(pSrv, title: "Trạng Thái Server", rightIcon: "bolt.fill", rightPage: "adm_sh_action")
        pSrv.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Tất cả|Singapore|US-West")

        let nodes: [(String, String, String, String, StudioSemanticTone)] = [
            ("admin-core-api-sg", "ONLINE · 18ms · CPU 24% · RAM 58%", "99.99%", "420 req/s", .green),
            ("neon-pg-primary", "ONLINE · 22ms · Conn 18/50", "100%", "148 MB", .cyan),
            ("worker-queue-02", "CẢNH BÁO · 94ms · RAM 84%", "99.42%", "Quá tải", .amber)
        ]
        for (i, nd) in nodes.enumerated() {
            let ny = 186.0 + Double(i) * 168.0
            pSrv.frame(.heroCard, x: midX, y: ny, w: fullW, h: 152, radius: 16)
            pSrv.icon("server.rack", x: pad + 26, y: ny - 46, size: 19, tone: nd.4)
            pSrv.badge(nd.0, x: pad + 126, y: ny - 46, w: 170, h: 20, style: .plainText, tone: .neutral)
            pSrv.badge(nd.2, x: cw - pad - 44, y: ny - 46, w: 68, h: 22, style: .softPill, tone: nd.4)
            pSrv.badge(nd.1, x: pad + 148, y: ny - 18, w: fullW - 44, h: 16, style: .plainText, tone: .muted)
            pSrv.frame(.uptimeBars, x: midX, y: ny + 14, w: fullW - 24, h: 30, radius: 8)
            pSrv.badge("Restart", x: pad + 56, y: ny + 52, w: 86, h: 28, style: .outlinePill, tone: .amber, tap: .showLoadingThen, targetPage: "adm_terminal", altText: "Đang khởi động lại \(nd.0)...", toast: "Đã Restart \(nd.0) thành công ✓")
            pSrv.badge("Xem Log", x: midX, y: ny + 52, w: 86, h: 28, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "adm_terminal")
            pSrv.badge(i == 2 ? "Báo lỗi 502" : "Ping 18ms", x: cw - pad - 56, y: ny + 52, w: 92, h: 28, style: .solidPill, tone: i == 2 ? .red : .accent, tap: i == 2 ? .showErrorAlert : .showToast, altText: "502 Bad Gateway · Quá tải RAM", toast: i == 2 ? "Node worker-queue-02 đang vượt 84% RAM. Bấm Restart hoặc bật Auto-Scale ngay!" : "Ping \(nd.0): 18ms · 200 OK ✓")
        }

        pSrv.badge("Bật Chế Độ Bảo Trì Khẩn", x: midX, y: 668, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openSheet, targetPage: "adm_sh_maint")
        addAdminDock(pSrv, active: 1)

        // =====================================================================
        // 3. QUẢN LÝ TÀI KHOẢN ĐÃ ĐĂNG KÝ (TỔNG 48.920 USER · ONLINE · KHÓA / VIP!)
        // =====================================================================
        let pUsr = PageCraft(
            id: "adm_users", name: "Quản Lý User",
            contentHeight: 860, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pUsr.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pUsr.badge("Tài khoản (48.920)", x: pad + 88, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pUsr.badge("1.284 Online", x: cw - pad - 60, y: 22, w: 108, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pUsr.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm email, UID, SĐT tài khoản...")

        let uFilters = ["Tất cả", "Đang Online", "VIP Pro", "Mới ĐK", "Đã khóa"]
        for (i, uf) in uFilters.enumerated() {
            let ux = pad + 50.0 + Double(i) * 100.0
            pUsr.badge(uf, x: ux, y: 116, w: 92, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "adm_u_filters", radio: "adm_u_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let userRows: [(String, String, String, StudioSemanticTone)] = [
            ("Nguyễn Minh An", "UID #48920 · Đang Online · iOS", "VIP 3", .green),
            ("Trần Thảo Vy", "UID #48919 · Đang Online · Web", "Online", .cyan),
            ("Lê Quốc Bảo", "UID #48918 · 5 phút trước · VIP", "VIP 2", .amber),
            ("Phạm Đức Anh", "UID #48917 · Vi phạm spam API", "Đã khóa", .red),
            ("Hoàng Thu Hà", "UID #48916 · ĐK hôm nay · Free", "Đã XM", .accent),
            ("Đỗ Gia Huy", "UID #48915 · Đang Online · iOS", "Online", .green)
        ]
        for (i, u) in userRows.enumerated() {
            let uy = 182.0 + Double(i) * 82.0
            pUsr.frame(.richRow, x: midX, y: uy, w: fullW, h: 72, radius: 14, tap: .openSheet, targetPage: "adm_sh_user")
            pUsr.frame(i < 2 ? .avatarStory : .avatarSmall, x: pad + 30, y: uy, w: 42, h: 42)
            pUsr.badge(u.0, x: pad + 132, y: uy - 12, w: 148, h: 20, style: .plainText, tone: .neutral)
            pUsr.badge(u.1, x: pad + 158, y: uy + 12, w: 200, h: 15, style: .plainText, tone: .muted)
            pUsr.badge(u.2, x: cw - pad - 42, y: uy, w: 68, h: 22, style: .softPill, tone: u.3)
        }
        addAdminDock(pUsr, active: 2)

        // =====================================================================
        // 4. TERMINAL & LIVE LOGS (KHUNG CODE CÓ SỐ DÒNG + CHẠY LỆNH + LẮC BÁO LỖI!)
        // =====================================================================
        let pTerm = PageCraft(
            id: "adm_terminal", name: "Terminal Live",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addAdminTopBar(pTerm, title: "Terminal & Live Logs", rightIcon: "arrow.clockwise", rightPage: "adm_terminal")

        pTerm.frame(.codeBlock, x: midX, y: 186, w: fullW, h: 228, accent: true, radius: 14)
        let termLines: [(String, StudioSemanticTone)] = [
            ("[17:12:04] WS pool: 1,284 active clients", .green),
            ("[17:12:08] POST /api/auth/register 201 14ms", .cyan),
            ("[17:12:11] DB Neon SG pool: 18/50 idle", .neutral),
            ("[17:12:15] WARN worker-02 RAM 84% spike", .amber),
            ("[17:12:19] WAF blocked IP 103.42.88.14", .red),
            ("[17:12:24] Healthcheck /ping -> 200 OK", .green)
        ]
        for (i, tl) in termLines.enumerated() {
            pTerm.badge(tl.0, x: pad + 184, y: 94.0 + Double(i) * 32.0, w: fullW - 44, h: 18, style: .plainText, tone: tl.1)
        }

        // Lệnh Nhanh Vuốt Ngang
        let cmdChips = ["ping -c 3", "htop", "pm2 restart", "clear-cache", "pg_dump"]
        for (i, cc) in cmdChips.enumerated() {
            let cx = pad + 52.0 + Double(i) * 104.0
            pTerm.badge(cc, x: cx, y: 330, w: 96, h: 28, style: .outlinePill, tone: .cyan, tap: .showToast, toast: "$ \(cc) -> 200 OK ✓", hScroll: "adm_term_cmds")
        }

        let admCmdInId = pTerm.frame(.inputField, id: "adm_cmd_input", x: midX, y: 382, w: fullW, h: 44, radius: 12, placeholder: "Nhập lệnh server (vd: systemctl status)...")
        pTerm.badge("Thử lệnh sai", x: pad + halfW / 2, y: 444, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: admCmdInId, toast: "Permission denied: Lệnh không hợp lệ!")
        pTerm.badge("Chạy Lệnh", x: cw - pad - halfW / 2, y: 444, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "adm_terminal", altText: "Đang thực thi lệnh SSH...", toast: "Hoàn tất lệnh trên admin-core-api ✓")
        addAdminDock(pTerm, active: 3)

        // =====================================================================
        // 5. THỐNG KÊ REALTIME (CHỌN KHUNG GIỜ NHẢY SỐ LIỆU TRỰC TIẾP!)
        // =====================================================================
        let pAna = PageCraft(
            id: "adm_analytics", name: "Thống Kê Live",
            contentHeight: 820, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addAdminTopBar(pAna, title: "Phân Tích Realtime")
        let anaValId = "adm_ana_metric_val"
        let ranges: [(String, String)] = [("Hôm nay", "142.8K lượt"), ("7 ngày", "984.2K lượt"), ("30 ngày", "4.12M lượt"), ("Năm nay", "38.6M lượt")]
        for (i, rg) in ranges.enumerated() {
            let rx = pad + 48.0 + Double(i) * 96.0
            pAna.badge(rg.0, x: rx, y: 80, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, targetPiece: anaValId, hScroll: "adm_ana_rg", radio: "adm_ana_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill, syncText: rg.1)
        }

        pAna.frame(.heroCard, x: midX, y: 214, w: fullW, h: 210, radius: 16)
        pAna.badge("Tổng lưu lượng truy cập", x: pad + 92, y: 132, w: 168, h: 18, style: .plainText, tone: .muted)
        pAna.badge("142.8K lượt", id: anaValId, x: pad + 78, y: 162, w: 140, h: 28, style: .plainText, tone: .accent)
        pAna.frame(.metricChart, x: midX, y: 248, w: fullW - 24, h: 112, radius: 12, motion: .pulse)

        pAna.badge("Phân bổ thiết bị", x: pad + 68, y: 350, w: 134, h: 20, style: .plainText, tone: .neutral)
        let devs: [(String, String, StudioSemanticTone)] = [("iOS (iPhone)", "68% · 873 online", .accent), ("Android", "24% · 308 online", .green), ("Web Desktop", "8% · 103 online", .amber)]
        for (i, dv) in devs.enumerated() {
            let dy = 402.0 + Double(i) * 64.0
            pAna.frame(.singleRow, x: midX, y: dy, w: fullW, h: 52, radius: 12)
            pAna.badge(dv.0, x: pad + 76, y: dy, w: 130, h: 19, style: .plainText, tone: .neutral)
            pAna.badge(dv.1, x: cw - pad - 74, y: dy, w: 132, h: 22, style: .softPill, tone: dv.2)
        }
        addAdminDock(pAna, active: 0)

        // =====================================================================
        // 6. TƯỜNG LỬA WAF & BẢO MẬT · 7. DATABASE · 8. CẢNH BÁO · 9. CÀI ĐẶT · 10. DEPLOY
        // =====================================================================
        let pSec = PageCraft(id: "adm_security", name: "Tường Lửa WAF", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addAdminTopBar(pSec, title: "Tường Lửa & Bảo Mật")
        pSec.frame(.mediumBanner, x: midX, y: 118, w: fullW, h: 92, accent: true, radius: 16)
        pSec.icon("checkmark.shield.fill", x: pad + 32, y: 118, size: 28, tone: .green)
        pSec.badge("WAF · Đang bảo vệ 24/7", x: pad + 150, y: 104, w: 192, h: 22, style: .plainText, tone: .onColor)
        pSec.badge("Đã chặn 1.420 request bất thường hôm nay", x: pad + 178, y: 130, w: 248, h: 16, style: .plainText, tone: .onColor)
        let secTogs = ["Chặn DDoS tự động (L7)", "Khóa đăng ký tài khoản mới", "Bắt buộc 2FA tài khoản Admin"]
        for (i, st) in secTogs.enumerated() {
            let sy = 204.0 + Double(i) * 64.0
            pSec.frame(.singleRow, x: midX, y: sy, w: fullW, h: 54, radius: 14)
            pSec.badge(st, x: pad + 124, y: sy, w: 220, h: 19, style: .plainText, tone: .neutral)
            pSec.frame(.switchToggle, x: cw - pad - 36, y: sy, w: 48, h: 26, accent: i != 1, toggled: i != 1, tap: .toggleState)
        }
        pSec.badge("Khóa Khẩn Toàn Hệ Thống", x: midX, y: 422, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .openAlert, targetPage: "adm_home", altText: "Kích hoạt chế độ Under Attack?", toast: "Mọi truy cập mới sẽ phải qua lớp kiểm tra bảo mật chống DDoS.")
        addAdminDock(pSec, active: 1)

        let pDb = PageCraft(id: "adm_db", name: "Cơ Sở Dữ Liệu", contentHeight: 720, builtHeight: ch, topBleed: true, bottomBleed: true)
        addAdminTopBar(pDb, title: "Neon PostgreSQL 16")
        pDb.frame(.heroCard, x: midX, y: 136, w: fullW, h: 128, radius: 16)
        pDb.badge("admin-core-db · Singapore", x: pad + 114, y: 94, w: 204, h: 20, style: .plainText, tone: .neutral)
        pDb.badge("SSL Ready", x: cw - pad - 50, y: 94, w: 80, h: 22, style: .softPill, tone: .green)
        pDb.badge("148 MB / 512 MB · 18 kết nối đang mở", x: pad + 144, y: 126, w: 264, h: 17, style: .plainText, tone: .muted)
        pDb.frame(.progressThin, x: midX, y: 164, w: fullW - 28, h: 12, motion: .progressRun)
        let dbTables = [("users", "48.920 dòng · 42 MB"), ("sessions", "1.284 dòng · 6 MB"), ("audit_logs", "214.500 dòng · 98 MB")]
        for (i, tb) in dbTables.enumerated() {
            let ty = 244.0 + Double(i) * 64.0
            pDb.frame(.singleRow, x: midX, y: ty, w: fullW, h: 52, radius: 12, tap: .showToast, toast: "Bảng \(tb.0): \(tb.1)")
            pDb.icon("tablecells.fill", x: pad + 24, y: ty, size: 18, tone: .green)
            pDb.badge(tb.0, x: pad + 84, y: ty, w: 96, h: 19, style: .plainText, tone: .neutral)
            pDb.badge(tb.1, x: cw - pad - 80, y: ty, w: 146, h: 17, style: .plainText, tone: .muted)
        }
        pDb.badge("Tạo Snapshot Backup Ngay", x: midX, y: 458, w: fullW, h: 44, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "adm_db", altText: "Đang sao lưu PostgreSQL...", toast: "Đã tạo Snapshot Neon DB thành công ✓")
        addAdminDock(pDb, active: 1)

        let pAlert = PageCraft(id: "adm_alerts", name: "Cảnh Báo", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addAdminTopBar(pAlert, title: "Trung Tâm Cảnh Báo")
        pAlert.badge("Bắn Banner Cảnh Báo Mẫu", x: midX, y: 86, w: fullW, h: 38, style: .solidPill, tone: .red, tap: .showPushBanner, targetPage: "adm_servers", altText: "Cảnh báo RAM worker-02 đạt 84%", altTone: .red, toast: "Hệ thống đề xuất Restart worker-queue-02 để giải phóng bộ nhớ.")
        let alerts: [(String, String, String, StudioSemanticTone, String)] = [
            ("exclamationmark.triangle.fill", "RAM worker-queue-02 vượt 84%", "6 phút trước · Singapore", .red, "adm_servers"),
            ("flame.fill", "Chặn 420 req nghi vấn DDoS", "22 phút trước · WAF", .amber, "adm_security"),
            ("person.badge.plus", "+342 tài khoản mới hôm nay", "1 giờ trước · Tăng 18%", .green, "adm_users"),
            ("checkmark.seal.fill", "Backup Neon DB hoàn tất", "03:00 · 148 MB an toàn", .cyan, "adm_db")
        ]
        for (i, a) in alerts.enumerated() {
            let ay = 158.0 + Double(i) * 82.0
            pAlert.frame(.richRow, x: midX, y: ay, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: a.4)
            pAlert.icon(a.0, x: pad + 26, y: ay, size: 19, tone: a.3)
            pAlert.badge(a.1, x: pad + 158, y: ay - 12, w: 222, h: 19, style: .plainText, tone: .neutral)
            pAlert.badge(a.2, x: pad + 136, y: ay + 12, w: 178, h: 15, style: .plainText, tone: .muted)
        }
        addAdminDock(pAlert, active: 0)

        let pSet = PageCraft(id: "adm_settings", name: "Cài Đặt Admin", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addAdminTopBar(pSet, title: "Cài Đặt Hệ Thống")
        pSet.frame(.heroCard, x: midX, y: 126, w: fullW, h: 112, radius: 16)
        pSet.badge("ADMIN_API_KEY (Keychain)", x: pad + 98, y: 92, w: 178, h: 17, style: .plainText, tone: .muted)
        let admKeyId = pSet.badge("zk_live_••••••••8f2a", id: "adm_api_key", x: pad + 106, y: 126, w: 192, h: 22, style: .plainText, tone: .cyan, tap: .toggleState, altText: "zk_live_99a4c1e08f2a", altTone: .green)
        pSet.icon("eye.fill", x: cw - pad - 60, y: 126, size: 19, tone: .muted, tap: .toggleState, targetPiece: admKeyId, altSymbol: "eye.slash.fill", altTone: .muted)
        pSet.icon("doc.on.doc.fill", x: cw - pad - 24, y: 126, size: 18, tone: .accent, tap: .showToast, toast: "Đã sao chép Admin API Key ✓")
        pSet.badge("Quyền: Super Admin · Toàn quyền", x: pad + 116, y: 160, w: 214, h: 20, style: .softPill, tone: .green)

        pSet.frame(.singleRow, x: midX, y: 224, w: fullW, h: 54, radius: 14)
        pSet.icon("faceid", x: pad + 26, y: 224, size: 20, tone: .green)
        pSet.badge("Khóa app bằng Face ID", x: pad + 126, y: 224, w: 170, h: 19, style: .plainText, tone: .neutral)
        pSet.frame(.switchToggle, x: cw - pad - 36, y: 224, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pSet.badge("Đăng xuất Super Admin", x: midX, y: 312, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "adm_home", altText: "Đăng xuất phiên Admin?", toast: "Phiên quản trị sẽ bị khóa và yêu cầu Face ID khi mở lại.")
        addAdminDock(pSet, active: 0)

        let pDep = PageCraft(id: "adm_deploy", name: "Deploy Cloud", builtHeight: ch, topBleed: true, bottomBleed: true)
        addAdminTopBar(pDep, title: "Triển Khai Production")
        pDep.frame(.heroCard, x: midX, y: 146, w: fullW, h: 148, radius: 16)
        pDep.badge("Release v4.2.0-prod", x: pad + 92, y: 98, w: 164, h: 22, style: .plainText, tone: .neutral)
        pDep.badge("LIVE", x: cw - pad - 40, y: 98, w: 58, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pDep.badge("Commit a8f2c19 · main · Build 34s", x: pad + 128, y: 130, w: 236, h: 17, style: .plainText, tone: .muted)
        pDep.frame(.progressThin, x: midX, y: 168, w: fullW - 28, h: 10, motion: .progressRun)
        pDep.badge("Deploy Bản Mới", x: pad + halfW / 2, y: 264, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "adm_home", altText: "Đang đẩy bản v4.2.1...", toast: "Deploy thành công v4.2.1 LIVE ✓")
        pDep.badge("Rollback v4.1", x: cw - pad - halfW / 2, y: 264, w: halfW, h: 44, style: .outlinePill, tone: .amber, tap: .openAlert, targetPage: "adm_home", altText: "Quay về bản v4.1.9?", toast: "Hệ thống sẽ hoàn tác về bản ổn định trước đó trong 10 giây.")
        addAdminDock(pDep, active: 1)

        // =====================================================================
        // 3 BẢNG TRƯỢT QUẢN TRỊ NHANH
        // =====================================================================
        let shUser = PageCraft(id: "adm_sh_user", name: "Quản Lý 1 User", kind: .sheet, sheetHeight: 350)
        shUser.badge("Nguyễn Minh An · #48920", x: pad + 114, y: 34, w: 210, h: 22, style: .plainText, tone: .neutral)
        shUser.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shUser.badge("Đang Online", x: pad + 56, y: 68, w: 96, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        shUser.badge("Đã đăng ký 14/08/2025", x: pad + 190, y: 68, w: 158, h: 16, style: .plainText, tone: .muted)
        shUser.frame(.singleRow, x: midX, y: 122, w: fullW, h: 48, radius: 12, tap: .toggleState, toast: "Đã nâng/hạ hạng VIP tài khoản ✓")
        shUser.icon("crown.fill", x: pad + 24, y: 122, size: 19, tone: .amber)
        shUser.badge("Cấp / Gỡ quyền VIP Pro", x: pad + 126, y: 122, w: 174, h: 19, style: .plainText, tone: .neutral)
        shUser.frame(.singleRow, x: midX, y: 180, w: fullW, h: 48, radius: 12, tap: .goBack, toast: "Đã gửi link đặt lại mật khẩu ✓")
        shUser.icon("key.fill", x: pad + 24, y: 180, size: 19, tone: .cyan)
        shUser.badge("Đặt lại mật khẩu & Đăng xuất", x: pad + 144, y: 180, w: 210, h: 19, style: .plainText, tone: .neutral)
        shUser.badge("Khóa tài khoản", x: pad + halfW / 2, y: 266, w: halfW, h: 44, style: .solidPill, tone: .red, tap: .openAlert, targetPage: "adm_users", altText: "Khóa vĩnh viễn #48920?", toast: "Tài khoản sẽ bị ngắt kết nối ngay lập tức.")
        shUser.badge("Đóng", x: cw - pad - halfW / 2, y: 266, w: halfW, h: 44, style: .outlinePill, tone: .neutral, tap: .goBack)

        let shAct = PageCraft(id: "adm_sh_action", name: "Lệnh Nhanh Server", kind: .sheet, sheetHeight: 310)
        shAct.badge("Thao tác cụm Server", x: pad + 88, y: 34, w: 166, h: 22, style: .plainText, tone: .neutral)
        shAct.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shAct.badge("Restart toàn bộ API Nodes", x: midX, y: 102, w: fullW, h: 44, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "adm_servers", altText: "Đang Restart 3 Nodes...", toast: "Toàn bộ cụm Server đã Online ✓")
        shAct.badge("Xóa Cache Redis (124 MB)", x: midX, y: 160, w: fullW, h: 44, style: .outlinePill, tone: .cyan, tap: .goBack, toast: "Đã dọn sạch bộ nhớ đệm Redis ✓")
        shAct.badge("Tạo Backup Database Ngay", x: midX, y: 218, w: fullW, h: 44, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "adm_db", altText: "Đang sao lưu Neon DB...", toast: "Backup hoàn tất ✓")

        let shMaint = PageCraft(id: "adm_sh_maint", name: "Thông Báo Bảo Trì", kind: .sheet, sheetHeight: 310)
        shMaint.badge("Cấu hình Chế độ Bảo trì", x: pad + 104, y: 34, w: 196, h: 22, style: .plainText, tone: .amber)
        shMaint.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let maintInId = shMaint.frame(.inputField, id: "adm_maint_input", x: midX, y: 106, w: fullW, h: 46, radius: 12, placeholder: "Lời nhắn bảo trì gửi toàn bộ User...")
        shMaint.badge("Bỏ trống (Test lỗi)", x: pad + halfW / 2, y: 182, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: maintInId, toast: "Vui lòng nhập lời nhắn bảo trì trước khi bật!")
        shMaint.badge("Bật Bảo Trì Ngay", x: cw - pad - halfW / 2, y: 182, w: halfW, h: 40, style: .solidPill, tone: .amber, tap: .showPushBanner, targetPage: "adm_home", altText: "Hệ thống đang Bảo trì", altTone: .amber, toast: "Đã gửi thông báo bảo trì tới 1.284 User đang Online!")

        return [
            pHome.build(), pSrv.build(), pUsr.build(), pTerm.build(), pAna.build(),
            pSec.build(), pDb.build(), pAlert.build(), pSet.build(), pDep.build(),
            shUser.build(), shAct.build(), shMaint.build()
        ]
    }
}
