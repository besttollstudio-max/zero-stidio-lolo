import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // G. ZALOPAY 1-1 TRÀN VIỀN — 12 MÀN HÌNH + 3 BẢNG TRƯỢT (QR ĐA NĂNG + BÀN PHÍM PIN THẬT!)
    // =========================================================================
    static func buildZaloPayApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addZaloPayDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "zp_home"),
                ("gift.fill", "Ưu đãi", "zp_deals"),
                ("qrcode.viewfinder", "Quét QR", "zp_scan"),
                ("clock.arrow.circlepath", "Lịch sử", "zp_hist"),
                ("person.fill", "Cá nhân", "zp_profile")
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

        func addZaloPayTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 36, y: 27, w: 66, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ ZALOPAY (CUỘN DỌC 1068pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "zp_home", name: "ZaloPay · Trang Chủ",
            contentHeight: 1068, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm dịch vụ ZaloPay...")
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Hỗ trợ ZaloPay 24/7", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "zp_hist", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Khối Xanh Zalo Liền Khối Với 4 Tác Vụ Nhanh
        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.down.circle.fill", "Nạp / Rút", "zp_topup"),
            ("qrcode", "Nhận tiền", "zp_myqr"),
            ("qrcode.viewfinder", "QR Đa Năng", "zp_scan"),
            ("arrow.left.arrow.right", "Chuyển tiền", "zp_transfer")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            pHome.icon(q.0, x: qx, y: 78, size: 24, tone: .onColor, tap: .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: q.2)
        }

        // Thẻ Số Dư ZaloPay Nổi Lên Mép Xanh
        pHome.frame(.heroCard, x: midX, y: 178, w: fullW, h: 104, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Số dư ZaloPay", x: pad + 58, y: 146, w: 102, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Đã định danh", x: cw - pad - 66, y: 146, w: 108, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill", tap: .navigatePage, targetPage: "zp_profile")
        let zpBalId = pHome.badge("8.420.000đ", id: "zp_home_bal", x: pad + 76, y: 176, w: 132, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 152, y: 176, size: 19, tone: .muted, tap: .toggleState, targetPiece: zpBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+ Nạp tiền", x: cw - pad - 56, y: 176, w: 88, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "zp_topup")
        pHome.badge("Sinh lời · 15.6M (+4.2%)", x: pad + 98, y: 210, w: 170, h: 22, style: .softPill, tone: .green, tap: .navigatePage, targetPage: "zp_saving")
        pHome.badge("Tài khoản trả sau", x: cw - pad - 72, y: 210, w: 122, h: 22, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm")

        // Lưới 4×3 = 12 Dịch Vụ ZaloPay Phẳng
        pHome.frame(.tallContainer, x: midX, y: 360, w: fullW, h: 236, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let zpRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("arrow.left.arrow.right", "Chuyển tiền", .accent, "zp_transfer"),
                ("building.columns.fill", "Chuyển NH", .accent, "zp_transfer"),
                ("bolt.fill", "Hóa đơn", .amber, "zp_bills"),
                ("iphone", "Nạp ĐT", .accent, "zp_sh_confirm")
            ],
            [
                ("wifi", "Data 4G/5G", .green, "zp_sh_confirm"),
                ("heart.circle.fill", "Sinh lời", .green, "zp_saving"),
                ("sparkles", "Tích lũy", .amber, "zp_saving"),
                ("banknote.fill", "Trả góp", .cyan, "zp_bills")
            ],
            [
                ("ticket.fill", "Vé phim", .amber, "zp_deals"),
                ("airplane", "Du lịch", .cyan, "zp_deals"),
                ("gift.fill", "Ưu đãi", .red, "zp_deals"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "zp_sh_all")
            ]
        ]
        for r in 0..<3 {
            let ry = 286.0 + Double(r) * 74.0
            for c in 0..<4 {
                let it = zpRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("zp_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Dải Banner Vuốt Ngang
        pHome.badge("Khám phá ZaloPay", x: pad + 68, y: 502, w: 134, h: 20, style: .plainText, tone: .neutral)
        let banW = 288.0
        let banY = 574.0
        let zpBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Quét QR Đa Năng · Hoàn 20%", "Quét mọi mã ngân hàng & ZaloPay", "QR", .accent, "zp_scan"),
            ("Số Dư Sinh Lời +4.2%/năm", "Tiền lời cộng mỗi ngày · Rút 24/7", "Sinh lời", .green, "zp_saving"),
            ("Miễn Phí Chuyển Ngân Hàng", "Chuyển nhanh 24/7 tới 40+ ngân hàng", "0đ phí", .cyan, "zp_transfer")
        ]
        for (i, b) in zpBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 108, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "zp_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 28, w: 72, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "zp_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "zp_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "zp_home_banners")
        }

        // Dải Thẻ Quà Vuốt Ngang
        pHome.badge("Ưu đãi ZaloPay", x: pad + 60, y: 654, w: 118, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 654, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "zp_deals")

        let vouW = 296.0
        let vouY = 714.0
        let zpVouchers: [(String, String, StudioSemanticTone)] = [
            ("Giảm 40K Quét QR Đa Năng", "Hot", .red),
            ("Hoàn 15K Hóa đơn Điện EVN", "Hoàn tiền", .green),
            ("Giảm 25K Nạp Data 4G", "Mới", .accent)
        ]
        for (i, v) in zpVouchers.enumerated() {
            let vx = pad + vouW / 2.0 + Double(i) * (vouW + 10.0)
            pHome.frame(.voucherTicket, x: vx, y: vouY, w: vouW, h: 76, radius: 14, hScroll: "zp_home_vouchers")
            pHome.badge(v.0, x: vx + 34, y: vouY - 14, w: 194, h: 18, style: .plainText, tone: .neutral, hScroll: "zp_home_vouchers")
            pHome.badge(v.1, x: vx - 22, y: vouY + 14, w: 78, h: 20, style: .softPill, tone: v.2, hScroll: "zp_home_vouchers")
            pHome.badge("Thu thập", x: vx + vouW / 2.0 - 44, y: vouY + 14, w: 72, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green, hScroll: "zp_home_vouchers")
        }

        // Tài Chính 2 Cột
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.badge("Sinh lời & Tích lũy", x: pad + 72, y: 784, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "zp_saving")
        pHome.icon("heart.circle.fill", x: pad + 26, y: 824, size: 22, tone: .green)
        pHome.badge("+4.2%", x: pad + halfW - 38, y: 824, w: 58, h: 20, style: .softPill, tone: .green)
        pHome.badge("Số dư sinh lời", x: pad + halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("15.600.000đ", x: pad + halfW / 2, y: 882, w: halfW - 14, h: 18, style: .plainText, tone: .accent)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "zp_bills")
        pHome.icon("bolt.fill", x: cw - pad - halfW + 26, y: 824, size: 22, tone: .amber)
        pHome.badge("Tự động", x: cw - pad - 42, y: 824, w: 66, h: 20, style: .softPill, tone: .accent)
        pHome.badge("Hóa đơn định kỳ", x: cw - pad - halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("2 hóa đơn sắp đến", x: cw - pad - halfW / 2, y: 882, w: halfW - 14, h: 17, style: .plainText, tone: .muted)

        // Giao Dịch Gần Đây
        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 934, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 934, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "zp_hist")
        pHome.frame(.richRow, x: midX, y: 990, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "zp_receipt")
        pHome.icon("arrow.up.right", x: pad + 28, y: 990, size: 20, tone: .red)
        pHome.badge("Chuyển tiền · Bạn Zalo", x: pad + 136, y: 978, w: 162, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "zp_receipt")
        pHome.badge("25/12/2026 · Thành công", x: pad + 136, y: 1002, w: 162, h: 16, style: .plainText, tone: .muted)
        pHome.badge("-350.000đ", x: cw - pad - 48, y: 990, w: 82, h: 22, style: .plainText, tone: .red)

        addZaloPayDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN ZALO / NGÂN HÀNG
        // =====================================================================
        let pTr = PageCraft(id: "zp_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addZaloPayTopBar(pTr, title: "Chuyển tiền 24/7", rightBadge: "Miễn phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm bạn Zalo, SĐT, ngân hàng...")

        let friends = ["Hoàng Nam", "Thảo Vy", "Đức Anh", "Thu Hà", "Quốc Bảo", "Lan Anh"]
        for (i, name) in friends.enumerated() {
            let ax = pad + 32.0 + Double(i) * 74.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(name)", hScroll: "zp_tr_friends")
            pTr.badge(name, x: ax, y: 224, w: 68, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "zp_tr_friends")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let zpTrAmtId = pTr.badge("350.000đ", id: "zp_tr_amt_lbl", x: pad + 74, y: 304, w: 124, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nhập lời nhắn gửi bạn Zalo...")

        let amts = [("50K", "50.000đ"), ("100K", "100.000đ"), ("200K", "200.000đ"), ("350K", "350.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 42.0 + Double(i) * 84.0
            pTr.badge(a.0, x: cx, y: 402, w: 74, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: zpTrAmtId, hScroll: "zp_tr_amts", radio: "zp_tr_amt", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("10TR (Thiếu)", x: pad + 42.0 + 6.0 * 84.0 + 18.0, y: 402, w: 108, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "zp_topup", altText: "Số dư ZaloPay không đủ", toast: "Bạn thiếu 1.580.000đ để chuyển 10.000.000đ. Nạp thêm từ ngân hàng liên kết?", hScroll: "zp_tr_amts", syncText: "Nạp tiền ngay")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "zp_sh_source")
        pTr.icon("creditcard.fill", x: pad + 24, y: 458, size: 20, tone: .accent)
        pTr.badge("Nguồn tiền", x: pad + 88, y: 458, w: 84, h: 20, style: .plainText, tone: .muted)
        pTr.badge("ZaloPay · 8.42M", x: cw - pad - 88, y: 458, w: 124, h: 20, style: .plainText, tone: .neutral)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm", pin: .bottom)
        addZaloPayDock(pTr, active: 0)

        // =====================================================================
        // 3. NẠP / RÚT TIỀN
        // =====================================================================
        let pTop = PageCraft(id: "zp_topup", name: "Nạp / Rút Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addZaloPayTopBar(pTop, title: "Nạp / Rút tiền")
        pTop.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40)

        pTop.frame(.heroCard, x: midX, y: 198, w: fullW, h: 158, radius: 16)
        pTop.badge("Số dư ZaloPay: 8.420.000đ", x: pad + 110, y: 140, w: 196, h: 20, style: .plainText, tone: .muted)
        pTop.frame(.sunkenPanel, x: midX, y: 180, w: fullW - 26, h: 44, radius: 10)
        let zpTopAmtId = pTop.badge("500.000đ", id: "zp_top_amt_lbl", x: pad + 78, y: 180, w: 132, h: 26, style: .plainText, tone: .accent)

        let topAmts = [("100K", "100.000đ"), ("200K", "200.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("2TR", "2.000.000đ"), ("5TR", "5.000.000đ")]
        let tw3 = (fullW - 40) / 3.0
        for i in 0..<6 {
            let r = i / 3; let c = i % 3
            let ax = pad + 14 + Double(c) * (tw3 + 6) + tw3 / 2
            let ay = 226.0 + Double(r) * 32.0
            pTop.badge(topAmts[i].0, x: ax, y: ay, w: tw3, h: 26, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: zpTopAmtId, radio: "zp_top_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: topAmts[i].1)
        }

        pTop.frame(.bankCard, x: midX, y: 334, w: fullW, h: 82, radius: 16, tap: .openSheet, targetPage: "zp_sh_source")
        pTop.badge("BIDV •••• 6612", x: pad + 124, y: 320, w: 138, h: 22, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "zp_sh_source")
        pTop.badge("Đã liên kết · Miễn phí", x: pad + 136, y: 346, w: 158, h: 20, style: .softPill, tone: .green)
        pTop.icon("chevron.right", x: cw - pad - 18, y: 334, size: 15, tone: .muted)

        pTop.badge("Nạp tiền ngay", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm", pin: .bottom)
        addZaloPayDock(pTop, active: 0)

        // =====================================================================
        // 4. QUÉT QR ĐA NĂNG (KHÓA CỨNG TOÀN MÀN)
        // =====================================================================
        let pScan = PageCraft(id: "zp_scan", name: "Quét QR Đa Năng", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét QR Đa Năng", x: midX, y: 27, w: 156, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)

        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét VietQR · ZaloPay · Ngân hàng", x: midX, y: 314, w: 238, h: 24, style: .softPill, tone: .accent)

        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent)
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)

        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "zp_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "zp_myqr")
        pScan.badge("QR của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)

        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "zp_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .green)
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)

        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm", pin: .bottom)
        addZaloPayDock(pScan, active: 2)

        // =====================================================================
        // 5. MÃ QR ĐA NĂNG CỦA TÔI
        // =====================================================================
        let pQr = PageCraft(id: "zp_myqr", name: "QR Của Tôi", builtHeight: ch, topBleed: true, bottomBleed: true)
        addZaloPayTopBar(pQr, title: "Mã QR Nhận Tiền")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("ZaloPay · QR Đa Năng", x: midX, y: 128, w: 174, h: 18, style: .plainText, tone: .accent)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Nhận từ mọi ngân hàng & ví", x: midX, y: 334, w: 206, h: 24, style: .softPill, tone: .green)
        pQr.badge("Lưu QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu mã QR Đa Năng ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK ZaloPay ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Gửi mã QR qua Zalo ✓")
        addZaloPayDock(pQr, active: 2)

        // =====================================================================
        // 6. THANH TOÁN HÓA ĐƠN
        // =====================================================================
        let pBill = PageCraft(id: "zp_bills", name: "Hóa Đơn", builtHeight: ch, topBleed: true, bottomBleed: true)
        addZaloPayTopBar(pBill, title: "Thanh toán hóa đơn")
        pBill.frame(.searchBar, x: midX, y: 84, w: fullW, h: 38, placeholder: "Tìm mã hóa đơn điện, nước, net...")
        pBill.frame(.mediumBanner, x: midX, y: 156, w: fullW, h: 86, radius: 16)
        let bCats: [(String, String, StudioSemanticTone)] = [
            ("bolt.fill", "Điện", .amber), ("drop.fill", "Nước", .cyan), ("wifi", "Internet", .green), ("banknote.fill", "Trả góp", .accent)
        ]
        for (i, b) in bCats.enumerated() {
            let bx = pad + 6 + svcW * (Double(i) + 0.5)
            pBill.frame(.circleIcon, x: bx, y: 146, w: 40, h: 40, border: .none, surface: .sunken)
            pBill.icon(b.0, x: bx, y: 146, size: 19, tone: b.2)
            pBill.badge(b.1, x: bx, y: 178, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }
        pBill.frame(.heroCard, x: midX, y: 290, w: fullW, h: 152, radius: 16)
        pBill.icon("bolt.fill", x: pad + 26, y: 242, size: 22, tone: .amber)
        pBill.badge("Điện EVN Miền Bắc · T12", x: pad + 132, y: 242, w: 176, h: 22, style: .plainText, tone: .neutral)
        pBill.badge("520.000đ", x: pad + 64, y: 282, w: 104, h: 28, style: .softPill, tone: .accent)
        pBill.badge("Thanh toán ngay", x: midX, y: 332, w: fullW - 28, h: 40, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm")
        pBill.frame(.singleRow, x: midX, y: 402, w: fullW, h: 52, radius: 14)
        pBill.badge("Tự động nhắc & thanh toán", x: pad + 106, y: 402, w: 184, h: 20, style: .plainText, tone: .neutral)
        pBill.frame(.switchToggle, x: cw - pad - 36, y: 402, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addZaloPayDock(pBill, active: 0)

        // =====================================================================
        // 7. SỐ DƯ SINH LỜI
        // =====================================================================
        let pSav = PageCraft(id: "zp_saving", name: "Số Dư Sinh Lời", builtHeight: ch, topBleed: true, bottomBleed: true)
        addZaloPayTopBar(pSav, title: "Số dư sinh lời")
        pSav.frame(.heroCard, x: midX, y: 158, w: fullW, h: 158, radius: 16)
        pSav.badge("Tài khoản sinh lời", x: pad + 78, y: 102, w: 132, h: 18, style: .plainText, tone: .muted)
        pSav.badge("+4.2%/năm", x: cw - pad - 52, y: 102, w: 86, h: 22, style: .softPill, tone: .green)
        pSav.badge("15.600.000đ", x: pad + 86, y: 138, w: 150, h: 30, style: .plainText, tone: .green)
        pSav.badge("Tiền lời hôm nay: +1.795đ", x: pad + 108, y: 170, w: 192, h: 20, style: .softPill, tone: .green)
        pSav.badge("Nạp thêm", x: pad + halfW / 2, y: 208, w: halfW - 14, h: 34, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm")
        pSav.badge("Rút nhanh", x: cw - pad - halfW / 2, y: 208, w: halfW - 14, h: 34, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_confirm")

        pSav.frame(.singleRow, x: midX, y: 276, w: fullW, h: 52, radius: 14)
        pSav.badge("Tự động sinh lời số dư ví", x: pad + 108, y: 276, w: 188, h: 20, style: .plainText, tone: .neutral)
        pSav.frame(.switchToggle, x: cw - pad - 36, y: 276, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addZaloPayDock(pSav, active: 0)

        // =====================================================================
        // 8. ƯU ĐÃI ZALOPAY
        // =====================================================================
        let pDeals = PageCraft(
            id: "zp_deals", name: "Ưu Đãi",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pDeals.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi ZaloPay", x: pad + 72, y: 22, w: 138, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm ưu đãi, quán ăn...")

        let dealCats = ["Tất cả", "QR Đa Năng", "Hóa đơn", "Ăn uống", "Di chuyển"]
        for (i, d) in dealCats.enumerated() {
            let dx = pad + 50.0 + Double(i) * 100.0
            pDeals.badge(d, x: dx, y: 116, w: 92, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "zp_deal_cats", radio: "zp_deal_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let dealRows: [(String, String, StudioSemanticTone)] = [
            ("Giảm 40K Quét QR Đa Năng", "Hot", .red),
            ("Hoàn 15K Hóa đơn Điện EVN", "Hoàn tiền", .green),
            ("Giảm 25K Nạp Data 4G", "Mới", .accent),
            ("Giảm 30K Vé Xem Phim", "Ưu đãi", .amber),
            ("Miễn phí chuyển tiền NH", "Miễn phí", .green)
        ]
        for (i, v) in dealRows.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pDeals.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pDeals.badge(v.0, x: pad + 174, y: vy - 12, w: 174, h: 20, style: .plainText, tone: .neutral)
            pDeals.badge(v.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: v.2)
            pDeals.badge("Thu thập", x: cw - pad - 44, y: vy, w: 72, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green)
        }
        addZaloPayDock(pDeals, active: 1)

        // =====================================================================
        // 9. LỊCH SỬ GIAO DỊCH
        // =====================================================================
        let pHist = PageCraft(
            id: "zp_hist", name: "Lịch Sử",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: pad + 82, y: 22, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm giao dịch ZaloPay...")

        let hFilters = ["Tất cả", "Tiền vào", "Tiền ra", "QR Đa Năng", "Sinh lời"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 50.0 + Double(i) * 100.0
            pHist.badge(hf, x: hx, y: 116, w: 92, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "zp_hist_filters", radio: "zp_hist_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        pHist.frame(.heroCard, x: midX, y: 184, w: fullW, h: 78, radius: 14)
        pHist.badge("Tiền vào: +11.200.000đ", x: pad + 94, y: 168, w: 162, h: 20, style: .plainText, tone: .green)
        pHist.badge("Tiền ra: -2.780.000đ", x: pad + 86, y: 198, w: 148, h: 20, style: .plainText, tone: .red)
        pHist.badge("TB biến động", x: cw - pad - 54, y: 184, w: 92, h: 24, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "zp_receipt", altText: "ZaloPay · Nhận +1.500.000đ", altTone: .green, toast: "Thảo Vy vừa chuyển tiền cho bạn · Chạm xem biên lai")

        let txList: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển tiền · Hoàng Nam", "25/12 · Thành công", "-350.000đ", .red),
            ("qrcode.viewfinder", "Quét QR · Quán Cà Phê", "24/12 · Thành công", "-65.000đ", .accent),
            ("arrow.down.left", "Nhận tiền · Thảo Vy", "23/12 · Thành công", "+1.500.000đ", .green),
            ("bolt.fill", "Hóa đơn Điện EVN", "22/12 · Thành công", "-520.000đ", .amber),
            ("heart.circle.fill", "Lời Số dư sinh lời", "22/12 · Hoàn tất", "+1.795đ", .green)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 278.0 + Double(i) * 82.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "zp_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 140, y: hy - 12, w: 174, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "zp_receipt")
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 48, y: hy, w: 86, h: 22, style: .plainText, tone: t.4)
        }
        addZaloPayDock(pHist, active: 3)

        // =====================================================================
        // 10. NHẬP MÃ PIN / SMART OTP (BÀN PHÍM SỐ THẬT -> TỰ NHẢY BIÊN LAI!)
        // =====================================================================
        let pOtp = PageCraft(id: "zp_otp", name: "Nhập PIN / OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("Xác thực ZaloPay", x: midX, y: 28, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)

        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN 6 số ZaloPay", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)

        let zpPinId = pOtp.frame(.pinCodeRow, id: "zp_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "zp_receipt", toast: "Xác thực ZaloPay thành công ✓")
        pOtp.badge("Quên PIN?", x: midX - 66, y: 278, w: 104, h: 26, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Mở khôi phục mã PIN ZaloPay")
        pOtp.badge("Thử sai PIN", x: midX + 66, y: 278, w: 108, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: zpPinId, toast: "Sai mã PIN ZaloPay · Còn 4 lần thử")

        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "zp_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        // =====================================================================
        // 11. BIÊN LAI GIAO DỊCH ZALOPAY
        // =====================================================================
        let pRecp = PageCraft(id: "zp_receipt", name: "Biên Lai GD", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Giao dịch thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("350.000đ", x: midX, y: 148, w: 160, h: 32, style: .plainText, tone: .accent)
        pRecp.badge("Miễn phí", x: midX, y: 180, w: 76, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("NGUYEN HOANG NAM", x: cw - pad - 82, y: 254, w: 146, h: 20, style: .plainText, tone: .neutral)
        pRecp.badge("Nguồn tiền", x: pad + 56, y: 290, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("Ví ZaloPay", x: cw - pad - 52, y: 290, w: 88, h: 20, style: .plainText, tone: .accent)
        pRecp.badge("Mã giao dịch", x: pad + 58, y: 326, w: 96, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("ZP2612257102", x: cw - pad - 68, y: 326, w: 118, h: 20, style: .plainText, tone: .neutral)
        pRecp.badge("Thời gian", x: pad + 50, y: 362, w: 80, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("25/12/2026", x: cw - pad - 56, y: 362, w: 94, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Chia sẻ Zalo", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã gửi biên lai qua Zalo ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "zp_home", pin: .bottom)

        // =====================================================================
        // 12. CÁ NHÂN & BẢO MẬT ZALOPAY
        // =====================================================================
        let pProf = PageCraft(
            id: "zp_profile", name: "Cá Nhân",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("0988 ••• 686 · Kim Cương", x: pad + 158, y: 62, w: 186, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Đã định danh CCCD", x: pad + 146, y: 86, w: 148, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "zp_sh_source")
        pProf.icon("creditcard.fill", x: pad + 26, y: 154, size: 20, tone: .accent)
        pProf.badge("Ngân hàng liên kết (2)", x: pad + 132, y: 154, w: 168, h: 20, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 220, w: fullW, h: 56, radius: 14)
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 220, size: 20, tone: .green)
        pProf.badge("Trung tâm bảo mật", x: pad + 118, y: 220, w: 142, h: 20, style: .plainText, tone: .neutral)
        pProf.badge("Đang bảo vệ", x: cw - pad - 60, y: 220, w: 96, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        pProf.frame(.singleRow, x: midX, y: 286, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 286, size: 20, tone: .green)
        pProf.badge("Thanh toán bằng Face ID", x: pad + 134, y: 286, w: 174, h: 20, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 286, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 352, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "zp_otp")
        pProf.icon("lock.fill", x: pad + 26, y: 352, size: 20, tone: .accent)
        pProf.badge("Đổi mã PIN / Smart OTP", x: pad + 132, y: 352, w: 170, h: 20, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 352, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 418, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài ZaloPay 1900 54 54 36")
        pProf.icon("headphones", x: pad + 26, y: 418, size: 20, tone: .accent)
        pProf.badge("Hỗ trợ khách hàng 24/7", x: pad + 132, y: 418, w: 170, h: 20, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 418, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 500, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "zp_home", altText: "Đăng xuất ZaloPay?", toast: "Xác nhận đăng xuất khỏi tài khoản ZaloPay.")
        addZaloPayDock(pProf, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shConf = PageCraft(id: "zp_sh_confirm", name: "Xác Nhận GD", kind: .sheet, sheetHeight: 350)
        shConf.badge("Xác nhận thanh toán", x: pad + 88, y: 34, w: 164, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shConf.frame(.singleRow, x: midX, y: 94, w: fullW, h: 54, radius: 14, tap: .openSheet, targetPage: "zp_sh_source")
        shConf.icon("wallet.pass.fill", x: pad + 24, y: 94, size: 20, tone: .accent)
        shConf.badge("ZaloPay · 8.420.000đ", x: pad + 128, y: 94, w: 162, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Đổi", x: cw - pad - 36, y: 94, w: 48, h: 24, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "zp_sh_source")

        shConf.frame(.singleRow, x: midX, y: 158, w: fullW, h: 48, radius: 14, tap: .navigatePage, targetPage: "zp_deals")
        shConf.icon("ticket.fill", x: pad + 24, y: 158, size: 19, tone: .amber)
        shConf.badge("Chọn ưu đãi ZaloPay", x: pad + 118, y: 158, w: 154, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Miễn phí", x: cw - pad - 48, y: 158, w: 72, h: 22, style: .softPill, tone: .green)

        shConf.badge("Tổng tiền: 350.000đ", x: pad + 92, y: 214, w: 168, h: 24, style: .plainText, tone: .accent)
        shConf.badge("Đang bảo vệ", x: cw - pad - 58, y: 214, w: 98, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        shConf.badge("Xác nhận & Nhập PIN", x: midX, y: 286, w: fullW - 4, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "zp_otp", altText: "Đang kiểm tra số dư...")

        let shSrc = PageCraft(id: "zp_sh_source", name: "Chọn Nguồn Tiền", kind: .sheet, sheetHeight: 330)
        shSrc.badge("Chọn nguồn tiền", x: pad + 78, y: 34, w: 140, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("wallet.pass.fill", "Ví ZaloPay", "8.420.000đ", .accent, true),
            ("heart.circle.fill", "Số dư sinh lời", "15.600.000đ", .green, false),
            ("building.columns.fill", "BIDV", "•••• 6612", .cyan, false),
            ("creditcard.fill", "MB Bank", "•••• 1094", .accent, false)
        ]
        for (i, s) in srcs.enumerated() {
            let sy = 90.0 + Double(i) * 56.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 48, radius: 14, tap: .goBack, toast: "Đã chọn nguồn: \(s.1)")
            shSrc.icon(s.0, x: pad + 24, y: sy, size: 19, tone: s.3)
            shSrc.badge(s.1, x: pad + 98, y: sy, w: 112, h: 20, style: .plainText, tone: .neutral)
            shSrc.badge(s.2, x: cw - pad - 92, y: sy, w: 92, h: 18, style: .plainText, tone: .muted)
            shSrc.icon(s.4 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.4 ? .accent : .muted, altSymbol: s.4 ? "circle" : "checkmark.circle.fill", altTone: s.4 ? .muted : .accent, radio: "zp_src_radio", isDefault: s.4)
        }

        let shAll = PageCraft(id: "zp_sh_all", name: "Tất Cả Dịch Vụ", kind: .sheet, sheetHeight: 370)
        shAll.badge("Tất cả tiện ích ZaloPay", x: pad + 94, y: 34, w: 174, h: 24, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<3 {
            let sy = 96.0 + Double(r) * 84.0
            for c in 0..<4 {
                let it = zpRows[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "zp_sh_all" ? "zp_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("zp_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pTr.build(), pTop.build(), pScan.build(), pQr.build(),
            pBill.build(), pSav.build(), pDeals.build(), pHist.build(),
            pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shAll.build()
        ]
    }
}
