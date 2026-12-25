import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // ZERO ADMIN v5.4 — 1-1 FULL VIEW · TÁCH RỜI 100% KHUNG VIỀN NGOÀI & KHUNG TRONG!
    // ĐỦ 10 MÀN HÌNH + 3 BẢNG TRƯỢT (LOGO MA TRẬN · STATUS · MENU 9 MỤC · 7 BOT · HOT PATCH · 120 BẢO MẬT)
    // =========================================================================
    static func buildZeroAdminV54App(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 13.0
        let outerW = cw - pad * 2               // Khung viền ngoài (bo 22pt chuẩn ZERO ADMIN v5.4)
        let innerPad = pad + 13.0               // Lề trong của các thẻ con
        let innerW = cw - innerPad * 2          // Chiều rộng các thẻ con bên trong
        let midX = cw / 2.0
        let halfInner = (innerW - 8.0) / 2.0

        func addInnerCardHeader(_ p: PageCraft, title: String, icon: String, iconTone: StudioSemanticTone, cardTopY: Double, rightText: String = "", rightPage: String = "") {
            let hy = cardTopY + 22.0
            p.icon(icon, x: innerPad + 20, y: hy, size: 15, tone: iconTone)
            p.badge(title, x: innerPad + 34 + 92, y: hy, w: 184, h: 19, style: .leftText, tone: .onColor)
            if !rightText.isEmpty {
                let isSh = rightPage.contains("_sh_")
                p.badge(rightText, x: cw - innerPad - 92, y: hy, w: 58, h: 24, style: .softPill, tone: .green, tap: isSh ? .openSheet : .navigatePage, targetPage: rightPage)
            }
            p.badge("‹ Menu", x: cw - innerPad - 34, y: hy, w: 56, h: 24, style: .softPill, tone: .neutral, tap: .goBack)
            p.frame(.dividerLine, x: midX, y: cardTopY + 42, w: innerW - 24, h: 4)
        }

        // =====================================================================
        // 1. MÀN HÌNH CHÍNH — 3 KHỐI TÁCH RỜI + KHUNG VIỀN NGOÀI RỜI (CHUẨN ZERO ADMIN v5.4!)
        // =====================================================================
        let pHome = PageCraft(
            id: "za_home", name: "ZERO ADMIN · Chính",
            contentHeight: 830, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (0) KHUNG VIỀN NGOÀI RỜI (Có thể chạm chọn, đổi viền, bo góc hoặc xóa độc lập!)
        pHome.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22, border: .thin, surface: .flat)

        // (1) KHỐI 1: ADMIN LOGO CARD (Tách rời khung trong + Logo Ma Trận 60fps + Đường kẻ + Chữ!)
        pHome.frame(.heroCard, x: midX, y: 80, w: innerW, h: 112, radius: 16, border: .thin, surface: .sunken)
        pHome.frame(.dotMatrixLogo, x: midX, y: 62, w: innerW - 36, h: 54)
        pHome.frame(.dividerLine, x: midX, y: 102, w: innerW - 28, h: 4)
        pHome.badge("ZERO ADMIN · CONTROL CORE", x: midX, y: 120, w: innerW - 24, h: 18, style: .plainText, tone: .cyan)

        // (2) KHỐI 2: SERVER STATUS CARD (Tách rời khung + Chấm Live + Trạng thái + Ping + Neon + Kết nối!)
        pHome.frame(.heroCard, x: midX, y: 180, w: innerW, h: 66, radius: 15, border: .thin, surface: .sunken, tap: .openSheet, targetPage: "za_sh_connect")
        pHome.icon("circle.fill", x: innerPad + 20, y: 168, size: 9, tone: .green, motion: .pulse)
        pHome.badge("SERVER ONLINE", x: innerPad + 32 + 78, y: 168, w: 156, h: 18, style: .leftText, tone: .green, tap: .toggleState, altText: "SERVER OFFLINE", altTone: .red)
        pHome.badge("admin-core · Neon PostgreSQL · 18ms", x: innerPad + 14 + 120, y: 192, w: 240, h: 14, style: .leftText, tone: .muted)
        pHome.badge("Kết nối", x: cw - innerPad - 40, y: 180, w: 64, h: 26, style: .softPill, tone: .cyan, tap: .openSheet, targetPage: "za_sh_connect")

        // (3) KHỐI 3: ADMIN MENU CARD (Khung trong lớn + Header + 9 Mục Chia 2 Nhóm — TÁCH RỜI TỪNG HÀNG!)
        pHome.frame(.tallContainer, x: midX, y: 506, w: innerW, h: 564, radius: 15, border: .thin, surface: .sunken)
        pHome.badge("QUẢN LÝ SERVER", x: innerPad + 14 + 78, y: 246, w: 156, h: 17, style: .leftText, tone: .muted)
        pHome.badge("Đồng bộ", x: cw - innerPad - 40, y: 246, w: 64, h: 22, style: .softPill, tone: .cyan, tap: .showLoadingThen, targetPage: "za_home", altText: "Đang đồng bộ admin-core...", toast: "✓ Đã đồng bộ Neon PostgreSQL (18ms)")
        pHome.frame(.dividerLine, x: midX, y: 266, w: innerW - 24, h: 4)

        let rowW = innerW - 24.0
        let rowTxtLeft = innerPad + 54.0
        let rowTxtW = max(130.0, (cw - innerPad - 96.0) - rowTxtLeft)
        let rowTxtCX = rowTxtLeft + rowTxtW / 2.0

        // Nhóm 1: 7 Mục Chính (Primary Group)
        let primaryRows: [(String, String, String, StudioSemanticTone, String)] = [
            ("person.2.fill", "Danh Sách Tài Khoản", "48 TK", .cyan, "za_accounts"),
            ("power.circle.fill", "Bật/Tắt Server", "ONLINE", .green, "za_power"),
            ("slider.horizontal.3", "Cấu Hình Server", "8 mục", .cyan, "za_config"),
            ("square.grid.2x2.fill", "Quản Lý Dịch Vụ", "48/48", .amber, "za_services"),
            ("waveform.path.ecg", "Giám Sát & Đơn Chạy", "12 đơn", .green, "za_orders"),
            ("megaphone.fill", "Thông Báo & Cập Nhật", "v1.5", .cyan, "za_notices"),
            ("square.stack.3d.up.fill", "Cập Nhật Nóng", "7 gói", .green, "za_hotpatch")
        ]
        for (i, it) in primaryRows.enumerated() {
            let ry = 298.0 + Double(i) * 51.0
            pHome.frame(.singleRow, x: midX, y: ry, w: rowW, h: 44, radius: 11, tap: .navigatePage, targetPage: it.4)
            pHome.frame(.branchLine, x: innerPad + 22, y: ry, w: 3, h: 20, accent: true)
            pHome.icon(it.0, x: innerPad + 38, y: ry, size: 15, tone: it.3)
            pHome.badge(it.1, x: rowTxtCX, y: ry, w: rowTxtW, h: 17, style: .leftText, tone: .onColor)
            pHome.badge(it.2, x: cw - innerPad - 56, y: ry, w: 58, h: 20, style: .rightText, tone: it.3)
            pHome.icon("chevron.right", x: cw - innerPad - 20, y: ry, size: 11, tone: .muted)
        }

        // Vạch ngăn cách giữa Nhóm Chính & Nhóm Bảo Mật
        pHome.frame(.dividerLine, x: midX, y: 642, w: rowW, h: 4)

        // Nhóm 2: 2 Mục Bảo Mật (Security Group)
        let secRows: [(String, String, String, StudioSemanticTone, String)] = [
            ("cpu.fill", "Đầu Não 7 Bot", "98/100", .green, "za_botbrain"),
            ("shield.lefthalf.filled", "Hộp Thư Bảo Mật", "3 tin", .red, "za_inbox")
        ]
        for (i, it) in secRows.enumerated() {
            let ry = 674.0 + Double(i) * 52.0
            pHome.frame(.singleRow, x: midX, y: ry, w: rowW, h: 44, radius: 11, tap: .navigatePage, targetPage: it.4)
            pHome.frame(.branchLine, x: innerPad + 22, y: ry, w: 3, h: 20, accent: i == 0)
            pHome.icon(it.0, x: innerPad + 38, y: ry, size: 15, tone: it.3)
            pHome.badge(it.1, x: rowTxtCX, y: ry, w: rowTxtW, h: 17, style: .leftText, tone: .onColor)
            pHome.badge(it.2, x: cw - innerPad - 56, y: ry, w: 58, h: 20, style: i == 1 ? .solidPill : .rightText, tone: it.3)
            pHome.icon("chevron.right", x: cw - innerPad - 20, y: ry, size: 11, tone: .muted)
        }

        // Nút mở nhanh Kho 120 Bảo Mật ở cuối thẻ
        pHome.badge("Mở Kho 120 Công Nghệ Bảo Mật Server >", x: midX, y: 766, w: rowW, h: 32, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "za_sec120")

        // =====================================================================
        // 2. DANH SÁCH TÀI KHOẢN (AccountListCard 1-1 · TÁCH RỜI TỪNG KHỐI!)
        // =====================================================================
        let pAcc = PageCraft(id: "za_accounts", name: "Danh Sách Tài Khoản", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAcc.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pAcc.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pAcc, title: "TÀI KHOẢN (48)", icon: "person.2.fill", iconTone: .cyan, cardTopY: 22, rightText: "+ Tạo", rightPage: "za_sh_create_user")

        pAcc.frame(.searchBar, x: midX, y: 92, w: rowW, h: 36, placeholder: "Tìm username hoặc tên...")
        pAcc.frame(.segmentedBar, x: midX, y: 138, w: rowW, h: 32, placeholder: "Tất cả (48)|Online (12)|Đã khóa (2)")

        let users: [(String, String, String, Bool, Bool)] = [
            ("minhan_vip", "Nguyễn Minh An · VIP 3", "12.850.000đ", true, false),
            ("thaovy_pro", "Trần Thảo Vy · Đại Lý", "4.620.000đ", true, false),
            ("quocbao88", "Lê Quốc Bảo · Member", "890.000đ", false, false),
            ("bot_spam99", "Tài khoản vi phạm", "0đ", false, true),
            ("hoangha_vn", "Hoàng Thu Hà · CTV", "2.150.000đ", true, false)
        ]
        for (i, u) in users.enumerated() {
            let uy = 204.0 + Double(i) * 76.0
            pAcc.frame(.richRow, x: midX, y: uy, w: rowW, h: 66, radius: 11, tap: .openSheet, targetPage: "za_sh_user_edit")
            pAcc.icon("circle.fill", x: innerPad + 24, y: uy, size: 8, tone: u.4 ? .red : (u.3 ? .green : .muted), motion: (u.3 && !u.4) ? .pulse : .none)
            pAcc.badge(u.0, x: innerPad + 38 + 80, y: uy - 10, w: 160, h: 17, style: .leftText, tone: .onColor)
            pAcc.badge(u.1, x: innerPad + 38 + 85, y: uy + 11, w: 170, h: 14, style: .leftText, tone: u.4 ? .red : .muted)
            pAcc.badge(u.2, x: cw - innerPad - 64, y: uy, w: 92, h: 17, style: .rightText, tone: .amber)
            pAcc.icon("chevron.right", x: cw - innerPad - 20, y: uy, size: 11, tone: .muted)
        }
        pAcc.badge("Chạm bất kỳ tài khoản để Cộng/Trừ số dư · Khóa · Đổi MK", x: midX, y: 598, w: rowW, h: 28, style: .softPill, tone: .cyan)

        // =====================================================================
        // 3. BẬT / TẮT SERVER (ServerPowerCard 1-1: ONLINE · BẢO TRÌ NGAY · HẸN GIỜ!)
        // =====================================================================
        let pPow = PageCraft(id: "za_power", name: "Bật/Tắt Server", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pPow.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pPow.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pPow, title: "BẬT / TẮT SERVER", icon: "power.circle.fill", iconTone: .green, cardTopY: 22)

        pPow.frame(.heroCard, x: midX, y: 116, w: rowW, h: 78, radius: 12)
        pPow.icon("circle.fill", x: innerPad + 28, y: 104, size: 10, tone: .green, motion: .pulse)
        let powStId = pPow.badge("SERVER ONLINE", id: "za_pow_st", x: innerPad + 42 + 84, y: 104, w: 168, h: 19, style: .leftText, tone: .green, tap: .toggleState, altText: "SERVER BẢO TRÌ", altTone: .red)
        pPow.badge("Khách đăng nhập & chạy dịch vụ bình thường", x: innerPad + 24 + 130, y: 130, w: 260, h: 14, style: .leftText, tone: .muted)

        pPow.badge("▶ Mở ONLINE", x: innerPad + 12 + (rowW - 8) / 4, y: 186, w: (rowW - 8) / 2, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_power", targetPiece: powStId, altText: "Đang mở ONLINE...", toast: "✓ Server đã mở ONLINE", syncText: "SERVER ONLINE")
        pPow.badge("Bảo Trì Ngay", x: cw - innerPad - 12 - (rowW - 8) / 4, y: 186, w: (rowW - 8) / 2, h: 42, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "Ngắt toàn bộ khách vào bảo trì?", toast: "Khách sẽ thấy màn hình bảo trì ngay lập tức!")

        // Khối Hẹn Giờ Đếm Ngược (30s · 1p · 3p · 5p · 15p · 30p)
        pPow.frame(.heroCard, x: midX, y: 296, w: rowW, h: 148, radius: 12)
        pPow.badge("HẸN GIỜ ĐẾM NGƯỢC BẢO TRÌ", x: innerPad + 24 + 110, y: 242, w: 220, h: 15, style: .leftText, tone: .amber)
        let cdTimes = ["30s", "1p", "3p", "5p", "15p", "30p"]
        let tW = (rowW - 44) / 6.0
        for (i, t) in cdTimes.enumerated() {
            let tx = innerPad + 22 + Double(i) * (tW + 4) + tW / 2.0
            pPow.badge(t, x: tx, y: 280, w: tW, h: 28, style: i == 3 ? .solidPill : .softPill, tone: .amber, radio: "za_cd_r", isDefault: i == 3, altStyle: i == 3 ? .softPill : .solidPill)
        }
        pPow.frame(.inputField, x: innerPad + 22 + 52, y: 332, w: 104, h: 36, radius: 8, placeholder: "300 giây")
        pPow.badge("Bắt Đầu Hẹn Giờ", x: cw - innerPad - 22 - (rowW - 134) / 2, y: 332, w: rowW - 134, h: 36, style: .solidPill, tone: .amber, tap: .showPushBanner, targetPage: "za_power", altText: "HẸN BẢO TRÌ · 05:00", altTone: .amber, toast: "Đã phát đồng hồ đếm ngược 5 phút tới toàn bộ App Khách!")

        // Khối Lời Nhắn Bảo Trì
        pPow.frame(.heroCard, x: midX, y: 472, w: rowW, h: 170, radius: 12)
        pPow.badge("LỜI NHẮN BẢO TRÌ", x: innerPad + 24 + 80, y: 408, w: 160, h: 15, style: .leftText, tone: .cyan)
        pPow.frame(.textArea, x: midX, y: 482, w: rowW - 22, h: 98, radius: 10, placeholder: "Hệ thống đang bảo trì nâng cấp, vui lòng quay lại sau ít phút...")

        // =====================================================================
        // 4. CẤU HÌNH SERVER (ServerConfigEditCard 1-1: 8 MỤC BẢO MẬT & VẬN HÀNH!)
        // =====================================================================
        let pCfg = PageCraft(id: "za_config", name: "Cấu Hình Server", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCfg.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pCfg.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pCfg, title: "CẤU HÌNH SERVER", icon: "slider.horizontal.3", iconTone: .cyan, cardTopY: 22)

        pCfg.badge("BẢO MẬT & TRUY CẬP", x: innerPad + 14 + 86, y: 82, w: 172, h: 15, style: .leftText, tone: .cyan)
        let cfgTogs = [("Khóa máy Admin (HWID)", false), ("Chặn VPN / Proxy", true)]
        for (i, ct) in cfgTogs.enumerated() {
            let cy = 120.0 + Double(i) * 56.0
            pCfg.frame(.singleRow, x: midX, y: cy, w: rowW, h: 48, radius: 11)
            pCfg.badge(ct.0, x: innerPad + 24 + 100, y: cy, w: 200, h: 17, style: .leftText, tone: .onColor)
            pCfg.frame(.switchToggle, x: cw - innerPad - 40, y: cy, w: 46, h: 25, accent: ct.1, toggled: ct.1, tap: .toggleState)
        }
        let cfgSegs = [
            ("Giới hạn thiết bị khách", "1 Máy|2 Máy|Tự do"),
            ("Sai mật khẩu tối đa", "3 lần|5 lần|10 lần"),
            ("Chế độ Anti-Crack", "Chặn ngay|Cảnh báo|Bẫy ngầm"),
            ("Chế độ Đăng ký", "Mở|Mã mời|Đóng"),
            ("Đơn chạy song song", "3 đơn|5 đơn|10 đơn"),
            ("Nạp tối thiểu", "10K|20K|50K|100K")
        ]
        for (i, cs) in cfgSegs.enumerated() {
            let sy = 244.0 + Double(i) * 76.0
            pCfg.badge(cs.0, x: innerPad + 16 + 100, y: sy - 20, w: 200, h: 15, style: .leftText, tone: .muted)
            pCfg.frame(.segmentedBar, x: midX, y: sy + 6, w: rowW, h: 34, placeholder: cs.1)
        }
        pCfg.badge("Lưu Cấu Hình Lên Neon", x: midX, y: 714, w: rowW, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_home", altText: "Đang lưu cấu hình lên Neon...", toast: "✓ Đã lưu 8 mục cấu hình lên Neon")

        // =====================================================================
        // 5. QUẢN LÝ DỊCH VỤ (ServiceCatalogCard 1-1: 8 NỀN TẢNG + MỤC CON!)
        // =====================================================================
        let pSvc = PageCraft(id: "za_services", name: "Quản Lý Dịch Vụ", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSvc.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pSvc.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pSvc, title: "DỊCH VỤ (48/48)", icon: "square.grid.2x2.fill", iconTone: .amber, cardTopY: 22)

        let plats = ["Facebook", "TikTok", "Telegram", "Instagram", "YouTube", "Threads", "X", "Shopee"]
        for (i, pl) in plats.enumerated() {
            pSvc.badge(pl, x: innerPad + 48.0 + Double(i) * 86.0, y: 92, w: 78, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .amber, hScroll: "za_plats", radio: "za_plat_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let svcs: [(String, String, Bool)] = [
            ("Buff Like Bài Viết (Việt)", "18.000đ/1K · Min 50", true),
            ("Buff Follow Cá Nhân (Sub)", "45.000đ/1K · BH 30 ngày", true),
            ("Buff View Reels Siêu Tốc", "12.000đ/1K · Đẩy FYP", true),
            ("Buff Mắt Livestream FB", "35.000đ/100 mắt · 30p", true),
            ("Buff Thành Viên Group", "65.000đ/1K · Công khai", false)
        ]
        for (i, s) in svcs.enumerated() {
            let sy = 160.0 + Double(i) * 76.0
            pSvc.frame(.richRow, x: midX, y: sy, w: rowW, h: 66, radius: 11)
            pSvc.badge(s.0, x: innerPad + 24 + 104, y: sy - 11, w: 208, h: 17, style: .leftText, tone: .onColor)
            pSvc.badge(s.1, x: innerPad + 24 + 104, y: sy + 11, w: 208, h: 14, style: .leftText, tone: .amber)
            pSvc.frame(.switchToggle, x: cw - innerPad - 40, y: sy, w: 46, h: 25, accent: s.2, toggled: s.2, tap: .toggleState)
        }
        pSvc.badge("Đồng Bộ 48 Dịch Vụ Lên Neon", x: midX, y: 562, w: rowW, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_services", altText: "Đang nạp 48 dịch vụ lên Neon...", toast: "✓ Đã nạp 48 dịch vụ (8 nền tảng) lên Neon")

        // =====================================================================
        // 6. GIÁM SÁT & ĐƠN CHẠY (OrderMonitorCard 1-1)
        // =====================================================================
        let pOrd = PageCraft(id: "za_orders", name: "Giám Sát Đơn Chạy", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pOrd.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pOrd.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pOrd, title: "ĐƠN CHẠY (12)", icon: "waveform.path.ecg", iconTone: .cyan, cardTopY: 22)

        let oW = (rowW - 18) / 4.0
        let oStats: [(String, String, StudioSemanticTone)] = [("8", "Đang chạy", .cyan), ("4", "Chờ xử lý", .amber), ("142", "Hoàn thành", .green), ("2", "Hủy/Lỗi", .red)]
        for (i, os) in oStats.enumerated() {
            let ox = innerPad + 12 + Double(i) * (oW + 6) + oW / 2.0
            pOrd.frame(.shortcutTile, x: ox, y: 104, w: oW, h: 58, radius: 10)
            pOrd.badge(os.0, x: ox, y: 94, w: oW - 4, h: 19, style: .plainText, tone: os.2)
            pOrd.badge(os.1, x: ox, y: 116, w: oW - 4, h: 12, style: .plainText, tone: .muted)
        }
        let orders = [("#ORD-982 · @minhan_vip", "Buff View TikTok · 8.5K / 10K", "ĐANG CHẠY", StudioSemanticTone.cyan), ("#ORD-981 · @thaovy_pro", "Buff Follow FB · 400 / 1K", "CHỜ DUYỆT", .amber), ("#ORD-980 · @quocbao88", "Buff Mem Telegram · 1K / 1K", "HOÀN THÀNH", .green)]
        for (i, o) in orders.enumerated() {
            let oy = 204.0 + Double(i) * 110.0
            pOrd.frame(.heroCard, x: midX, y: oy, w: rowW, h: 98, radius: 12)
            pOrd.badge(o.0, x: innerPad + 24 + 94, y: oy - 28, w: 188, h: 16, style: .leftText, tone: .cyan)
            pOrd.badge(o.2, x: cw - innerPad - 54, y: oy - 28, w: 76, h: 20, style: .softPill, tone: o.3)
            pOrd.badge(o.1, x: innerPad + 24 + 120, y: oy - 2, w: 240, h: 16, style: .leftText, tone: .onColor)
            pOrd.frame(.progressThin, x: midX, y: oy + 26, w: rowW - 24, h: 7, motion: i == 0 ? .progressRun : .none)
        }

        // =====================================================================
        // 7. THÔNG BÁO & CẬP NHẬT · 8. CẬP NHẬT NÓNG (HOT PATCH) · 9. ĐẦU NÃO 7 BOT · 10. HỘP THƯ BẢO MẬT · 11. KHO 120 BẢO MẬT
        // =====================================================================
        let pNot = PageCraft(id: "za_notices", name: "Thông Báo & Cập Nhật", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNot.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pNot.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pNot, title: "THÔNG BÁO & CẬP NHẬT", icon: "megaphone.fill", iconTone: .cyan, cardTopY: 22)
        pNot.frame(.heroCard, x: midX, y: 186, w: rowW, h: 214, radius: 12)
        pNot.badge("CẬP NHẬT APP KHÁCH", x: innerPad + 24 + 90, y: 98, w: 180, h: 15, style: .leftText, tone: .cyan)
        pNot.frame(.inputField, x: innerPad + 24 + (rowW - 32) / 4, y: 136, w: (rowW - 32) / 2, h: 36, radius: 8, placeholder: "Bản mới: 1.5.0")
        pNot.frame(.inputField, x: cw - innerPad - 24 - (rowW - 32) / 4, y: 136, w: (rowW - 32) / 2, h: 36, radius: 8, placeholder: "Tối thiểu: 1.4.0")
        pNot.frame(.inputField, x: midX, y: 184, w: rowW - 24, h: 36, radius: 8, placeholder: "Link tải IPA / Web...")
        pNot.badge("Lưu Cấu Hình Cập Nhật", x: midX, y: 242, w: rowW - 24, h: 38, style: .solidPill, tone: .cyan, tap: .showPushBanner, targetPage: "za_notices", altText: "ZERO · Đã phát bản v1.5.0!", altTone: .green, toast: "✓ App Khách sẽ nhận thông báo cập nhật ngay lập tức!")
        pNot.badge("BẢNG TIN ĐÃ ĐĂNG (2)", x: innerPad + 16 + 90, y: 320, w: 180, h: 15, style: .leftText, tone: .muted)
        pNot.frame(.richRow, x: midX, y: 374, w: rowW, h: 72, radius: 11)
        pNot.badge("📌 Ưu đãi nạp VietQR +10%", x: innerPad + 24 + 120, y: 360, w: 240, h: 17, style: .leftText, tone: .amber)
        pNot.badge("Áp dụng toàn bộ thành viên hôm nay", x: innerPad + 24 + 120, y: 386, w: 240, h: 14, style: .leftText, tone: .muted)

        let pHot = PageCraft(id: "za_hotpatch", name: "Cập Nhật Nóng", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pHot.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pHot.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pHot, title: "SIÊU THỊ CẬP NHẬT NÓNG", icon: "square.stack.3d.up.fill", iconTone: .green, cardTopY: 22)
        let hpTabs = ["Logo 80", "Theme 32", "Bộ VIP 100", "Nhãn DV", "Menu & Bank", "Banner", "Cloud"]
        for (i, ht) in hpTabs.enumerated() {
            pHot.badge(ht, x: innerPad + 50.0 + Double(i) * 90.0, y: 92, w: 82, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .cyan, hScroll: "za_hp_t", radio: "za_hp_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        pHot.frame(.heroCard, x: midX, y: 174, w: rowW, h: 104, radius: 12)
        pHot.frame(.dotMatrixLogo, x: midX, y: 162, w: rowW - 30, h: 48)
        pHot.badge("ZERO ADMIN · LIVE PREVIEW 60FPS", x: midX, y: 206, w: rowW - 20, h: 15, style: .plainText, tone: .cyan)
        pHot.badge("Phát Logo Này Ngay (~0.5 KB SSE)", x: midX, y: 258, w: rowW, h: 40, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_home", altText: "Đang đẩy SSE tới App Khách...", toast: "✓ Đã phát gói logo v4 (~0.5 KB)")

        let pBot = PageCraft(id: "za_botbrain", name: "Đầu Não 7 Bot", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pBot.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pBot.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pBot, title: "ĐẦU NÃO 7 BOT", icon: "cpu.fill", iconTone: .green, cardTopY: 22)
        pBot.frame(.heroCard, x: midX, y: 122, w: rowW, h: 92, radius: 12)
        pBot.badge("CHỈ SỐ AN TOÀN SERVER: 98 / 100", x: innerPad + 24 + 120, y: 98, w: 240, h: 18, style: .leftText, tone: .green)
        pBot.frame(.progressThin, x: midX, y: 138, w: rowW - 24, h: 8)
        let bots = [("BOT-01 · AUTH GUARD", "Canh đăng nhập & ADMIN_KEY"), ("BOT-02 · WALLET AUDIT", "Chống nạp trùng & trừ tiền song song"), ("BOT-04 · DEVICE LOCK", "Canh HWID & chống share tài khoản"), ("BOT-05 · ANTI-CRACK", "Chống bắt gói tin & sửa mã App"), ("BOT-07 · CORE WATCHDOG", "Điều phối 6 bot & canh Neon DB")]
        for (i, b) in bots.enumerated() {
            let by = 212.0 + Double(i) * 72.0
            pBot.frame(.richRow, x: midX, y: by, w: rowW, h: 62, radius: 10)
            pBot.badge(b.0, x: innerPad + 24 + 104, y: by - 10, w: 208, h: 16, style: .leftText, tone: .cyan)
            pBot.badge(b.1, x: innerPad + 24 + 116, y: by + 11, w: 232, h: 14, style: .leftText, tone: .muted)
            pBot.badge("ACTIVE", x: cw - innerPad - 44, y: by, w: 58, h: 20, style: .softPill, tone: .green)
        }

        let pInb = PageCraft(id: "za_inbox", name: "Hộp Thư Bảo Mật", contentHeight: 830, builtHeight: ch, topBleed: true, bottomBleed: true)
        pInb.frame(.tallContainer, x: midX, y: 406, w: outerW, h: 796, radius: 22)
        pInb.frame(.tallContainer, x: midX, y: 406, w: innerW, h: 770, radius: 15, surface: .sunken)
        addInnerCardHeader(pInb, title: "HỘP THƯ BẢO MẬT (3)", icon: "shield.lefthalf.filled", iconTone: .red, cardTopY: 22)
        pInb.frame(.segmentedBar, x: midX, y: 92, w: rowW, h: 32, placeholder: "Tất cả|Chưa đọc|Nguy hiểm|Cảnh báo")
        let alerts = [("BOT-04 · Phát hiện máy Jailbreak", "HWID DEAD-BEEF · IP 103.42.88.14", StudioSemanticTone.red), ("BOT-01 · Sai mật khẩu 5 lần", "Khóa tạm IP 14.161.22.90 trong 15p", .amber), ("BOT-07 · Sao lưu Neon DB xong", "Snapshot 148 MB · 0ms downtime", .cyan)]
        for (i, a) in alerts.enumerated() {
            let ay = 160.0 + Double(i) * 78.0
            pInb.frame(.richRow, x: midX, y: ay, w: rowW, h: 68, radius: 11)
            pInb.badge(a.0, x: innerPad + 24 + 120, y: ay - 11, w: 240, h: 17, style: .leftText, tone: a.2)
            pInb.badge(a.1, x: innerPad + 24 + 120, y: ay + 12, w: 240, h: 14, style: .leftText, tone: .muted)
        }
        pInb.badge("Mở Kho 120 Công Nghệ Bảo Mật >", x: midX, y: 412, w: rowW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "za_sec120")

        let pSec120 = PageCraft(id: "za_sec120", name: "Kho 120 Bảo Mật", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSec120.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSec120.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSec120.badge("Kho 120 Bảo Mật Server", x: midX, y: 27, w: 210, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let secH = max(500.0, ch - 68.0)
        pSec120.frame(.securityVaultPanel, x: midX, y: 58.0 + secH / 2.0, w: outerW, h: secH, radius: 14)

        // =====================================================================
        // 3 BẢNG TRƯỢT: KẾT NỐI ADMIN-CORE · CHỈNH TÀI KHOẢN · TẠO TÀI KHOẢN
        // =====================================================================
        let shConn = PageCraft(id: "za_sh_connect", name: "Kết Nối admin-core", kind: .sheet, sheetHeight: 330)
        shConn.badge("Kết Nối Render · Neon · GitHub", x: pad + 120, y: 32, w: 240, h: 20, style: .leftText, tone: .cyan)
        shConn.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let zaUrlId = shConn.frame(.inputField, id: "za_url_in", x: midX, y: 88, w: outerW, h: 42, radius: 10, placeholder: "https://admin-core-4c2v.onrender.com")
        shConn.frame(.inputField, x: midX, y: 144, w: outerW, h: 42, radius: 10, placeholder: "ADMIN_KEY (Lưu Keychain thiết bị)...")
        shConn.badge("Test URL Sai", x: pad + (outerW - 10) / 4, y: 218, w: (outerW - 10) / 2, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: zaUrlId, toast: "URL phải bắt đầu bằng https:// và đúng ADMIN_KEY!")
        shConn.badge("Kết Nối Ngay", x: cw - pad - (outerW - 10) / 4, y: 218, w: (outerW - 10) / 2, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_home", altText: "Đang xác thực Keychain...", toast: "✓ Đã kết nối admin-core (18ms)")

        let shUser = PageCraft(id: "za_sh_user_edit", name: "Chỉnh Tài Khoản", kind: .sheet, sheetHeight: 350)
        shUser.badge("@minhan_vip · 12.850.000đ", x: pad + 115, y: 32, w: 230, h: 20, style: .leftText, tone: .amber)
        shUser.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shUser.frame(.inputField, x: midX, y: 86, w: outerW, h: 40, radius: 10, placeholder: "Nhập số tiền VNĐ (10K · 50K · 100K · 500K)...")
        let b3 = (outerW - 12) / 3.0
        shUser.badge("+ Cộng", x: pad + b3 / 2, y: 146, w: b3, h: 36, style: .solidPill, tone: .green, tap: .goBack, toast: "✓ Đã cộng số dư cho @minhan_vip")
        shUser.badge("- Trừ", x: midX, y: 146, w: b3, h: 36, style: .solidPill, tone: .amber, tap: .goBack, toast: "✓ Đã trừ số dư @minhan_vip")
        shUser.badge("= Đặt", x: cw - pad - b3 / 2, y: 146, w: b3, h: 36, style: .solidPill, tone: .cyan, tap: .goBack, toast: "✓ Đã đặt lại số dư @minhan_vip")
        shUser.badge("Khóa / Mở Khóa TK", x: pad + (outerW - 10) / 4, y: 214, w: (outerW - 10) / 2, h: 40, style: .outlinePill, tone: .amber, tap: .toggleState, altText: "Đã Khóa 🔒", altTone: .red)
        shUser.badge("Đổi Mật Khẩu", x: cw - pad - (outerW - 10) / 4, y: 214, w: (outerW - 10) / 2, h: 40, style: .outlinePill, tone: .cyan, tap: .goBack, toast: "✓ Đã đặt lại mật khẩu")
        shUser.badge("Xóa Vĩnh Viễn Tài Khoản", x: midX, y: 278, w: outerW, h: 40, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "Xóa vĩnh viễn @minhan_vip?", toast: "Hành động này không thể hoàn tác!")

        let shCreate = PageCraft(id: "za_sh_create_user", name: "Tạo Tài Khoản Mới", kind: .sheet, sheetHeight: 330)
        shCreate.badge("Tạo Tài Khoản Khách Mới", x: pad + 115, y: 32, w: 230, h: 20, style: .leftText, tone: .green)
        shCreate.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let cuId = shCreate.frame(.inputField, id: "za_cu_in", x: midX, y: 86, w: outerW, h: 40, radius: 10, placeholder: "Username (tối thiểu 3 ký tự)...")
        shCreate.frame(.inputField, x: midX, y: 140, w: outerW, h: 40, radius: 10, placeholder: "Mật khẩu & Số dư đầu (VNĐ)...")
        shCreate.badge("Test Trống", x: pad + (outerW - 10) / 4, y: 214, w: (outerW - 10) / 2, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: cuId, toast: "Username tối thiểu 3 ký tự!")
        shCreate.badge("Khởi Tạo Tài Khoản", x: cw - pad - (outerW - 10) / 4, y: 214, w: (outerW - 10) / 2, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "za_accounts", altText: "Đang lưu tài khoản lên Neon...", toast: "✓ Đã tạo tài khoản khách mới")

        return [
            pHome.build(), pAcc.build(), pPow.build(), pCfg.build(), pSvc.build(),
            pOrd.build(), pNot.build(), pHot.build(), pBot.build(), pInb.build(), pSec120.build(),
            shConn.build(), shUser.build(), shCreate.build()
        ]
    }
}
