import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // J. NGÂN HÀNG ĐỎ (TECHCOMBANK MOBILE) 1-1 TRÀN VIỀN — 11 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildTechcombankApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addTCBDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "tcb_home"),
                ("sparkles", "Rewards", "tcb_rewards"),
                ("qrcode.viewfinder", "Quét QR", "tcb_scan"),
                ("clock.arrow.circlepath", "Lịch sử", "tcb_hist"),
                ("gearshape.fill", "Cài đặt", "tcb_profile")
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

        func addTCBTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 68, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ TECHCOMBANK MOBILE (SINH LỜI TỰ ĐỘNG + U-POINT + VIETQR!)
        // =====================================================================
        let pHome = PageCraft(
            id: "tcb_home", name: "Techcombank",
            contentHeight: 1080, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "tcb_profile", pin: .top)
        pHome.badge("Xin chào, Huỳnh", x: pad + 98, y: 20, w: 118, h: 17, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("TCB PRIORITY", x: pad + 82, y: 38, w: 86, h: 16, style: .solidPill, tone: .onColor, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "tcb_hist", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tcb_hist", pin: .top)
        pHome.badge("4", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .amber, pin: .top)

        // Khối Đỏ TCB Mở Rộng + 4 Nút Tác Vụ Chính
        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.left.arrow.right", "Chuyển tiền", "tcb_transfer"),
            ("qrcode.viewfinder", "Quét QR", "tcb_scan"),
            ("bolt.fill", "Hóa đơn", "tcb_sh_bills"),
            ("creditcard.fill", "Thẻ TCB", "tcb_cards")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            let isSheet = q.2.hasPrefix("tcb_sh")
            pHome.icon(q.0, x: qx, y: 78, size: 23, tone: .onColor, tap: isSheet ? .openSheet : .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: isSheet ? .openSheet : .navigatePage, targetPage: q.2)
        }

        // Thẻ Tài Khoản & Sinh Lời Tự Động (Độc Quyền Techcombank!)
        pHome.frame(.heroCard, x: midX, y: 182, w: fullW, h: 112, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Tài khoản thanh toán", x: pad + 72, y: 146, w: 132, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Miễn phí 0đ", x: cw - pad - 54, y: 146, w: 86, h: 20, style: .softPill, tone: .green)
        let tcbBalId = pHome.badge("185.640.000đ", id: "tcb_home_bal", x: pad + 82, y: 178, w: 148, h: 28, style: .plainText, tone: .neutral, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 168, y: 178, size: 19, tone: .muted, tap: .toggleState, targetPiece: tcbBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("Mã QR", x: cw - pad - 44, y: 178, w: 68, h: 28, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "tcb_myqr")
        pHome.badge("Sinh lời tự động · +4.0%/năm", x: pad + 126, y: 214, w: 232, h: 22, style: .softPill, tone: .green, tap: .navigatePage, targetPage: "tcb_autoearn")

        // Lưới 4×2 Tiện Ích TCB Phẳng
        pHome.frame(.tallContainer, x: midX, y: 338, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let tcbSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("chart.line.uptrend.xyaxis", "Sinh lời", .green, "tcb_autoearn"),
                ("sparkles", "U-Point", .amber, "tcb_rewards"),
                ("creditcard.fill", "Thẻ tín dụng", .accent, "tcb_cards"),
                ("banknote.fill", "Rút không thẻ", .neutral, "tcb_scan")
            ],
            [
                ("bolt.fill", "Điện · Nước", .amber, "tcb_sh_bills"),
                ("iphone", "Nạp ĐT", .accent, "tcb_sh_bills"),
                ("qrcode", "VietQR Shop", .red, "tcb_myqr"),
                ("gift.fill", "Ưu đãi", .red, "tcb_rewards")
            ]
        ]
        for r in 0..<2 {
            let ry = 294.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = tcbSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("tcb_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Thẻ Sinh Lời Tự Động Nổi Bật
        pHome.frame(.mediumBanner, x: midX, y: 490, w: fullW, h: 102, accent: true, radius: 16, border: .none, tap: .navigatePage, targetPage: "tcb_autoearn")
        pHome.badge("SINH LỜI TỰ ĐỘNG", x: pad + 82, y: 462, w: 140, h: 20, style: .solidPill, tone: .onColor)
        pHome.badge("Lợi suất đến 4.0%/năm · Thanh khoản 24/7", x: pad + 150, y: 492, w: 274, h: 20, style: .plainText, tone: .onColor)
        pHome.badge("Tiền lời hôm nay: +20.340đ →", x: pad + 114, y: 518, w: 202, h: 18, style: .plainText, tone: .onColor)

        // Dải Thẻ Quà U-Point Vuốt Ngang
        pHome.badge("Techcombank Rewards · 48.200 điểm", x: pad + 128, y: 568, w: 248, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Đổi quà", x: cw - pad - 34, y: 568, w: 64, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "tcb_rewards")

        let vouW = 286.0
        let vouY = 626.0
        let tcbDeals: [(String, String, StudioSemanticTone)] = [
            ("Hoàn 10% Quét QR Techcombank", "U-Point", .red),
            ("Đổi 1.000 điểm lấy 50K Shopee", "Hot", .amber),
            ("Phòng chờ Priority · Miễn phí", "VIP", .neutral)
        ]
        for (i, d) in tcbDeals.enumerated() {
            let vx = pad + vouW / 2.0 + Double(i) * (vouW + 10.0)
            pHome.frame(.voucherTicket, x: vx, y: vouY, w: vouW, h: 74, radius: 14, hScroll: "tcb_home_rewards")
            pHome.badge(d.0, x: vx + 34, y: vouY - 12, w: 188, h: 18, style: .plainText, tone: .neutral, hScroll: "tcb_home_rewards")
            pHome.badge(d.1, x: vx - 24, y: vouY + 14, w: 72, h: 20, style: .softPill, tone: d.2, hScroll: "tcb_home_rewards")
            pHome.badge("Đổi ngay", x: vx + vouW / 2.0 - 44, y: vouY + 14, w: 72, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã đổi ✓", altTone: .green, hScroll: "tcb_home_rewards")
        }

        // Thẻ & Tài Sản 2 Cột
        let halfW = (fullW - 10) / 2.0
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 734, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "tcb_cards")
        pHome.icon("creditcard.fill", x: pad + 26, y: 706, size: 20, tone: .accent)
        pHome.badge("TCB Visa Signature", x: pad + halfW / 2, y: 738, w: halfW - 12, h: 18, style: .plainText, tone: .neutral)
        pHome.badge("Hoàn 5% Nhà hàng", x: pad + halfW / 2, y: 762, w: halfW - 12, h: 16, style: .plainText, tone: .muted)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 734, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "tcb_autoearn")
        pHome.icon("chart.line.uptrend.xyaxis", x: cw - pad - halfW + 26, y: 706, size: 20, tone: .green)
        pHome.badge("Chứng chỉ quỹ", x: cw - pad - halfW / 2, y: 738, w: halfW - 12, h: 18, style: .plainText, tone: .neutral)
        pHome.badge("+9.2% / năm", x: cw - pad - halfW / 2, y: 762, w: halfW - 12, h: 17, style: .plainText, tone: .green)

        // Biến Động Số Dư Gần Đây
        pHome.badge("Biến động số dư", x: pad + 68, y: 814, w: 132, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 814, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "tcb_hist")

        let homeTxs: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển tiền · Nguyễn Lan", "25/12 · Thành công", "-2.500.000đ", .red),
            ("chart.line.uptrend.xyaxis", "Trả lời Sinh Lời Tự Động", "25/12 · Tự động", "+20.340đ", .green),
            ("qrcode.viewfinder", "Thanh toán VietQR · Cafe", "24/12 · +120 U-Point", "-85.000đ", .red)
        ]
        for (i, tx) in homeTxs.enumerated() {
            let ty = 870.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: "tcb_receipt")
            pHome.icon(tx.0, x: pad + 28, y: ty, size: 19, tone: tx.4)
            pHome.badge(tx.1, x: pad + 148, y: ty - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tcb_receipt")
            pHome.badge(tx.2, x: pad + 136, y: ty + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHome.badge(tx.3, x: cw - pad - 48, y: ty, w: 86, h: 20, style: .plainText, tone: tx.4)
        }
        addTCBDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN TECHCOMBANK (RADIO + SYNCTEXT!)
        // =====================================================================
        let pTr = PageCraft(id: "tcb_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTCBTopBar(pTr, title: "Chuyển tiền & Thanh toán", rightBadge: "0đ phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nội bộ|Napas 24/7|Số thẻ")
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, STK, ngân hàng...")

        let contacts = ["Nguyễn Lan", "Tuấn Anh", "Minh Hải", "Gia Đình", "Chủ Nhà"]
        for (i, c) in contacts.enumerated() {
            let ax = pad + 34.0 + Double(i) * 76.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(c)", hScroll: "tcb_tr_contacts")
            pTr.badge(c, x: ax, y: 224, w: 72, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "tcb_tr_contacts")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let tcbAmtId = pTr.badge("2.500.000đ", id: "tcb_tr_amt_lbl", x: pad + 82, y: 304, w: 136, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Lời nhắn chuyển khoản...")

        let amts = [("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("2.5TR", "2.500.000đ"), ("5TR", "5.000.000đ"), ("10TR", "10.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 44.0 + Double(i) * 86.0
            pTr.badge(a.0, x: cx, y: 402, w: 76, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: tcbAmtId, hScroll: "tcb_tr_amts", radio: "tcb_tr_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("300TR (Thiếu)", x: pad + 44.0 + 5.0 * 86.0 + 20.0, y: 402, w: 112, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "tcb_sh_source", altText: "Số dư khả dụng không đủ", toast: "Tài khoản 1903 8821 còn 185.640.000đ, không đủ chuyển 300.000.000đ.", hScroll: "tcb_tr_amts", syncText: "Đổi nguồn")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "tcb_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 19, tone: .accent)
        pTr.badge("TK Thanh toán TCB", x: pad + 116, y: 458, w: 142, h: 20, style: .plainText, tone: .neutral)
        pTr.badge("185.64M", x: cw - pad - 60, y: 458, w: 78, h: 20, style: .plainText, tone: .accent)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "tcb_sh_confirm", pin: .bottom)
        addTCBDock(pTr, active: 0)

        // =====================================================================
        // 3. QUÉT QR & 4. QR CỦA TÔI & 5. SINH LỜI TỰ ĐỘNG & 6. THẺ TCB & 7. REWARDS
        // =====================================================================
        let pScan = PageCraft(id: "tcb_scan", name: "Quét QR TCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã QR", x: midX, y: 27, w: 120, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)
        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét VietQR · Tích điểm U-Point", x: midX, y: 314, w: 226, h: 24, style: .softPill, tone: .accent)
        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)
        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "tcb_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "tcb_myqr")
        pScan.badge("QR của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)
        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "tcb_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .neutral, tap: .openSheet, targetPage: "tcb_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)
        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "tcb_sh_confirm", pin: .bottom)
        addTCBDock(pScan, active: 2)

        let pQr = PageCraft(id: "tcb_myqr", name: "Mã QR TCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTCBTopBar(pQr, title: "Mã QR Nhận Tiền TCB")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("1903 8821 9999 01 · Techcombank", x: midX, y: 128, w: 230, h: 18, style: .plainText, tone: .muted)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Miễn phí 0đ · Nhận tức thì", x: midX, y: 334, w: 200, h: 24, style: .softPill, tone: .green)
        pQr.badge("Tải ảnh QR", x: pad + 64, y: 378, w: 100, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu mã QR Techcombank ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 86, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK TCB ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 86, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã mở chia sẻ QR ✓")
        addTCBDock(pQr, active: 2)

        let pAuto = PageCraft(id: "tcb_autoearn", name: "Sinh Lời Tự Động", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTCBTopBar(pAuto, title: "Sinh Lời Tự Động", rightBadge: "4.0%")
        pAuto.frame(.heroCard, x: midX, y: 154, w: fullW, h: 154, radius: 16)
        pAuto.badge("Số dư đang sinh lời", x: pad + 82, y: 100, w: 146, h: 18, style: .plainText, tone: .muted)
        pAuto.badge("Đang bật", x: cw - pad - 46, y: 100, w: 72, h: 22, style: .dotPill, tone: .green, motion: .pulse)
        pAuto.badge("175.640.000đ", x: pad + 86, y: 136, w: 156, h: 28, style: .plainText, tone: .accent)
        pAuto.badge("Tổng lời đã nhận: +4.820.500đ", x: pad + 114, y: 170, w: 212, h: 20, style: .softPill, tone: .green)
        pAuto.badge("Vẫn chi tiêu & chuyển khoản 24/7 bình thường", x: midX, y: 204, w: 286, h: 17, style: .plainText, tone: .muted)

        pAuto.frame(.singleRow, x: midX, y: 270, w: fullW, h: 54, radius: 14)
        pAuto.badge("Bật Sinh Lời Tự Động (Ngưỡng 10TR)", x: pad + 136, y: 270, w: 236, h: 19, style: .plainText, tone: .neutral)
        pAuto.frame(.switchToggle, x: cw - pad - 36, y: 270, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pAuto.frame(.richRow, x: midX, y: 348, w: fullW, h: 68, radius: 14)
        pAuto.icon("chart.line.uptrend.xyaxis", x: pad + 28, y: 348, size: 20, tone: .green)
        pAuto.badge("Tiền lời hôm nay 25/12", x: pad + 136, y: 336, w: 162, h: 19, style: .plainText, tone: .neutral)
        pAuto.badge("Cộng tự động vào 00:05", x: pad + 136, y: 360, w: 162, h: 16, style: .plainText, tone: .muted)
        pAuto.badge("+20.340đ", x: cw - pad - 48, y: 348, w: 80, h: 22, style: .plainText, tone: .green)
        addTCBDock(pAuto, active: 0)

        let pCards = PageCraft(id: "tcb_cards", name: "Thẻ Techcombank", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTCBTopBar(pCards, title: "Quản lý Thẻ TCB")
        pCards.frame(.bankCard, x: midX, y: 136, w: fullW, h: 126, accent: true, radius: 16)
        pCards.badge("TCB VISA SIGNATURE", x: midX + 20, y: 104, w: 176, h: 20, style: .plainText, tone: .onColor)
        pCards.badge("•••• •••• •••• 3309", x: midX, y: 138, w: 200, h: 20, style: .plainText, tone: .onColor)
        pCards.badge("Hạn mức: 250.000.000đ · Hoàn 5%", x: midX, y: 170, w: 236, h: 18, style: .plainText, tone: .onColor)

        pCards.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, radius: 14)
        pCards.icon("lock.fill", x: pad + 24, y: 238, size: 19, tone: .red)
        pCards.badge("Khóa thẻ tạm thời", x: pad + 110, y: 238, w: 140, h: 20, style: .plainText, tone: .neutral)
        pCards.frame(.switchToggle, x: cw - pad - 36, y: 238, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pCards.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, radius: 14)
        pCards.icon("globe", x: pad + 24, y: 300, size: 19, tone: .accent)
        pCards.badge("Thanh toán trực tuyến (E-Com)", x: pad + 148, y: 300, w: 208, h: 19, style: .plainText, tone: .neutral)
        pCards.frame(.switchToggle, x: cw - pad - 36, y: 300, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pCards.frame(.heroCard, x: midX, y: 388, w: fullW, h: 92, radius: 16)
        pCards.badge("Hạn mức thanh toán / ngày", x: pad + 104, y: 364, w: 182, h: 18, style: .plainText, tone: .muted)
        pCards.badge("100.000.000đ", x: cw - pad - 58, y: 364, w: 100, h: 20, style: .plainText, tone: .accent)
        pCards.frame(.sliderThin, x: midX, y: 406, w: fullW - 28, h: 24)
        addTCBDock(pCards, active: 0)

        let pRew = PageCraft(
            id: "tcb_rewards", name: "U-Point Rewards",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pRew.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pRew.badge("Techcombank Rewards", x: pad + 96, y: 22, w: 184, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pRew.badge("48.200 điểm", x: cw - pad - 54, y: 22, w: 94, h: 22, style: .solidPill, tone: .onColor, pin: .top)
        pRew.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm voucher U-Point, hoàn tiền...")

        let rCats = ["Tất cả", "Ăn uống", "Mua sắm", "Du lịch", "Hoàn tiền"]
        for (i, rc) in rCats.enumerated() {
            let rx = pad + 48.0 + Double(i) * 96.0
            pRew.badge(rc, x: rx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tcb_rew_cats", radio: "tcb_rew_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let rewRows = [
            ("Đổi 1.000 U-Point → 50K Shopee", "Hot"),
            ("Hoàn 10% Quét QR tại WinMart", "Hoàn tiền"),
            ("Giảm 100K Nhà hàng Golden Gate", "Ưu đãi"),
            ("Miễn phí phòng chờ sân bay", "Priority")
        ]
        for (i, rw) in rewRows.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pRew.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pRew.badge(rw.0, x: pad + 174, y: vy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pRew.badge(rw.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: .red)
            pRew.badge("Đổi quà", x: cw - pad - 44, y: vy, w: 68, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã đổi ✓", altTone: .green)
        }
        addTCBDock(pRew, active: 1)

        // 8. LỊCH SỬ & 9. SMART OTP & 10. BIÊN LAI & 11. CÀI ĐẶT
        let pHist = PageCraft(
            id: "tcb_hist", name: "Lịch Sử TCB",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: pad + 82, y: 22, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.badge("TB biến động", x: cw - pad - 52, y: 22, w: 90, h: 22, style: .solidPill, tone: .onColor, tap: .showPushBanner, targetPage: "tcb_receipt", altText: "Techcombank · +20.340đ Sinh Lời", altTone: .green, toast: "Tiền lời tự động hôm nay đã cộng vào tài khoản", pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm giao dịch Techcombank...")

        let hFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Sinh lời", "Quét QR"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 48.0 + Double(i) * 96.0
            pHist.badge(hf, x: hx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tcb_hist_flt", radio: "tcb_hist_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        for (i, tx) in homeTxs.enumerated() {
            let hy = 186.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: "tcb_receipt")
            pHist.icon(tx.0, x: pad + 28, y: hy, size: 19, tone: tx.4)
            pHist.badge(tx.1, x: pad + 148, y: hy - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tcb_receipt")
            pHist.badge(tx.2, x: pad + 136, y: hy + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHist.badge(tx.3, x: cw - pad - 48, y: hy, w: 86, h: 20, style: .plainText, tone: tx.4)
        }
        addTCBDock(pHist, active: 3)

        let pOtp = PageCraft(id: "tcb_otp", name: "Smart OTP TCB", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("Techcombank Smart OTP", x: midX, y: 28, w: 186, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)
        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã mở khóa Smart OTP", x: midX, y: 132, w: 234, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)
        let tcbPinId = pOtp.frame(.pinCodeRow, id: "tcb_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "tcb_receipt", toast: "Xác thực Smart OTP thành công ✓")
        pOtp.badge("Thử sai Smart OTP", x: midX, y: 278, w: 142, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: tcbPinId, toast: "Mã mở khóa Smart OTP không đúng · Còn 4 lần")
        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "tcb_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        let pRecp = PageCraft(id: "tcb_receipt", name: "Biên Lai TCB", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Chuyển thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("2.500.000đ", x: midX, y: 148, w: 168, h: 30, style: .plainText, tone: .accent)
        pRecp.badge("Techcombank · 0đ phí", x: midX, y: 180, w: 158, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("NGUYEN THI LAN", x: cw - pad - 76, y: 254, w: 132, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Mã giao dịch", x: pad + 56, y: 294, w: 94, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("FT2635988124", x: cw - pad - 68, y: 294, w: 118, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã chia sẻ biên lai TCB ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "tcb_home", pin: .bottom)

        let pProf = PageCraft(
            id: "tcb_profile", name: "Cài Đặt TCB",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Techcombank Priority", x: pad + 148, y: 64, w: 168, h: 18, style: .plainText, tone: .onColor, pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "tcb_autoearn")
        pProf.icon("chart.line.uptrend.xyaxis", x: pad + 26, y: 154, size: 19, tone: .green)
        pProf.badge("Sinh Lời Tự Động (Đang bật)", x: pad + 148, y: 154, w: 198, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 218, size: 19, tone: .green)
        pProf.badge("Xác thực sinh trắc học Face ID", x: pad + 150, y: 218, w: 204, h: 19, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 218, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 282, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "tcb_otp")
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 282, size: 19, tone: .green)
        pProf.badge("Cài đặt Smart OTP", x: pad + 114, y: 282, w: 136, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 282, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 374, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "tcb_home", altText: "Đăng xuất Techcombank?", toast: "Xác nhận kết thúc phiên đăng nhập.")
        addTCBDock(pProf, active: 4)

        // 3 BẢNG TRƯỢT
        let shConf = PageCraft(id: "tcb_sh_confirm", name: "Xác Nhận TCB", kind: .sheet, sheetHeight: 340)
        shConf.badge("Xác nhận giao dịch", x: pad + 88, y: 34, w: 160, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 122, radius: 14)
        shConf.badge("TK nguồn: 1903 8821 9999 01", x: pad + 124, y: 100, w: 222, h: 19, style: .plainText, tone: .neutral)
        shConf.badge("Số tiền: 2.500.000đ · 0đ phí", x: pad + 118, y: 134, w: 210, h: 20, style: .plainText, tone: .accent)
        shConf.badge("Bảo vệ bởi Techcombank Smart OTP", x: pad + 134, y: 168, w: 242, h: 17, style: .plainText, tone: .green)
        shConf.badge("Xác thực & Chuyển ngay", x: midX, y: 256, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "tcb_otp", altText: "Đang xác thực sinh trắc học...")

        let shSrc = PageCraft(id: "tcb_sh_source", name: "Chọn Nguồn Tiền", kind: .sheet, sheetHeight: 290)
        shSrc.badge("Chọn tài khoản nguồn", x: pad + 92, y: 34, w: 172, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs = [("TK Thanh toán TCB", "185.640.000đ", true), ("Thẻ Visa Signature", "HM 250M", false)]
        for (i, s) in srcs.enumerated() {
            let sy = 96.0 + Double(i) * 60.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.0)")
            shSrc.badge(s.0, x: pad + 92, y: sy, w: 150, h: 19, style: .plainText, tone: .neutral)
            shSrc.badge(s.1, x: cw - pad - 92, y: sy, w: 98, h: 18, style: .plainText, tone: .accent)
            shSrc.icon(s.2 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.2 ? .accent : .muted, altSymbol: s.2 ? "circle" : "checkmark.circle.fill", altTone: s.2 ? .muted : .accent, radio: "tcb_src_r", isDefault: s.2)
        }

        let shBills = PageCraft(id: "tcb_sh_bills", name: "Thanh Toán Hóa Đơn", kind: .sheet, sheetHeight: 320)
        shBills.badge("Thanh toán hóa đơn 0đ phí", x: pad + 106, y: 34, w: 202, h: 22, style: .plainText, tone: .neutral)
        shBills.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let bills: [(String, String, String, StudioSemanticTone)] = [
            ("bolt.fill", "Hóa đơn Điện EVN", "685.000đ", .amber),
            ("drop.fill", "Hóa đơn Nước sạch", "142.000đ", .cyan),
            ("wifi", "Internet FPT Telecom", "235.000đ", .green)
        ]
        for (i, b) in bills.enumerated() {
            let by = 96.0 + Double(i) * 62.0
            shBills.frame(.singleRow, x: midX, y: by, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "tcb_sh_confirm")
            shBills.icon(b.0, x: pad + 24, y: by, size: 19, tone: b.3)
            shBills.badge(b.1, x: pad + 122, y: by, w: 158, h: 19, style: .plainText, tone: .neutral)
            shBills.badge(b.2, x: cw - pad - 48, y: by, w: 78, h: 20, style: .softPill, tone: .accent)
        }

        return [
            pHome.build(), pTr.build(), pScan.build(), pQr.build(), pAuto.build(),
            pCards.build(), pRew.build(), pHist.build(), pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shBills.build()
        ]
    }
}
