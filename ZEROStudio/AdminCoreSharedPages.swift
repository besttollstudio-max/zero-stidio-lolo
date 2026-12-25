import SwiftUI

extension AppTemplateBuilder {
    enum AdminDockStyle {
        case standard5
        case centerFAB5
        case minimal4
        case ideBar5
    }

    static func addAdminSharedDock(
        _ p: PageCraft,
        pfx: String,
        active: Int,
        style: AdminDockStyle,
        cw: Double,
        ch: Double
    ) {
        let midX = cw / 2.0
        let dockH = (style == .centerFAB5) ? 62.0 : 56.0
        let dockY = ch - dockH / 2.0

        switch style {
        case .centerFAB5:
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("waveform.path.ecg", "Server", "\(pfx)_home"),
                ("person.2.fill", "Khách", "\(pfx)_users"),
                ("megaphone.fill", "Phát TB", "\(pfx)_broadcast"),
                ("iphone", "Thiết bị", "\(pfx)_devices"),
                ("lock.shield.fill", "Bảo mật", "\(pfx)_security")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(it.0, x: midX, y: dockY - 12, size: 22, tone: .onColor, tap: active == 2 ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                } else {
                    p.icon(it.0, x: ix, y: dockY + 2, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                    p.badge(it.1, x: ix, y: dockY + 21, w: step - 2, h: 13, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                }
            }

        case .standard5, .minimal4, .ideBar5:
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("waveform.path.ecg", "Tổng quan", "\(pfx)_home"),
                ("person.2.fill", "Khách", "\(pfx)_users"),
                ("square.grid.2x2.fill", "Dịch vụ", "\(pfx)_services"),
                ("iphone", "Thiết bị", "\(pfx)_devices"),
                ("lock.shield.fill", "Bảo mật", "\(pfx)_security")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 13, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
    }

    static func buildAdminSharedSubPages(
        pfx: String,
        brandName: String,
        dockStyle: AdminDockStyle,
        cw: Double,
        ch: Double
    ) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = (dockStyle == .centerFAB5) ? 62.0 : 56.0

        // Shared pixel-perfect left-column geometry for list cards
        let iconCX = pad + 33.0           // Icon box (42×42) center -> left edge pad+12, right edge pad+54
        let txtLeft = pad + 64.0          // All list text starts at exact same pixel: pad+64!

        func addSubTop(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 224, h: 22, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let isSh = rightPage.contains("_sh_")
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .accent, tap: rightPage.isEmpty ? .none : (isSh ? .openSheet : .navigatePage), targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 2. QUẢN LÝ TÀI KHOẢN KHÁCH (48.920 TK · CĂN LỀ TRÁI THẲNG TẮP!)
        // =====================================================================
        let pUsers = PageCraft(id: "\(pfx)_users", name: "Tài Khoản Khách", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        pUsers.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pUsers.badge("Tài khoản (48.920)", x: pad + 92, y: 22, w: 184, h: 22, style: .leftText, tone: .onColor, pin: .top)
        pUsers.badge("1.284 Online", x: cw - pad - 54, y: 22, w: 108, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pUsers.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm TK, Email, SĐT, UID, UUID máy...")

        let uFilters = ["Tất cả", "Đang Online", "VIP Pro", "Đã khóa"]
        for (i, uf) in uFilters.enumerated() {
            pUsers.badge(uf, x: pad + 48.0 + Double(i) * 96.0, y: 114, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "\(pfx)_uf", radio: "\(pfx)_ufr", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let uTxtW = max(120.0, (cw - pad - 88.0) - txtLeft)
        let uTxtCX = txtLeft + uTxtW / 2.0
        let custRows: [(String, String, String, String, StudioSemanticTone)] = [
            ("@minhan_vip · #48920", "iPhone 16 Pro Max · 12.85M", "Online", "UUID 9A4F-88C1", .green),
            ("@thaovy_pro · #48919", "iPhone 15 Pro · 4.62M", "Online", "UUID 4C2D-91FA", .cyan),
            ("@quocbao88 · #48918", "Samsung S24 Ultra · 890K", "VIP 2", "UUID 7E8B-330A", .amber),
            ("@bot_spam99 · #48917", "iPhone X Jailbreak · 0đ", "Đã khóa", "BLOCKED HWID", .red),
            ("@hoangha_vn · #48916", "iPad Pro M4 · 2.15M", "Online", "UUID 2B11-77C0", .green)
        ]
        for (i, cr) in custRows.enumerated() {
            let cy = 180.0 + Double(i) * 86.0
            pUsers.frame(.richRow, x: midX, y: cy, w: fullW, h: 76, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
            pUsers.frame(i < 2 ? .avatarStory : .avatarSmall, x: iconCX, y: cy, w: 42, h: 42)
            pUsers.badge(cr.0, x: uTxtCX, y: cy - 18, w: uTxtW, h: 18, style: .leftText, tone: .neutral)
            pUsers.badge(cr.1, x: uTxtCX, y: cy + 2, w: uTxtW, h: 15, style: .leftText, tone: .muted)
            pUsers.badge(cr.3, x: uTxtCX, y: cy + 20, w: uTxtW, h: 14, style: .leftText, tone: cr.4)
            pUsers.badge(cr.2, x: cw - pad - 42, y: cy - 9, w: 68, h: 22, style: .softPill, tone: cr.4)
            pUsers.badge("Chi tiết >", x: cw - pad - 42, y: cy + 17, w: 68, h: 14, style: .plainText, tone: .accent)
        }
        pUsers.badge("Phát Thông Báo Tới Khách", x: midX, y: 632, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        addAdminSharedDock(pUsers, pfx: pfx, active: 1, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 3. CHI TIẾT 1 TÀI KHOẢN KHÁCH (KEY TRÁI .leftText · VALUE PHẢI .rightText THẲNG TẮP!)
        // =====================================================================
        let pUDet = PageCraft(id: "\(pfx)_user_detail", name: "Chi Tiết Tài Khoản", contentHeight: 920, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pUDet, title: "Hồ Sơ Khách #48920", rightIcon: "wallet.pass.fill", rightPage: "\(pfx)_sh_topup")

        pUDet.frame(.heroCard, x: midX, y: 144, w: fullW, h: 158, radius: 16)
        pUDet.frame(.avatarStory, x: pad + 36, y: 106, w: 48, h: 48)
        let hdrTxtLeft = pad + 70.0
        let hdrTxtW = max(120.0, (cw - pad - 86.0) - hdrTxtLeft)
        pUDet.badge("@minhan_vip", x: hdrTxtLeft + hdrTxtW / 2.0, y: 94, w: hdrTxtW, h: 20, style: .leftText, tone: .neutral)
        pUDet.badge("UID #48920 · VIP Pro", x: hdrTxtLeft + hdrTxtW / 2.0, y: 117, w: hdrTxtW, h: 15, style: .leftText, tone: .amber)
        pUDet.badge("Online", x: cw - pad - 44, y: 96, w: 68, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pUDet.frame(.dividerLine, x: midX, y: 146, w: fullW - 24, h: 4)
        pUDet.badge("Số dư hiện tại", x: pad + 14 + 75, y: 168, w: 150, h: 15, style: .leftText, tone: .muted)
        let uBalId = pUDet.badge("12.850.000đ", id: "\(pfx)_udet_bal", x: pad + 14 + 90, y: 196, w: 180, h: 26, style: .leftText, tone: .green)
        pUDet.badge("+ Nạp Tiền", x: cw - pad - 58, y: 188, w: 96, h: 34, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "\(pfx)_sh_topup")

        let lblLeft = pad + 14.0
        let lblW = 104.0
        let valRight = cw - pad - 14.0
        let valW = 186.0

        pUDet.badge("Thông tin đăng ký tài khoản", x: pad + 115, y: 248, w: 230, h: 18, style: .leftText, tone: .muted)
        pUDet.frame(.tallContainer, x: midX, y: 376, w: fullW, h: 224, radius: 16)

        pUDet.badge("Tài khoản", x: lblLeft + lblW / 2, y: 292, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("@minhan_vip", x: valRight - valW / 2, y: 292, w: valW, h: 18, style: .rightText, tone: .neutral)
        pUDet.frame(.dividerLine, x: midX, y: 318, w: fullW - 24, h: 4)

        pUDet.badge("Mật khẩu", x: lblLeft + lblW / 2, y: 346, w: lblW, h: 17, style: .leftText, tone: .muted)
        let uPassId = pUDet.badge("••••••••••", id: "\(pfx)_udet_pw", x: valRight - 28 - 76, y: 346, w: 152, h: 18, style: .rightText, tone: .amber, tap: .toggleState, altText: "An@2026#Pro", altTone: .green)
        pUDet.icon("eye.fill", x: valRight - 10, y: 346, size: 18, tone: .accent, tap: .toggleState, targetPiece: uPassId, altSymbol: "eye.slash.fill", altTone: .muted)
        pUDet.frame(.dividerLine, x: midX, y: 372, w: fullW - 24, h: 4)

        pUDet.badge("Email", x: lblLeft + lblW / 2, y: 400, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("minh.an@gmail.com", x: valRight - valW / 2, y: 400, w: valW, h: 18, style: .rightText, tone: .cyan)
        pUDet.frame(.dividerLine, x: midX, y: 426, w: fullW - 24, h: 4)

        pUDet.badge("Số điện thoại", x: lblLeft + lblW / 2, y: 454, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("0988 686 999", x: valRight - valW / 2, y: 454, w: valW, h: 18, style: .rightText, tone: .neutral)

        pUDet.badge("Thiết bị & Mã máy thật (HWID)", x: pad + 125, y: 514, w: 250, h: 18, style: .leftText, tone: .muted)
        pUDet.frame(.tallContainer, x: midX, y: 616, w: fullW, h: 172, radius: 16)

        pUDet.badge("Tên thiết bị", x: lblLeft + lblW / 2, y: 558, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("iPhone 16 Pro Max", x: valRight - valW / 2, y: 558, w: valW, h: 18, style: .rightText, tone: .neutral)
        pUDet.frame(.dividerLine, x: midX, y: 584, w: fullW - 24, h: 4)

        pUDet.badge("UUID máy", x: lblLeft + lblW / 2, y: 612, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("9A4F-88C1-E20B-7741", x: valRight - valW / 2, y: 612, w: valW, h: 16, style: .rightText, tone: .cyan, tap: .showToast, toast: "Đã sao chép UUID máy thật ✓")
        pUDet.frame(.dividerLine, x: midX, y: 638, w: fullW - 24, h: 4)

        pUDet.badge("IP & Hệ ĐH", x: lblLeft + lblW / 2, y: 668, w: lblW, h: 17, style: .leftText, tone: .muted)
        pUDet.badge("113.190.42.88 · iOS 18.2", x: valRight - valW / 2, y: 668, w: valW, h: 16, style: .rightText, tone: .green)

        pUDet.badge("Nạp Tiền TK", x: pad + halfW / 2, y: 744, w: halfW, h: 42, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "\(pfx)_sh_topup")
        pUDet.badge("Nhắn Tin Riêng", x: cw - pad - halfW / 2, y: 744, w: halfW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        pUDet.badge("Khóa Tài Khoản", x: pad + halfW / 2, y: 798, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .toggleState, altText: "Đã Khóa TK 🔒", altTone: .red, toast: "Đã đổi trạng thái khóa tài khoản #48920")
        pUDet.badge("Block UUID Máy", x: cw - pad - halfW / 2, y: 798, w: halfW, h: 42, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
        addAdminSharedDock(pUDet, pfx: pfx, active: 1, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 4. DANH SÁCH DỊCH VỤ APP KHÁCH (ICON CĂN TÂM Ô VUÔNG · CHỮ CĂN TRÁI · SWITCH TRẮNG!)
        // =====================================================================
        let pSvcs = PageCraft(id: "\(pfx)_services", name: "Dịch Vụ App", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pSvcs, title: "Dịch Vụ App (64)", rightIcon: "plus.circle.fill", rightPage: "\(pfx)_sh_add_svc")
        pSvcs.frame(.segmentedBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Hoạt động (60)|Bảo trì (4)|Tất cả")

        let sTxtW = max(130.0, (cw - pad - 72.0) - txtLeft)
        let sTxtCX = txtLeft + sTxtW / 2.0
        let svcList: [(String, String, Bool, StudioSemanticTone)] = [
            ("Buff Follow TikTok VIP", "42đ / lượt · Đang chạy", true, .green),
            ("Buff Like Facebook Nhanh", "15đ / lượt · Đang chạy", true, .cyan),
            ("View YouTube 4K Bảo Hành", "28đ / lượt · Đang chạy", true, .accent),
            ("Tăng Mem Telegram Real", "35đ / lượt · Đang bảo trì", false, .amber),
            ("Auto Nạp Tiền VietQR 10s", "0% phí · Hoạt động 24/7", true, .green),
            ("Cổng Đặt Đơn API Đại Lý", "v4 JSON · Đang bảo trì", false, .amber)
        ]
        for (i, sv) in svcList.enumerated() {
            let sy = 152.0 + Double(i) * 84.0
            pSvcs.frame(.richRow, x: midX, y: sy, w: fullW, h: 72, radius: 14)
            pSvcs.frame(.iconBoxSmall, x: iconCX, y: sy, w: 42, h: 42, radius: 12, border: .thin, surface: .sunken)
            pSvcs.icon("bolt.fill", x: iconCX, y: sy, size: 19, tone: sv.3)
            pSvcs.badge(sv.0, x: sTxtCX, y: sy - 11, w: sTxtW, h: 18, style: .leftText, tone: .neutral)
            pSvcs.badge(sv.1, x: sTxtCX, y: sy + 12, w: sTxtW, h: 15, style: .leftText, tone: sv.2 ? .green : .amber)
            pSvcs.frame(.switchToggle, x: cw - pad - 36, y: sy, w: 48, h: 26, accent: sv.2, toggled: sv.2, tap: .toggleState, toast: "Đã bật/tắt bảo trì: \(sv.0)")
        }
        pSvcs.badge("+ Thêm Dịch Vụ Cho App Khách", x: midX, y: 678, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc")
        addAdminSharedDock(pSvcs, pfx: pfx, active: dockStyle == .centerFAB5 ? 0 : 2, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 5. THIẾT BỊ ĐÃ ĐĂNG NHẬP SERVER (ICON CĂN TÂM · CHỮ THẲNG LỀ TRÁI!)
        // =====================================================================
        let pDevs = PageCraft(id: "\(pfx)_devices", name: "Thiết Bị Login", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pDevs, title: "Thiết Bị Đăng Nhập (14)", rightIcon: "lock.shield.fill", rightPage: "\(pfx)_security")
        pDevs.frame(.segmentedBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Tất cả (14)|Online (9)|Đã Block (2)")

        let dTxtW = max(130.0, (cw - pad - 88.0) - txtLeft)
        let dTxtCX = txtLeft + dTxtW / 2.0
        let devRows: [(String, String, String, String, Bool)] = [
            ("iphone", "iPhone 16 Pro Max · iOS 18.2", "UUID: 9A4F-88C1-E20B · @minhan", "113.190.42.88 · Hà Nội", false),
            ("iphone", "iPhone 15 Pro · iOS 18.1", "UUID: 4C2D-91FA-B804 · @thaovy", "14.161.22.90 · TP.HCM", false),
            ("iphone", "Samsung S24 Ultra · Android 15", "UUID: 7E8B-330A-9F12 · @quocbao", "27.72.104.19 · Đà Nẵng", false),
            ("ipad", "iPad Pro M4 · iPadOS 18", "UUID: 2B11-77C0-4D9E · @hoangha", "42.118.55.12 · Hải Phòng", false),
            ("exclamationmark.triangle.fill", "iPhone X (Jailbreak ⚠️)", "UUID: DEAD-BEEF-4402 · @bot99", "103.42.88.14 · VPN Blocked", true)
        ]
        for (i, dv) in devRows.enumerated() {
            let dy = 160.0 + Double(i) * 94.0
            pDevs.frame(.richRow, x: midX, y: dy, w: fullW, h: 82, radius: 14, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
            pDevs.frame(.iconBoxSmall, x: iconCX, y: dy, w: 42, h: 42, radius: 12, border: .thin, surface: .sunken)
            pDevs.icon(dv.0, x: iconCX, y: dy, size: 20, tone: dv.4 ? .red : .cyan)
            pDevs.badge(dv.1, x: dTxtCX, y: dy - 20, w: dTxtW, h: 17, style: .leftText, tone: dv.4 ? .red : .neutral)
            pDevs.badge(dv.2, x: dTxtCX, y: dy + 1, w: dTxtW, h: 14, style: .leftText, tone: .cyan)
            pDevs.badge(dv.3, x: dTxtCX, y: dy + 20, w: dTxtW, h: 14, style: .leftText, tone: .muted)
            pDevs.badge(dv.4 ? "Đã Block" : "Block", x: cw - pad - 44, y: dy, w: 72, h: 28, style: dv.4 ? .solidPill : .outlinePill, tone: .red, tap: .toggleState, altText: dv.4 ? "Mở khóa" : "Đã Block", altTone: dv.4 ? .green : .red, toast: "Đã đổi trạng thái chặn HWID: \(dv.1)")
        }
        pDevs.badge("Chặn & Đá Tất Cả Máy Đáng Ngờ", x: midX, y: 662, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "Đã khóa 2 thiết bị Jailbreak/VPN!", toast: "Hệ thống đã thu hồi toàn bộ phiên JWT và đưa 2 UUID máy lạ vào danh sách đen vĩnh viễn.")
        addAdminSharedDock(pDevs, pfx: pfx, active: 3, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 6. KHO 120 CÔNG NGHỆ BẢO MẬT SERVER
        // =====================================================================
        let pSec = PageCraft(id: "\(pfx)_security", name: "Kho 120 Bảo Mật", builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pSec, title: "Kho 120 Bảo Mật Server", rightIcon: "bell.badge.fill", rightPage: "\(pfx)_broadcast")
        let secPanelH = max(460.0, ch - 54.0 - dockH - 12.0)
        pSec.frame(.securityVaultPanel, x: midX, y: 58.0 + secPanelH / 2.0, w: fullW, h: secPanelH, radius: 14)
        addAdminSharedDock(pSec, pfx: pfx, active: 4, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 7. HỘP TIN NHẮN & PHÁT THÔNG BÁO TOÀN SERVER (PLACEHOLDER CHUẨN + CĂN TRÁI THẲNG!)
        // =====================================================================
        let pBroad = PageCraft(id: "\(pfx)_broadcast", name: "Phát Thông Báo", contentHeight: 840, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pBroad, title: "Phát Thông Báo Server")

        let bTargets = ["Toàn Server", "1.284 Online", "Chỉ VIP", "1 UID"]
        for (i, bt) in bTargets.enumerated() {
            pBroad.badge(bt, x: pad + 52.0 + Double(i) * 102.0, y: 80, w: 94, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "\(pfx)_btg", radio: "\(pfx)_btr", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let bTitleId = pBroad.frame(.inputField, id: "\(pfx)_broad_in", x: midX, y: 132, w: fullW, h: 44, radius: 12, placeholder: "Tiêu đề thông báo toàn server...")
        pBroad.frame(.textArea, x: midX, y: 214, w: fullW, h: 94, radius: 12, placeholder: "Nội dung tin nhắn gửi tới toàn bộ app khách...")

        pBroad.badge("Test Bỏ Trống", x: pad + halfW / 2, y: 294, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: bTitleId, toast: "Vui lòng nhập tiêu đề & nội dung thông báo!")
        pBroad.badge("Phát Toàn Server", x: cw - pad - halfW / 2, y: 294, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "\(pfx)_home", altText: "\(brandName) · Thông báo toàn Server 📢", altTone: .green, toast: "Đã gửi thông báo đẩy thành công tới 48.920 tài khoản & 1.284 máy đang Online!")

        pBroad.badge("Hộp tin nhắn từ khách (3 chưa đọc)", x: pad + 132, y: 356, w: 264, h: 19, style: .leftText, tone: .neutral)
        let mTxtW = max(140.0, (cw - pad - 48.0) - txtLeft)
        let mTxtCX = txtLeft + mTxtW / 2.0
        let tickets: [(String, String, String)] = [
            ("@minhan_vip · Nạp tiền", "Admin kiểm tra giúp mình đơn VietQR 500K", "2p"),
            ("@thaovy_pro · Báo lỗi", "Dịch vụ Telegram đang bảo trì bao lâu vậy?", "14p"),
            ("@quocbao88 · Mở máy", "Mình mới đổi iPhone 16, duyệt UUID mới giúp", "1g")
        ]
        for (i, tk) in tickets.enumerated() {
            let ty = 414.0 + Double(i) * 82.0
            pBroad.frame(.richRow, x: midX, y: ty, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
            pBroad.frame(.iconBoxSmall, x: iconCX, y: ty, w: 42, h: 42, radius: 12, border: .thin, surface: .sunken)
            pBroad.icon("envelope.fill", x: iconCX, y: ty, size: 19, tone: i == 0 ? .green : .cyan)
            pBroad.badge(tk.0, x: mTxtCX, y: ty - 12, w: mTxtW, h: 18, style: .leftText, tone: .neutral)
            pBroad.badge(tk.1, x: mTxtCX, y: ty + 12, w: mTxtW, h: 15, style: .leftText, tone: .muted)
            pBroad.badge(tk.2, x: cw - pad - 24, y: ty, w: 32, h: 16, style: .rightText, tone: .accent)
        }
        addAdminSharedDock(pBroad, pfx: pfx, active: dockStyle == .centerFAB5 ? 2 : 0, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 8. LIÊN KẾT SERVER HẠ TẦNG 3 NỀN TẢNG: RENDER · NEON POSTGRESQL · GITHUB!
        // =====================================================================
        let pConn = PageCraft(id: "\(pfx)_connect", name: "Liên Kết Server", contentHeight: 900, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pConn, title: "Liên Kết Server · Cloud", rightIcon: "arrow.clockwise", rightPage: "\(pfx)_connect")

        // Khối Trạng Thái Tổng (ONLINE 3/3 <-> OFFLINE Chưa liên kết!)
        pConn.frame(.heroCard, x: midX, y: 118, w: fullW, h: 108, radius: 16)
        let connBadgeId = pConn.badge("ONLINE · Đã liên kết 3/3", id: "\(pfx)_conn_st", x: pad + 106, y: 90, w: 184, h: 24, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE · Chưa liên kết", altTone: .red, motion: .pulse)
        pConn.badge("Ngắt / Bật", x: cw - pad - 48, y: 90, w: 78, h: 26, style: .outlinePill, tone: .red, tap: .toggleState, targetPiece: connBadgeId, altText: "Kết nối lại", altTone: .green, toast: "Đã chuyển trạng thái liên kết Server!")
        pConn.badge("Render (18ms)  ·  Neon DB (SSL)  ·  GitHub (main)", x: pad + 14 + (fullW - 28) / 2, y: 136, w: fullW - 28, h: 16, style: .leftText, tone: .cyan)

        // MỤC 1: RENDER CLOUD (BACKEND API SERVER)
        pConn.badge("1. RENDER CLOUD · BACKEND API", x: pad + 130, y: 196, w: 260, h: 16, style: .leftText, tone: .muted)
        pConn.frame(.richRow, x: midX, y: 256, w: fullW, h: 88, radius: 14, tap: .openSheet, targetPage: "\(pfx)_sh_render")
        pConn.frame(.iconBoxSmall, x: iconCX, y: 256, w: 44, h: 44, radius: 12, border: .thin, surface: .sunken)
        pConn.icon("server.rack", x: iconCX, y: 256, size: 20, tone: .accent)
        let cTxtW = max(130.0, (cw - pad - 96.0) - txtLeft)
        let cTxtCX = txtLeft + cTxtW / 2.0
        pConn.badge("Render Backend API", x: cTxtCX, y: 234, w: cTxtW, h: 18, style: .leftText, tone: .neutral)
        pConn.badge("admin-core-4c2v.onrender.com", x: cTxtCX, y: 256, w: cTxtW, h: 14, style: .leftText, tone: .cyan)
        pConn.badge("srv-c98x · Deploy Hook · API Key", x: cTxtCX, y: 276, w: cTxtW, h: 14, style: .leftText, tone: .muted)
        pConn.badge("ONLINE", x: cw - pad - 48, y: 244, w: 74, h: 22, style: .softPill, tone: .green, tap: .toggleState, altText: "OFFLINE", altTone: .red)
        pConn.badge("Cấu hình >", x: cw - pad - 48, y: 272, w: 74, h: 15, style: .plainText, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_render")

        // MỤC 2: NEON POSTGRESQL (DATABASE SERVER)
        pConn.badge("2. NEON POSTGRESQL · DATABASE", x: pad + 130, y: 322, w: 260, h: 16, style: .leftText, tone: .muted)
        pConn.frame(.richRow, x: midX, y: 382, w: fullW, h: 88, radius: 14, tap: .openSheet, targetPage: "\(pfx)_sh_neon")
        pConn.frame(.iconBoxSmall, x: iconCX, y: 382, w: 44, h: 44, radius: 12, border: .thin, surface: .sunken)
        pConn.icon("cylinder.split.1x2.fill", x: iconCX, y: 382, size: 20, tone: .green)
        pConn.badge("Neon PostgreSQL 16", x: cTxtCX, y: 360, w: cTxtW, h: 18, style: .leftText, tone: .neutral)
        pConn.badge("ep-cool-sg.aws.neon.tech/neondb", x: cTxtCX, y: 382, w: cTxtW, h: 14, style: .leftText, tone: .green)
        pConn.badge("Branch: main · SSL · Pool 18/50", x: cTxtCX, y: 402, w: cTxtW, h: 14, style: .leftText, tone: .muted)
        pConn.badge("SSL OK", x: cw - pad - 48, y: 370, w: 74, h: 22, style: .softPill, tone: .green, tap: .toggleState, altText: "Chưa LK", altTone: .red)
        pConn.badge("Cấu hình >", x: cw - pad - 48, y: 398, w: 74, h: 15, style: .plainText, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_neon")

        // MỤC 3: GITHUB REPOSITORY & ACTIONS (CI/CD)
        pConn.badge("3. GITHUB REPO & ACTIONS · CI/CD", x: pad + 135, y: 448, w: 270, h: 16, style: .leftText, tone: .muted)
        pConn.frame(.richRow, x: midX, y: 508, w: fullW, h: 88, radius: 14, tap: .openSheet, targetPage: "\(pfx)_sh_github")
        pConn.frame(.iconBoxSmall, x: iconCX, y: 508, w: 44, h: 44, radius: 12, border: .thin, surface: .sunken)
        pConn.icon("arrow.triangle.branch", x: iconCX, y: 508, size: 20, tone: .purple)
        pConn.badge("GitHub Repo & Actions", x: cTxtCX, y: 486, w: cTxtW, h: 18, style: .leftText, tone: .neutral)
        pConn.badge("besttollstudio-max/admin-core", x: cTxtCX, y: 508, w: cTxtW, h: 14, style: .leftText, tone: .cyan)
        pConn.badge("Branch: main · Token ghp_••••", x: cTxtCX, y: 528, w: cTxtW, h: 14, style: .leftText, tone: .muted)
        pConn.badge("Synced", x: cw - pad - 48, y: 496, w: 74, h: 22, style: .softPill, tone: .cyan, tap: .toggleState, altText: "Chưa LK", altTone: .red)
        pConn.badge("Cấu hình >", x: cw - pad - 48, y: 524, w: 74, h: 15, style: .plainText, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_github")

        // Nút Test Đồng Bộ Cả 3 Nền Tảng + Công Tắc Bảo Trì Toàn Server
        pConn.badge("Test Kết Nối Cả 3 (Render · Neon · GitHub)", x: midX, y: 594, w: fullW, h: 44, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang kiểm tra Render · Neon · GitHub...", toast: "✓ Render 18ms · ✓ Neon SSL · ✓ GitHub Token OK!")

        pConn.frame(.singleRow, x: midX, y: 666, w: fullW, h: 56, radius: 14)
        pConn.icon("wrench.and.screwdriver.fill", x: pad + 26, y: 666, size: 20, tone: .amber)
        pConn.badge("Bật Bảo Trì Toàn Server", x: pad + 52 + 100, y: 666, w: 200, h: 18, style: .leftText, tone: .neutral)
        pConn.frame(.switchToggle, x: cw - pad - 36, y: 666, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState, toast: "Đã đổi trạng thái Bảo trì toàn Server!")
        addAdminSharedDock(pConn, pfx: pfx, active: 0, style: dockStyle, cw: cw, ch: ch)

        // =====================================================================
        // 6 BẢNG TRƯỢT TƯƠNG TÁC (NẠP TIỀN · THÊM DV · BLOCK MÁY · RENDER · NEON · GITHUB!)
        // =====================================================================
        let shTopup = PageCraft(id: "\(pfx)_sh_topup", name: "Nạp Tiền Tài Khoản", kind: .sheet, sheetHeight: 330)
        shTopup.badge("Nạp tiền cho @minhan_vip", x: pad + 110, y: 32, w: 220, h: 20, style: .leftText, tone: .neutral)
        shTopup.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let topAmtId = shTopup.badge("+500.000đ", id: "\(pfx)_topup_val", x: midX, y: 82, w: 180, h: 32, style: .plainText, tone: .green)
        let topP4 = (fullW - 18) / 4.0
        let amts = [("+100K", "+100.000đ"), ("+500K", "+500.000đ"), ("+1TR", "+1.000.000đ"), ("+5TR", "+5.000.000đ")]
        for (i, a) in amts.enumerated() {
            let ax = pad + Double(i) * (topP4 + 6) + topP4 / 2.0
            shTopup.badge(a.0, x: ax, y: 132, w: topP4, h: 30, style: i == 1 ? .solidPill : .outlinePill, tone: .green, targetPiece: topAmtId, radio: "\(pfx)_top_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: a.1)
        }
        shTopup.frame(.inputField, x: midX, y: 186, w: fullW, h: 42, radius: 12, placeholder: "Ghi chú nạp (vd: Nạp VietQR #8821)...")
        shTopup.badge("Cộng Số Dư Ngay", x: midX, y: 258, w: fullW, h: 46, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "\(pfx)_user_detail", targetPiece: uBalId, altText: "Đang cộng tiền vào ví #48920...", toast: "Đã cộng tiền vào tài khoản @minhan_vip ✓", syncText: "13.350.000đ")

        let shAddSvc = PageCraft(id: "\(pfx)_sh_add_svc", name: "Thêm Dịch Vụ Mới", kind: .sheet, sheetHeight: 330)
        shAddSvc.badge("Thêm Dịch Vụ Cho App Khách", x: pad + 120, y: 32, w: 240, h: 20, style: .leftText, tone: .neutral)
        shAddSvc.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let svcInId = shAddSvc.frame(.inputField, id: "\(pfx)_addsvc_in", x: midX, y: 92, w: fullW, h: 42, radius: 12, placeholder: "Tên dịch vụ mới (vd: Buff Tim TikTok)...")
        shAddSvc.frame(.inputField, x: midX, y: 148, w: fullW, h: 42, radius: 12, placeholder: "Đơn giá / 1 lượt (vd: 25đ)...")
        shAddSvc.badge("Test Trống", x: pad + halfW / 2, y: 236, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: svcInId, toast: "Nhập tên dịch vụ trước khi thêm!")
        shAddSvc.badge("Lưu & Đẩy App Khách", x: cw - pad - halfW / 2, y: 236, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "\(pfx)_services", altText: "Đang đồng bộ lên App Khách...", toast: "Đã thêm dịch vụ mới lên toàn hệ thống ✓")

        let shBlkDev = PageCraft(id: "\(pfx)_sh_block_dev", name: "Khóa / Block Thiết Bị", kind: .sheet, sheetHeight: 310)
        shBlkDev.badge("Kiểm Soát Thiết Bị HWID", x: pad + 110, y: 32, w: 220, h: 20, style: .leftText, tone: .red)
        shBlkDev.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shBlkDev.badge("iPhone 16 Pro Max · UUID 9A4F-88C1-E20B", x: midX, y: 82, w: fullW, h: 26, style: .softPill, tone: .cyan)
        shBlkDev.badge("Khóa Tạm Thiết Bị 24 Giờ", x: midX, y: 138, w: fullW, h: 42, style: .outlinePill, tone: .amber, tap: .goBack, toast: "Đã tạm khóa thiết bị 24 giờ ✓")
        shBlkDev.badge("Block Vĩnh Viễn UUID (HWID Ban)", x: midX, y: 194, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "\(pfx)_devices", altText: "Đang chặn HWID trên tường lửa...", toast: "Đã Block vĩnh viễn UUID máy trên toàn Server ✓")
        shBlkDev.badge("Gỡ Block / Cho Phép Đăng Nhập", x: midX, y: 250, w: fullW, h: 38, style: .softPill, tone: .green, tap: .goBack, toast: "Đã gỡ chặn thiết bị ✓")

        // SHEET 4: CẤU HÌNH LIÊN KẾT RENDER CLOUD
        let shRender = PageCraft(id: "\(pfx)_sh_render", name: "Cấu Hình Render", kind: .sheet, sheetHeight: 370)
        shRender.badge("Liên Kết Render Cloud", x: pad + 110, y: 32, w: 220, h: 20, style: .leftText, tone: .accent)
        shRender.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let rndUrlId = shRender.frame(.inputField, id: "\(pfx)_rnd_url", x: midX, y: 88, w: fullW, h: 42, radius: 12, placeholder: "https://admin-core-4c2v.onrender.com")
        shRender.frame(.inputField, x: midX, y: 142, w: fullW, h: 42, radius: 12, placeholder: "Render Service ID (srv-c98x...)")
        shRender.frame(.inputField, x: midX, y: 196, w: fullW, h: 42, radius: 12, placeholder: "Render API Key (rnd_••••••••)")
        shRender.badge("Test URL Sai", x: pad + halfW / 2, y: 262, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: rndUrlId, toast: "URL Render không hợp lệ hoặc Service đang Sleep!")
        shRender.badge("Lưu & Liên Kết", x: cw - pad - halfW / 2, y: 262, w: halfW, h: 40, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang xác thực Render API...", toast: "Đã liên kết Render Cloud (Ping 18ms) ✓")
        shRender.badge("Trigger Redeploy Render Ngay", x: midX, y: 318, w: fullW, h: 40, style: .softPill, tone: .accent, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang gọi Deploy Hook Render...", toast: "Render đang build bản mới nhất ✓")

        // SHEET 5: CẤU HÌNH LIÊN KẾT NEON POSTGRESQL
        let shNeon = PageCraft(id: "\(pfx)_sh_neon", name: "Cấu Hình Neon DB", kind: .sheet, sheetHeight: 360)
        shNeon.badge("Liên Kết Neon PostgreSQL", x: pad + 120, y: 32, w: 240, h: 20, style: .leftText, tone: .green)
        shNeon.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let neonUrlId = shNeon.frame(.inputField, id: "\(pfx)_neon_url", x: midX, y: 88, w: fullW, h: 42, radius: 12, placeholder: "postgres://neondb_owner:••@neon.tech/neondb")
        shNeon.frame(.inputField, x: midX, y: 142, w: fullW, h: 42, radius: 12, placeholder: "Branch: main  ·  Region: Singapore (SG)")
        shNeon.frame(.singleRow, x: midX, y: 198, w: fullW, h: 46, radius: 12)
        shNeon.badge("Bắt buộc SSL Mode (require)", x: pad + 14 + 100, y: 198, w: 200, h: 17, style: .leftText, tone: .neutral)
        shNeon.frame(.switchToggle, x: cw - pad - 36, y: 198, w: 46, h: 24, accent: true, toggled: true, tap: .toggleState)
        shNeon.badge("Test Lỗi SQL", x: pad + halfW / 2, y: 262, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: neonUrlId, toast: "Connection String Neon sai mật khẩu hoặc thiếu sslmode!")
        shNeon.badge("Kết Nối Neon DB", x: cw - pad - halfW / 2, y: 262, w: halfW, h: 40, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang chạy SELECT 1 trên Neon...", toast: "Neon PostgreSQL 16 SSL Connected (11ms) ✓")
        shNeon.badge("Tạo Snapshot Backup Ngay", x: midX, y: 314, w: fullW, h: 38, style: .softPill, tone: .cyan, tap: .goBack, toast: "Đã tạo điểm khôi phục PITR trên Neon ✓")

        // SHEET 6: CẤU HÌNH LIÊN KẾT GITHUB REPO & ACTIONS
        let shGithub = PageCraft(id: "\(pfx)_sh_github", name: "Cấu Hình GitHub", kind: .sheet, sheetHeight: 370)
        shGithub.badge("Liên Kết GitHub Repo & Token", x: pad + 125, y: 32, w: 250, h: 20, style: .leftText, tone: .purple)
        shGithub.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let ghRepoId = shGithub.frame(.inputField, id: "\(pfx)_gh_repo", x: midX, y: 88, w: fullW, h: 42, radius: 12, placeholder: "besttollstudio-max/admin-core")
        shGithub.frame(.inputField, x: midX, y: 142, w: fullW, h: 42, radius: 12, placeholder: "Branch: main  ·  Workflow: build-ipa.yml")
        shGithub.frame(.inputField, x: midX, y: 196, w: fullW, h: 42, radius: 12, placeholder: "Personal Access Token (ghp_••••••••)")
        shGithub.badge("Test Token Sai", x: pad + halfW / 2, y: 262, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: ghRepoId, toast: "GitHub Token thiếu quyền repo/workflow hoặc hết hạn!")
        shGithub.badge("Lưu & Xác Thực", x: cw - pad - halfW / 2, y: 262, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang kiểm tra GitHub API v3...", toast: "Đã liên kết GitHub Repo & Token OK ✓")
        shGithub.badge("Kích Hoạt GitHub Actions Ngay", x: midX, y: 318, w: fullW, h: 40, style: .softPill, tone: .purple, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang gửi workflow_dispatch...", toast: "GitHub Actions đang chạy build trên main ✓")

        return [
            pUsers.build(), pUDet.build(), pSvcs.build(), pDevs.build(),
            pSec.build(), pBroad.build(), pConn.build(),
            shTopup.build(), shAddSvc.build(), shBlkDev.build(),
            shRender.build(), shNeon.build(), shGithub.build()
        ]
    }
}
