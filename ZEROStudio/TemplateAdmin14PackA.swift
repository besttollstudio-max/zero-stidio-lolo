import SwiftUI

extension AppTemplateBuilder {
    // 1. ZERO_ADMIN (ADMIN DARK) — BỐ CỤC COMMAND BENTO 2×2 + BIỂU ĐỒ CỘT LIVE
    static func buildAdminZeroDarkApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "za"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Admin Dark · Server", contentHeight: 1120, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("server.rack", x: pad + 14, y: 27, size: 19, tone: .accent, pin: .top)
        pHome.badge("ADMIN CORE", x: pad + 78, y: 27, w: 112, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("ONLINE", x: cw - pad - 88, y: 27, w: 74, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)
        pHome.icon("megaphone.fill", x: cw - pad - 18, y: 27, size: 19, tone: .amber, tap: .navigatePage, targetPage: "\(pfx)_broadcast", pin: .top)

        pHome.frame(.richRow, x: midX, y: 94, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.icon("link", x: pad + 24, y: 94, size: 19, tone: .cyan)
        pHome.badge("admin-core-4c2v.onrender.com", x: pad + 156, y: 84, w: 204, h: 16, style: .plainText, tone: .neutral)
        pHome.badge("Render · Neon DB · GitHub (18ms)", x: pad + 146, y: 105, w: 184, h: 14, style: .plainText, tone: .green)
        pHome.badge("Kết nối", x: cw - pad - 40, y: 94, w: 64, h: 26, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_connect")

        let b2x2: [(String, String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "1.284", "Đang Online", .green, "\(pfx)_users"),
            ("person.3.fill", "48.920", "Tổng Tài Khoản", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "64", "Dịch Vụ App", .cyan, "\(pfx)_services"),
            ("waveform.path.ecg", "18ms", "Ping Server", .amber, "\(pfx)_connect")
        ]
        for (idx, b) in b2x2.enumerated() {
            let r = idx / 2; let c = idx % 2
            let bx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let by = 186.0 + Double(r) * 102.0
            pHome.frame(.bentoSquare, x: bx, y: by, w: halfW, h: 92, radius: 14, tap: .navigatePage, targetPage: b.4)
            pHome.icon(b.0, x: bx - halfW / 2 + 22, y: by - 22, size: 18, tone: b.3)
            pHome.badge(b.1, x: bx, y: by + 2, w: halfW - 14, h: 26, style: .plainText, tone: b.3)
            pHome.badge(b.2, x: bx, y: by + 28, w: halfW - 14, h: 14, style: .plainText, tone: .muted)
        }

        pHome.badge("Lưu lượng truy cập Live", x: pad + 88, y: 358, w: 174, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.metricChart, x: midX, y: 434, w: fullW, h: 118, radius: 14, motion: .pulse)

        pHome.frame(.singleRow, x: midX, y: 530, w: fullW, h: 54, radius: 14)
        pHome.icon("wrench.and.screwdriver.fill", x: pad + 24, y: 530, size: 19, tone: .amber)
        pHome.badge("Bảo trì toàn Server", x: pad + 114, y: 530, w: 148, h: 18, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 530, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState, toast: "Đã bật/tắt Bảo trì toàn Server!")

        pHome.badge("Bảng điều khiển quản trị", x: pad + 88, y: 584, w: 176, h: 19, style: .plainText, tone: .neutral)
        let nav3 = (fullW - 16) / 3.0
        let mods: [(String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "TK Khách", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "Dịch Vụ", .cyan, "\(pfx)_services"),
            ("iphone", "Thiết Bị", .green, "\(pfx)_devices"),
            ("lock.shield.fill", "120 Bảo Mật", .red, "\(pfx)_security"),
            ("megaphone.fill", "Phát TB", .amber, "\(pfx)_broadcast"),
            ("link", "Kết Nối", .purple, "\(pfx)_connect")
        ]
        for (idx, m) in mods.enumerated() {
            let r = idx / 3; let c = idx % 3
            let mx = pad + Double(c) * (nav3 + 8) + nav3 / 2.0
            let my = 648.0 + Double(r) * 86.0
            pHome.frame(.shortcutTile, x: mx, y: my, w: nav3, h: 76, radius: 14, tap: .navigatePage, targetPage: m.3)
            pHome.icon(m.0, x: mx, y: my - 12, size: 21, tone: m.2)
            pHome.badge(m.1, x: mx, y: my + 18, w: nav3 - 6, h: 15, style: .plainText, tone: .neutral)
        }

        pHome.frame(.mediumBanner, x: midX, y: 842, w: fullW, h: 86, accent: true, radius: 16, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.icon("checkmark.shield.fill", x: pad + 30, y: 842, size: 28, tone: .green)
        pHome.badge("Kho 120 Công Nghệ Bảo Mật", x: pad + 158, y: 828, w: 204, h: 19, style: .plainText, tone: .onColor)
        pHome.badge("108/120 đang bật · Bấm để tùy chỉnh", x: pad + 168, y: 854, w: 224, h: 15, style: .plainText, tone: .onColor)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Admin Dark", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 2. MINIMAL (TỐI GIẢN APPLE) — HERO SPARKLINE GIỮA + 3 KPI NGANG + NHÓM iOS SETTINGS
    static func buildAdminMinimalApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "mn"
        let pad = 16.0; let fullW = cw - pad * 2; let midX = cw / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Apple Minimal · Server", contentHeight: 1060, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Server Studio", x: pad + 64, y: 27, w: 128, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("● Online · 18ms", x: cw - pad - 62, y: 27, w: 118, h: 24, style: .softPill, tone: .green, tap: .toggleState, altText: "● Offline", altTone: .red, pin: .top)

        pHome.frame(.heroCard, x: midX, y: 174, w: fullW, h: 204, radius: 22)
        pHome.badge("Người đang truy cập trực tuyến", x: midX, y: 94, w: 224, h: 16, style: .plainText, tone: .muted)
        pHome.badge("1.284", x: midX, y: 132, w: 148, h: 40, style: .plainText, tone: .accent)
        pHome.frame(.sparklineChart, x: midX, y: 214, w: fullW - 24, h: 98, accent: true, radius: 16)

        let k3 = (fullW - 16) / 3.0
        let minKpi: [(String, String, StudioSemanticTone, String)] = [
            ("48.920", "Tài khoản", .accent, "\(pfx)_users"),
            ("64", "Dịch vụ", .cyan, "\(pfx)_services"),
            ("14 máy", "Thiết bị", .green, "\(pfx)_devices")
        ]
        for (i, k) in minKpi.enumerated() {
            let kx = pad + Double(i) * (k3 + 8) + k3 / 2.0
            pHome.frame(.kpiThirdTile, x: kx, y: 326, w: k3, h: 74, radius: 18, tap: .navigatePage, targetPage: k.3)
            pHome.badge(k.0, x: kx, y: 314, w: k3 - 8, h: 22, style: .plainText, tone: k.2)
            pHome.badge(k.1, x: kx, y: 340, w: k3 - 8, h: 14, style: .plainText, tone: .muted)
        }

        pHome.badge("HỆ THỐNG & LIÊN KẾT", x: pad + 78, y: 392, w: 156, h: 15, style: .plainText, tone: .muted)
        pHome.frame(.tallContainer, x: midX, y: 472, w: fullW, h: 122, radius: 20)
        pHome.icon("link", x: pad + 26, y: 440, size: 18, tone: .cyan)
        pHome.badge("Render · Neon · GitHub (18ms)", x: pad + 148, y: 440, w: 204, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.icon("chevron.right", x: cw - pad - 18, y: 440, size: 13, tone: .muted)
        pHome.frame(.dividerLine, x: midX + 12, y: 472, w: fullW - 44, h: 4)
        pHome.icon("wrench.and.screwdriver.fill", x: pad + 26, y: 502, size: 18, tone: .amber)
        pHome.badge("Chế độ Bảo trì Server", x: pad + 126, y: 502, w: 164, h: 18, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 502, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.badge("PHÂN HỆ QUẢN TRỊ", x: pad + 72, y: 562, w: 140, h: 15, style: .plainText, tone: .muted)
        let rows: [(String, String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "Quản lý Tài khoản khách", "48.920 TK", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "Dịch vụ & Bảo trì dịch vụ", "64 DV", .cyan, "\(pfx)_services"),
            ("iphone", "Thiết bị đăng nhập & Block", "14 máy", .green, "\(pfx)_devices"),
            ("lock.shield.fill", "Kho 120 Công nghệ Bảo mật", "108/120", .red, "\(pfx)_security"),
            ("megaphone.fill", "Phát Thông Báo & Hộp Tin", "3 mới", .amber, "\(pfx)_broadcast")
        ]
        for (i, rw) in rows.enumerated() {
            let ry = 610.0 + Double(i) * 66.0
            pHome.frame(.singleRow, x: midX, y: ry, w: fullW, h: 56, radius: 18, tap: .navigatePage, targetPage: rw.4)
            pHome.icon(rw.0, x: pad + 24, y: ry, size: 19, tone: rw.3)
            pHome.badge(rw.1, x: pad + 144, y: ry, w: 188, h: 17, style: .plainText, tone: .neutral)
            pHome.badge(rw.2, x: cw - pad - 54, y: ry, w: 68, h: 22, style: .softPill, tone: rw.3)
            pHome.icon("chevron.right", x: cw - pad - 16, y: ry, size: 12, tone: .muted)
        }

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .minimal4, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Apple Minimal", dockStyle: .minimal4, cw: cw, ch: ch)
    }

    // 3. AMOLED (AMOLED ĐEN) — 3 ĐỒNG HỒ RING GAUGE ĐỈNH + 22 VẠCH UPTIME + THẺ ĐÔI OLED
    static func buildAdminAmoledApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "am"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "AMOLED · Telemetry", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("OLED TELEMETRY", x: pad + 82, y: 27, w: 152, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("ONLINE 18ms", x: cw - pad - 56, y: 27, w: 102, h: 24, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)

        pHome.frame(.heroCard, x: midX, y: 136, w: fullW, h: 140, radius: 18)
        let rings: [(String, String, String, StudioSemanticTone, String)] = [
            ("78", "1.284", "Online Live", .green, "\(pfx)_users"),
            ("90", "108/120", "Bảo Mật", .cyan, "\(pfx)_security"),
            ("24", "18ms", "Tải Ping", .amber, "\(pfx)_connect")
        ]
        let gStep = fullW / 3.0
        for (i, r) in rings.enumerated() {
            let rx = pad + gStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: rx, y: 126, w: 74, h: 74, tap: .navigatePage, targetPage: r.4, placeholder: r.0)
            pHome.badge(r.1, x: rx, y: 126, w: 54, h: 16, style: .plainText, tone: r.3)
            pHome.badge(r.2, x: rx, y: 180, w: gStep - 6, h: 14, style: .plainText, tone: .muted)
        }

        pHome.badge("Uptime 99.98% · 30 ngày", x: pad + 88, y: 234, w: 174, h: 17, style: .plainText, tone: .neutral)
        pHome.badge("Kết nối >", x: cw - pad - 38, y: 234, w: 72, h: 17, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.frame(.uptimeBars, x: midX, y: 272, w: fullW, h: 44, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_connect")

        pHome.frame(.heroCard, x: pad + halfW / 2, y: 374, w: halfW, h: 126, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.icon("person.2.fill", x: pad + 26, y: 338, size: 20, tone: .cyan)
        pHome.badge("48.920", x: pad + halfW / 2, y: 374, w: halfW - 14, h: 30, style: .plainText, tone: .onColor)
        pHome.badge("Tài khoản · Xem & Nạp", x: pad + halfW / 2, y: 408, w: halfW - 10, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.heroCard, x: cw - pad - halfW / 2, y: 374, w: halfW, h: 126, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_services")
        pHome.icon("square.grid.2x2.fill", x: cw - pad - halfW + 26, y: 338, size: 20, tone: .green)
        pHome.badge("64 DV", x: cw - pad - halfW / 2, y: 374, w: halfW - 14, h: 30, style: .plainText, tone: .onColor)
        pHome.badge("Dịch vụ · Bảo trì/Thêm", x: cw - pad - halfW / 2, y: 408, w: halfW - 10, h: 14, style: .plainText, tone: .muted)

        pHome.badge("Phát Thông Báo", x: pad + halfW / 2, y: 472, w: halfW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        pHome.badge("Block Thiết Bị (14)", x: cw - pad - halfW / 2, y: 472, w: halfW, h: 46, style: .outlinePill, tone: .red, tap: .navigatePage, targetPage: "\(pfx)_devices")

        pHome.frame(.singleRow, x: midX, y: 544, w: fullW, h: 56, radius: 16)
        pHome.icon("wrench.and.screwdriver.fill", x: pad + 24, y: 544, size: 19, tone: .amber)
        pHome.badge("Bật / Tắt Bảo Trì Server", x: pad + 132, y: 544, w: 180, h: 18, style: .plainText, tone: .onColor)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 544, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.frame(.richRow, x: midX, y: 626, w: fullW, h: 76, radius: 16, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.icon("lock.shield.fill", x: pad + 26, y: 626, size: 24, tone: .green)
        pHome.badge("Kho 120 Công Nghệ Bảo Mật", x: pad + 158, y: 614, w: 206, h: 18, style: .plainText, tone: .onColor)
        pHome.badge("WAF · HWID · VPN · Anti-Fraud · Bật/Tắt", x: pad + 174, y: 638, w: 238, h: 14, style: .plainText, tone: .cyan)
        pHome.icon("chevron.right", x: cw - pad - 16, y: 626, size: 13, tone: .muted)

        pHome.frame(.metricChart, x: midX, y: 744, w: fullW, h: 122, radius: 16, motion: .pulse)
        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "AMOLED Admin", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 4. TITANIUM (TITAN XÁM PRO) — BENTO LỆCH ASYMMETRIC + FAB DOCK + THIẾT BỊ TRỰC TIẾP
    static func buildAdminTitaniumApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "ti"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0
        let leftW = fullW * 0.54; let rightW = fullW - leftW - 10.0
        let leftX = pad + leftW / 2.0; let rightX = cw - pad - rightW / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Titanium · Console", contentHeight: 1060, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("TITANIUM PRO", x: pad + 72, y: 27, w: 136, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("LINKED", x: cw - pad - 82, y: 27, w: 66, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)
        pHome.icon("link", x: cw - pad - 18, y: 27, size: 19, tone: .amber, tap: .navigatePage, targetPage: "\(pfx)_connect", pin: .top)

        pHome.frame(.bentoTall, x: leftX, y: 176, w: leftW, h: 212, radius: 20, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.badge("Đang Online", x: leftX - 24, y: 98, w: 96, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pHome.badge("1.284", x: leftX, y: 142, w: leftW - 18, h: 36, style: .plainText, tone: .onColor)
        pHome.frame(.sparklineChart, x: leftX, y: 226, w: leftW - 18, h: 84, accent: true, radius: 12)

        pHome.frame(.bentoSquare, x: rightX, y: 120, w: rightW, h: 100, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.badge("48.920", x: rightX, y: 108, w: rightW - 12, h: 24, style: .plainText, tone: .amber)
        pHome.badge("Tài khoản", x: rightX, y: 136, w: rightW - 12, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.bentoSquare, x: rightX, y: 232, w: rightW, h: 100, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_services")
        pHome.badge("64 DV · 18ms", x: rightX, y: 220, w: rightW - 12, h: 20, style: .plainText, tone: .cyan)
        pHome.badge("Dịch vụ & Ping", x: rightX, y: 248, w: rightW - 12, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 326, w: fullW, h: 56, radius: 18)
        pHome.icon("wrench.and.screwdriver.fill", x: pad + 24, y: 326, size: 19, tone: .amber)
        pHome.badge("Bảo trì toàn Server", x: pad + 114, y: 326, w: 148, h: 18, style: .plainText, tone: .onColor)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 326, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.badge("Thiết bị đang đăng nhập (14)", x: pad + 106, y: 382, w: 206, h: 19, style: .plainText, tone: .onColor)
        pHome.badge("Tất cả >", x: cw - pad - 34, y: 382, w: 64, h: 17, style: .plainText, tone: .amber, tap: .navigatePage, targetPage: "\(pfx)_devices")

        let tiDevs = [("iPhone 16 Pro Max", "UUID 9A4F · @minhan_vip", false), ("iPhone X (Jailbreak ⚠️)", "UUID DEAD · VPN Đáng ngờ", true)]
        for (i, d) in tiDevs.enumerated() {
            let dy = 442.0 + Double(i) * 80.0
            pHome.frame(.richRow, x: midX, y: dy, w: fullW, h: 70, radius: 16, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
            pHome.icon("iphone", x: pad + 24, y: dy, size: 20, tone: d.2 ? .red : .amber)
            pHome.badge(d.0, x: pad + 136, y: dy - 12, w: 172, h: 18, style: .plainText, tone: d.2 ? .red : .onColor)
            pHome.badge(d.1, x: pad + 140, y: dy + 12, w: 180, h: 14, style: .plainText, tone: .muted)
            pHome.badge(d.2 ? "Đã Block" : "Block", x: cw - pad - 42, y: dy, w: 68, h: 28, style: d.2 ? .solidPill : .outlinePill, tone: .red, tap: .toggleState, altText: d.2 ? "Gỡ" : "Đã Block", altTone: d.2 ? .green : .red)
        }

        pHome.frame(.richRow, x: midX, y: 618, w: fullW, h: 74, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.icon("lock.shield.fill", x: pad + 26, y: 618, size: 22, tone: .amber)
        pHome.badge("Kho 120 Bảo Mật Server", x: pad + 148, y: 606, w: 192, h: 19, style: .plainText, tone: .onColor)
        pHome.badge("Bật/Tắt 120 công nghệ WAF, HWID, DB, VPN", x: pad + 178, y: 630, w: 248, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.richRow, x: midX, y: 706, w: fullW, h: 70, radius: 18, tap: .navigatePage, targetPage: "\(pfx)_services")
        pHome.icon("square.grid.2x2.fill", x: pad + 26, y: 706, size: 20, tone: .cyan)
        pHome.badge("64 Dịch Vụ App · Thêm & Bảo Trì", x: pad + 168, y: 706, w: 230, h: 18, style: .plainText, tone: .onColor)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .centerFAB5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Titanium Admin", dockStyle: .centerFAB5, cw: cw, ch: ch)
    }

    // 5. MONOCHROME (ĐEN TRẮNG) — SWISS TYPOGRAPHIC GRID SẮC CẠNH
    static func buildAdminMonoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "mo"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 8.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Mono · Server Index", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("MONO // 01", x: pad + 56, y: 27, w: 108, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("ONLINE · 18MS", x: cw - pad - 58, y: 27, w: 112, h: 24, style: .outlinePill, tone: .onColor, tap: .toggleState, altText: "OFFLINE", altTone: .red, pin: .top)

        pHome.badge("ACTIVE CONNECTIONS", x: pad + 78, y: 80, w: 152, h: 15, style: .plainText, tone: .muted)
        pHome.badge("1,284", x: pad + 76, y: 124, w: 150, h: 46, style: .plainText, tone: .onColor)
        pHome.badge("LINK SERVER ↗", x: cw - pad - 62, y: 124, w: 118, h: 34, style: .solidPill, tone: .onColor, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.frame(.dividerLine, x: midX, y: 168, w: fullW, h: 4)

        let grid: [(String, String, String)] = [
            ("48,920", "ACCOUNTS →", "\(pfx)_users"),
            ("64", "SERVICES →", "\(pfx)_services"),
            ("14", "DEVICES →", "\(pfx)_devices"),
            ("108/120", "SECURITY →", "\(pfx)_security")
        ]
        for (idx, g) in grid.enumerated() {
            let r = idx / 2; let c = idx % 2
            let gx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let gy = 232.0 + Double(r) * 102.0
            pHome.frame(.bentoSquare, x: gx, y: gy, w: halfW, h: 92, radius: 4, border: .bold, tap: .navigatePage, targetPage: g.2)
            pHome.badge(g.0, x: gx, y: gy - 10, w: halfW - 14, h: 28, style: .plainText, tone: .onColor)
            pHome.badge(g.1, x: gx, y: gy + 22, w: halfW - 14, h: 14, style: .plainText, tone: .muted)
        }

        pHome.frame(.singleRow, x: midX, y: 422, w: fullW, h: 54, radius: 4)
        pHome.badge("MAINTENANCE MODE", x: pad + 92, y: 422, w: 164, h: 18, style: .plainText, tone: .onColor)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 422, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        let monoLinks = [("01 / BROADCAST & INBOX", "\(pfx)_broadcast"), ("02 / CUSTOMER PROFILE & TOPUP", "\(pfx)_user_detail"), ("03 / ADD NEW APP SERVICE", "\(pfx)_sh_add_svc"), ("04 / 120 SECURITY MATRIX", "\(pfx)_security")]
        for (i, ml) in monoLinks.enumerated() {
            let my = 492.0 + Double(i) * 60.0
            let isSh = ml.1.contains("_sh_")
            pHome.frame(.singleRow, x: midX, y: my, w: fullW, h: 50, radius: 4, tap: isSh ? .openSheet : .navigatePage, targetPage: ml.1)
            pHome.badge(ml.0, x: pad + 132, y: my, w: 244, h: 17, style: .plainText, tone: .onColor)
            pHome.icon("chevron.right", x: cw - pad - 18, y: my, size: 13, tone: .muted)
        }
        pHome.frame(.uptimeBars, x: midX, y: 760, w: fullW, h: 38, radius: 4)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .minimal4, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "MONO Server", dockStyle: .minimal4, cw: cw, ch: ch)
    }

    // 6. HACKER (MATRIX CLI) — TERMINAL CODEBLOCK ĐỈNH + LỆNH NHANH CLI VUỐT NGANG
    static func buildAdminHackerApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "hk"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Matrix · Root CLI", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("terminal.fill", x: pad + 16, y: 27, size: 18, tone: .green, pin: .top)
        pHome.badge("root@zero-core:~#", x: pad + 104, y: 27, w: 152, h: 18, style: .plainText, tone: .green, pin: .top)
        pHome.badge("ONLINE", x: cw - pad - 42, y: 27, w: 72, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)

        pHome.frame(.codeBlock, x: midX, y: 184, w: fullW, h: 224, accent: true, radius: 6, tap: .navigatePage, targetPage: "\(pfx)_connect")
        let cli: [(String, StudioSemanticTone)] = [
            ("$ server --status   -> ONLINE (18ms)", .green),
            ("  online_users      = 1,284 active", .cyan),
            ("  registered_total  = 48,920 accounts", .neutral),
            ("  app_services      = 64 (4 maint)", .amber),
            ("  logged_devices    = 14 (2 blocked)", .red),
            ("  security_shields  = 108 / 120 ACTIVE", .green)
        ]
        for (i, c) in cli.enumerated() {
            pHome.badge(c.0, x: pad + 184, y: 94.0 + Double(i) * 32.0, w: fullW - 44, h: 16, style: .plainText, tone: c.1)
        }

        let cmds: [(String, String)] = [("connect", "\(pfx)_connect"), ("users --ls", "\(pfx)_users"), ("svc --add", "\(pfx)_sh_add_svc"), ("dev --ban", "\(pfx)_devices"), ("shield 120", "\(pfx)_security"), ("broadcast", "\(pfx)_broadcast")]
        for (i, cm) in cmds.enumerated() {
            let isSh = cm.1.contains("_sh_")
            pHome.badge("$ \(cm.0)", x: pad + 58.0 + Double(i) * 116.0, y: 326, w: 108, h: 30, style: .outlinePill, tone: .green, tap: isSh ? .openSheet : .navigatePage, targetPage: cm.1, hScroll: "hk_cmds")
        }

        let hkCmdId = pHome.frame(.inputField, id: "hk_cli_in", x: midX, y: 380, w: fullW, h: 44, radius: 6, placeholder: "$ gõ lệnh (vd: ban --uuid DEAD-BEEF)...")
        pHome.badge("Test Lỗi Syntax", x: pad + halfW / 2, y: 440, w: halfW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: hkCmdId, toast: "bash: syntax error · Lệnh không hợp lệ!")
        pHome.badge("Mở 120 Bảo Mật", x: cw - pad - halfW / 2, y: 440, w: halfW, h: 38, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "\(pfx)_security")

        pHome.frame(.singleRow, x: midX, y: 508, w: fullW, h: 52, radius: 6)
        pHome.badge("maintenance_mode = FALSE", x: pad + 124, y: 508, w: 204, h: 17, style: .plainText, tone: .amber)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 508, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.frame(.uptimeBars, x: midX, y: 576, w: fullW, h: 38, radius: 6)
        pHome.frame(.richRow, x: midX, y: 650, w: fullW, h: 68, radius: 6, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
        pHome.badge("> Inspect UID #48920 (@minhan_vip)", x: pad + 152, y: 638, w: 244, h: 17, style: .plainText, tone: .green)
        pHome.badge("  UUID: 9A4F-88C1 · Bal: 12.85M · Tap to Topup", x: pad + 168, y: 662, w: 274, h: 14, style: .plainText, tone: .muted)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Matrix Root", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 7. LINEAR (LINEAR TÍM) — TÌM NHANH ĐỈNH + PROGRESS HEALTH + 4 PILLS NGANG + LUỒNG LIVE
    static func buildAdminLinearApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "ln"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Linear · Server Ops", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Linear Server Ops", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("+ Phát TB", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast", pin: .top)

        pHome.frame(.searchBar, x: midX, y: 80, w: fullW, h: 38, placeholder: "Tìm UID khách, UUID thiết bị, dịch vụ, bảo mật...")

        pHome.frame(.heroCard, x: midX, y: 174, w: fullW, h: 124, radius: 18, surface: .glass, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("Server Connected · 18ms", x: pad + 106, y: 134, w: 186, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "Offline · Chưa liên kết", altTone: .red, motion: .pulse)
        pHome.badge("108/120 Shield", x: cw - pad - 58, y: 134, w: 104, h: 22, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.frame(.progressThin, x: midX, y: 174, w: fullW - 28, h: 10, motion: .progressRun)
        pHome.badge("Chế độ Bảo trì Server: TẮT", x: pad + 106, y: 210, w: 188, h: 16, style: .plainText, tone: .muted)
        pHome.frame(.switchToggle, x: cw - pad - 38, y: 210, w: 46, h: 24, accent: false, toggled: false, tap: .toggleState)

        let lnPills: [(String, StudioSemanticTone, String)] = [
            ("● 1.284 Online", .green, "\(pfx)_users"),
            ("48.920 Tài khoản", .accent, "\(pfx)_users"),
            ("64 Dịch vụ", .cyan, "\(pfx)_services"),
            ("14 Thiết bị", .amber, "\(pfx)_devices")
        ]
        for (i, lp) in lnPills.enumerated() {
            pHome.badge(lp.0, x: pad + 68.0 + Double(i) * 136.0, y: 268, w: 128, h: 32, style: .softPill, tone: lp.1, tap: .navigatePage, targetPage: lp.2, hScroll: "ln_kpi_p")
        }

        pHome.badge("LIVE OPERATIONS STREAM", x: pad + 92, y: 318, w: 178, h: 15, style: .plainText, tone: .muted)
        let stream: [(String, String, String, StudioSemanticTone, String)] = [
            ("USR-48920 · @minhan_vip nạp +500K", "iPhone 16 Pro Max · UUID 9A4F", "Nạp tiền", .green, "\(pfx)_user_detail"),
            ("DEV-099 · Phát hiện máy Jailbreak", "UUID DEAD-BEEF · IP VPN 103.42.*", "Block ngay", .red, "\(pfx)_devices"),
            ("SVC-04 · Mem Telegram đang bảo trì", "Chạm để mở lại hoặc thêm dịch vụ", "Dịch vụ", .amber, "\(pfx)_services"),
            ("SEC-120 · WAF vừa chặn 420 request", "108/120 công nghệ bảo mật đang bật", "Bảo mật", .accent, "\(pfx)_security"),
            ("MSG-03 · 3 tin nhắn mới từ khách", "Phát thông báo toàn server ngay", "Hộp tin", .cyan, "\(pfx)_broadcast")
        ]
        for (i, st) in stream.enumerated() {
            let sy = 374.0 + Double(i) * 82.0
            pHome.frame(.richRow, x: midX, y: sy, w: fullW, h: 72, radius: 14, surface: .glass, tap: .navigatePage, targetPage: st.4)
            pHome.icon("circle.fill", x: pad + 20, y: sy, size: 8, tone: st.3, motion: i < 2 ? .pulse : .none)
            pHome.badge(st.0, x: pad + 156, y: sy - 12, w: 222, h: 17, style: .plainText, tone: .onColor)
            pHome.badge(st.1, x: pad + 148, y: sy + 12, w: 206, h: 14, style: .plainText, tone: .muted)
            pHome.badge(st.2, x: cw - pad - 42, y: sy, w: 72, h: 22, style: .softPill, tone: st.3)
        }

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Linear Ops", dockStyle: .standard5, cw: cw, ch: ch)
    }
}
