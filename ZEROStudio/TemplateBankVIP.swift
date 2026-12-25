import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // I. NGÂN HÀNG VIP (PRIVATE BANKING) 1-1 TRÀN VIỀN — 11 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildBankVIPApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addBankVIPDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Tài sản", "bv_home"),
                ("creditcard.fill", "Thẻ VIP", "bv_cards"),
                ("qrcode.viewfinder", "VietQR", "bv_scan"),
                ("clock.arrow.circlepath", "Sao kê", "bv_hist"),
                ("person.fill", "Private", "bv_profile")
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

        func addBankVIPTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 68, h: 22, style: .solidPill, tone: .accent, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ PRIVATE BANKING (CUỘN DỌC 1090pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "bv_home", name: "Private Banking",
            contentHeight: 1096, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "bv_profile", pin: .top)
        pHome.badge("HUYNH NGUYEN", x: pad + 98, y: 20, w: 118, h: 17, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("PRIVATE VIP", x: pad + 78, y: 38, w: 78, h: 16, style: .solidPill, tone: .accent, pin: .top)
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .accent, tap: .openSheet, targetPage: "bv_sh_rm", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "bv_hist", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Khối Navy Mở Rộng Liền Khối Với 4 Nút Nhanh
        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.left.arrow.right", "Chuyển 24/7", "bv_transfer"),
            ("qrcode.viewfinder", "Quét VietQR", "bv_scan"),
            ("banknote.fill", "Tiết kiệm", "bv_savings"),
            ("creditcard.fill", "Thẻ Kim Loại", "bv_cards")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            pHome.icon(q.0, x: qx, y: 78, size: 23, tone: .accent, tap: .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 2, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: q.2)
        }

        // Thẻ Tổng Tài Sản VIP (Synced Eye Toggle!)
        pHome.frame(.heroCard, x: midX, y: 184, w: fullW, h: 114, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Tổng tài sản quy đổi", x: pad + 72, y: 148, w: 132, h: 18, style: .plainText, tone: .muted)
        pHome.badge("+8.4% YTD", x: cw - pad - 54, y: 148, w: 86, h: 22, style: .softPill, tone: .green)
        let bvBalId = pHome.badge("2.480.000.000đ", id: "bv_home_bal", x: pad + 92, y: 182, w: 168, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 188, y: 182, size: 19, tone: .muted, tap: .toggleState, targetPiece: bvBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("STK: 8888 9999 01", x: pad + 78, y: 218, w: 142, h: 20, style: .softPill, tone: .cyan, tap: .showToast, toast: "Đã sao chép STK 8888 9999 01 ✓")
        pHome.badge("Gọi RM riêng", x: cw - pad - 60, y: 218, w: 102, h: 24, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bv_sh_rm")

        // Lưới 4×2 Dịch Vụ Private Banking
        pHome.frame(.tallContainer, x: midX, y: 342, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let bvSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("globe", "Chuyển QT", .cyan, "bv_fx"),
                ("chart.line.uptrend.xyaxis", "Trái phiếu", .green, "bv_savings"),
                ("dollarsign.circle.fill", "Ngoại tệ FX", .amber, "bv_fx"),
                ("airplane", "Phòng chờ", .cyan, "bv_cards")
            ],
            [
                ("shield.fill", "Bảo hiểm", .green, "bv_savings"),
                ("bolt.fill", "Hóa đơn", .amber, "bv_sh_confirm"),
                ("qrcode", "QR Cá nhân", .accent, "bv_myqr"),
                ("headphones", "Chuyên viên", .accent, "bv_sh_rm")
            ]
        ]
        for r in 0..<2 {
            let ry = 298.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = bvSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("bv_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Dải Thẻ Kim Loại Vuốt Ngang (Real .bankCard!)
        pHome.badge("Thẻ Private của tôi", x: pad + 72, y: 458, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Quản lý", x: cw - pad - 34, y: 458, w: 64, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "bv_cards")

        let cardW = 286.0
        let cardY = 532.0
        let vipCards: [(String, String, String, Bool)] = [
            ("Visa Infinite Metal", "•••• •••• •••• 8899", "Hạn mức 2.000.000.000đ", true),
            ("Mastercard World Elite", "•••• •••• •••• 6688", "Hoàn 5% Chi tiêu QT", false)
        ]
        for (i, c) in vipCards.enumerated() {
            let cx = pad + cardW / 2.0 + Double(i) * (cardW + 12.0)
            pHome.frame(.bankCard, x: cx, y: cardY, w: cardW, h: 112, accent: c.3, radius: 16, tap: .navigatePage, targetPage: "bv_cards", hScroll: "bv_home_cards")
            pHome.badge(c.0, x: cx + 18, y: cardY - 26, w: 184, h: 20, style: .plainText, tone: c.3 ? .neutral : .accent, hScroll: "bv_home_cards")
            pHome.badge(c.1, x: cx + 12, y: cardY + 6, w: 200, h: 18, style: .plainText, tone: c.3 ? .neutral : .neutral, hScroll: "bv_home_cards")
            pHome.badge(c.2, x: cx + 12, y: cardY + 32, w: 214, h: 17, style: .plainText, tone: c.3 ? .neutral : .muted, hScroll: "bv_home_cards")
        }

        // Dải Tỷ Giá Ngoại Tệ Live Vuốt Ngang
        pHome.badge("Tỷ giá ngoại tệ trực tuyến", x: pad + 94, y: 616, w: 186, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Đổi tiền", x: cw - pad - 34, y: 616, w: 66, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "bv_fx")

        let fxW = 148.0
        let fxY = 678.0
        let fxList = [("USD / VND", "25.410", "+0.12%"), ("EUR / VND", "26.890", "+0.28%"), ("JPY / VND", "164.5", "-0.08%"), ("GBP / VND", "31.920", "+0.19%")]
        for (i, fx) in fxList.enumerated() {
            let fxX = pad + fxW / 2.0 + Double(i) * (fxW + 10.0)
            pHome.frame(.bentoSquare, x: fxX, y: fxY, w: fxW, h: 86, radius: 14, tap: .navigatePage, targetPage: "bv_fx", hScroll: "bv_home_fx")
            pHome.badge(fx.0, x: fxX, y: fxY - 22, w: fxW - 14, h: 18, style: .plainText, tone: .muted, hScroll: "bv_home_fx")
            pHome.badge(fx.1, x: fxX, y: fxY + 4, w: fxW - 14, h: 22, style: .plainText, tone: .accent, hScroll: "bv_home_fx")
            pHome.badge(fx.2, x: fxX, y: fxY + 26, w: 66, h: 18, style: .softPill, tone: fx.2.hasPrefix("-") ? .red : .green, hScroll: "bv_home_fx")
        }

        // Danh Mục Đầu Tư & Giao Dịch Gần Đây
        let halfW = (fullW - 10) / 2.0
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 786, w: halfW, h: 96, radius: 16, tap: .navigatePage, targetPage: "bv_savings")
        pHome.icon("banknote.fill", x: pad + 26, y: 758, size: 20, tone: .green)
        pHome.badge("Tiết kiệm Online", x: pad + halfW / 2, y: 788, w: halfW - 14, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("1.800.000.000đ", x: pad + halfW / 2, y: 814, w: halfW - 14, h: 18, style: .plainText, tone: .accent)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 786, w: halfW, h: 96, radius: 16, tap: .navigatePage, targetPage: "bv_savings")
        pHome.icon("chart.line.uptrend.xyaxis", x: cw - pad - halfW + 26, y: 758, size: 20, tone: .cyan)
        pHome.badge("Trái phiếu VIP", x: cw - pad - halfW / 2, y: 788, w: halfW - 14, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("680.000.000đ", x: cw - pad - halfW / 2, y: 814, w: halfW - 14, h: 18, style: .plainText, tone: .cyan)

        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 864, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Sao kê", x: cw - pad - 34, y: 864, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "bv_hist")

        let homeTxs: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển 24/7 · BĐS Vinhomes", "25/12 · Thành công", "-50.000.000đ", .red),
            ("arrow.down.left", "Lãi Trái Phiếu Quý 4", "24/12 · Thành công", "+18.400.000đ", .green)
        ]
        for (i, tx) in homeTxs.enumerated() {
            let ty = 922.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "bv_receipt")
            pHome.icon(tx.0, x: pad + 28, y: ty, size: 20, tone: tx.4)
            pHome.badge(tx.1, x: pad + 148, y: ty - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "bv_receipt")
            pHome.badge(tx.2, x: pad + 132, y: ty + 12, w: 142, h: 16, style: .plainText, tone: .muted)
            pHome.badge(tx.3, x: cw - pad - 54, y: ty, w: 94, h: 20, style: .plainText, tone: tx.4)
        }
        addBankVIPDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN NAPAS 24/7 (RADIO + SYNCTEXT SỐ TIỀN THẬT!)
        // =====================================================================
        let pTr = PageCraft(id: "bv_transfer", name: "Chuyển 24/7", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBankVIPTopBar(pTr, title: "Chuyển tiền Napas 24/7", rightBadge: "Miễn phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nội bộ|Napas 24/7|Số thẻ")
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, số tài khoản, ngân hàng...")

        let contacts = ["Minh Quân", "BĐS Land", "Thu Thảo", "Chứng Khoán", "Đối Tác VIP"]
        for (i, c) in contacts.enumerated() {
            let ax = pad + 34.0 + Double(i) * 76.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người thụ hưởng: \(c)", hScroll: "bv_tr_contacts")
            pTr.badge(c, x: ax, y: 224, w: 72, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "bv_tr_contacts")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (Hạn mức 5 tỷ/ngày)", x: pad + 126, y: 270, w: 230, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let bvAmtId = pTr.badge("50.000.000đ", id: "bv_tr_amt_lbl", x: pad + 88, y: 304, w: 148, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nội dung chuyển khoản...")

        let amts = [("5TR", "5.000.000đ"), ("10TR", "10.000.000đ"), ("50TR", "50.000.000đ"), ("100TR", "100.000.000đ"), ("500TR", "500.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 44.0 + Double(i) * 86.0
            pTr.badge(a.0, x: cx, y: 402, w: 76, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: bvAmtId, hScroll: "bv_tr_amts", radio: "bv_tr_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("6 Tỷ (Vượt HM)", x: pad + 44.0 + 5.0 * 86.0 + 22.0, y: 402, w: 118, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "bv_sh_rm", altText: "Vượt hạn mức 5 tỷ/ngày", toast: "Giao dịch vượt hạn mức chuyển 24/7 trong ngày. Liên hệ chuyên viên RM để mở hạn mức?", hScroll: "bv_tr_amts", syncText: "Gọi RM ngay")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "bv_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 19, tone: .accent)
        pTr.badge("TK Thanh toán VIP", x: pad + 116, y: 458, w: 142, h: 20, style: .plainText, tone: .neutral)
        pTr.badge("680.000.000đ", x: cw - pad - 76, y: 458, w: 106, h: 20, style: .plainText, tone: .accent)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bv_sh_confirm", pin: .bottom)
        addBankVIPDock(pTr, active: 0)

        // =====================================================================
        // 3. QUÉT VIETQR & 4. QR CÁ NHÂN
        // =====================================================================
        let pScan = PageCraft(id: "bv_scan", name: "Quét VietQR", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã VietQR", x: midX, y: 27, w: 156, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)

        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét mã VietQR Napas 24/7", x: midX, y: 314, w: 214, h: 24, style: .softPill, tone: .accent)

        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR từ máy")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)

        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "bv_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .neutral, tap: .navigatePage, targetPage: "bv_myqr")
        pScan.badge("QR của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)

        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "bv_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .cyan, tap: .openSheet, targetPage: "bv_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)

        pScan.badge("Mô phỏng Quét VietQR", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bv_sh_confirm", pin: .bottom)
        addBankVIPDock(pScan, active: 2)

        let pQr = PageCraft(id: "bv_myqr", name: "QR Cá Nhân", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBankVIPTopBar(pQr, title: "Mã VietQR Private")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("STK: 8888 9999 01 · Private", x: midX, y: 128, w: 206, h: 18, style: .plainText, tone: .accent)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Nhận tiền Napas 24/7 Miễn phí", x: midX, y: 334, w: 220, h: 24, style: .softPill, tone: .green)
        pQr.badge("Tải QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu mã VietQR ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK 8888 9999 01 ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã mở chia sẻ VietQR ✓")
        addBankVIPDock(pQr, active: 2)

        // =====================================================================
        // 5. QUẢN LÝ THẺ KIM LOẠI PRIVATE
        // =====================================================================
        let pCard = PageCraft(id: "bv_cards", name: "Thẻ Kim Loại", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBankVIPTopBar(pCard, title: "Quản lý Thẻ Private")

        pCard.frame(.bankCard, x: midX, y: 136, w: fullW, h: 126, accent: true, radius: 18)
        pCard.badge("VISA INFINITE METAL", x: midX + 24, y: 104, w: 186, h: 20, style: .plainText, tone: .neutral)
        pCard.badge("•••• •••• •••• 8899", x: midX, y: 138, w: 200, h: 20, style: .plainText, tone: .neutral)
        pCard.badge("Khả dụng: 1.850.000.000đ", x: midX, y: 170, w: 210, h: 18, style: .plainText, tone: .neutral)

        pCard.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, radius: 14)
        pCard.icon("lock.fill", x: pad + 24, y: 238, size: 19, tone: .red)
        pCard.badge("Tạm khóa thẻ khẩn cấp", x: pad + 130, y: 238, w: 172, h: 20, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 238, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pCard.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, radius: 14)
        pCard.icon("globe", x: pad + 24, y: 300, size: 19, tone: .cyan)
        pCard.badge("Thanh toán Quốc tế / Online", x: pad + 140, y: 300, w: 194, h: 20, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 300, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pCard.frame(.heroCard, x: midX, y: 392, w: fullW, h: 104, radius: 16)
        pCard.badge("Hạn mức chi tiêu / ngày", x: pad + 98, y: 364, w: 172, h: 18, style: .plainText, tone: .muted)
        pCard.badge("500.000.000đ", x: cw - pad - 62, y: 364, w: 104, h: 20, style: .plainText, tone: .accent)
        pCard.frame(.sliderThin, x: midX, y: 406, w: fullW - 28, h: 24)
        pCard.badge("Phòng chờ thương gia: Không giới hạn", x: midX, y: 432, w: 256, h: 18, style: .softPill, tone: .green)
        addBankVIPDock(pCard, active: 1)

        // =====================================================================
        // 6. TIẾT KIỆM & TRÁI PHIẾU (RADIO KỲ HẠN -> TỰ NHẢY LÃI SUẤT!)
        // =====================================================================
        let pSav = PageCraft(id: "bv_savings", name: "Tiết Kiệm VIP", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBankVIPTopBar(pSav, title: "Tiết kiệm & Trái phiếu")

        pSav.frame(.heroCard, x: midX, y: 140, w: fullW, h: 130, radius: 16)
        pSav.badge("Tổng sổ tiết kiệm (3 sổ)", x: pad + 94, y: 98, w: 168, h: 18, style: .plainText, tone: .muted)
        let bvRateId = pSav.badge("Lãi suất: 6.2%/năm", id: "bv_sav_rate", x: cw - pad - 72, y: 98, w: 126, h: 22, style: .softPill, tone: .green)
        pSav.badge("1.800.000.000đ", x: pad + 92, y: 138, w: 168, h: 28, style: .plainText, tone: .accent)
        pSav.badge("Ước tính tiền lãi: +111.600.000đ", x: pad + 126, y: 176, w: 230, h: 18, style: .plainText, tone: .green)

        pSav.badge("Chọn kỳ hạn mở sổ mới", x: pad + 88, y: 230, w: 170, h: 18, style: .plainText, tone: .muted)
        let terms = [("1 Tháng", "Lãi suất: 4.5%/năm"), ("3 Tháng", "Lãi suất: 4.9%/năm"), ("6 Tháng", "Lãi suất: 5.6%/năm"), ("12 Tháng", "Lãi suất: 6.2%/năm"), ("24 Tháng", "Lãi suất: 6.6%/năm")]
        for (i, t) in terms.enumerated() {
            let tx = pad + 48.0 + Double(i) * 96.0
            pSav.badge(t.0, x: tx, y: 266, w: 88, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: bvRateId, hScroll: "bv_sav_terms", radio: "bv_sav_term", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: t.1)
        }

        pSav.frame(.richRow, x: midX, y: 344, w: fullW, h: 72, radius: 14)
        pSav.icon("banknote.fill", x: pad + 32, y: 344, size: 21, tone: .green)
        pSav.badge("Sổ Tiết Kiệm #01 · 12T", x: pad + 148, y: 332, w: 168, h: 19, style: .plainText, tone: .neutral)
        pSav.badge("Đáo hạn: 15/06/2027 · 6.2%", x: pad + 150, y: 356, w: 172, h: 16, style: .plainText, tone: .muted)
        pSav.badge("1.000M", x: cw - pad - 44, y: 344, w: 68, h: 22, style: .softPill, tone: .accent)

        pSav.badge("Mở Sổ Tiết Kiệm Online", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bv_sh_confirm", pin: .bottom)
        addBankVIPDock(pSav, active: 0)

        // =====================================================================
        // 7. ĐỔI NGOẠI TỆ FX TRỰC TUYẾN (RADIO LOẠI TIỀN -> TỰ NHẢY TỶ GIÁ!)
        // =====================================================================
        let pFx = PageCraft(id: "bv_fx", name: "Ngoại Tệ FX", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBankVIPTopBar(pFx, title: "Mua bán Ngoại tệ FX", rightBadge: "Ưu đãi")

        let fxCurrencies = [("USD", "1 USD = 25.410 VND"), ("EUR", "1 EUR = 26.890 VND"), ("GBP", "1 GBP = 31.920 VND"), ("JPY", "1 JPY = 164.5 VND"), ("SGD", "1 SGD = 18.850 VND")]
        let bvFxRateId = "bv_fx_rate_lbl"
        for (i, f) in fxCurrencies.enumerated() {
            let fx = pad + 42.0 + Double(i) * 82.0
            pFx.badge(f.0, x: fx, y: 84, w: 72, h: 30, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, targetPiece: bvFxRateId, hScroll: "bv_fx_curr", radio: "bv_fx_pick", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill, syncText: f.1)
        }

        pFx.frame(.heroCard, x: midX, y: 196, w: fullW, h: 158, radius: 16)
        pFx.badge("1 USD = 25.410 VND", id: bvFxRateId, x: midX, y: 142, w: 224, h: 26, style: .softPill, tone: .cyan)
        pFx.frame(.sunkenPanel, x: midX, y: 194, w: fullW - 26, h: 42, radius: 10)
        pFx.badge("Mua: 5.000 USD", x: pad + 92, y: 194, w: 148, h: 22, style: .plainText, tone: .accent)
        pFx.badge("Quy đổi: 127.050.000 VND · Miễn phí", x: midX, y: 244, w: 262, h: 18, style: .plainText, tone: .green)

        pFx.badge("Khớp Lệnh Mua Ngoại Tệ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bv_sh_confirm", pin: .bottom)
        addBankVIPDock(pFx, active: 0)

        // =====================================================================
        // 8. SAO KÊ & 9. SMART OTP & 10. BIÊN LAI & 11. HỒ SƠ PRIVATE
        // =====================================================================
        let pHist = PageCraft(
            id: "bv_hist", name: "Sao Kê VIP",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Sao kê & Biến động", x: pad + 88, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.badge("TB số dư +", x: cw - pad - 48, y: 22, w: 82, h: 22, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "bv_receipt", altText: "Biến động số dư · +18.400.000đ", altTone: .green, toast: "TK 8888 9999 01 nhận lãi Trái phiếu Quý 4", pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm giao dịch, đối tác...")

        let hFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Thẻ VIP", "Ngoại tệ"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 48.0 + Double(i) * 96.0
            pHist.badge(hf, x: hx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "bv_hist_flt", radio: "bv_hist_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let txList: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển 24/7 · BĐS Vinhomes", "25/12 · Thành công", "-50.000.000đ", .red),
            ("arrow.down.left", "Lãi Trái Phiếu Quý 4", "24/12 · Thành công", "+18.400.000đ", .green),
            ("creditcard.fill", "Visa Infinite · Qatar Airways", "21/12 · Thành công", "-28.900.000đ", .amber),
            ("dollarsign.circle.fill", "Mua ngoại tệ 5.000 USD", "18/12 · Thành công", "-127.050.000đ", .cyan),
            ("arrow.down.left", "Tất toán sổ Tiết kiệm #02", "15/12 · Hoàn tất", "+520.000.000đ", .green)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 186.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: "bv_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 148, y: hy - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "bv_receipt")
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 142, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 54, y: hy, w: 94, h: 20, style: .plainText, tone: t.4)
        }
        addBankVIPDock(pHist, active: 3)

        let pOtp = PageCraft(id: "bv_otp", name: "Smart OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("Xác thực Smart OTP", x: midX, y: 28, w: 164, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)
        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN Smart OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)
        let bvPinId = pOtp.frame(.pinCodeRow, id: "bv_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "bv_receipt", toast: "Xác thực Smart OTP thành công ✓")
        pOtp.badge("Thử sai Smart OTP", x: midX, y: 278, w: 142, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: bvPinId, toast: "Sai mã Smart OTP · Sai 5 lần sẽ tạm khóa")
        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "bv_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        let pRecp = PageCraft(id: "bv_receipt", name: "Biên Lai VIP", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .accent, pin: .top)
        pRecp.badge("Chuyển khoản thành công", x: midX, y: 80, w: 214, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("50.000.000đ", x: midX, y: 148, w: 180, h: 30, style: .plainText, tone: .accent)
        pRecp.badge("Napas 24/7 · Miễn phí", x: midX, y: 180, w: 158, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người thụ hưởng", x: pad + 64, y: 254, w: 112, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("CONG TY BDS VINHOMES", x: cw - pad - 88, y: 254, w: 160, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Mã giao dịch", x: pad + 56, y: 294, w: 94, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("PB2612259981", x: cw - pad - 68, y: 294, w: 118, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Thời gian", x: pad + 48, y: 334, w: 78, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("25/12/2026", x: cw - pad - 56, y: 334, w: 94, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã chia sẻ ủy nhiệm chi ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "bv_home", pin: .bottom)

        let pProf = PageCraft(
            id: "bv_profile", name: "Hồ Sơ Private",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Hội viên Private Banking", x: pad + 158, y: 64, w: 186, h: 18, style: .plainText, tone: .accent, pin: .top)
        pProf.badge("VIP", x: cw - pad - 34, y: 44, w: 50, h: 24, style: .solidPill, tone: .accent, pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "bv_sh_rm")
        pProf.icon("headphones", x: pad + 26, y: 154, size: 20, tone: .accent)
        pProf.badge("Chuyên viên RM riêng 24/7", x: pad + 144, y: 154, w: 192, h: 20, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 220, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 220, size: 20, tone: .green)
        pProf.badge("Sinh trắc học Face ID", x: pad + 128, y: 220, w: 162, h: 20, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 220, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 284, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "bv_otp")
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 284, size: 20, tone: .green)
        pProf.badge("Cài đặt Smart OTP · 5 tỷ/ngày", x: pad + 150, y: 284, w: 206, h: 20, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 284, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 374, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "bv_home", altText: "Đăng xuất Private Banking?", toast: "Xác nhận kết thúc phiên giao dịch.")
        addBankVIPDock(pProf, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shConf = PageCraft(id: "bv_sh_confirm", name: "Xác Nhận GD", kind: .sheet, sheetHeight: 340)
        shConf.badge("Xác nhận giao dịch VIP", x: pad + 94, y: 34, w: 176, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 122, radius: 14)
        shConf.badge("Từ TK: 8888 9999 01 (Private)", x: pad + 124, y: 100, w: 222, h: 19, style: .plainText, tone: .neutral)
        shConf.badge("Số tiền: 50.000.000đ · Miễn phí", x: pad + 124, y: 134, w: 224, h: 20, style: .plainText, tone: .accent)
        shConf.badge("Xác thực sinh trắc học + Smart OTP", x: pad + 132, y: 168, w: 238, h: 17, style: .plainText, tone: .green)
        shConf.badge("Xác nhận & Nhập Smart OTP", x: midX, y: 256, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "bv_otp", altText: "Đang kiểm tra Napas 24/7...")

        let shSrc = PageCraft(id: "bv_sh_source", name: "Chọn Tài Khoản", kind: .sheet, sheetHeight: 300)
        shSrc.badge("Chọn tài khoản nguồn", x: pad + 92, y: 34, w: 172, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs: [(String, String, Bool)] = [
            ("TK VIP 8888 9999 01", "680.000.000đ", true),
            ("TK Ngoại tệ USD", "$18,500.00", false),
            ("Thẻ Visa Infinite", "HM 2.000M", false)
        ]
        for (i, s) in srcs.enumerated() {
            let sy = 92.0 + Double(i) * 58.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.0)")
            shSrc.badge(s.0, x: pad + 92, y: sy, w: 154, h: 19, style: .plainText, tone: .neutral)
            shSrc.badge(s.1, x: cw - pad - 92, y: sy, w: 96, h: 18, style: .plainText, tone: .accent)
            shSrc.icon(s.2 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.2 ? .accent : .muted, altSymbol: s.2 ? "circle" : "checkmark.circle.fill", altTone: s.2 ? .muted : .accent, radio: "bv_src_r", isDefault: s.2)
        }

        let shRM = PageCraft(id: "bv_sh_rm", name: "Chuyên Viên RM", kind: .sheet, sheetHeight: 280)
        shRM.badge("Chuyên viên quản lý tài sản", x: pad + 114, y: 34, w: 214, h: 22, style: .plainText, tone: .accent)
        shRM.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shRM.frame(.singleRow, x: midX, y: 104, w: fullW, h: 74, radius: 16)
        shRM.frame(.avatarStory, x: pad + 34, y: 104, w: 48, h: 48)
        shRM.badge("Trần Minh Khôi · Senior RM", x: pad + 158, y: 92, w: 184, h: 19, style: .plainText, tone: .neutral)
        shRM.badge("Trực tuyến 24/7 · Hotline VIP", x: pad + 156, y: 116, w: 180, h: 16, style: .plainText, tone: .green)
        shRM.badge("Gọi trực tiếp", x: pad + halfW / 2, y: 198, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đang kết nối chuyên viên RM...")
        shRM.badge("Nhắn tin ngay", x: cw - pad - halfW / 2, y: 198, w: halfW, h: 42, style: .outlinePill, tone: .cyan, tap: .goBack, toast: "Đã mở khung chat RM 24/7 ✓")

        return [
            pHome.build(), pTr.build(), pScan.build(), pQr.build(), pCard.build(),
            pSav.build(), pFx.build(), pHist.build(), pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shRM.build()
        ]
    }
}
