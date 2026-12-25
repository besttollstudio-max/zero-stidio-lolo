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

        case .minimal4:
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("server.rack", "Tổng quan", "\(pfx)_home"),
                ("person.2.fill", "Tài khoản", "\(pfx)_users"),
                ("iphone", "Thiết bị", "\(pfx)_devices"),
                ("lock.shield.fill", "120 Bảo mật", "\(pfx)_security")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }

        case .standard5, .ideBar5:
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

        func addSubTop(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 204, h: 22, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let isSh = rightPage.contains("_sh_")
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .accent, tap: rightPage.isEmpty ? .none : (isSh ? .openSheet : .navigatePage), targetPage: rightPage, pin: .top)
            }
        }

        // 2. QUẢN LÝ TÀI KHOẢN KHÁCH
        let pUsers = PageCraft(id: "\(pfx)_users", name: "Tài Khoản Khách", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        pUsers.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pUsers.badge("Tài khoản (48.920)", x: pad + 88, y: 22, w: 172, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pUsers.badge("1.284 Online", x: cw - pad - 58, y: 22, w: 104, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pUsers.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm TK, Email, SĐT, UID, UUID máy...")

        let uFilters = ["Tất cả", "Đang Online", "VIP Pro", "Đã khóa"]
        for (i, uf) in uFilters.enumerated() {
            pUsers.badge(uf, x: pad + 48.0 + Double(i) * 96.0, y: 114, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "\(pfx)_uf", radio: "\(pfx)_ufr", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let custRows: [(String, String, String, String, StudioSemanticTone)] = [
            ("@minhan_vip · #48920", "iPhone 16 Pro Max · 12.85M", "Online", "UUID 9A4F", .green),
            ("@thaovy_pro · #48919", "iPhone 15 Pro · 4.62M", "Online", "UUID 4C2D", .cyan),
            ("@quocbao88 · #48918", "Samsung S24 Ultra · 890K", "VIP 2", "UUID 7E8B", .amber),
            ("@bot_spam99 · #48917", "iPhone X Jailbreak · 0đ", "Đã khóa", "BLOCKED", .red),
            ("@hoangha_vn · #48916", "iPad Pro M4 · 2.15M", "Online", "UUID 2B11", .green)
        ]
        for (i, cr) in custRows.enumerated() {
            let cy = 180.0 + Double(i) * 86.0
            pUsers.frame(.richRow, x: midX, y: cy, w: fullW, h: 76, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
            pUsers.frame(i < 2 ? .avatarStory : .avatarSmall, x: pad + 28, y: cy, w: 42, h: 42)
            pUsers.badge(cr.0, x: pad + 148, y: cy - 16, w: 184, h: 18, style: .plainText, tone: .neutral)
            pUsers.badge(cr.1, x: pad + 154, y: cy + 5, w: 196, h: 15, style: .plainText, tone: .muted)
            pUsers.badge(cr.3, x: pad + 92, y: cy + 24, w: 74, h: 14, style: .plainText, tone: cr.4)
            pUsers.badge(cr.2, x: cw - pad - 42, y: cy - 8, w: 68, h: 22, style: .softPill, tone: cr.4)
            pUsers.badge("Chi tiết >", x: cw - pad - 42, y: cy + 18, w: 68, h: 14, style: .plainText, tone: .accent)
        }
        pUsers.badge("Phát Thông Báo Tới Khách", x: midX, y: 632, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        addAdminSharedDock(pUsers, pfx: pfx, active: 1, style: dockStyle, cw: cw, ch: ch)

        // 3. CHI TIẾT 1 TÀI KHOẢN KHÁCH
        let pUDet = PageCraft(id: "\(pfx)_user_detail", name: "Chi Tiết Tài Khoản", contentHeight: 920, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pUDet, title: "Hồ Sơ Khách #48920", rightIcon: "wallet.pass.fill", rightPage: "\(pfx)_sh_topup")

        pUDet.frame(.heroCard, x: midX, y: 144, w: fullW, h: 158, radius: 16)
        pUDet.frame(.avatarStory, x: pad + 34, y: 108, w: 50, h: 50)
        pUDet.badge("@minhan_vip", x: pad + 124, y: 94, w: 126, h: 20, style: .plainText, tone: .neutral)
        pUDet.badge("UID #48920 · VIP Pro", x: pad + 144, y: 118, w: 166, h: 15, style: .plainText, tone: .amber)
        pUDet.badge("Online", x: cw - pad - 42, y: 96, w: 66, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pUDet.frame(.dividerLine, x: midX, y: 146, w: fullW - 24, h: 4)
        pUDet.badge("Số dư hiện tại", x: pad + 62, y: 168, w: 112, h: 15, style: .plainText, tone: .muted)
        let uBalId = pUDet.badge("12.850.000đ", id: "\(pfx)_udet_bal", x: pad + 82, y: 196, w: 154, h: 26, style: .plainText, tone: .green)
        pUDet.badge("+ Nạp Tiền", x: cw - pad - 56, y: 190, w: 96, h: 34, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "\(pfx)_sh_topup")

        pUDet.badge("Thông tin đăng ký tài khoản", x: pad + 102, y: 248, w: 200, h: 18, style: .plainText, tone: .muted)
        pUDet.frame(.tallContainer, x: midX, y: 376, w: fullW, h: 224, radius: 16)

        pUDet.badge("Tài khoản", x: pad + 54, y: 292, w: 88, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("@minhan_vip", x: cw - pad - 76, y: 292, w: 132, h: 18, style: .plainText, tone: .neutral)
        pUDet.frame(.dividerLine, x: midX, y: 318, w: fullW - 24, h: 4)

        pUDet.badge("Mật khẩu", x: pad + 52, y: 346, w: 84, h: 17, style: .plainText, tone: .muted)
        let uPassId = pUDet.badge("••••••••••", id: "\(pfx)_udet_pw", x: cw - pad - 102, y: 346, w: 126, h: 18, style: .plainText, tone: .amber, tap: .toggleState, altText: "An@2026#Pro", altTone: .green)
        pUDet.icon("eye.fill", x: cw - pad - 24, y: 346, size: 18, tone: .accent, tap: .toggleState, targetPiece: uPassId, altSymbol: "eye.slash.fill", altTone: .muted)
        pUDet.frame(.dividerLine, x: midX, y: 372, w: fullW - 24, h: 4)

        pUDet.badge("Email", x: pad + 40, y: 400, w: 60, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("minh.an@gmail.com", x: cw - pad - 88, y: 400, w: 162, h: 18, style: .plainText, tone: .cyan)
        pUDet.frame(.dividerLine, x: midX, y: 426, w: fullW - 24, h: 4)

        pUDet.badge("Số điện thoại", x: pad + 62, y: 454, w: 104, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("0988 686 999", x: cw - pad - 74, y: 454, w: 128, h: 18, style: .plainText, tone: .neutral)

        pUDet.badge("Thiết bị & Mã máy thật (HWID)", x: pad + 114, y: 514, w: 222, h: 18, style: .plainText, tone: .muted)
        pUDet.frame(.tallContainer, x: midX, y: 616, w: fullW, h: 172, radius: 16)

        pUDet.badge("Tên thiết bị", x: pad + 56, y: 558, w: 94, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("iPhone 16 Pro Max", x: cw - pad - 82, y: 558, w: 152, h: 18, style: .plainText, tone: .neutral)
        pUDet.frame(.dividerLine, x: midX, y: 584, w: fullW - 24, h: 4)

        pUDet.badge("UUID máy", x: pad + 52, y: 612, w: 84, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("9A4F-88C1-E20B-7741", x: cw - pad - 96, y: 612, w: 176, h: 16, style: .plainText, tone: .cyan, tap: .showToast, toast: "Đã sao chép UUID máy thật ✓")
        pUDet.frame(.dividerLine, x: midX, y: 638, w: fullW - 24, h: 4)

        pUDet.badge("IP & Hệ ĐH", x: pad + 54, y: 668, w: 90, h: 17, style: .plainText, tone: .muted)
        pUDet.badge("113.190.42.88 · iOS 18.2", x: cw - pad - 96, y: 668, w: 176, h: 16, style: .plainText, tone: .green)

        pUDet.badge("Nạp Tiền TK", x: pad + halfW / 2, y: 744, w: halfW, h: 42, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "\(pfx)_sh_topup")
        pUDet.badge("Nhắn Tin Riêng", x: cw - pad - halfW / 2, y: 744, w: halfW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "\(pfx)_broadcast")
        pUDet.badge("Khóa Tài Khoản", x: pad + halfW / 2, y: 798, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .toggleState, altText: "Đã Khóa TK 🔒", altTone: .red, toast: "Đã đổi trạng thái khóa tài khoản #48920")
        pUDet.badge("Block UUID Máy", x: cw - pad - halfW / 2, y: 798, w: halfW, h: 42, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
        addAdminSharedDock(pUDet, pfx: pfx, active: 1, style: dockStyle, cw: cw, ch: ch)

        // 4. DANH SÁCH DỊCH VỤ APP KHÁCH
        let pSvcs = PageCraft(id: "\(pfx)_services", name: "Dịch Vụ App", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pSvcs, title: "Dịch Vụ App (64)", rightIcon: "plus.circle.fill", rightPage: "\(pfx)_sh_add_svc")
        pSvcs.frame(.segmentedBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Hoạt động (60)|Bảo trì (4)|Tất cả")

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
            pSvcs.icon("bolt.fill", x: pad + 24, y: sy, size: 19, tone: sv.3)
            pSvcs.badge(sv.0, x: pad + 148, y: sy - 12, w: 196, h: 18, style: .plainText, tone: .neutral)
            pSvcs.badge(sv.1, x: pad + 146, y: sy + 12, w: 192, h: 15, style: .plainText, tone: sv.2 ? .green : .amber)
            pSvcs.frame(.switchToggle, x: cw - pad - 36, y: sy, w: 48, h: 26, accent: sv.2, toggled: sv.2, tap: .toggleState, toast: "Đã bật/tắt bảo trì: \(sv.0)")
        }
        pSvcs.badge("+ Thêm Dịch Vụ Cho App Khách", x: midX, y: 678, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "\(pfx)_sh_add_svc")
        addAdminSharedDock(pSvcs, pfx: pfx, active: dockStyle == .standard5 || dockStyle == .ideBar5 ? 2 : 0, style: dockStyle, cw: cw, ch: ch)

        // 5. THIẾT BỊ ĐÃ ĐĂNG NHẬP SERVER
        let pDevs = PageCraft(id: "\(pfx)_devices", name: "Thiết Bị Login", contentHeight: 880, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pDevs, title: "Thiết Bị Đăng Nhập (14)", rightIcon: "lock.shield.fill", rightPage: "\(pfx)_security")
        pDevs.frame(.segmentedBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Tất cả (14)|Online (9)|Đã Block (2)")

        let devRows: [(String, String, String, String, Bool)] = [
            ("iphone", "iPhone 16 Pro Max · iOS 18.2", "UUID: 9A4F-88C1-E20B-7741 · @minhan", "113.190.42.88 · Hà Nội", false),
            ("iphone", "iPhone 15 Pro · iOS 18.1", "UUID: 4C2D-91FA-B804-112E · @thaovy", "14.161.22.90 · TP.HCM", false),
            ("iphone", "Samsung S24 Ultra · Android 15", "UUID: 7E8B-330A-9F12-664C · @quocbao", "27.72.104.19 · Đà Nẵng", false),
            ("ipad", "iPad Pro M4 · iPadOS 18", "UUID: 2B11-77C0-4D9E-883A · @hoangha", "42.118.55.12 · Hải Phòng", false),
            ("exclamationmark.triangle.fill", "iPhone X (Jailbreak ⚠️)", "UUID: DEAD-BEEF-4402-991X · @bot99", "103.42.88.14 · VPN Blocked", true)
        ]
        for (i, dv) in devRows.enumerated() {
            let dy = 160.0 + Double(i) * 96.0
            pDevs.frame(.richRow, x: midX, y: dy, w: fullW, h: 84, radius: 14, tap: .openSheet, targetPage: "\(pfx)_sh_block_dev")
            pDevs.icon(dv.0, x: pad + 24, y: dy, size: 22, tone: dv.4 ? .red : .cyan)
            pDevs.badge(dv.1, x: pad + 148, y: dy - 22, w: 196, h: 17, style: .plainText, tone: dv.4 ? .red : .neutral)
            pDevs.badge(dv.2, x: pad + 158, y: dy, w: 214, h: 14, style: .plainText, tone: .cyan)
            pDevs.badge(dv.3, x: pad + 132, y: dy + 22, w: 168, h: 14, style: .plainText, tone: .muted)
            pDevs.badge(dv.4 ? "Đã Block" : "Block", x: cw - pad - 42, y: dy, w: 68, h: 28, style: dv.4 ? .solidPill : .outlinePill, tone: .red, tap: .toggleState, altText: dv.4 ? "Mở khóa" : "Đã Block", altTone: dv.4 ? .green : .red, toast: "Đã đổi trạng thái chặn HWID: \(dv.1)")
        }
        pDevs.badge("Chặn & Đá Tất Cả Máy Đáng Ngờ", x: midX, y: 668, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "Đã khóa 2 thiết bị Jailbreak/VPN!", toast: "Hệ thống đã thu hồi toàn bộ phiên JWT và đưa 2 UUID máy lạ vào danh sách đen vĩnh viễn.")
        addAdminSharedDock(pDevs, pfx: pfx, active: dockStyle == .minimal4 ? 2 : 3, style: dockStyle, cw: cw, ch: ch)

        // 6. KHO 120 CÔNG NGHỆ BẢO MẬT SERVER
        let pSec = PageCraft(id: "\(pfx)_security", name: "Kho 120 Bảo Mật", builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pSec, title: "Kho 120 Bảo Mật Server", rightIcon: "bell.badge.fill", rightPage: "\(pfx)_broadcast")
        let secPanelH = max(460.0, ch - 54.0 - dockH - 12.0)
        pSec.frame(.securityVaultPanel, x: midX, y: 58.0 + secPanelH / 2.0, w: fullW, h: secPanelH, radius: 14)
        addAdminSharedDock(pSec, pfx: pfx, active: dockStyle == .minimal4 ? 3 : 4, style: dockStyle, cw: cw, ch: ch)

        // 7. HỘP TIN NHẮN & PHÁT THÔNG BÁO TOÀN SERVER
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

        pBroad.badge("Hộp tin nhắn từ khách (3 chưa đọc)", x: pad + 126, y: 356, w: 248, h: 19, style: .plainText, tone: .neutral)
        let tickets: [(String, String, String)] = [
            ("@minhan_vip · Nạp tiền", "Admin kiểm tra giúp mình đơn VietQR 500K", "2p"),
            ("@thaovy_pro · Báo lỗi", "Dịch vụ Telegram đang bảo trì bao lâu vậy?", "14p"),
            ("@quocbao88 · Mở máy", "Mình mới đổi iPhone 16, duyệt UUID mới giúp", "1g")
        ]
        for (i, tk) in tickets.enumerated() {
            let ty = 414.0 + Double(i) * 82.0
            pBroad.frame(.richRow, x: midX, y: ty, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "\(pfx)_user_detail")
            pBroad.icon("envelope.fill", x: pad + 24, y: ty, size: 19, tone: i == 0 ? .green : .cyan)
            pBroad.badge(tk.0, x: pad + 140, y: ty - 12, w: 184, h: 18, style: .plainText, tone: .neutral)
            pBroad.badge(tk.1, x: pad + 162, y: ty + 12, w: 224, h: 15, style: .plainText, tone: .muted)
            pBroad.badge(tk.2, x: cw - pad - 24, y: ty, w: 34, h: 16, style: .plainText, tone: .accent)
        }
        addAdminSharedDock(pBroad, pfx: pfx, active: dockStyle == .centerFAB5 ? 2 : 0, style: dockStyle, cw: cw, ch: ch)

        // 8. KẾT NỐI SERVER
        let pConn = PageCraft(id: "\(pfx)_connect", name: "Kết Nối Server", contentHeight: 800, builtHeight: ch, topBleed: true, bottomBleed: true)
        addSubTop(pConn, title: "Kết Nối & Liên Kết Server")

        pConn.frame(.heroCard, x: midX, y: 126, w: fullW, h: 122, radius: 16)
        let connBadgeId = pConn.badge("ONLINE · Đã liên kết (18ms)", id: "\(pfx)_conn_st", x: pad + 114, y: 92, w: 204, h: 24, style: .dotPill, tone: .green, tap: .toggleState, altText: "OFFLINE · Chưa liên kết", altTone: .red, motion: .pulse)
        pConn.badge("Ngắt / Bật", x: cw - pad - 48, y: 92, w: 80, h: 26, style: .outlinePill, tone: .red, tap: .toggleState, targetPiece: connBadgeId, altText: "Kết nối lại", altTone: .green, toast: "Đã chuyển trạng thái liên kết Server!")
        pConn.badge("Host: admin-core-4c2v.onrender.com", x: pad + 148, y: 130, w: fullW - 36, h: 17, style: .plainText, tone: .cyan)
        pConn.badge("Database: Neon PostgreSQL 16 SSL · Singapore", x: pad + 158, y: 156, w: fullW - 36, h: 15, style: .plainText, tone: .muted)

        pConn.badge("Địa chỉ Server API (URL)", x: pad + 92, y: 212, w: 176, h: 17, style: .plainText, tone: .muted)
        let urlInId = pConn.frame(.inputField, id: "\(pfx)_url_in", x: midX, y: 252, w: fullW, h: 44, radius: 12, placeholder: "https://admin-core-4c2v.onrender.com")

        pConn.badge("Khóa Admin API Key (Bí mật)", x: pad + 104, y: 298, w: 200, h: 17, style: .plainText, tone: .muted)
        pConn.frame(.inputField, x: midX, y: 338, w: fullW, h: 44, radius: 12, placeholder: "zk_live_••••••••••••••••8f2a")

        pConn.badge("Test Ping (18ms)", x: pad + halfW / 2, y: 406, w: halfW, h: 42, style: .outlinePill, tone: .cyan, tap: .showLoadingThen, targetPage: "\(pfx)_connect", altText: "Đang đo Ping tới Server...", toast: "Ping 18ms · 200 OK · TLS 1.3 ✓")
        pConn.badge("Liên Kết Server", x: cw - pad - halfW / 2, y: 406, w: halfW, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "\(pfx)_home", altText: "Đang xác thực Admin Key...", toast: "Đã liên kết Server thành công (ONLINE 18ms) ✓")

        pConn.badge("Test Lỗi URL Sai", x: midX, y: 464, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: urlInId, toast: "Không thể kết nối: URL Server sai hoặc chưa mở cổng!")

        pConn.frame(.singleRow, x: midX, y: 534, w: fullW, h: 56, radius: 14)
        pConn.icon("wrench.and.screwdriver.fill", x: pad + 24, y: 534, size: 20, tone: .amber)
        pConn.badge("Bật Bảo Trì Toàn Server", x: pad + 132, y: 534, w: 178, h: 18, style: .plainText, tone: .neutral)
        pConn.frame(.switchToggle, x: cw - pad - 36, y: 534, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState, toast: "Đã đổi trạng thái Bảo trì toàn Server!")
        addAdminSharedDock(pConn, pfx: pfx, active: 0, style: dockStyle, cw: cw, ch: ch)

        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        let shTopup = PageCraft(id: "\(pfx)_sh_topup", name: "Nạp Tiền Tài Khoản", kind: .sheet, sheetHeight: 330)
        shTopup.badge("Nạp tiền cho @minhan_vip", x: pad + 106, y: 32, w: 200, h: 20, style: .plainText, tone: .neutral)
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
        shAddSvc.badge("Thêm Dịch Vụ Cho App Khách", x: pad + 118, y: 32, w: 224, h: 20, style: .plainText, tone: .neutral)
        shAddSvc.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let svcInId = shAddSvc.frame(.inputField, id: "\(pfx)_addsvc_in", x: midX, y: 92, w: fullW, h: 42, radius: 12, placeholder: "Tên dịch vụ mới (vd: Buff Tim TikTok)...")
        shAddSvc.frame(.inputField, x: midX, y: 148, w: fullW, h: 42, radius: 12, placeholder: "Đơn giá / 1 lượt (vd: 25đ)...")
        shAddSvc.badge("Test Trống", x: pad + halfW / 2, y: 236, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: svcInId, toast: "Nhập tên dịch vụ trước khi thêm!")
        shAddSvc.badge("Lưu & Đẩy App Khách", x: cw - pad - halfW / 2, y: 236, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "\(pfx)_services", altText: "Đang đồng bộ lên App Khách...", toast: "Đã thêm dịch vụ mới lên toàn hệ thống ✓")

        let shBlkDev = PageCraft(id: "\(pfx)_sh_block_dev", name: "Khóa / Block Thiết Bị", kind: .sheet, sheetHeight: 310)
        shBlkDev.badge("Kiểm Soát Thiết Bị HWID", x: pad + 104, y: 32, w: 196, h: 20, style: .plainText, tone: .red)
        shBlkDev.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shBlkDev.badge("iPhone 16 Pro Max · UUID 9A4F-88C1-E20B", x: midX, y: 82, w: fullW, h: 26, style: .softPill, tone: .cyan)
        shBlkDev.badge("Khóa Tạm Thiết Bị 24 Giờ", x: midX, y: 138, w: fullW, h: 42, style: .outlinePill, tone: .amber, tap: .goBack, toast: "Đã tạm khóa thiết bị 24 giờ ✓")
        shBlkDev.badge("Block Vĩnh Viễn UUID (HWID Ban)", x: midX, y: 194, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "\(pfx)_devices", altText: "Đang chặn HWID trên tường lửa...", toast: "Đã Block vĩnh viễn UUID máy trên toàn Server ✓")
        shBlkDev.badge("Gỡ Block / Cho Phép Đăng Nhập", x: midX, y: 250, w: fullW, h: 38, style: .softPill, tone: .green, tap: .goBack, toast: "Đã gỡ chặn thiết bị ✓")

        return [
            pUsers.build(), pUDet.build(), pSvcs.build(), pDevs.build(),
            pSec.build(), pBroad.build(), pConn.build(),
            shTopup.build(), shAddSvc.build(), shBlkDev.build()
        ]
    }
}
