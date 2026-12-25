import SwiftUI

extension AppTemplateBuilder {
    // 8. CRIMSON (ĐỎ AN NINH SOC) — BANNER DEFCON + BLOCK THIẾT BỊ TRỰC TIẾP + 120 BẢO MẬT ĐỈNH
    static func buildAdminCrimsonApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "cr"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Crimson · SOC Shield", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("lock.shield.fill", x: pad + 16, y: 27, size: 19, tone: .red, pin: .top)
        pHome.badge("RED OPS · SOC", x: pad + 88, y: 27, w: 126, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("DEFCON 2", x: cw - pad - 48, y: 27, w: 84, h: 22, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "\(pfx)_security", pin: .top)

        pHome.frame(.mediumBanner, x: midX, y: 126, w: fullW, h: 118, accent: true, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.badge("108 / 120 LỚP BẢO MẬT ĐANG BẬT", x: pad + 128, y: 88, w: 232, h: 22, style: .solidPill, tone: .onColor)
        pHome.badge("Kho Công Nghệ An Ninh Server", x: pad + 132, y: 124, w: 242, h: 20, style: .plainText, tone: .onColor)
        pHome.badge("WAF · DDoS · HWID Block · Anti-Fraud · Bấm mở >", x: pad + 162, y: 152, w: fullW - 32, h: 15, style: .plainText, tone: .onColor)

        let q4 = (fullW - 18) / 4.0
        let crStats: [(String, String, StudioSemanticTone, String)] = [
            ("1.284", "Online", .green, "\(pfx)_users"),
            ("48.9K", "Tài khoản", .onColor, "\(pfx)_users"),
            ("64 DV", "Dịch vụ", .amber, "\(pfx)_services"),
            ("18ms", "Ping", .cyan, "\(pfx)_connect")
        ]
        for (i, s) in crStats.enumerated() {
            let sx = pad + Double(i) * (q4 + 6) + q4 / 2.0
            pHome.frame(.shortcutTile, x: sx, y: 234, w: q4, h: 68, radius: 10, tap: .navigatePage, targetPage: s.3)
            pHome.badge(s.0, x: sx, y: 222, w: q4 - 4, h: 19, style: .plainText, tone: s.2)
            pHome.badge(s.1, x: sx, y: 248, w: q4 - 4, h: 13, style: .plainText, tone: .muted)
        }

        pHome.badge("THIẾT BỊ CẢNH BÁO · CHẶN NHANH", x: pad + 114, y: 294, w: 224, h: 16, style: .plainText, tone: .red)
        pHome.frame(.richRow, x: midX, y: 352, w: fullW, h: 78, radius: 12, border: .bold, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
        pHome.icon("exclamationmark.triangle.fill", x: pad + 24, y: 352, size: 21, tone: .red, motion: .pulse)
        pHome.badge("iPhone X · Jailbreak + VPN", x: pad + 144, y: 338, w: 186, h: 18, style: .plainText, tone: .red)
        pHome.badge("UUID DEAD-BEEF · 103.42.88.14", x: pad + 148, y: 364, w: 194, h: 14, style: .plainText, tone: .muted)
        pHome.badge("BLOCK", x: cw - pad - 38, y: 352, w: 62, h: 30, style: .solidPill, tone: .red, tap: .toggleState, altText: "LOCKED", altTone: .amber)

        pHome.frame(.singleRow, x: midX, y: 432, w: fullW, h: 54, radius: 12)
        pHome.badge("KHÓA BẢO TRÌ KHẨN CẤP", x: pad + 112, y: 432, w: 192, h: 18, style: .plainText, tone: .amber)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 432, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.badge("Kết Nối: ONLINE (18ms)", x: pad + halfW / 2, y: 500, w: halfW, h: 42, style: .outlinePill, tone: .green, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("Phát Cảnh Báo Server", x: cw - pad - halfW / 2, y: 500, w: halfW, h: 42, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "\(pfx)_broadcast")

        pHome.frame(.uptimeBars, x: midX, y: 564, w: fullW, h: 40, radius: 10)
        pHome.frame(.richRow, x: midX, y: 642, w: fullW, h: 68, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
        pHome.badge("Kiểm tra TK @minhan_vip (#48920)", x: pad + 150, y: 630, w: 244, h: 18, style: .plainText, tone: .onColor)
        pHome.badge("Xem Mật khẩu · Email · UUID · Nạp Tiền", x: pad + 156, y: 654, w: 256, h: 14, style: .plainText, tone: .muted)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Crimson SOC", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 9. NORD (BẮC ÂU NORD) — SPARKLINE + UPTIME NỬA TRÊN + LƯỚI 6 Ô VUÔNG 3×2 DỊU MẮT
    static func buildAdminNordApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "nd"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Nord · Cloud Hub", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("NORD CLOUD", x: pad + 64, y: 27, w: 122, h: 22, style: .plainText, tone: .accent, pin: .top)
        pHome.badge("Online · 18ms", x: cw - pad - 58, y: 27, w: 108, h: 24, style: .dotPill, tone: .green, tap: .toggleState, altText: "Offline", altTone: .red, motion: .pulse, pin: .top)

        pHome.frame(.heroCard, x: midX, y: 124, w: fullW, h: 112, radius: 16)
        pHome.badge("Server: admin-core.onrender.com", x: pad + 132, y: 92, w: 236, h: 17, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("Đổi URL", x: cw - pad - 44, y: 92, w: 68, h: 24, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.frame(.dividerLine, x: midX, y: 122, w: fullW - 24, h: 4)
        pHome.badge("Chế độ Bảo trì toàn Server", x: pad + 108, y: 150, w: 188, h: 17, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 150, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.frame(.sparklineChart, x: midX, y: 246, w: fullW, h: 102, accent: true, radius: 16)
        pHome.badge("1.284 Online  ·  99.98% Uptime", x: pad + 114, y: 214, w: 214, h: 18, style: .softPill, tone: .green)
        pHome.frame(.uptimeBars, x: midX, y: 326, w: fullW, h: 38, radius: 12)

        let g3 = (fullW - 16) / 3.0
        let cards: [(String, String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "48.9K", "Tài Khoản", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "64 DV", "Dịch Vụ", .cyan, "\(pfx)_services"),
            ("iphone", "14 Máy", "Thiết Bị", .green, "\(pfx)_devices"),
            ("lock.shield.fill", "108/120", "Bảo Mật", .red, "\(pfx)_security"),
            ("megaphone.fill", "Phát TB", "Hộp Tin", .amber, "\(pfx)_broadcast"),
            ("wallet.pass.fill", "Nạp TK", "Hồ Sơ #1", .green, "\(pfx)_user_detail")
        ]
        for (idx, c) in cards.enumerated() {
            let r = idx / 3; let col = idx % 3
            let cx = pad + Double(col) * (g3 + 8) + g3 / 2.0
            let cy = 422.0 + Double(r) * 116.0
            pHome.frame(.bentoSquare, x: cx, y: cy, w: g3, h: 106, radius: 16, tap: .navigatePage, targetPage: c.4)
            pHome.icon(c.0, x: cx, y: cy - 26, size: 21, tone: c.3)
            pHome.badge(c.1, x: cx, y: cy + 4, w: g3 - 8, h: 20, style: .plainText, tone: .onColor)
            pHome.badge(c.2, x: cx, y: cy + 30, w: g3 - 8, h: 14, style: .plainText, tone: .muted)
        }
        pHome.badge("+ Thêm Dịch Vụ Mới Cho App Khách", x: midX, y: 632, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc")

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Nord Cloud", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 10. DRACULA (DRACULA DEV) — SEGMENTED BAR + CODE CONFIG + DỊCH VỤ BẬT/TẮT NGAY TRÊN HOME
    static func buildAdminDraculaApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "dr"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Dracula · Dev Ops", contentHeight: 1040, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("DRACULA.OPS", x: pad + 68, y: 27, w: 128, h: 22, style: .plainText, tone: .accent, pin: .top)
        pHome.badge("18ms ONLINE", x: cw - pad - 56, y: 27, w: 104, h: 24, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)

        pHome.frame(.segmentedBar, x: midX, y: 78, w: fullW, h: 38, placeholder: "Server Live|Khách & Máy|120 Bảo Mật")

        pHome.frame(.codeBlock, x: midX, y: 170, w: fullW, h: 124, accent: true, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("API: https://admin-core-4c2v.onrender.com", x: pad + 184, y: 132, w: fullW - 44, h: 16, style: .plainText, tone: .cyan)
        pHome.badge("ONLINE: 1,284  |  USERS: 48,920  |  SVC: 64", x: pad + 184, y: 166, w: fullW - 44, h: 16, style: .plainText, tone: .green)
        pHome.badge("SHIELD: 108/120 ACTIVE · TAP TO CONFIG", x: pad + 184, y: 200, w: fullW - 44, h: 16, style: .plainText, tone: .accent)

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 292, w: halfW, h: 94, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.badge("48.920 TK", x: pad + halfW / 2, y: 278, w: halfW - 12, h: 24, style: .plainText, tone: .accent)
        pHome.badge("1.284 đang Online", x: pad + halfW / 2, y: 306, w: halfW - 12, h: 15, style: .plainText, tone: .green)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 292, w: halfW, h: 94, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_devices")
        pHome.badge("14 Thiết Bị", x: cw - pad - halfW / 2, y: 278, w: halfW - 12, h: 24, style: .plainText, tone: .cyan)
        pHome.badge("2 máy đã Block", x: cw - pad - halfW / 2, y: 306, w: halfW - 12, h: 15, style: .plainText, tone: .red)

        pHome.badge("Dịch vụ App Khách (Bật/Tắt bảo trì nhanh)", x: pad + 144, y: 368, w: 282, h: 18, style: .plainText, tone: .onColor)
        let drSvcs = [("Bảo trì Toàn Server", false), ("Buff Follow TikTok VIP", true), ("Auto Nạp VietQR 10s", true), ("Mem Telegram Real", false)]
        for (i, ds) in drSvcs.enumerated() {
            let dy = 418.0 + Double(i) * 62.0
            pHome.frame(.singleRow, x: midX, y: dy, w: fullW, h: 52, radius: 12)
            pHome.badge(ds.0, x: pad + 124, y: dy, w: 224, h: 17, style: .plainText, tone: i == 0 ? .amber : .onColor)
            pHome.frame(.switchToggle, x: cw - pad - 36, y: dy, w: 48, h: 26, accent: ds.1, toggled: ds.1, tap: .toggleState)
        }
        pHome.badge("+ Thêm Dịch Vụ", x: pad + halfW / 2, y: 682, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc")
        pHome.badge("Kho 120 Bảo Mật", x: cw - pad - halfW / 2, y: 682, w: halfW, h: 42, style: .outlinePill, tone: .green, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.badge("Phát Thông Báo Toàn Server", x: midX, y: 740, w: fullW, h: 42, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "\(pfx)_broadcast")

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Dracula Dev", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 11. GITHUB_DARK (GITHUB OPS) — KHỐI MY WORK 6 HÀNG ICON MÀU ĐẶC TRƯNG GITHUB
    static func buildAdminGitHubApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "gh"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "GitHub · Server Ops", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Server Home", x: pad + 62, y: 27, w: 120, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("ONLINE", x: cw - pad - 82, y: 27, w: 68, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse, pin: .top)
        pHome.icon("plus.circle.fill", x: cw - pad - 16, y: 27, size: 21, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc", pin: .top)

        pHome.badge("Server Administration", x: pad + 82, y: 78, w: 162, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.tallContainer, x: midX, y: 254, w: fullW, h: 316, radius: 14)
        let ghRows: [(String, String, String, StudioSemanticTone, String)] = [
            ("link", "Render · Neon DB · GitHub", "18ms", .green, "\(pfx)_connect"),
            ("person.2.fill", "Tài khoản khách & Nạp tiền", "48.9K", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "Dịch vụ App & Bảo trì DV", "64 DV", .cyan, "\(pfx)_services"),
            ("iphone", "Thiết bị Login & Block UUID", "14 máy", .amber, "\(pfx)_devices"),
            ("lock.shield.fill", "Kho 120 Công nghệ Bảo mật", "108/120", .red, "\(pfx)_security"),
            ("megaphone.fill", "Phát Thông Báo & Hộp Tin", "3 mới", .purple, "\(pfx)_broadcast")
        ]
        for (i, r) in ghRows.enumerated() {
            let ry = 122.0 + Double(i) * 52.0
            pHome.frame(.iconBoxSmall, x: pad + 26, y: ry, w: 30, h: 30, radius: 8, border: .none, surface: .sunken, tap: .navigatePage, targetPage: r.4)
            pHome.icon(r.0, x: pad + 26, y: ry, size: 15, tone: r.3)
            pHome.badge(r.1, x: pad + 144, y: ry, w: 190, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: r.4)
            pHome.badge(r.2, x: cw - pad - 54, y: ry, w: 58, h: 20, style: .softPill, tone: r.3)
            pHome.icon("chevron.right", x: cw - pad - 16, y: ry, size: 12, tone: .muted)
            if i < ghRows.count - 1 {
                pHome.frame(.dividerLine, x: midX + 20, y: ry + 26, w: fullW - 56, h: 4)
            }
        }

        let k3 = (fullW - 16) / 3.0
        pHome.frame(.kpiThirdTile, x: pad + k3 / 2, y: 462, w: k3, h: 66, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.badge("1.284", x: pad + k3 / 2, y: 450, w: k3 - 8, h: 22, style: .plainText, tone: .green)
        pHome.badge("Online", x: pad + k3 / 2, y: 476, w: k3 - 8, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.kpiThirdTile, x: midX, y: 462, w: k3, h: 66, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_services")
        pHome.badge("64", x: midX, y: 450, w: k3 - 8, h: 22, style: .plainText, tone: .accent)
        pHome.badge("Dịch vụ", x: midX, y: 476, w: k3 - 8, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.kpiThirdTile, x: cw - pad - k3 / 2, y: 462, w: k3, h: 66, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("18ms", x: cw - pad - k3 / 2, y: 450, w: k3 - 8, h: 22, style: .plainText, tone: .cyan)
        pHome.badge("Ping", x: cw - pad - k3 / 2, y: 476, w: k3 - 8, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 536, w: fullW, h: 52, radius: 12)
        pHome.badge("Chế độ Bảo trì Server", x: pad + 104, y: 536, w: 184, h: 18, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 536, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.badge("Server Activity Graph · 30d", x: pad + 102, y: 590, w: 196, h: 17, style: .plainText, tone: .muted)
        pHome.frame(.uptimeBars, x: midX, y: 630, w: fullW, h: 42, radius: 10)
        pHome.frame(.richRow, x: midX, y: 706, w: fullW, h: 68, radius: 12, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
        pHome.badge("Khách hàng VIP mới nhất: @minhan_vip", x: pad + 158, y: 694, w: 256, h: 17, style: .plainText, tone: .neutral)
        pHome.badge("Số dư 12.85M · iPhone 16 Pro Max · Chạm nạp tiền", x: pad + 168, y: 718, w: 276, h: 14, style: .plainText, tone: .green)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "GitHub Ops", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 12. VERCEL_BLACK (VERCEL ĐEN) — THẺ PRODUCTION EDGE ĐỈNH + 3 EDGE KPI + UPTIME + CHART
    static func buildAdminVercelApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "vc"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Vercel · Edge Admin", contentHeight: 1020, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("▲ zero-server", x: pad + 64, y: 27, w: 124, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("PROD", x: pad + 154, y: 27, w: 54, h: 20, style: .outlinePill, tone: .onColor, pin: .top)
        pHome.icon("megaphone.fill", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "\(pfx)_broadcast", pin: .top)

        pHome.frame(.heroCard, x: midX, y: 158, w: fullW, h: 174, radius: 10)
        pHome.badge("admin-core-4c2v.onrender.com", x: pad + 132, y: 94, w: 232, h: 18, style: .plainText, tone: .onColor)
        pHome.badge("ONLINE", x: cw - pad - 42, y: 94, w: 68, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red, motion: .pulse)
        pHome.badge("Ping 18ms · 1,284 Online · 108/120 WAF Shields", x: pad + 154, y: 126, w: fullW - 30, h: 15, style: .plainText, tone: .muted)
        pHome.frame(.dividerLine, x: midX, y: 154, w: fullW - 24, h: 4)
        let b3 = (fullW - 36) / 3.0
        pHome.badge("Kết nối", x: pad + 12 + b3 / 2, y: 196, w: b3, h: 32, style: .outlinePill, tone: .onColor, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("120 WAF", x: midX, y: 196, w: b3, h: 32, style: .outlinePill, tone: .green, tap: .navigatePage, targetPage: "\(pfx)_security")
        pHome.badge("Phát TB", x: cw - pad - 12 - b3 / 2, y: 196, w: b3, h: 32, style: .solidPill, tone: .onColor, tap: .navigatePage, targetPage: "\(pfx)_broadcast")

        let k3 = (fullW - 16) / 3.0
        let vKpis: [(String, String, StudioSemanticTone, String)] = [
            ("48.9K", "Tài Khoản", .onColor, "\(pfx)_users"),
            ("64 DV", "Dịch Vụ", .cyan, "\(pfx)_services"),
            ("14 Máy", "Thiết Bị", .amber, "\(pfx)_devices")
        ]
        for (i, k) in vKpis.enumerated() {
            let kx = pad + Double(i) * (k3 + 8) + k3 / 2.0
            pHome.frame(.kpiThirdTile, x: kx, y: 296, w: k3, h: 72, radius: 10, tap: .navigatePage, targetPage: k.3)
            pHome.badge(k.0, x: kx, y: 284, w: k3 - 8, h: 22, style: .plainText, tone: k.2)
            pHome.badge(k.1, x: kx, y: 310, w: k3 - 8, h: 14, style: .plainText, tone: .muted)
        }

        pHome.frame(.singleRow, x: midX, y: 374, w: fullW, h: 52, radius: 10)
        pHome.badge("Edge Maintenance Mode", x: pad + 106, y: 374, w: 184, h: 18, style: .plainText, tone: .onColor)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 374, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pHome.frame(.uptimeBars, x: midX, y: 440, w: fullW, h: 40, radius: 8)
        pHome.frame(.metricChart, x: midX, y: 544, w: fullW, h: 126, radius: 10, motion: .pulse)

        pHome.badge("Hồ Sơ Khách & Nạp Tiền", x: pad + halfW / 2, y: 656, w: halfW, h: 42, style: .outlinePill, tone: .onColor, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
        pHome.badge("+ Thêm Dịch Vụ App", x: cw - pad - halfW / 2, y: 656, w: halfW, h: 42, style: .solidPill, tone: .onColor, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc")

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Vercel Edge", dockStyle: .standard5, cw: cw, ch: ch)
    }

    // 13. VSCODE_DARK (VS CODE IDE) — CỘT SIDEBAR ICON TRÁI + VÙNG CHÍNH SERVER.ENV + THANH XANH ĐÁY!
    static func buildAdminVSCodeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "vs"
        let railW = 50.0
        let panelLeft = railW + 10.0
        let panelW = cw - panelLeft - 12.0
        let panelMidX = panelLeft + panelW / 2.0
        let midX = cw / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "VS Code · Server IDE", contentHeight: 860, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("server.env — ZERO ADMIN", x: 122, y: 27, w: 204, h: 19, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("18ms", x: cw - 42, y: 27, w: 56, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFF", altTone: .red, motion: .pulse, pin: .top)

        pHome.frame(.sunkenPanel, x: railW / 2.0, y: 420, w: railW, h: 740, radius: 0, border: .none)
        let sideIcons: [(String, StudioSemanticTone, String)] = [
            ("server.rack", .accent, "\(pfx)_connect"),
            ("person.2.fill", .cyan, "\(pfx)_users"),
            ("square.grid.2x2.fill", .green, "\(pfx)_services"),
            ("iphone", .amber, "\(pfx)_devices"),
            ("lock.shield.fill", .red, "\(pfx)_security"),
            ("megaphone.fill", .purple, "\(pfx)_broadcast")
        ]
        for (i, si) in sideIcons.enumerated() {
            let sy = 88.0 + Double(i) * 58.0
            if i == 0 {
                pHome.frame(.branchLine, x: 2.5, y: sy, w: 4, h: 28, accent: true)
            }
            pHome.icon(si.0, x: railW / 2.0, y: sy, size: 20, tone: si.1, tap: .navigatePage, targetPage: si.2)
        }

        pHome.badge("server.env", x: panelLeft + 52, y: 76, w: 96, h: 26, style: .solidPill, tone: .accent)
        pHome.badge("users.db", x: panelLeft + 150, y: 76, w: 86, h: 26, style: .outlinePill, tone: .muted, tap: .navigatePage, targetPage: "\(pfx)_users")
        pHome.badge("waf.120", x: panelLeft + 242, y: 76, w: 84, h: 26, style: .outlinePill, tone: .muted, tap: .navigatePage, targetPage: "\(pfx)_security")

        pHome.frame(.codeBlock, x: panelMidX, y: 204, w: panelW, h: 204, accent: true, radius: 8, tap: .navigatePage, targetPage: "\(pfx)_connect")
        let envLines: [(String, StudioSemanticTone)] = [
            ("SERVER_STATUS = \"ONLINE\"", .green),
            ("ONLINE_USERS  = 1284", .cyan),
            ("TOTAL_ACCOUNTS= 48920", .accent),
            ("APP_SERVICES  = 64", .amber),
            ("PING_MS       = 18", .green),
            ("SHIELDS_ON    = 108 / 120", .purple)
        ]
        for (i, el) in envLines.enumerated() {
            pHome.badge(el.0, x: panelLeft + 152, y: 122.0 + Double(i) * 30.0, w: panelW - 42, h: 16, style: .plainText, tone: el.1)
        }

        pHome.frame(.singleRow, x: panelMidX, y: 342, w: panelW, h: 50, radius: 8)
        pHome.badge("Bảo trì Server", x: panelLeft + 74, y: 342, w: 124, h: 17, style: .plainText, tone: .onColor)
        pHome.frame(.switchToggle, x: cw - 42, y: 342, w: 46, h: 24, accent: false, toggled: false, tap: .toggleState)

        let pw2 = (panelW - 8) / 2.0
        let ideBtns: [(String, StudioSemanticTone, String)] = [
            ("Khách #48920", .cyan, "\(pfx)_user_detail"),
            ("Block Thiết Bị", .red, "\(pfx)_devices"),
            ("120 Bảo Mật", .green, "\(pfx)_security"),
            ("+ Dịch Vụ", .amber, "\(pfx)_sh_add_svc")
        ]
        for (idx, ib) in ideBtns.enumerated() {
            let r = idx / 2; let c = idx % 2
            let bx = panelLeft + Double(c) * (pw2 + 8) + pw2 / 2.0
            let by = 412.0 + Double(r) * 58.0
            let isSh = ib.2.contains("_sh_")
            pHome.badge(ib.0, x: bx, y: by, w: pw2, h: 44, style: .softPill, tone: ib.1, tap: isSh ? .openSheet : .navigatePage, targetPage: ib.2)
        }

        pHome.frame(.singleRow, x: panelMidX, y: 534, w: panelW, h: 36, accent: true, radius: 6, border: .none, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        pHome.badge("⚡ Kết nối ONLINE · 108/120 WAF · Phát TB >", x: panelMidX, y: 534, w: panelW - 10, h: 16, style: .plainText, tone: .onColor)
        pHome.frame(.metricChart, x: panelMidX, y: 632, w: panelW, h: 124, radius: 8, motion: .pulse)

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .ideBar5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "VS Code Admin", dockStyle: .ideBar5, cw: cw, ch: ch)
    }

    // 14. SUPABASE_DB (SUPABASE ADMIN) — 3 VÒNG DB + LƯỚI 2×2 BACKEND + HỘP PHÁT TB & BẢO TRÌ
    static func buildAdminSupabaseApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pfx = "sb"
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0
        let pHome = PageCraft(id: "\(pfx)_home", name: "Supabase · Backend", contentHeight: 1060, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("cylinder.split.1x2.fill", x: pad + 16, y: 27, size: 19, tone: .accent, pin: .top)
        pHome.badge("supabase-prod", x: pad + 88, y: 27, w: 128, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("Healthy · 18ms", x: cw - pad - 60, y: 27, w: 112, h: 22, style: .dotPill, tone: .green, tap: .toggleState, altText: "Offline", altTone: .red, motion: .pulse, pin: .top)

        let sbBento: [(String, String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "Auth Users", "48.920 TK · 1.284 On", .accent, "\(pfx)_users"),
            ("square.grid.2x2.fill", "App Services", "64 DV · 4 Bảo trì", .cyan, "\(pfx)_services"),
            ("iphone", "HWID Devices", "14 Máy · 2 Blocked", .amber, "\(pfx)_devices"),
            ("lock.shield.fill", "120 Security", "108/120 RLS + WAF", .green, "\(pfx)_security")
        ]
        for (idx, s) in sbBento.enumerated() {
            let r = idx / 2; let c = idx % 2
            let sx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let sy = 122.0 + Double(r) * 108.0
            pHome.frame(.bentoSquare, x: sx, y: sy, w: halfW, h: 98, radius: 14, tap: .navigatePage, targetPage: s.4)
            pHome.icon(s.0, x: sx - halfW / 2 + 22, y: sy - 24, size: 20, tone: s.3)
            pHome.badge("LIVE", x: sx + halfW / 2 - 28, y: sy - 24, w: 42, h: 18, style: .softPill, tone: .green)
            pHome.badge(s.1, x: sx, y: sy + 6, w: halfW - 14, h: 19, style: .plainText, tone: .onColor)
            pHome.badge(s.2, x: sx, y: sy + 30, w: halfW - 14, h: 14, style: .plainText, tone: .muted)
        }

        pHome.frame(.heroCard, x: midX, y: 344, w: fullW, h: 118, radius: 14)
        pHome.badge("PostgreSQL 16 · ap-southeast-1 (Singapore)", x: pad + 148, y: 306, w: 268, h: 16, style: .plainText, tone: .muted)
        pHome.badge("Render · Neon · GitHub", x: pad + halfW / 2, y: 344, w: halfW - 12, h: 32, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_connect")
        pHome.badge("Phát Thông Báo", x: cw - pad - halfW / 2, y: 344, w: halfW - 12, h: 32, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        pHome.badge("Chế độ Bảo trì Server", x: pad + 92, y: 384, w: 164, h: 16, style: .plainText, tone: .neutral)
        pHome.frame(.switchToggle, x: cw - pad - 36, y: 384, w: 46, h: 24, accent: false, toggled: false, tap: .toggleState)

        let gStep = fullW / 3.0
        let sbG: [(String, String, String, StudioSemanticTone)] = [("28", "148MB", "Storage", .accent), ("36", "18/50", "Pool Conn", .cyan), ("90", "108/120", "Shields", .green)]
        for (i, g) in sbG.enumerated() {
            let gx = pad + gStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: gx, y: 464, w: 66, h: 66, placeholder: g.0)
            pHome.badge(g.1, x: gx, y: 464, w: 50, h: 15, style: .plainText, tone: g.3)
            pHome.badge(g.2, x: gx, y: 510, w: gStep - 6, h: 14, style: .plainText, tone: .muted)
        }

        pHome.frame(.uptimeBars, x: midX, y: 558, w: fullW, h: 40, radius: 10)
        pHome.frame(.metricChart, x: midX, y: 666, w: fullW, h: 126, radius: 12, motion: .pulse)
        pHome.badge("Xem & Nạp Tiền Khách #48920", x: midX, y: 774, w: fullW, h: 42, style: .outlinePill, tone: .green, tap: .navigatePage, targetPage: "\(pfx)_user_detail")

        addAdminSharedDock(pHome, pfx: pfx, active: 0, style: .standard5, cw: cw, ch: ch)
        return [pHome.build()] + buildAdminSharedSubPages(pfx: pfx, brandName: "Supabase Admin", dockStyle: .standard5, cw: cw, ch: ch)
    }
}
