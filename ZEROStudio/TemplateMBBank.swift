import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // K. MB BANK (APP MBBANK) 1-1 TRÀN VIỀN — 11 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildMBBankApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addMBDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "mb_home"),
                ("creditcard.fill", "Thẻ MB", "mb_cards"),
                ("qrcode.viewfinder", "VietQR", "mb_scan"),
                ("square.grid.2x2.fill", "Tiện ích", "mb_miniapp"),
                ("person.fill", "Cá nhân", "mb_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(it.0, x: midX, y: dockY - 12, size: 24, tone: .onColor, tap: active == 2 ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                } else {
                    p.icon(it.0, x: ix, y: dockY + 2, size: 20, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                    p.badge(it.1, x: ix, y: dockY + 21, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                }
            }
        }

        func addMBTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 68, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ MB BANK (TÀI KHOẢN SỐ ĐẸP · HI COLLECTION · MINI APP!)
        // =====================================================================
        let pHome = PageCraft(
            id: "mb_home", name: "MB Bank",
            contentHeight: 1088, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "mb_profile", pin: .top)
        pHome.badge("HUYNH NGUYEN", x: pad + 98, y: 20, w: 118, h: 17, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("MB PRIORITY", x: pad + 82, y: 38, w: 86, h: 16, style: .solidPill, tone: .red, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "mb_miniapp", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "mb_hist", pin: .top)
        pHome.badge("3", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.left.arrow.right", "Chuyển tiền", "mb_transfer"),
            ("qrcode.viewfinder", "Quét VietQR", "mb_scan"),
            ("banknote.fill", "Tiền gửi số", "mb_savings"),
            ("creditcard.fill", "Thẻ Hi", "mb_cards")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            pHome.icon(q.0, x: qx, y: 78, size: 23, tone: .onColor, tap: .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: q.2)
        }

        // Thẻ Tài Khoản Số Đẹp MB
        pHome.frame(.heroCard, x: midX, y: 184, w: fullW, h: 114, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Tài khoản nguồn MB", x: pad + 72, y: 148, w: 132, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Số đẹp VIP", x: cw - pad - 52, y: 148, w: 84, h: 22, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "mb_sh_niceacc")
        let mbBalId = pHome.badge("92.450.000đ", id: "mb_home_bal", x: pad + 78, y: 182, w: 140, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 158, y: 182, size: 19, tone: .muted, tap: .toggleState, targetPiece: mbBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("8888 6868 88", x: pad + 68, y: 218, w: 118, h: 20, style: .softPill, tone: .cyan, tap: .showToast, toast: "Đã sao chép STK số đẹp 8888 6868 88 ✓")
        pHome.badge("VietQR của tôi", x: cw - pad - 64, y: 218, w: 112, h: 24, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "mb_myqr")

        // Lưới 4×2 Tính Năng MB Phẳng
        pHome.frame(.tallContainer, x: midX, y: 342, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let mbSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("creditcard.fill", "Hi Collection", .accent, "mb_cards"),
                ("banknote.fill", "Tiền gửi số", .green, "mb_savings"),
                ("crown.fill", "Số đẹp 0đ", .amber, "mb_sh_niceacc"),
                ("square.grid.2x2.fill", "Mini App", .cyan, "mb_miniapp")
            ],
            [
                ("bolt.fill", "Hóa đơn", .amber, "mb_sh_confirm"),
                ("iphone", "Nạp ĐT", .accent, "mb_sh_confirm"),
                ("sparkles", "MB Star", .red, "mb_miniapp"),
                ("clock.arrow.circlepath", "Biến động", .muted, "mb_hist")
            ]
        ]
        for r in 0..<2 {
            let ry = 298.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = mbSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("mb_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Dải Thẻ Đa Năng Hi Collection Vuốt Ngang
        pHome.badge("Thẻ Đa Năng MB Hi Collection", x: pad + 106, y: 458, w: 208, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 458, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mb_cards")

        let cardW = 286.0
        let cardY = 532.0
        let hiCards: [(String, String, String, Bool)] = [
            ("MB Hi Visa · 2in1 Đa Năng", "Không in số thẻ · Định danh 10s", "Đang hoạt động", true),
            ("MB JCB Priority Platinum", "Hoàn 10% Mua sắm & Ẩm thực", "Hạn mức 150M", false)
        ]
        for (i, c) in hiCards.enumerated() {
            let cx = pad + cardW / 2.0 + Double(i) * (cardW + 12.0)
            pHome.frame(.bankCard, x: cx, y: cardY, w: cardW, h: 112, accent: c.3, radius: 16, tap: .navigatePage, targetPage: "mb_cards", hScroll: "mb_home_cards")
            pHome.badge(c.0, x: cx + 22, y: cardY - 24, w: 196, h: 20, style: .plainText, tone: .onColor, hScroll: "mb_home_cards")
            pHome.badge(c.1, x: cx + 14, y: cardY + 6, w: 214, h: 17, style: .plainText, tone: c.3 ? .onColor : .muted, hScroll: "mb_home_cards")
            pHome.badge(c.2, x: cx + 14, y: cardY + 32, w: 142, h: 20, style: .softPill, tone: c.3 ? .onColor : .green, hScroll: "mb_home_cards")
        }

        // Dải Banner Mini App & Ưu Đãi Vuốt Ngang
        let banW = 286.0
        let banY = 668.0
        let mbBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Chọn Tài Khoản Số Đẹp 0đ", "Tứ quý · Lộc phát · Ngày sinh", "HOT", .red, "mb_sh_niceacc"),
            ("Tiền Gửi Số · Lãi +5.8%/năm", "Rút gốc linh hoạt từng phần 24/7", "LÃI CAO", .green, "mb_savings"),
            ("Chợ Mini App · 200+ Tiện Ích", "Đặt vé máy bay, taxi, mua sắm", "MINI APP", .cyan, "mb_miniapp")
        ]
        for (i, b) in mbBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            let isSheet = b.4.hasPrefix("mb_sh")
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 102, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "mb_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 26, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "mb_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 20, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "mb_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 17, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "mb_home_banners")
        }

        // Giao Dịch Gần Đây MB
        pHome.badge("Biến động số dư", x: pad + 68, y: 752, w: 132, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Tất cả", x: cw - pad - 28, y: 752, w: 54, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mb_hist")

        let homeTxs: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển 24/7 · Đức Mạnh", "25/12 · Thành công", "-1.500.000đ", .red),
            ("arrow.down.left", "Nhận VietQR · Khách hàng", "24/12 · Thành công", "+4.200.000đ", .green),
            ("banknote.fill", "Mở sổ Tiền gửi số 6T", "22/12 · Hoàn tất", "-20.000.000đ", .cyan)
        ]
        for (i, tx) in homeTxs.enumerated() {
            let ty = 810.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mb_receipt")
            pHome.icon(tx.0, x: pad + 28, y: ty, size: 19, tone: tx.4)
            pHome.badge(tx.1, x: pad + 148, y: ty - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mb_receipt")
            pHome.badge(tx.2, x: pad + 136, y: ty + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHome.badge(tx.3, x: cw - pad - 50, y: ty, w: 90, h: 20, style: .plainText, tone: tx.4)
        }
        addMBDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN MB (RADIO + SYNCTEXT!)
        // =====================================================================
        let pTr = PageCraft(id: "mb_transfer", name: "Chuyển Tiền MB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMBTopBar(pTr, title: "Chuyển tiền 24/7", rightBadge: "Miễn phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nội bộ|Napas 24/7|Số thẻ")
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, số đẹp MB, ngân hàng...")

        let contacts = ["Đức Mạnh", "Hoài Thương", "Bảo Long", "Mẹ", "Đối Tác"]
        for (i, c) in contacts.enumerated() {
            let ax = pad + 34.0 + Double(i) * 76.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(c)", hScroll: "mb_tr_contacts")
            pTr.badge(c, x: ax, y: 224, w: 72, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "mb_tr_contacts")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let mbAmtId = pTr.badge("1.500.000đ", id: "mb_tr_amt_lbl", x: pad + 82, y: 304, w: 136, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Lời nhắn chuyển tiền...")

        let amts = [("200K", "200.000đ"), ("500K", "500.000đ"), ("1.5TR", "1.500.000đ"), ("5TR", "5.000.000đ"), ("10TR", "10.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 44.0 + Double(i) * 86.0
            pTr.badge(a.0, x: cx, y: 402, w: 76, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: mbAmtId, hScroll: "mb_tr_amts", radio: "mb_tr_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("200TR (Thiếu)", x: pad + 44.0 + 5.0 * 86.0 + 20.0, y: 402, w: 112, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "mb_sh_source", altText: "Tài khoản MB không đủ tiền", toast: "TK 8888 6868 88 còn 92.450.000đ. Chuyển sang thẻ Hi Visa 2in1?", hScroll: "mb_tr_amts", syncText: "Đổi nguồn")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "mb_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 19, tone: .accent)
        pTr.badge("TK 8888 6868 88", x: pad + 114, y: 458, w: 138, h: 20, style: .plainText, tone: .neutral)
        pTr.badge("92.45M", x: cw - pad - 58, y: 458, w: 74, h: 20, style: .plainText, tone: .accent)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mb_sh_confirm", pin: .bottom)
        addMBDock(pTr, active: 0)

        // 3. QUÉT QR & 4. QR CỦA TÔI
        let pScan = PageCraft(id: "mb_scan", name: "Quét QR MB", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét VietQR MB", x: midX, y: 27, w: 150, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)
        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét VietQR & Rút tiền ATM", x: midX, y: 314, w: 216, h: 24, style: .softPill, tone: .accent)
        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)
        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "mb_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "mb_myqr")
        pScan.badge("QR của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)
        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "mb_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .cyan, tap: .openSheet, targetPage: "mb_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)
        pScan.badge("Mô phỏng Quét VietQR", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mb_sh_confirm", pin: .bottom)
        addMBDock(pScan, active: 2)

        let pQr = PageCraft(id: "mb_myqr", name: "VietQR MB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMBTopBar(pQr, title: "Mã VietQR MB Bank")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("8888 6868 88 · MB Bank", x: midX, y: 128, w: 196, h: 18, style: .plainText, tone: .cyan)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Nhận tiền 24/7 · 0đ phí", x: midX, y: 334, w: 190, h: 24, style: .softPill, tone: .green)
        pQr.badge("Tải QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu VietQR MB ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK 8888 6868 88 ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã mở chia sẻ VietQR ✓")
        addMBDock(pQr, active: 2)

        // 5. THẺ HI COLLECTION
        let pCard = PageCraft(id: "mb_cards", name: "Thẻ Hi Collection", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMBTopBar(pCard, title: "Thẻ Hi Collection")
        pCard.frame(.bankCard, x: midX, y: 136, w: fullW, h: 126, accent: true, radius: 16)
        pCard.badge("MB HI VISA · 2IN1", x: midX + 20, y: 104, w: 176, h: 20, style: .plainText, tone: .onColor)
        pCard.badge("Thẻ không in số · Bảo mật cao", x: midX, y: 138, w: 224, h: 18, style: .plainText, tone: .onColor)
        pCard.badge("Hạn mức: 150.000.000đ", x: midX, y: 170, w: 206, h: 18, style: .plainText, tone: .onColor)

        pCard.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, radius: 14)
        pCard.icon("lock.fill", x: pad + 24, y: 238, size: 19, tone: .red)
        pCard.badge("Khóa thẻ tạm thời", x: pad + 114, y: 238, w: 144, h: 20, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 238, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pCard.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, radius: 14)
        pCard.icon("globe", x: pad + 24, y: 300, size: 19, tone: .cyan)
        pCard.badge("Thanh toán Online / Apple Pay", x: pad + 148, y: 300, w: 208, h: 19, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 300, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pCard.frame(.heroCard, x: midX, y: 388, w: fullW, h: 92, radius: 16)
        pCard.badge("Hạn mức chi tiêu / ngày", x: pad + 98, y: 364, w: 172, h: 18, style: .plainText, tone: .muted)
        pCard.badge("50.000.000đ", x: cw - pad - 58, y: 364, w: 96, h: 20, style: .plainText, tone: .accent)
        pCard.frame(.sliderThin, x: midX, y: 406, w: fullW - 28, h: 24)
        addMBDock(pCard, active: 1)

        // 6. TIỀN GỬI SỐ (RADIO KỲ HẠN -> TỰ NHẢY LÃI!)
        let pSav = PageCraft(id: "mb_savings", name: "Tiền Gửi Số", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMBTopBar(pSav, title: "Tiền gửi số MB")
        pSav.frame(.heroCard, x: midX, y: 140, w: fullW, h: 130, radius: 16)
        pSav.badge("Tổng tiền gửi tích lũy", x: pad + 90, y: 98, w: 160, h: 18, style: .plainText, tone: .muted)
        let mbRateId = pSav.badge("Lãi suất: 5.8%/năm", id: "mb_sav_rate", x: cw - pad - 72, y: 98, w: 126, h: 22, style: .softPill, tone: .green)
        pSav.badge("120.000.000đ", x: pad + 86, y: 138, w: 156, h: 28, style: .plainText, tone: .accent)
        pSav.badge("Rút gốc linh hoạt 24/7 không mất lãi", x: pad + 132, y: 176, w: 242, h: 17, style: .plainText, tone: .green)

        let terms = [("1 Tháng", "Lãi suất: 4.1%/năm"), ("3 Tháng", "Lãi suất: 4.6%/năm"), ("6 Tháng", "Lãi suất: 5.3%/năm"), ("12 Tháng", "Lãi suất: 5.8%/năm")]
        for (i, t) in terms.enumerated() {
            let tx = pad + 48.0 + Double(i) * 96.0
            pSav.badge(t.0, x: tx, y: 240, w: 88, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: mbRateId, hScroll: "mb_sav_terms", radio: "mb_sav_r", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: t.1)
        }
        pSav.badge("Mở Sổ Tiền Gửi Số", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mb_sh_confirm", pin: .bottom)
        addMBDock(pSav, active: 0)

        // 7. CHỢ MINI APP & 8. LỊCH SỬ & 9. DIGITAL OTP & 10. BIÊN LAI & 11. CÁ NHÂN
        let pMini = PageCraft(
            id: "mb_miniapp", name: "Chợ Mini App",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pMini.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pMini.badge("Chợ Mini App MB", x: pad + 78, y: 22, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMini.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm Mini App, vé bay, hóa đơn...")

        let mCats = ["Tất cả", "Vé bay", "Du lịch", "Mua sắm", "Hóa đơn"]
        for (i, mc) in mCats.enumerated() {
            let mx = pad + 48.0 + Double(i) * 96.0
            pMini.badge(mc, x: mx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mb_mini_cats", radio: "mb_mini_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let miniRows: [(String, String, String, StudioSemanticTone)] = [
            ("airplane", "Đặt Vé Máy Bay Vietnam Airlines", "Hoàn 150K qua MB", .cyan),
            ("car.fill", "Đặt Taxi Xanh SM / Mai Linh", "Giảm 30% chuyến đầu", .green),
            ("bolt.fill", "Thanh Toán Điện · Nước · Net", "Tự động nhắc lịch", .amber),
            ("sparkles", "Đổi Điểm MB Star Rewards", "12.400 điểm khả dụng", .red)
        ]
        for (i, mr) in miniRows.enumerated() {
            let my = 186.0 + Double(i) * 84.0
            pMini.frame(.richRow, x: midX, y: my, w: fullW, h: 72, radius: 14, tap: .openSheet, targetPage: "mb_sh_confirm")
            pMini.icon(mr.0, x: pad + 32, y: my, size: 21, tone: mr.3)
            pMini.badge(mr.1, x: pad + 168, y: my - 12, w: 206, h: 19, style: .plainText, tone: .neutral)
            pMini.badge(mr.2, x: pad + 148, y: my + 12, w: 168, h: 16, style: .plainText, tone: .muted)
            pMini.icon("chevron.right", x: cw - pad - 16, y: my, size: 14, tone: .muted)
        }
        addMBDock(pMini, active: 3)

        let pHist = PageCraft(
            id: "mb_hist", name: "Biến Động MB",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addMBTopBar(pHist, title: "Biến động số dư")
        pHist.badge("Thử TB biến động +4.2TR", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "mb_receipt", altText: "MB Bank · +4.200.000đ VietQR", altTone: .green, toast: "TK 8888 6868 88 vừa nhận tiền qua mã VietQR", pin: .bottom)
        let hFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Thẻ Hi"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 48.0 + Double(i) * 96.0
            pHist.badge(hf, x: hx, y: 82, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mb_hist_flt", radio: "mb_hist_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        for (i, tx) in homeTxs.enumerated() {
            let hy = 152.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: "mb_receipt")
            pHist.icon(tx.0, x: pad + 28, y: hy, size: 19, tone: tx.4)
            pHist.badge(tx.1, x: pad + 148, y: hy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pHist.badge(tx.2, x: pad + 136, y: hy + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHist.badge(tx.3, x: cw - pad - 50, y: hy, w: 90, h: 20, style: .plainText, tone: tx.4)
        }
        addMBDock(pHist, active: 0)

        let pOtp = PageCraft(id: "mb_otp", name: "Digital OTP MB", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("MB Digital OTP", x: midX, y: 28, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)
        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN Digital OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Digital OTP", x: midX - 54, y: 164, w: 94, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)
        let mbPinId = pOtp.frame(.pinCodeRow, id: "mb_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "mb_receipt", toast: "Xác thực Digital OTP thành công ✓")
        pOtp.badge("Thử sai Digital OTP", x: midX, y: 278, w: 146, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: mbPinId, toast: "Sai PIN Digital OTP · Còn 4 lần thử")
        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "mb_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        let halfW = (fullW - 10) / 2.0
        let pRecp = PageCraft(id: "mb_receipt", name: "Biên Lai MB", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Chuyển khoản thành công", x: midX, y: 80, w: 214, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("1.500.000đ", x: midX, y: 148, w: 168, h: 30, style: .plainText, tone: .accent)
        pRecp.badge("MB Bank · Miễn phí 24/7", x: midX, y: 180, w: 168, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("NGUYEN DUC MANH", x: cw - pad - 82, y: 254, w: 148, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Mã giao dịch", x: pad + 56, y: 294, w: 94, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("MB2612257719", x: cw - pad - 68, y: 294, w: 118, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã chia sẻ biên lai MB ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mb_home", pin: .bottom)

        let pProf = PageCraft(
            id: "mb_profile", name: "Cá Nhân MB",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("MB Priority · 12.400 Star", x: pad + 158, y: 64, w: 186, h: 18, style: .plainText, tone: .onColor, pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 14, tap: .openSheet, targetPage: "mb_sh_niceacc")
        pProf.icon("crown.fill", x: pad + 26, y: 154, size: 19, tone: .amber)
        pProf.badge("Chọn Tài khoản Số đẹp", x: pad + 134, y: 154, w: 174, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 218, size: 19, tone: .green)
        pProf.badge("Đăng nhập bằng Face ID", x: pad + 134, y: 218, w: 174, h: 19, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 218, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 282, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "mb_otp")
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 282, size: 19, tone: .green)
        pProf.badge("Cài đặt Digital OTP", x: pad + 118, y: 282, w: 144, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 282, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 374, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "mb_home", altText: "Đăng xuất MB Bank?", toast: "Xác nhận kết thúc phiên đăng nhập.")
        addMBDock(pProf, active: 4)

        // 3 BẢNG TRƯỢT
        let shConf = PageCraft(id: "mb_sh_confirm", name: "Xác Nhận MB", kind: .sheet, sheetHeight: 340)
        shConf.badge("Xác nhận giao dịch MB", x: pad + 92, y: 34, w: 174, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 122, radius: 14)
        shConf.badge("TK nguồn: 8888 6868 88 (MB)", x: pad + 120, y: 100, w: 214, h: 19, style: .plainText, tone: .neutral)
        shConf.badge("Số tiền: 1.500.000đ · Miễn phí", x: pad + 120, y: 134, w: 214, h: 20, style: .plainText, tone: .accent)
        shConf.badge("Bảo mật bởi MB Digital OTP", x: pad + 116, y: 168, w: 204, h: 17, style: .plainText, tone: .green)
        shConf.badge("Xác thực Digital OTP", x: midX, y: 256, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "mb_otp", altText: "Đang lấy mã Digital OTP...")

        let shSrc = PageCraft(id: "mb_sh_source", name: "Nguồn Tiền MB", kind: .sheet, sheetHeight: 290)
        shSrc.badge("Chọn nguồn tiền MB", x: pad + 88, y: 34, w: 164, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs = [("TK Số đẹp 8888 6868 88", "92.450.000đ", true), ("Thẻ Hi Visa 2in1", "HM 150M", false)]
        for (i, s) in srcs.enumerated() {
            let sy = 96.0 + Double(i) * 60.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.0)")
            shSrc.badge(s.0, x: pad + 98, y: sy, w: 166, h: 19, style: .plainText, tone: .neutral)
            shSrc.badge(s.1, x: cw - pad - 88, y: sy, w: 92, h: 18, style: .plainText, tone: .accent)
            shSrc.icon(s.2 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.2 ? .accent : .muted, altSymbol: s.2 ? "circle" : "checkmark.circle.fill", altTone: s.2 ? .muted : .accent, radio: "mb_src_r", isDefault: s.2)
        }

        let shNice = PageCraft(id: "mb_sh_niceacc", name: "Chọn Số Đẹp MB", kind: .sheet, sheetHeight: 340)
        shNice.badge("Kho Tài khoản Số đẹp 0đ", x: pad + 102, y: 34, w: 194, h: 22, style: .plainText, tone: .amber)
        shNice.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let niceList = [("6868 8888 68", "Lộc Phát · 0đ"), ("9999 0909 99", "Tứ Quý 9 · 0đ"), ("0988 686 888", "Theo SĐT · 0đ")]
        for (i, n) in niceList.enumerated() {
            let ny = 96.0 + Double(i) * 62.0
            shNice.frame(.singleRow, x: midX, y: ny, w: fullW, h: 52, radius: 14, tap: .goBack, toast: "Đã giữ số đẹp \(n.0) ✓")
            shNice.badge(n.0, x: pad + 88, y: ny, w: 148, h: 20, style: .plainText, tone: .cyan)
            shNice.badge(n.1, x: cw - pad - 68, y: ny, w: 112, h: 22, style: .softPill, tone: .amber)
        }
        shNice.badge("Mở Ngay Miễn Phí", x: midX, y: 288, w: fullW - 6, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã cấp tài khoản số đẹp thành công ✓")

        return [
            pHome.build(), pTr.build(), pScan.build(), pQr.build(), pCard.build(),
            pSav.build(), pMini.build(), pHist.build(), pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shNice.build()
        ]
    }
}
