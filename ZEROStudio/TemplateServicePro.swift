import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // A. DỊCH VỤ PRO (SMM) 1-1 TRÀN VIỀN — 8 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    static func buildServiceProApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addServiceDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "sv_home"),
                ("plus.circle.fill", "Tạo đơn", "sv_order"),
                ("list.bullet.rectangle.fill", "Đơn hàng", "sv_history"),
                ("person.fill", "Tài khoản", "sv_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(
                    it.0, x: ix, y: dockY - 7, size: 20,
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

        func addServiceTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 72, h: 22, style: .solidPill, tone: .onColor, tap: rightPage.isEmpty ? .none : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ DỊCH VỤ PRO (DASHBOARD SMM · KPI 3 CỘT · TÌM NHANH · ĐƠN LIVE!)
        // =====================================================================
        let pHome = PageCraft(
            id: "sv_home", name: "Dịch Vụ Pro",
            contentHeight: 1120, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Xanh Điện Tử Ghim Cứng
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("circle.fill", x: pad + 12, y: 27, size: 9, tone: .green, motion: .pulse, pin: .top)
        pHome.badge("Dịch Vụ Pro", x: pad + 72, y: 27, w: 106, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("Online", x: pad + 158, y: 27, w: 66, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Hỗ trợ Telegram 24/7", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sv_noti", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Nền Xanh Nối + Thẻ Số Dư CTV VIP Gọn Sắc Nét
        pHome.frame(.headerBar, x: midX, y: 84, w: cw, h: 72, accent: true, radius: 22, border: .none)

        pHome.frame(.heroCard, x: midX, y: 120, w: fullW, h: 104, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Số dư khả dụng", x: pad + 62, y: 88, w: 112, h: 18, style: .plainText, tone: .muted)
        pHome.badge("CTV VIP", x: cw - pad - 48, y: 88, w: 72, h: 22, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "sv_pricing")
        let svBalId = pHome.badge("4.850.000đ", id: "sv_home_bal", x: pad + 76, y: 118, w: 132, h: 28, style: .plainText, tone: .cyan, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 154, y: 118, size: 19, tone: .muted, tap: .toggleState, targetPiece: svBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+ Nạp VietQR", x: cw - pad - 60, y: 118, w: 96, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_topup")
        pHome.badge("Auto 10s · +10% nạp", x: pad + 88, y: 152, w: 150, h: 22, style: .dotPill, tone: .green, tap: .navigatePage, targetPage: "sv_topup", motion: .pulse)
        pHome.badge("Tạo đơn nhanh", x: cw - pad - 68, y: 152, w: 112, h: 22, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_order")

        // (C) 3 Ô Chỉ Số KPI Rời Đặc Trưng Dashboard SMM
        let kpiGap = 8.0
        let kpiW = (fullW - kpiGap * 2) / 3.0
        let kpiItems: [(String, String, StudioSemanticTone, String)] = [
            ("4", "Đang chạy", .cyan, "sv_history"),
            ("128", "Hoàn thành", .green, "sv_history"),
            ("24.5M", "Tổng nạp", .amber, "sv_topup")
        ]
        for (i, k) in kpiItems.enumerated() {
            let kx = pad + Double(i) * (kpiW + kpiGap) + kpiW / 2.0
            pHome.frame(.kpiThirdTile, x: kx, y: 218, w: kpiW, h: 66, radius: 14, tap: .navigatePage, targetPage: k.3)
            pHome.badge(k.0, x: kx, y: 206, w: kpiW - 10, h: 24, style: .plainText, tone: k.2)
            pHome.badge(k.1, x: kx, y: 230, w: kpiW - 10, h: 16, style: .plainText, tone: .muted)
        }

        // (D) Thanh Tìm Nhanh Dịch Vụ
        pHome.frame(.searchBar, x: midX, y: 278, w: fullW, h: 38, tap: .navigatePage, targetPage: "sv_order", placeholder: "Tìm buff like, follow, mắt live, view...")

        // (E) Lưới 4×2 Nền Tảng MXH
        pHome.frame(.tallContainer, x: midX, y: 396, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let platRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("hand.thumbsup.fill", "Facebook", .accent, "sv_order"),
                ("play.circle.fill", "TikTok", .red, "sv_order"),
                ("heart.fill", "Instagram", .purple, "sv_order"),
                ("paperplane.fill", "Telegram", .cyan, "sv_order")
            ],
            [
                ("play.rectangle.fill", "YouTube", .red, "sv_order"),
                ("bag.fill", "Shopee", .amber, "sv_order"),
                ("tag.fill", "Bảng giá", .green, "sv_pricing"),
                ("terminal.fill", "Log Live", .cyan, "sv_logs")
            ]
        ]
        for r in 0..<2 {
            let ry = 352.0 + Double(r) * 78.0
            for c in 0..<4 {
                let it = platRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: .navigatePage, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
            }
        }

        // (F) ĐƠN HÀNG ĐANG CHẠY TRỰC TIẾP (Đẩy Lên Ngay Giữa Màn Hình Chuẩn App SMM!)
        pHome.badge("Đơn đang chạy", x: pad + 56, y: 510, w: 112, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Tất cả", x: cw - pad - 28, y: 510, w: 54, h: 18, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "sv_history")

        pHome.frame(.heroCard, x: midX, y: 590, w: fullW, h: 122, radius: 16, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.icon("arrow.triangle.2.circlepath", x: pad + 24, y: 550, size: 17, tone: .cyan, motion: .spin)
        pHome.badge("#ORD-9824 · Follow TikTok", x: pad + 132, y: 550, w: 182, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("68%", x: cw - pad - 30, y: 550, w: 42, h: 20, style: .plainText, tone: .cyan)
        pHome.frame(.progressThin, x: midX, y: 584, w: fullW - 28, h: 12, motion: .progressRun)
        pHome.badge("680 / 1.000 · Delay 5s", x: pad + 88, y: 620, w: 156, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Xem Log", x: cw - pad - 48, y: 620, w: 76, h: 26, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_logs")

        // (G) DẢI GÓI CHẠY NHIỀU NHẤT VUỐT NGANG
        pHome.badge("Gói chạy nhiều nhất", x: pad + 82, y: 682, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Bảng giá", x: cw - pad - 38, y: 682, w: 72, h: 18, style: .plainText, tone: .cyan, tap: .navigatePage, targetPage: "sv_pricing")

        let hotW = 166.0
        let hotY = 750.0
        let hotSvcs: [(String, String, String, StudioSemanticTone)] = [
            ("Buff Like FB", "15đ / lượt", "Nhanh", .accent),
            ("View TikTok", "8đ / lượt", "Auto", .cyan),
            ("Follow IG", "42đ / lượt", "Bảo hành", .purple),
            ("Mem Telegram", "35đ / lượt", "VIP", .green)
        ]
        for (i, h) in hotSvcs.enumerated() {
            let hx = pad + hotW / 2.0 + Double(i) * (hotW + 10.0)
            pHome.frame(.bentoSquare, x: hx, y: hotY, w: hotW, h: 98, radius: 14, tap: .navigatePage, targetPage: "sv_order", hScroll: "sv_home_hot")
            pHome.badge(h.2, x: hx - hotW / 2.0 + 42, y: hotY - 26, w: 68, h: 20, style: .softPill, tone: h.3, hScroll: "sv_home_hot")
            pHome.badge(h.0, x: hx, y: hotY + 4, w: hotW - 14, h: 20, style: .plainText, tone: .neutral, hScroll: "sv_home_hot")
            pHome.badge(h.1, x: hx, y: hotY + 28, w: hotW - 14, h: 18, style: .plainText, tone: .cyan, hScroll: "sv_home_hot")
        }

        // (H) DẢI BANNER ƯU ĐÃI HỆ THỐNG VUỐT NGANG
        pHome.badge("Ưu đãi hệ thống", x: pad + 64, y: 828, w: 128, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 898.0
        let svBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Thưởng Nạp VietQR +10%", "Tự động cộng tiền sau 10 giây", "AUTO", .accent, "sv_topup"),
            ("Server VIP Tốc Độ Cao", "Bảo hành 30 ngày · Không tụt", "VIP", .amber, "sv_pricing"),
            ("Chiết Khấu Đại Lý 25%", "Hỗ trợ API & Webhook riêng", "PRO", .cyan, "sv_account")
        ]
        for (i, b) in svBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 104, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "sv_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 44, y: banY - 26, w: 62, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "sv_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, hScroll: "sv_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "sv_home_banners")
        }

        pHome.frame(.pagerDots, x: midX, y: 960, w: 60, h: 10, accent: false)

        // (I) ĐƠN VỪA HOÀN THÀNH
        pHome.frame(.richRow, x: midX, y: 1018, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "sv_sh_detail")
        pHome.icon("checkmark.seal.fill", x: pad + 33, y: 1018, size: 22, tone: .green)
        pHome.badge("#ORD-9821 · Like FB", x: pad + 144, y: 1006, w: 160, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("500 / 500 · Bảo hành", x: pad + 144, y: 1030, w: 160, h: 16, style: .plainText, tone: .muted)
        pHome.badge("Hoàn thành", x: cw - pad - 54, y: 1018, w: 88, h: 22, style: .dotPill, tone: .green)

        addServiceDock(pHome, active: 0)

        // =====================================================================
        // 2. TẠO ĐƠN DỊCH VỤ (CUỘN DỌC 760pt · 2 DẢI CHIP VUỐT NGANG!)
        // =====================================================================
        let pOrd = PageCraft(
            id: "sv_order", name: "Tạo Đơn",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pOrd, title: "Tạo đơn dịch vụ", rightBadge: "Bảng giá", rightPage: "sv_pricing")

        // Dải Nền Tảng Vuốt Ngang
        let ordPlats = ["Facebook", "TikTok", "Instagram", "Telegram", "YouTube", "Shopee"]
        for (i, pl) in ordPlats.enumerated() {
            let px = pad + 48.0 + Double(i) * 96.0
            pOrd.badge(pl, x: px, y: 80, w: 88, h: 28, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, hScroll: "sv_ord_plats", radio: "sv_ord_plat", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill)
        }

        // Dải Loại Dịch Vụ Vuốt Ngang
        let ordTypes = ["Tăng Follow", "Tăng Like", "Tăng View", "Mắt Live", "Bình luận", "Share"]
        for (i, tp) in ordTypes.enumerated() {
            let tx = pad + 52.0 + Double(i) * 102.0
            pOrd.badge(tp, x: tx, y: 120, w: 94, h: 26, style: i == 0 ? .softPill : .outlinePill, tone: .cyan, hScroll: "sv_ord_types", radio: "sv_ord_type", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .softPill)
        }

        // Link Mục Tiêu (Sạch 100%, Không Đè Placeholder!)
        pOrd.badge("Link mục tiêu / ID kênh", x: pad + 88, y: 164, w: 174, h: 18, style: .plainText, tone: .muted)
        let svLinkId = pOrd.frame(.inputField, id: "sv_ord_link", x: midX, y: 198, w: fullW, h: 44, radius: 12, placeholder: "Dán link bài viết, kênh hoặc ID...")
        pOrd.badge("Thử sai link", x: cw - pad - 48, y: 164, w: 86, h: 20, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: svLinkId, toast: "Link không hợp lệ · Vui lòng dán đúng URL công khai")

        // Chọn Server
        pOrd.badge("Máy chủ (Server)", x: pad + 64, y: 242, w: 126, h: 18, style: .plainText, tone: .muted)
        pOrd.frame(.singleRow, x: midX, y: 278, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.icon("server.rack", x: pad + 24, y: 278, size: 19, tone: .cyan)
        pOrd.badge("SV3 · Tốc độ nhanh · 18đ", x: pad + 132, y: 278, w: 176, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_server")
        pOrd.badge("Online", x: cw - pad - 60, y: 278, w: 66, h: 22, style: .dotPill, tone: .green)
        pOrd.icon("chevron.right", x: cw - pad - 16, y: 278, size: 14, tone: .muted)

        // Số Lượng & Time Delay
        pOrd.frame(.heroCard, x: midX, y: 394, w: fullW, h: 152, radius: 16)
        pOrd.badge("Số lượng (mặc định 1.000)", x: pad + 98, y: 344, w: 174, h: 18, style: .plainText, tone: .neutral)
        pOrd.frame(.stepperBox, x: cw - pad - 56, y: 344, w: 94, h: 30)
        pOrd.frame(.sliderThin, x: midX, y: 382, w: fullW - 28, h: 22)

        pOrd.badge("Time Delay (giây giữa các phiên)", x: pad + 114, y: 416, w: 206, h: 18, style: .plainText, tone: .muted)
        pOrd.badge("5s", x: cw - pad - 32, y: 416, w: 42, h: 22, style: .softPill, tone: .amber)
        pOrd.frame(.sliderThin, x: midX, y: 446, w: fullW - 28, h: 22)

        // Bảo Hành & Tóm Tắt Chi Phí
        pOrd.frame(.singleRow, x: midX, y: 506, w: fullW, h: 50, radius: 14)
        pOrd.icon("shield.fill", x: pad + 24, y: 506, size: 18, tone: .green)
        pOrd.badge("Bảo hành tự động 30 ngày", x: pad + 130, y: 506, w: 174, h: 20, style: .plainText, tone: .neutral)
        pOrd.frame(.switchToggle, x: cw - pad - 36, y: 506, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pOrd.frame(.sunkenPanel, x: midX, y: 576, w: fullW, h: 64, radius: 14)
        pOrd.badge("Tổng thanh toán", x: pad + 68, y: 562, w: 118, h: 18, style: .plainText, tone: .muted)
        pOrd.badge("18.000đ", x: cw - pad - 52, y: 562, w: 86, h: 24, style: .plainText, tone: .cyan)
        pOrd.badge("Chiết khấu CTV VIP -15%", x: pad + 92, y: 590, w: 164, h: 18, style: .softPill, tone: .green)

        pOrd.badge("Thanh toán & Chạy Đơn · 18.000đ", x: midX, y: 654, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sv_sh_confirm")
        addServiceDock(pOrd, active: 1)

        // =====================================================================
        // 3. QUẢN LÝ ĐƠN HÀNG (CUỘN DỌC 790pt · 6 CHIP LỌC VUỐT NGANG!)
        // =====================================================================
        let pHist = PageCraft(
            id: "sv_history", name: "Đơn Hàng",
            contentHeight: 790, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Đơn hàng của tôi", x: pad + 78, y: 22, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm mã đơn #ORD, link...")

        let svFilters = ["Tất cả", "Đang chạy", "Chờ duyệt", "Hoàn thành", "Tạm dừng", "Hoàn tiền"]
        for (i, f) in svFilters.enumerated() {
            let fx = pad + 48.0 + Double(i) * 98.0
            pHist.badge(f, x: fx, y: 116, w: 90, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "sv_hist_filters", radio: "sv_hist_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        // Đơn 1 Đang Chạy (Có Progress Live)
        pHist.frame(.heroCard, x: midX, y: 214, w: fullW, h: 134, radius: 16, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.icon("arrow.triangle.2.circlepath", x: pad + 24, y: 170, size: 17, tone: .cyan, motion: .spin)
        pHist.badge("#ORD-9824 · Follow TikTok", x: pad + 132, y: 170, w: 182, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
        pHist.badge("Đang chạy", x: cw - pad - 54, y: 170, w: 86, h: 22, style: .dotPill, tone: .cyan, motion: .pulse)
        pHist.frame(.progressThin, x: midX, y: 210, w: fullW - 28, h: 12, motion: .progressRun)
        pHist.badge("680 / 1.000 · SV3", x: pad + 76, y: 250, w: 130, h: 18, style: .plainText, tone: .muted)
        pHist.badge("Xem Log", x: cw - pad - 122, y: 250, w: 72, h: 26, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "sv_logs")
        pHist.badge("Tạm dừng", x: cw - pad - 44, y: 250, w: 74, h: 26, style: .softPill, tone: .amber, tap: .toggleState, altText: "Chạy tiếp", altTone: .green)

        // 4 Đơn Tiếp Theo
        let svOrders: [(String, String, String, String, StudioSemanticTone)] = [
            ("checkmark.seal.fill", "#ORD-9821 · Like Bài Viết FB", "500/500 · 7.500đ", "Hoàn thành", .green),
            ("arrow.triangle.2.circlepath", "#ORD-9819 · Mem Telegram", "200/500 · 17.500đ", "Đang chạy", .cyan),
            ("checkmark.seal.fill", "#ORD-9815 · View Video IG", "10K/10K · 80.000đ", "Hoàn thành", .green),
            ("xmark.circle.fill", "#ORD-9808 · Mắt Live FB", "0/200 · Hoàn 12.000đ", "Hoàn tiền", .red)
        ]
        for (i, o) in svOrders.enumerated() {
            let oy = 336.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: oy, w: fullW, h: 72, radius: 14, tap: .openSheet, targetPage: "sv_sh_detail")
            pHist.icon(o.0, x: pad + 33, y: oy, size: 20, tone: o.4)
            pHist.badge(o.1, x: pad + 150, y: oy - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sv_sh_detail")
            pHist.badge(o.2, x: pad + 138, y: oy + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHist.badge(o.3, x: cw - pad - 50, y: oy, w: 82, h: 22, style: .softPill, tone: o.4)
        }
        addServiceDock(pHist, active: 2)

        // =====================================================================
        // 4. NẠP TIỀN VIETQR TỰ ĐỘNG (CUỘN DỌC 740pt + MỆNH GIÁ VUỐT NGANG!)
        // =====================================================================
        let pTop = PageCraft(
            id: "sv_topup", name: "Nạp Tiền QR",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pTop, title: "Nạp tiền tự động", rightBadge: "Auto 10s")

        let topChips = ["50K", "100K", "200K", "500K", "1TR", "2TR"]
        for (i, tc) in topChips.enumerated() {
            let tx = pad + 42.0 + Double(i) * 82.0
            pTop.badge(tc, x: tx, y: 82, w: 72, h: 28, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, hScroll: "sv_topup_amts", radio: "sv_top_amt", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill)
        }

        pTop.frame(.receiptCard, x: midX, y: 266, w: fullW, h: 312, radius: 18)
        pTop.badge("MB Bank · VietQR 24/7", x: midX, y: 132, w: 180, h: 22, style: .plainText, tone: .cyan)
        pTop.frame(.qrMiniBox, x: midX, y: 224, w: 140, h: 140)
        pTop.badge("Nội dung CK: NAPPRO8824", x: midX, y: 334, w: 208, h: 26, style: .softPill, tone: .amber, tap: .showToast, toast: "Đã sao chép NAPPRO8824 ✓")
        pTop.badge("Sao chép STK", x: pad + 78, y: 382, w: 112, h: 32, style: .outlinePill, tone: .cyan, tap: .showToast, toast: "Đã sao chép STK MB Bank ✓")
        pTop.badge("Tôi đã chuyển", x: cw - pad - 78, y: 382, w: 118, h: 32, style: .solidPill, tone: .accent, tap: .showToast, toast: "Hệ thống đang kiểm tra giao dịch...")

        pTop.badge("Lịch sử nạp gần đây", x: pad + 78, y: 454, w: 150, h: 20, style: .plainText, tone: .neutral)
        pTop.frame(.richRow, x: midX, y: 508, w: fullW, h: 66, radius: 14)
        pTop.icon("creditcard.fill", x: pad + 32, y: 508, size: 20, tone: .green)
        pTop.badge("MB Bank · Auto VietQR", x: pad + 144, y: 496, w: 162, h: 19, style: .plainText, tone: .neutral)
        pTop.badge("25/12 · Thành công", x: pad + 132, y: 520, w: 138, h: 16, style: .plainText, tone: .muted)
        pTop.badge("+500.000đ", x: cw - pad - 50, y: 508, w: 86, h: 22, style: .softPill, tone: .green)

        pTop.frame(.richRow, x: midX, y: 586, w: fullW, h: 66, radius: 14)
        pTop.icon("creditcard.fill", x: pad + 32, y: 586, size: 20, tone: .cyan)
        pTop.badge("Vietcombank · Auto", x: pad + 138, y: 574, w: 150, h: 19, style: .plainText, tone: .neutral)
        pTop.badge("22/12 · Thành công", x: pad + 132, y: 598, w: 138, h: 16, style: .plainText, tone: .muted)
        pTop.badge("+200.000đ", x: cw - pad - 50, y: 586, w: 86, h: 22, style: .softPill, tone: .green)

        addServiceDock(pTop, active: 0)

        // =====================================================================
        // 5. BẢNG GIÁ & CẤP BẬC VIP
        // =====================================================================
        let pPrice = PageCraft(
            id: "sv_pricing", name: "Bảng Giá VIP",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addServiceTopBar(pPrice, title: "Bảng giá & Cấp bậc")

        pPrice.frame(.heroCard, x: midX, y: 132, w: fullW, h: 122, radius: 16)
        pPrice.icon("crown.fill", x: pad + 26, y: 94, size: 22, tone: .amber)
        pPrice.badge("Hạng CTV VIP · Giảm 15%", x: pad + 136, y: 94, w: 184, h: 22, style: .plainText, tone: .amber)
        pPrice.frame(.progressThin, x: midX, y: 134, w: fullW - 28, h: 12, motion: .progressRun)
        pPrice.badge("Nạp thêm 2.15M lên Đại Lý (-25%)", x: pad + 126, y: 166, w: 224, h: 18, style: .plainText, tone: .muted)

        let prices: [(String, String, String, StudioSemanticTone)] = [
            ("hand.thumbsup.fill", "Facebook Like Bài Viết", "15đ / lượt", .accent),
            ("play.circle.fill", "TikTok View Video Nhanh", "8đ / lượt", .cyan),
            ("person.2.fill", "TikTok Follow Thật", "38đ / lượt", .red),
            ("paperplane.fill", "Telegram Member Kênh", "35đ / lượt", .cyan),
            ("heart.fill", "Instagram Follow VIP", "42đ / lượt", .purple)
        ]
        for (i, pr) in prices.enumerated() {
            let py = 242.0 + Double(i) * 74.0
            pPrice.frame(.singleRow, x: midX, y: py, w: fullW, h: 62, radius: 14, tap: .navigatePage, targetPage: "sv_order")
            pPrice.icon(pr.0, x: pad + 24, y: py, size: 20, tone: pr.3)
            pPrice.badge(pr.1, x: pad + 132, y: py, w: 178, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sv_order")
            pPrice.badge(pr.2, x: cw - pad - 54, y: py, w: 88, h: 24, style: .softPill, tone: pr.3)
        }
        addServiceDock(pPrice, active: 0)

        // =====================================================================
        // 6. NHẬT KÝ CHẠY LIVE (EXECUTION LOGS)
        // =====================================================================
        let pLogs = PageCraft(id: "sv_logs", name: "Nhật Ký Live", builtHeight: ch, topBleed: true, bottomBleed: true)
        addServiceTopBar(pLogs, title: "Nhật ký chạy Live", rightBadge: "LIVE")

        pLogs.frame(.heroCard, x: midX, y: 116, w: fullW, h: 92, radius: 16)
        pLogs.badge("#ORD-9824 · Follow TikTok", x: pad + 114, y: 94, w: 196, h: 20, style: .plainText, tone: .neutral)
        pLogs.badge("68%", x: cw - pad - 34, y: 94, w: 46, h: 22, style: .softPill, tone: .cyan)
        pLogs.frame(.progressThin, x: midX, y: 132, w: fullW - 28, h: 12, motion: .progressRun)

        pLogs.frame(.sunkenPanel, x: midX, y: 314, w: fullW, h: 268, radius: 16)
        let logLines: [(String, StudioSemanticTone)] = [
            ("[13:30:02] Khởi tạo phiên #ORD-9824", .muted),
            ("[13:30:04] Kết nối SV3 · Ping 22ms ✓", .green),
            ("[13:30:09] Bắt đầu chạy · Delay 5 giây", .cyan),
            ("[13:30:15] Hoàn tất đợt 1: +220 follow", .green),
            ("[13:30:22] Hoàn tất đợt 2: +460 follow", .green),
            ("[13:30:28] Đang chạy đợt 3 · 680/1000", .amber)
        ]
        for (i, ll) in logLines.enumerated() {
            pLogs.badge(ll.0, x: midX, y: 208.0 + Double(i) * 38.0, w: fullW - 24, h: 20, style: .plainText, tone: ll.1)
        }

        let halfW = (fullW - 10) / 2.0
        pLogs.badge("Tạm dừng", x: pad + halfW / 2, y: dockY - 62, w: halfW, h: 44, style: .outlinePill, tone: .amber, tap: .toggleState, altText: "Chạy tiếp", altTone: .green, pin: .bottom)
        pLogs.badge("Sao chép Log", x: cw - pad - halfW / 2, y: dockY - 62, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã sao chép nhật ký chạy ✓", pin: .bottom)
        addServiceDock(pLogs, active: 2)

        // =====================================================================
        // 7. THÔNG BÁO HỆ THỐNG
        // =====================================================================
        let pNoti = PageCraft(id: "sv_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        addServiceTopBar(pNoti, title: "Thông báo")
        pNoti.badge("Thử TB Đơn Hoàn Thành", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "sv_logs", altText: "Đơn #ORD-9824 đã hoàn thành 100%", altTone: .green, toast: "Đã tăng đủ 1.000/1.000 Follow TikTok · Chạm xem Log", pin: .bottom)

        let svNotis = [
            ("Đơn #ORD-9821 đã hoàn thành 100%", "Vừa xong · Đơn hàng", "sv_history"),
            ("Cộng +500.000đ qua MB Bank Auto", "18 phút trước · Nạp tiền", "sv_topup"),
            ("Mở mới SV3 TikTok siêu tốc 18đ", "Hôm nay · Hệ thống", "sv_pricing"),
            ("Phiên #ORD-9824 đạt tiến độ 68%", "Hôm nay · Log Live", "sv_logs")
        ]
        for (i, n) in svNotis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: n.2)
            pNoti.icon("bell.badge.fill", x: pad + 33, y: ny, size: 20, tone: i == 0 ? .green : .cyan)
            pNoti.badge(n.0, x: pad + 172, y: ny - 10, w: 214, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 146, y: ny + 14, w: 162, h: 16, style: .plainText, tone: .muted)
        }
        addServiceDock(pNoti, active: 0)

        // =====================================================================
        // 8. TÀI KHOẢN & API KEY
        // =====================================================================
        let pAcc = PageCraft(
            id: "sv_account", name: "Tài Khoản",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("ID #8824 · CTV VIP", x: pad + 130, y: 60, w: 132, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("VIP", x: cw - pad - 34, y: 44, w: 50, h: 24, style: .solidPill, tone: .amber, pin: .top)
        pAcc.badge("Đã xác thực", x: pad + 124, y: 84, w: 106, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        let accRows: [(String, String, StudioSemanticTone, String)] = [
            ("Lịch sử nạp tiền VietQR", "wallet.pass.fill", .green, "sv_topup"),
            ("Bảng giá & Cấp bậc VIP", "tag.fill", .amber, "sv_pricing"),
            ("Nhật ký chạy trực tiếp", "terminal.fill", .cyan, "sv_logs"),
            ("Hỗ trợ Telegram 24/7", "headphones", .accent, "sv_noti")
        ]
        for (i, r) in accRows.enumerated() {
            let ry = 154.0 + Double(i) * 64.0
            pAcc.frame(.singleRow, x: midX, y: ry, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: r.3)
            pAcc.icon(r.1, x: pad + 24, y: ry, size: 19, tone: r.2)
            pAcc.badge(r.0, x: pad + 136, y: ry, w: 178, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: r.3)
            pAcc.icon("chevron.right", x: cw - pad - 18, y: ry, size: 14, tone: .muted)
        }

        pAcc.frame(.singleRow, x: midX, y: 410, w: fullW, h: 54, radius: 14)
        pAcc.icon("key.fill", x: pad + 24, y: 410, size: 19, tone: .amber)
        pAcc.badge("API Key: sk_live_••••88", x: pad + 134, y: 410, w: 174, h: 20, style: .plainText, tone: .cyan, tap: .toggleState, altText: "API Key: Đã sao chép ✓", altTone: .green)
        pAcc.icon("doc.on.doc.fill", x: cw - pad - 20, y: 410, size: 18, tone: .muted, tap: .showToast, toast: "Đã sao chép API Key ✓")

        pAcc.frame(.singleRow, x: midX, y: 474, w: fullW, h: 54, radius: 14)
        pAcc.icon("bell.badge.fill", x: pad + 24, y: 474, size: 19, tone: .cyan)
        pAcc.badge("Báo khi đơn hoàn thành", x: pad + 132, y: 474, w: 172, h: 20, style: .plainText, tone: .neutral)
        pAcc.frame(.switchToggle, x: cw - pad - 36, y: 474, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pAcc.badge("Đăng xuất", x: midX, y: 556, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sv_home", altText: "Đăng xuất Dịch Vụ Pro?", toast: "Xác nhận kết thúc phiên đăng nhập hiện tại.")
        addServiceDock(pAcc, active: 3)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shSrv = PageCraft(id: "sv_sh_server", name: "Chọn Server", kind: .sheet, sheetHeight: 340)
        shSrv.badge("Chọn máy chủ chạy đơn", x: pad + 96, y: 34, w: 174, h: 22, style: .plainText, tone: .neutral)
        shSrv.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srvList: [(String, String, String, StudioSemanticTone)] = [
            ("bolt.fill", "SV3 · Nhanh · 18đ", "Online", .cyan),
            ("shield.fill", "SV5 · Bảo hành · 32đ", "Online", .green),
            ("crown.fill", "SV8 · VIP Thật · 45đ", "Online", .amber),
            ("pause.circle.fill", "SV1 · Giá rẻ · 12đ", "Bảo trì", .red)
        ]
        for (i, s) in srvList.enumerated() {
            let sy = 92.0 + Double(i) * 58.0
            shSrv.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: i == 3 ? .showErrorAlert : .goBack, toast: i == 3 ? "Máy chủ SV1 đang bảo trì định kỳ. Vui lòng chọn SV3 hoặc SV5 đang Online." : "Đã chọn \(s.1)")
            shSrv.icon(s.0, x: pad + 24, y: sy, size: 18, tone: s.3)
            shSrv.badge(s.1, x: pad + 128, y: sy, w: 168, h: 20, style: .plainText, tone: .neutral, tap: .goBack)
            shSrv.badge(s.2, x: cw - pad - 46, y: sy, w: 72, h: 22, style: .dotPill, tone: i == 3 ? .amber : .green)
        }

        let shConf = PageCraft(id: "sv_sh_confirm", name: "Xác Nhận Đơn", kind: .sheet, sheetHeight: 330)
        shConf.badge("Xác nhận tạo đơn mới", x: pad + 92, y: 34, w: 170, h: 22, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 132, w: fullW, h: 120, radius: 14)
        shConf.badge("Dịch vụ: Follow TikTok · SV3", x: pad + 116, y: 98, w: 206, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Số lượng: 1.000 · Delay 5s", x: pad + 110, y: 130, w: 194, h: 18, style: .plainText, tone: .muted)
        shConf.badge("Tổng trừ ví: 18.000đ", x: pad + 96, y: 164, w: 168, h: 22, style: .plainText, tone: .cyan)
        shConf.badge("Thiếu số dư", x: pad + halfW / 2, y: 248, w: halfW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "sv_topup", altText: "Số dư ví không đủ", toast: "Cần tối thiểu 18.000đ để chạy đơn này. Nạp tự động qua VietQR 10s?", syncText: "Nạp VietQR")
        shConf.badge("Chạy Ngay", x: cw - pad - halfW / 2, y: 248, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "sv_logs", altText: "Đang đẩy đơn lên SV3...", toast: "Đơn #ORD-9825 đã bắt đầu chạy ✓")

        let shDet = PageCraft(id: "sv_sh_detail", name: "Chi Tiết Đơn", kind: .sheet, sheetHeight: 360)
        shDet.badge("Chi tiết #ORD-9824", x: pad + 82, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shDet.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shDet.frame(.receiptCard, x: midX, y: 166, w: fullW, h: 186, radius: 16)
        shDet.badge("Đang chạy · 680/1.000", x: pad + 96, y: 106, w: 164, h: 24, style: .dotPill, tone: .cyan, motion: .pulse)
        shDet.badge("Bảo hành", x: cw - pad - 54, y: 106, w: 84, h: 24, style: .softPill, tone: .green)
        shDet.frame(.progressThin, x: midX, y: 194, w: fullW - 32, h: 12, motion: .progressRun)
        shDet.badge("SV3 · Delay 5s · 18.000đ", x: midX, y: 226, w: 206, h: 18, style: .plainText, tone: .muted)
        shDet.badge("Xem Log Live", x: pad + halfW / 2, y: 298, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sv_logs")
        shDet.badge("Hoàn tiền", x: cw - pad - halfW / 2, y: 298, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sv_history", altText: "Yêu cầu hoàn tiền?", toast: "Hệ thống sẽ hoàn số lượng chưa chạy về ví.")

        return [
            pHome.build(), pOrd.build(), pHist.build(), pTop.build(),
            pPrice.build(), pLogs.build(), pNoti.build(), pAcc.build(),
            shSrv.build(), shConf.build(), shDet.build()
        ]
    }

}
