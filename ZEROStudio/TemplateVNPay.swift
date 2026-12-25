import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // H. VNPAY QR 1-1 TRÀN VIỀN — 12 MÀN HÌNH + 3 BẢNG TRƯỢT (VNPAY TAXI + VNSHOP + SOFT OTP!)
    // =========================================================================
    static func buildVNPayApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addVNPayDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "vn_home"),
                ("gift.fill", "Ưu đãi", "vn_deals"),
                ("qrcode.viewfinder", "VNPAY-QR", "vn_scan"),
                ("clock.arrow.circlepath", "Lịch sử", "vn_hist"),
                ("gearshape.fill", "Cài đặt", "vn_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(
                        it.0, x: midX, y: dockY - 12, size: 24,
                        tone: .onColor,
                        tap: active == 2 ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                } else {
                    p.icon(
                        it.0, x: ix, y: dockY + 2, size: 20,
                        tone: active == idx ? .accent : .muted,
                        tap: active == idx ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                    p.badge(
                        it.1, x: ix, y: dockY + 21, w: step - 2, h: 14,
                        style: .plainText,
                        tone: active == idx ? .accent : .muted,
                        tap: active == idx ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                }
            }
        }

        func addVNPayTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 36, y: 27, w: 66, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ VÍ VNPAY 1-1 (THẺ VÍ ĐỎ-XANH · 4 Ô LỐI TẮT · CỤM TAXI & DU LỊCH ĐẦU TRANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "vn_home", name: "VNPAY · Trang Chủ",
            contentHeight: 1120, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Thanh Đầu Trang VNPAY: Avatar + Lời Chào + eKYC + Tìm Kiếm + Chuông
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarSmall, x: pad + 16, y: 27, w: 32, h: 32, border: .none, tap: .navigatePage, targetPage: "vn_account", pin: .top)
        pHome.badge("Huỳnh Nguyên", x: pad + 88, y: 20, w: 112, h: 18, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "vn_account", pin: .top)
        pHome.badge("eKYC · Đã định danh", x: pad + 98, y: 38, w: 132, h: 15, style: .plainText, tone: .green, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "vn_vnshop", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "vn_hist", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Nền Xanh Navy Nối + Thẻ Ví VNPAY Ngang Có Nút Đỏ VNPAY-QR Đặc Trưng
        pHome.frame(.headerBar, x: midX, y: 84, w: cw, h: 72, accent: true, radius: 22, border: .none)

        pHome.frame(.heroCard, x: midX, y: 118, w: fullW, h: 98, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Số dư Ví VNPAY", x: pad + 60, y: 88, w: 108, h: 17, style: .plainText, tone: .muted)
        pHome.badge("Soft OTP", x: cw - pad - 48, y: 88, w: 78, h: 20, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill", tap: .navigatePage, targetPage: "vn_otp")
        let vnBalId = pHome.badge("6.340.000đ", id: "vn_home_bal", x: pad + 72, y: 118, w: 132, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 148, y: 118, size: 19, tone: .muted, tap: .toggleState, targetPiece: vnBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("Nạp ví", x: cw - pad - 118, y: 146, w: 72, h: 26, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm")
        pHome.badge("VNPAY-QR", x: cw - pad - 48, y: 146, w: 86, h: 26, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "vn_scan")
        pHome.badge("Ví Gia Đình · 3 TV", x: pad + 78, y: 146, w: 132, h: 22, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "vn_account")

        // (C) Hàng 4 Ô Vuông Lối Tắt Nhanh Kiểu VNPAY (Khác Hẳn MoMo & ZaloPay!)
        let scGap = 8.0
        let scW = (fullW - scGap * 3) / 4.0
        let vnShortcuts: [(String, String, StudioSemanticTone, String)] = [
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "vn_transfer"),
            ("iphone", "Nạp ĐT", .accent, "vn_sh_confirm"),
            ("bolt.fill", "Hóa đơn", .amber, "vn_sh_confirm"),
            ("qrcode", "QR Nhận", .red, "vn_myqr")
        ]
        for (i, s) in vnShortcuts.enumerated() {
            let sx = pad + Double(i) * (scW + scGap) + scW / 2.0
            let isSheet = s.3.hasPrefix("vn_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pHome.frame(.shortcutTile, x: sx, y: 214, w: scW, h: 68, radius: 14, tap: act, targetPage: s.3)
            pHome.icon(s.0, x: sx, y: 202, size: 21, tone: s.2)
            pHome.badge(s.1, x: sx, y: 232, w: scW - 4, h: 15, style: .plainText, tone: .neutral)
        }

        // (D) ĐẶC SẢN VNPAY ĐẶT NGAY TRÊN ĐẦU: ĐI LẠI & DU LỊCH (2 CỘT NỔI BẬT!)
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.badge("Đi lại & Du lịch", x: pad + 62, y: 278, w: 124, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Ưu đãi 40%", x: cw - pad - 44, y: 278, w: 82, h: 20, style: .softPill, tone: .red, tap: .navigatePage, targetPage: "vn_deals")

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 344, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "vn_taxi")
        pHome.icon("car.fill", x: pad + 26, y: 316, size: 22, tone: .accent)
        pHome.badge("-40%", x: pad + halfW - 34, y: 316, w: 50, h: 20, style: .solidPill, tone: .red)
        pHome.badge("VNPAY Taxi", x: pad + halfW / 2, y: 348, w: halfW - 14, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xanh SM · Mai Linh", x: pad + halfW / 2, y: 372, w: halfW - 14, h: 16, style: .plainText, tone: .muted)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 344, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "vn_travel")
        pHome.icon("airplane", x: cw - pad - halfW + 26, y: 316, size: 22, tone: .cyan)
        pHome.badge("-100K", x: cw - pad - 36, y: 316, w: 54, h: 20, style: .softPill, tone: .cyan)
        pHome.badge("Vé Bay & KS", x: cw - pad - halfW / 2, y: 348, w: halfW - 14, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Đặt vé 24/7 giá tốt", x: cw - pad - halfW / 2, y: 372, w: halfW - 14, h: 16, style: .plainText, tone: .muted)

        // (E) Lưới 4×2 Hệ Sinh Thái VNPAY (VnShop · Vé Phim · Giao Hàng · NH...)
        pHome.frame(.tallContainer, x: midX, y: 498, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let vnRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bag.fill", "VnShop", .red, "vn_vnshop"),
                ("ticket.fill", "Vé phim", .red, "vn_travel"),
                ("building.2.fill", "Khách sạn", .accent, "vn_travel"),
                ("shippingbox.fill", "Giao hàng", .green, "vn_taxi")
            ],
            [
                ("figure.run", "Thể thao", .green, "vn_deals"),
                ("gift.fill", "Ưu đãi", .red, "vn_deals"),
                ("building.columns.fill", "Liên kết NH", .accent, "vn_sh_source"),
                ("ellipsis.circle.fill", "Xem thêm", .muted, "vn_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 454.0 + Double(r) * 78.0
            for c in 0..<4 {
                let it = vnRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("vn_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
            }
        }

        // (F) Dải Banner Hệ Sinh Thái VNPAY Vuốt Ngang
        pHome.badge("Hệ sinh thái VNPAY", x: pad + 72, y: 612, w: 142, h: 20, style: .plainText, tone: .neutral)
        let banW = 288.0
        let banY = 682.0
        let vnBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Quét VNPAY-QR · Giảm 50K", "Áp dụng tại 350.000+ điểm bán", "QR", .red, "vn_scan"),
            ("VNPAY Taxi · Giảm Đến 40%", "Xanh SM · Mai Linh · G7 · Be", "TAXI", .accent, "vn_taxi"),
            ("VnShop · Hàng Chính Hãng", "Freeship 0đ + Voucher 100K", "SHOP", .red, "vn_vnshop")
        ]
        for (i, b) in vnBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 106, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "vn_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 44, y: banY - 26, w: 64, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "vn_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, hScroll: "vn_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "vn_home_banners")
        }

        // (G) Dải Mã Giảm VNPAY-QR Vuốt Ngang
        pHome.badge("Mã giảm VNPAY-QR", x: pad + 72, y: 762, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 762, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vn_deals")

        let vouW = 296.0
        let vouY = 822.0
        let vnVouchers: [(String, String, StudioSemanticTone)] = [
            ("Nhập VNPAY50 · Giảm 50K", "VNPAY-QR", .red),
            ("Giảm 40K đặt VNPAY Taxi", "Taxi", .accent),
            ("Giảm 100K Vé Máy Bay", "Du lịch", .cyan)
        ]
        for (i, v) in vnVouchers.enumerated() {
            let vx = pad + vouW / 2.0 + Double(i) * (vouW + 10.0)
            pHome.frame(.voucherTicket, x: vx, y: vouY, w: vouW, h: 76, radius: 14, hScroll: "vn_home_vouchers")
            pHome.badge(v.0, x: vx + 34, y: vouY - 14, w: 194, h: 18, style: .plainText, tone: .neutral, hScroll: "vn_home_vouchers")
            pHome.badge(v.1, x: vx - 22, y: vouY + 14, w: 82, h: 20, style: .softPill, tone: v.2, hScroll: "vn_home_vouchers")
            pHome.badge("Lưu mã", x: vx + vouW / 2.0 - 42, y: vouY + 14, w: 68, h: 24, style: .solidPill, tone: .red, tap: .toggleState, altText: "Dùng ngay", altTone: .green, hScroll: "vn_home_vouchers")
        }

        // (H) Giao Dịch VNPAY-QR Gần Đây
        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 904, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 904, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vn_hist")
        pHome.frame(.richRow, x: midX, y: 962, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "vn_receipt")
        pHome.icon("qrcode.viewfinder", x: pad + 28, y: 962, size: 20, tone: .red)
        pHome.badge("VNPAY-QR · WinMart+", x: pad + 136, y: 950, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("25/12/2026 · Giảm 20K", x: pad + 136, y: 974, w: 162, h: 16, style: .plainText, tone: .green)
        pHome.badge("-185.000đ", x: cw - pad - 48, y: 962, w: 82, h: 22, style: .plainText, tone: .red)

        addVNPayDock(pHome, active: 0)

        // =====================================================================
        // 2. QUÉT VNPAY-QR (CAMERA TỐI TRÀN VIỀN 100%!)
        // =====================================================================
        let pScan = PageCraft(id: "vn_scan", name: "Quét VNPAY-QR", builtHeight: ch, topBleed: false, bottomBleed: true)
        let vnCamH = max(720.0, ch + 180.0)
        pScan.frame(.tallContainer, x: midX, y: vnCamH / 2.0 - 40.0, w: cw, h: vnCamH, radius: 0, border: .none, surface: .sunken)

        pScan.icon("chevron.left", x: pad + 12, y: 28, size: 20, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã VNPAY-QR", x: midX, y: 28, w: 168, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 28, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, toast: "Đã bật/tắt đèn Flash", pin: .top)

        pScan.frame(.qrMiniBox, x: midX, y: 196, w: 184, h: 184, radius: 22)
        pScan.frame(.progressThin, x: midX, y: 196, w: 176, h: 6, motion: .progressRun)
        pScan.badge("Nhập VNPAY50 giảm ngay 50K tại quầy", x: midX, y: 318, w: 256, h: 26, style: .solidPill, tone: .red)

        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 396, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh VNPAY-QR từ máy")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 396, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh VNPAY-QR từ máy")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 432, w: 72, h: 16, style: .plainText, tone: .onColor)

        pScan.frame(.circleIcon, x: midX, y: 396, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "vn_myqr")
        pScan.icon("qrcode", x: midX, y: 396, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "vn_myqr")
        pScan.badge("QR Nhận tiền", x: midX, y: 432, w: 94, h: 16, style: .plainText, tone: .onColor)

        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 396, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "vn_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 396, size: 20, tone: .green, tap: .openSheet, targetPage: "vn_sh_source")
        pScan.badge("Ngân hàng", x: cw - pad - s3 * 0.5, y: 432, w: 84, h: 16, style: .plainText, tone: .onColor)

        pScan.badge("Mô phỏng Quét VNPAY-QR", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)
        addVNPayDock(pScan, active: 2)

        // =====================================================================
        // 3. MÃ QR NHẬN TIỀN VNPAY
        // =====================================================================
        let pQr = PageCraft(id: "vn_myqr", name: "QR Nhận Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pQr, title: "Mã QR Nhận Tiền")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("Ví VNPAY · VietQR 24/7", x: midX, y: 128, w: 182, h: 18, style: .plainText, tone: .accent)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Miễn phí nhận từ 40+ ngân hàng", x: midX, y: 334, w: 218, h: 24, style: .softPill, tone: .green)
        pQr.badge("Tải QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu ảnh mã VNPAY-QR ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK Ví VNPAY ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã mở bảng chia sẻ QR ✓")
        addVNPayDock(pQr, active: 2)

        // =====================================================================
        // 4. CHUYỂN TIỀN 24/7
        // =====================================================================
        let pTr = PageCraft(id: "vn_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pTr, title: "Chuyển tiền 24/7", rightBadge: "Miễn phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm SĐT Ví VNPAY, số tài khoản...")

        let contacts = ["Minh Tuấn", "Phương Anh", "Gia Huy", "Thanh Nga", "Bố"]
        for (i, name) in contacts.enumerated() {
            let ax = pad + 32.0 + Double(i) * 74.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(name)", hScroll: "vn_tr_contacts")
            pTr.badge(name, x: ax, y: 224, w: 68, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "vn_tr_contacts")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let vnTrAmtId = pTr.badge("200.000đ", id: "vn_tr_amt_lbl", x: pad + 74, y: 304, w: 124, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nội dung chuyển tiền...")

        let amts = [("100K", "100.000đ"), ("200K", "200.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("2TR", "2.000.000đ"), ("5TR", "5.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 42.0 + Double(i) * 84.0
            pTr.badge(a.0, x: cx, y: 402, w: 74, h: 30, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vnTrAmtId, hScroll: "vn_tr_amts", radio: "vn_tr_amt", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("10TR (Thiếu)", x: pad + 42.0 + 6.0 * 84.0 + 18.0, y: 402, w: 108, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "vn_sh_source", altText: "Số dư Ví VNPAY không đủ", toast: "Số dư 6.340.000đ không đủ chuyển 10.000.000đ. Chuyển sang tài khoản ngân hàng?", hScroll: "vn_tr_amts", syncText: "Đổi nguồn NH")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "vn_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 19, tone: .accent)
        pTr.badge("Nguồn tiền", x: pad + 88, y: 458, w: 84, h: 20, style: .plainText, tone: .muted)
        pTr.badge("Ví VNPAY · 6.34M", x: cw - pad - 88, y: 458, w: 128, h: 20, style: .plainText, tone: .neutral)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)
        addVNPayDock(pTr, active: 0)

        // =====================================================================
        // 5. VNPAY TAXI (FULL-BLEED MAP + CHỌN HÃNG XANH SM / MAI LINH!)
        // =====================================================================
        let pTaxi = PageCraft(id: "vn_taxi", name: "VNPAY Taxi", builtHeight: ch, topBleed: false, bottomBleed: true)
        let mapH = max(620.0, ch + 180.0)
        pTaxi.frame(.mapCanvas, x: midX, y: mapH / 2.0 - 40.0, w: cw, h: mapH, radius: 0, border: .none)
        pTaxi.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pTaxi.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pTaxi.badge("VNPAY Taxi", x: midX, y: 34, w: 112, h: 28, style: .solidPill, tone: .accent, pin: .top)
        pTaxi.frame(.circleIcon, x: cw - pad - 20, y: ch - 404, w: 38, h: 38, border: .none, surface: .shadow, tap: .showToast, toast: "Về vị trí hiện tại", pin: .bottom)
        pTaxi.icon("scope", x: cw - pad - 20, y: ch - 404, size: 19, tone: .accent, tap: .showToast, toast: "Về vị trí hiện tại", pin: .bottom)

        pTaxi.frame(.tallContainer, x: midX, y: ch - 190, w: cw, h: 380, radius: 22, border: .thin, surface: .flat, pin: .bottom)
        let vnTaxiBtnId = "vn_taxi_book_btn"
        let taxis: [(String, String, String, String, Bool)] = [
            ("Taxi 4 chỗ · Xanh SM", "3 phút · Xe điện êm ái", "54.000đ", "Đặt Xanh SM · 34.000đ", true),
            ("Taxi 4 chỗ · Mai Linh", "4 phút · Giá cố định", "59.000đ", "Đặt Mai Linh · 39.000đ", false),
            ("Taxi 7 chỗ · Gia đình", "5 phút · Rộng rãi", "72.000đ", "Đặt Taxi 7 chỗ · 52.000đ", false)
        ]
        for (i, tx) in taxis.enumerated() {
            let ty = ch - 322.0 + Double(i) * 66.0
            pTaxi.frame(.singleRow, x: midX, y: ty, w: fullW, h: 56, radius: 14, border: tx.4 ? .bold : .thin, targetPiece: vnTaxiBtnId, pin: .bottom, radio: "vn_taxi_pick", isDefault: tx.4, syncText: tx.3)
            pTaxi.icon("car.fill", x: pad + 24, y: ty, size: 22, tone: tx.4 ? .cyan : .accent, pin: .bottom)
            pTaxi.badge(tx.0, x: pad + 132, y: ty - 10, w: 168, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
            pTaxi.badge(tx.1, x: pad + 126, y: ty + 12, w: 156, h: 15, style: .plainText, tone: .muted, pin: .bottom)
            pTaxi.badge(tx.2, x: cw - pad - 48, y: ty, w: 78, h: 22, style: .plainText, tone: tx.4 ? .accent : .neutral, pin: .bottom)
        }
        pTaxi.badge("Ví VNPAY", x: pad + 54, y: ch - 118, w: 94, h: 28, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_source", pin: .bottom)
        pTaxi.badge("Mã TAXI40 · -20K", x: cw - pad - 72, y: ch - 118, w: 126, h: 28, style: .softPill, tone: .red, pin: .bottom)
        pTaxi.badge("Đặt Xanh SM · 34.000đ", id: vnTaxiBtnId, x: midX, y: ch - 62, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)

        // =====================================================================
        // 6. ĐẶT VÉ MÁY BAY · TÀU · KHÁCH SẠN
        // =====================================================================
        let pTrv = PageCraft(id: "vn_travel", name: "Vé Bay & Du Lịch", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pTrv, title: "Đặt vé Máy bay · Tàu")
        pTrv.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)

        pTrv.frame(.routeTrackCard, x: midX, y: 166, w: fullW, h: 108, radius: 16)
        pTrv.badge("Hà Nội (HAN) · Nội Bài", x: pad + 134, y: 138, w: 186, h: 20, style: .plainText, tone: .neutral)
        pTrv.badge("TP.HCM (SGN) · Tân Sơn Nhất", x: pad + 148, y: 192, w: 214, h: 20, style: .plainText, tone: .accent)

        let dates = ["26/12", "27/12", "28/12", "29/12", "30/12"]
        for (i, d) in dates.enumerated() {
            let dx = pad + 44.0 + Double(i) * 86.0
            pTrv.badge(d, x: dx, y: 248, w: 78, h: 30, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vn_trv_dates", radio: "vn_trv_d", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill)
        }

        let flights = [
            ("Vietnam Airlines · 08:30", "1.450.000đ · Bay thẳng"),
            ("Vietjet Air · 11:15", "980.000đ · Giảm 100K")
        ]
        for (i, fl) in flights.enumerated() {
            let fy = 318.0 + Double(i) * 82.0
            pTrv.frame(.richRow, x: midX, y: fy, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "vn_sh_confirm")
            pTrv.icon("airplane", x: pad + 32, y: fy, size: 20, tone: .cyan)
            pTrv.badge(fl.0, x: pad + 150, y: fy - 12, w: 178, h: 19, style: .plainText, tone: .neutral)
            pTrv.badge(fl.1, x: pad + 146, y: fy + 12, w: 170, h: 16, style: .plainText, tone: .accent)
            pTrv.badge("Chọn", x: cw - pad - 38, y: fy, w: 56, h: 28, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm")
        }
        addVNPayDock(pTrv, active: 0)

        // =====================================================================
        // 7. VNSHOP MUA SẮM CHÍNH HÃNG
        // =====================================================================
        let pShop = PageCraft(
            id: "vn_vnshop", name: "VnShop",
            contentHeight: 780, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pShop.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pShop.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pShop.badge("VnShop · Chính Hãng", x: midX, y: 22, w: 174, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pShop.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm hàng chính hãng trên VnShop...")

        let shopCats = ["Tất cả", "Công nghệ", "Gia dụng", "Sức khỏe", "Mỹ phẩm"]
        for (i, sc) in shopCats.enumerated() {
            let sx = pad + 48.0 + Double(i) * 96.0
            pShop.badge(sc, x: sx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .red, hScroll: "vn_shop_cats", radio: "vn_shop_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let pw = (fullW - 10) / 2.0
        let shopItems = [
            ("Apple Watch SE 2", "5.890.000đ"),
            ("Máy Lọc Không Khí", "2.490.000đ"),
            ("Nồi Cơm Điện Tử", "1.190.000đ"),
            ("Tai Nghe Bluetooth", "690.000đ")
        ]
        for idx in 0..<4 {
            let r = idx / 2; let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 254.0 + Double(r) * 212.0
            pShop.frame(.productCard, x: px, y: py, w: pw, h: 200, radius: 14, tap: .openSheet, targetPage: "vn_sh_confirm")
            pShop.badge("VnShop", x: px - pw / 2 + 38, y: py - 80, w: 62, h: 20, style: .solidPill, tone: .red)
            pShop.badge(shopItems[idx].0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral)
            pShop.badge(shopItems[idx].1, x: px, y: py + 66, w: pw - 12, h: 20, style: .plainText, tone: .accent)
        }
        addVNPayDock(pShop, active: 0)

        // =====================================================================
        // 8. ƯU ĐÃI VNPAY
        // =====================================================================
        let pDeals = PageCraft(
            id: "vn_deals", name: "Ưu Đãi",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pDeals.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi Ví VNPAY", x: pad + 78, y: 22, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm mã VNPAY-QR, Taxi...")

        let dealCats = ["Tất cả", "VNPAY-QR", "Taxi", "Vé bay", "VnShop"]
        for (i, d) in dealCats.enumerated() {
            let dx = pad + 48.0 + Double(i) * 96.0
            pDeals.badge(d, x: dx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .red, hScroll: "vn_deal_cats", radio: "vn_deal_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let dealRows: [(String, String, StudioSemanticTone)] = [
            ("Nhập VNPAY50 · Giảm 50K QR", "VNPAY-QR", .red),
            ("Giảm 40% đặt VNPAY Taxi", "Taxi", .accent),
            ("Giảm 100K Vé Máy Bay", "Du lịch", .cyan),
            ("Freeship 0đ VnShop Mall", "VnShop", .green),
            ("Giảm 30K Vé Xem Phim", "Giải trí", .amber)
        ]
        for (i, v) in dealRows.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pDeals.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pDeals.badge(v.0, x: pad + 174, y: vy - 12, w: 174, h: 20, style: .plainText, tone: .neutral)
            pDeals.badge(v.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: v.2)
            pDeals.badge("Lưu mã", x: cw - pad - 44, y: vy, w: 68, h: 28, style: .solidPill, tone: .red, tap: .toggleState, altText: "Dùng ngay", altTone: .green)
        }
        addVNPayDock(pDeals, active: 1)

        // =====================================================================
        // 9. LỊCH SỬ GIAO DỊCH VNPAY
        // =====================================================================
        let pHist = PageCraft(
            id: "vn_hist", name: "Lịch Sử",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: pad + 82, y: 22, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm giao dịch VNPAY...")

        let hFilters = ["Tất cả", "VNPAY-QR", "Taxi", "Chuyển tiền", "VnShop"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 50.0 + Double(i) * 100.0
            pHist.badge(hf, x: hx, y: 116, w: 92, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vn_hist_filters", radio: "vn_hist_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        pHist.frame(.heroCard, x: midX, y: 184, w: fullW, h: 78, radius: 14)
        pHist.badge("Tiền vào: +9.000.000đ", x: pad + 90, y: 168, w: 154, h: 20, style: .plainText, tone: .green)
        pHist.badge("Tiền ra: -2.660.000đ", x: pad + 86, y: 198, w: 148, h: 20, style: .plainText, tone: .red)
        pHist.badge("TB VNPAY-QR", x: cw - pad - 54, y: 184, w: 94, h: 24, style: .solidPill, tone: .red, tap: .showPushBanner, targetPage: "vn_receipt", altText: "VNPAY-QR · Thanh toán thành công", altTone: .green, toast: "-185.000đ tại WinMart+ (Đã giảm 20K mã VNPAY50)")

        let txList: [(String, String, String, String, StudioSemanticTone)] = [
            ("qrcode.viewfinder", "VNPAY-QR · WinMart+", "25/12 · Thành công", "-185.000đ", .red),
            ("car.fill", "VNPAY Taxi · Xanh SM", "24/12 · Thành công", "-34.000đ", .accent),
            ("arrow.down.left", "Nạp từ VietinBank", "23/12 · Thành công", "+3.000.000đ", .green),
            ("bag.fill", "VnShop · Tai nghe", "21/12 · Thành công", "-690.000đ", .red),
            ("airplane", "Vé máy bay HAN-SGN", "18/12 · Thành công", "-1.450.000đ", .cyan)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 278.0 + Double(i) * 82.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "vn_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 140, y: hy - 12, w: 174, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "vn_receipt")
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 48, y: hy, w: 86, h: 22, style: .plainText, tone: t.4)
        }
        addVNPayDock(pHist, active: 3)

        // =====================================================================
        // 10. XÁC THỰC SOFT OTP / PIN (BÀN PHÍM SỐ THẬT -> TỰ NHẢY BIÊN LAI!)
        // =====================================================================
        let pOtp = PageCraft(id: "vn_otp", name: "Soft OTP / PIN", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("VNPAY Soft OTP", x: midX, y: 28, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)

        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN Soft OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Soft OTP", x: midX - 54, y: 164, w: 88, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .red)

        let vnPinId = pOtp.frame(.pinCodeRow, id: "vn_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "vn_receipt", toast: "Xác thực Soft OTP thành công ✓")
        pOtp.badge("Gửi lại mã", x: midX - 66, y: 278, w: 104, h: 26, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã cấp mới mã Soft OTP ✓")
        pOtp.badge("Thử sai OTP", x: midX + 66, y: 278, w: 108, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: vnPinId, toast: "Mã Soft OTP không đúng · Vui lòng thử lại")

        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "vn_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        // =====================================================================
        // 11. BIÊN LAI VNPAY-QR
        // =====================================================================
        let pRecp = PageCraft(id: "vn_receipt", name: "Biên Lai VNPAY", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Thanh toán thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("185.000đ", x: midX, y: 148, w: 160, h: 32, style: .plainText, tone: .accent)
        pRecp.badge("VNPAY-QR · -20K", x: midX, y: 180, w: 124, h: 22, style: .softPill, tone: .red)
        pRecp.badge("Điểm chấp nhận", x: pad + 64, y: 254, w: 108, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("WinMart+ Hoàn Kiếm", x: cw - pad - 82, y: 254, w: 148, h: 20, style: .plainText, tone: .neutral)
        pRecp.badge("Nguồn tiền", x: pad + 56, y: 290, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("Ví VNPAY", x: cw - pad - 50, y: 290, w: 84, h: 20, style: .plainText, tone: .accent)
        pRecp.badge("Mã giao dịch", x: pad + 58, y: 326, w: 96, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("VN2612254418", x: cw - pad - 68, y: 326, w: 118, h: 20, style: .plainText, tone: .neutral)
        pRecp.badge("Thời gian", x: pad + 50, y: 362, w: 80, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("25/12/2026", x: cw - pad - 56, y: 362, w: 94, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Lưu biên lai", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu biên lai VNPAY ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "vn_home", pin: .bottom)

        // =====================================================================
        // 12. CÀI ĐẶT & VÍ GIA ĐÌNH
        // =====================================================================
        let pAcc = PageCraft(
            id: "vn_account", name: "Cài Đặt VNPAY",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Ví Gia Đình · 3 thành viên", x: pad + 160, y: 62, w: 192, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Đã định danh eKYC", x: pad + 146, y: 86, w: 148, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        pAcc.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "vn_sh_source")
        pAcc.icon("building.columns.fill", x: pad + 26, y: 154, size: 19, tone: .accent)
        pAcc.badge("Ngân hàng liên kết (3)", x: pad + 132, y: 154, w: 168, h: 20, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pAcc.frame(.singleRow, x: midX, y: 220, w: fullW, h: 56, radius: 14, tap: .navigatePage, targetPage: "vn_otp")
        pAcc.icon("checkmark.shield.fill", x: pad + 26, y: 220, size: 20, tone: .green)
        pAcc.badge("Cài đặt Soft OTP", x: pad + 114, y: 220, w: 136, h: 20, style: .plainText, tone: .neutral)
        pAcc.badge("Đang bật", x: cw - pad - 54, y: 220, w: 80, h: 22, style: .softPill, tone: .green)

        pAcc.frame(.singleRow, x: midX, y: 286, w: fullW, h: 54, radius: 14)
        pAcc.icon("faceid", x: pad + 26, y: 286, size: 20, tone: .green)
        pAcc.badge("Đăng nhập bằng Face ID", x: pad + 132, y: 286, w: 170, h: 20, style: .plainText, tone: .neutral)
        pAcc.frame(.switchToggle, x: cw - pad - 36, y: 286, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pAcc.frame(.singleRow, x: midX, y: 352, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài VNPAY 1900 5555 77")
        pAcc.icon("headphones", x: pad + 26, y: 352, size: 20, tone: .accent)
        pAcc.badge("Trung tâm hỗ trợ 24/7", x: pad + 130, y: 352, w: 168, h: 20, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 352, size: 14, tone: .muted)

        pAcc.badge("Đăng xuất", x: midX, y: 444, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "vn_home", altText: "Đăng xuất Ví VNPAY?", toast: "Xác nhận đăng xuất khỏi Ví VNPAY.")
        addVNPayDock(pAcc, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shConf = PageCraft(id: "vn_sh_confirm", name: "Xác Nhận VNPAY", kind: .sheet, sheetHeight: 350)
        shConf.badge("Xác nhận thanh toán", x: pad + 88, y: 34, w: 164, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shConf.frame(.singleRow, x: midX, y: 94, w: fullW, h: 54, radius: 14, tap: .openSheet, targetPage: "vn_sh_source")
        shConf.icon("wallet.pass.fill", x: pad + 24, y: 94, size: 20, tone: .accent)
        shConf.badge("Ví VNPAY · 6.340.000đ", x: pad + 130, y: 94, w: 166, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Đổi", x: cw - pad - 36, y: 94, w: 48, h: 24, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_source")

        shConf.frame(.singleRow, x: midX, y: 158, w: fullW, h: 48, radius: 14, tap: .navigatePage, targetPage: "vn_deals")
        shConf.icon("ticket.fill", x: pad + 24, y: 158, size: 19, tone: .red)
        shConf.badge("Mã giảm giá VNPAY50", x: pad + 124, y: 158, w: 164, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("-20.000đ", x: cw - pad - 48, y: 158, w: 74, h: 22, style: .softPill, tone: .red)

        shConf.badge("Tổng thanh toán: 185.000đ", x: pad + 104, y: 214, w: 196, h: 24, style: .plainText, tone: .accent)
        shConf.badge("Soft OTP", x: cw - pad - 50, y: 214, w: 80, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        shConf.badge("Xác nhận & Nhập Soft OTP", x: midX, y: 286, w: fullW - 4, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "vn_otp", altText: "Đang khởi tạo Soft OTP...")

        let shSrc = PageCraft(id: "vn_sh_source", name: "Ngân Hàng Liên Kết", kind: .sheet, sheetHeight: 330)
        shSrc.badge("Chọn nguồn tiền", x: pad + 78, y: 34, w: 140, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("wallet.pass.fill", "Ví VNPAY", "6.340.000đ", .accent, true),
            ("building.columns.fill", "VietinBank", "•••• 5501", .cyan, false),
            ("building.columns.fill", "Vietcombank", "•••• 8821", .green, false),
            ("creditcard.fill", "Agribank", "•••• 7720", .red, false)
        ]
        for (i, s) in srcs.enumerated() {
            let sy = 90.0 + Double(i) * 56.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 48, radius: 14, tap: .goBack, toast: "Đã chọn nguồn: \(s.1)")
            shSrc.icon(s.0, x: pad + 24, y: sy, size: 19, tone: s.3)
            shSrc.badge(s.1, x: pad + 98, y: sy, w: 112, h: 20, style: .plainText, tone: .neutral)
            shSrc.badge(s.2, x: cw - pad - 92, y: sy, w: 92, h: 18, style: .plainText, tone: .muted)
            shSrc.icon(s.4 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.4 ? .accent : .muted, altSymbol: s.4 ? "circle" : "checkmark.circle.fill", altTone: s.4 ? .muted : .accent, radio: "vn_src_radio", isDefault: s.4)
        }

        let shAll = PageCraft(id: "vn_sh_all", name: "Tất Cả Tiện Ích", kind: .sheet, sheetHeight: 370)
        shAll.badge("Hệ sinh thái VNPAY", x: pad + 82, y: 34, w: 156, h: 24, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let vnAllItems: [(String, String, StudioSemanticTone, String)] = [
            ("qrcode.viewfinder", "VNPAY-QR", .red, "vn_scan"),
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "vn_transfer"),
            ("car.fill", "VNPAY Taxi", .accent, "vn_taxi"),
            ("airplane", "Vé máy bay", .cyan, "vn_travel"),
            ("bag.fill", "VnShop", .red, "vn_vnshop"),
            ("ticket.fill", "Vé phim", .red, "vn_travel"),
            ("building.2.fill", "Khách sạn", .accent, "vn_travel"),
            ("shippingbox.fill", "Giao hàng", .green, "vn_taxi"),
            ("bolt.fill", "Hóa đơn", .amber, "vn_sh_confirm"),
            ("iphone", "Nạp ĐT", .accent, "vn_sh_confirm"),
            ("gift.fill", "Ưu đãi", .red, "vn_deals"),
            ("building.columns.fill", "Liên kết NH", .accent, "vn_sh_source")
        ]
        for (idx, it) in vnAllItems.enumerated() {
            let r = idx / 4; let c = idx % 4
            let sy = 96.0 + Double(r) * 84.0
            let sx = pad + 6 + svcW * (Double(c) + 0.5)
            let act: StudioTapActionType = it.3.hasPrefix("vn_sh") ? .openSheet : .navigatePage
            shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
            shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2)
            shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }

        return [
            pHome.build(), pScan.build(), pQr.build(), pTr.build(), pTaxi.build(),
            pTrv.build(), pShop.build(), pDeals.build(), pHist.build(),
            pOtp.build(), pRecp.build(), pAcc.build(),
            shConf.build(), shSrc.build(), shAll.build()
        ]
    }
}
