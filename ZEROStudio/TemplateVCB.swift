import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // M. VCB XANH LÁ (VCB DIGIBANK) 1-1 TRÀN VIỀN — 11 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildVCBApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addVCBDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "vcb_home"),
                ("arrow.left.arrow.right", "Chuyển tiền", "vcb_transfer"),
                ("qrcode.viewfinder", "Quét QR", "vcb_scan"),
                ("sparkles", "Rewards", "vcb_rewards"),
                ("gearshape.fill", "Cài đặt", "vcb_profile")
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

        func addVCBTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 68, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ VCB DIGIBANK (YOUPRO · VCB REWARDS · SMART OTP!)
        // =====================================================================
        let pHome = PageCraft(
            id: "vcb_home", name: "VCB Digibank",
            contentHeight: 1080, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "vcb_profile", pin: .top)
        pHome.badge("HUYNH NGUYEN", x: pad + 98, y: 20, w: 118, h: 17, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("VCB PRIORITY", x: pad + 82, y: 38, w: 88, h: 16, style: .solidPill, tone: .amber, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "vcb_hist", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "vcb_hist", pin: .top)
        pHome.badge("3", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.left.arrow.right", "Chuyển 24/7", "vcb_transfer"),
            ("qrcode.viewfinder", "Quét QR", "vcb_scan"),
            ("banknote.fill", "Tiết kiệm", "vcb_savings"),
            ("creditcard.fill", "Quản lý thẻ", "vcb_cards")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            pHome.icon(q.0, x: qx, y: 78, size: 23, tone: .onColor, tap: .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: q.2)
        }

        // Thẻ Tài Khoản Vietcombank
        pHome.frame(.heroCard, x: midX, y: 184, w: fullW, h: 114, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Tài khoản thanh toán", x: pad + 72, y: 148, w: 132, h: 18, style: .plainText, tone: .muted)
        pHome.badge("YouPro", x: cw - pad - 44, y: 148, w: 66, h: 20, style: .softPill, tone: .accent)
        let vcbBalId = pHome.badge("142.900.000đ", id: "vcb_home_bal", x: pad + 82, y: 182, w: 148, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 168, y: 182, size: 19, tone: .muted, tap: .toggleState, targetPiece: vcbBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("1018 8821 99", x: pad + 66, y: 218, w: 112, h: 20, style: .softPill, tone: .green, tap: .showToast, toast: "Đã sao chép STK 1018 8821 99 ✓")
        pHome.badge("Mã VietQR", x: cw - pad - 54, y: 218, w: 92, h: 24, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "vcb_myqr")

        // Lưới 4×2 Tính Năng VCB Digibank
        pHome.frame(.tallContainer, x: midX, y: 342, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let vcbSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bolt.fill", "Hóa đơn", .amber, "vcb_sh_confirm"),
                ("iphone", "Nạp ĐT", .accent, "vcb_sh_confirm"),
                ("sparkles", "VCB Rewards", .amber, "vcb_rewards"),
                ("car.fill", "Đặt Taxi", .green, "vcb_sh_confirm")
            ],
            [
                ("airplane", "Vé máy bay", .cyan, "vcb_sh_confirm"),
                ("shield.fill", "Bảo hiểm", .green, "vcb_savings"),
                ("clock.arrow.circlepath", "Sao kê", .muted, "vcb_hist"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "vcb_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 298.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = vcbSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("vcb_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Dải Banner VCB Digibank Vuốt Ngang
        pHome.badge("Ưu đãi VCB Digibank", x: pad + 78, y: 458, w: 154, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 528.0
        let vcbBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("VCB Rewards · Đổi Quà Không Giới Hạn", "32.800 điểm · Đổi Voucher & Dặm bay", "VIP", .amber, "vcb_rewards"),
            ("Tiết Kiệm Trực Tuyến · +0.2% Lãi Suất", "Mở sổ online 24/7 chỉ từ 3.000.000đ", "ONLINE", .green, "vcb_savings"),
            ("Miễn Phí Chuyển Tiền & Duy Trì TK", "Không yêu cầu số dư tối thiểu", "0Đ PHÍ", .cyan, "vcb_transfer")
        ]
        for (i, b) in vcbBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 104, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "vcb_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 44, y: banY - 26, w: 66, h: 20, style: .solidPill, tone: i == 0 ? .amber : b.3, hScroll: "vcb_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 20, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "vcb_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 17, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "vcb_home_banners")
        }

        // 2 Khối Tiết Kiệm + VCB Rewards
        let halfW = (fullW - 10) / 2.0
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 654, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "vcb_savings")
        pHome.icon("banknote.fill", x: pad + 26, y: 626, size: 20, tone: .green)
        pHome.badge("Tiết kiệm Online", x: pad + halfW / 2, y: 658, w: halfW - 12, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("250.000.000đ · 5.2%", x: pad + halfW / 2, y: 682, w: halfW - 12, h: 17, style: .plainText, tone: .green)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 654, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "vcb_rewards")
        pHome.icon("sparkles", x: cw - pad - halfW + 26, y: 626, size: 20, tone: .amber)
        pHome.badge("VCB Rewards", x: cw - pad - halfW / 2, y: 658, w: halfW - 12, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("32.800 điểm", x: cw - pad - halfW / 2, y: 682, w: halfW - 12, h: 17, style: .plainText, tone: .amber)

        // Lịch Sử Giao Dịch Gần Đây
        pHome.badge("Lịch sử giao dịch", x: pad + 68, y: 734, w: 136, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Sao kê", x: cw - pad - 34, y: 734, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vcb_hist")

        let homeTxs: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển 24/7 · Hoàng Phúc", "25/12 · Miễn phí", "-3.000.000đ", .red),
            ("arrow.down.left", "Nhận lương Tháng 12", "24/12 · Thành công", "+28.500.000đ", .green),
            ("bolt.fill", "Thanh toán Điện EVN", "22/12 · Tự động", "-740.000đ", .amber)
        ]
        for (i, tx) in homeTxs.enumerated() {
            let ty = 792.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "vcb_receipt")
            pHome.icon(tx.0, x: pad + 28, y: ty, size: 19, tone: tx.4)
            pHome.badge(tx.1, x: pad + 148, y: ty - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "vcb_receipt")
            pHome.badge(tx.2, x: pad + 136, y: ty + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHome.badge(tx.3, x: cw - pad - 50, y: ty, w: 90, h: 20, style: .plainText, tone: tx.4)
        }
        addVCBDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN VCB (RADIO + SYNCTEXT!)
        // =====================================================================
        let pTr = PageCraft(id: "vcb_transfer", name: "Chuyển Tiền VCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVCBTopBar(pTr, title: "Chuyển tiền nhanh 24/7", rightBadge: "0đ phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nội bộ|Napas 24/7|Số thẻ")
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, số tài khoản VCB / NH...")

        let contacts = ["Hoàng Phúc", "Thanh Mai", "Công Ty", "Gia Đình", "Bố"]
        for (i, c) in contacts.enumerated() {
            let ax = pad + 34.0 + Double(i) * 76.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người thụ hưởng: \(c)", hScroll: "vcb_tr_contacts")
            pTr.badge(c, x: ax, y: 224, w: 72, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "vcb_tr_contacts")
        }

        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let vcbAmtId = pTr.badge("3.000.000đ", id: "vcb_tr_amt_lbl", x: pad + 82, y: 304, w: 136, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nội dung chuyển tiền...")

        let amts = [("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("3TR", "3.000.000đ"), ("5TR", "5.000.000đ"), ("10TR", "10.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 44.0 + Double(i) * 86.0
            pTr.badge(a.0, x: cx, y: 402, w: 76, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vcbAmtId, hScroll: "vcb_tr_amts", radio: "vcb_tr_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("200TR (Thiếu)", x: pad + 44.0 + 5.0 * 86.0 + 20.0, y: 402, w: 112, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "vcb_sh_source", altText: "Số dư VCB không đủ", toast: "TK 1018 8821 99 còn 142.900.000đ, không đủ cho lệnh 200.000.000đ.", hScroll: "vcb_tr_amts", syncText: "Đổi nguồn")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "vcb_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 19, tone: .accent)
        pTr.badge("TK 1018 8821 99", x: pad + 114, y: 458, w: 138, h: 20, style: .plainText, tone: .neutral)
        pTr.badge("142.90M", x: cw - pad - 58, y: 458, w: 78, h: 20, style: .plainText, tone: .accent)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vcb_sh_confirm", pin: .bottom)
        addVCBDock(pTr, active: 1)

        // 3. QUÉT QR & 4. VIETQR & 5. TIẾT KIỆM & 6. THẺ & 7. REWARDS
        let pScan = PageCraft(id: "vcb_scan", name: "Quét QR VCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã QR VCB", x: midX, y: 27, w: 152, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)
        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét VNPAY-QR & VietQR 24/7", x: midX, y: 314, w: 222, h: 24, style: .softPill, tone: .accent)
        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)
        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "vcb_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .neutral, tap: .navigatePage, targetPage: "vcb_myqr")
        pScan.badge("QR của tôi", x: midX, y: 428, w: 84, h: 16, style: .plainText, tone: .accent)
        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "vcb_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .green, tap: .openSheet, targetPage: "vcb_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)
        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vcb_sh_confirm", pin: .bottom)
        addVCBDock(pScan, active: 2)

        let pQr = PageCraft(id: "vcb_myqr", name: "VietQR VCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVCBTopBar(pQr, title: "Mã VietQR Vietcombank")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pQr.badge("1018 8821 99 · Vietcombank", x: midX, y: 128, w: 204, h: 18, style: .plainText, tone: .green)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Nhận tiền Napas 24/7 · 0đ phí", x: midX, y: 334, w: 214, h: 24, style: .softPill, tone: .green)
        pQr.badge("Tải QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu VietQR VCB ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép STK VCB ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Đã chia sẻ VietQR ✓")
        addVCBDock(pQr, active: 2)

        let pSav = PageCraft(id: "vcb_savings", name: "Tiết Kiệm VCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVCBTopBar(pSav, title: "Tiết kiệm trực tuyến")
        pSav.frame(.heroCard, x: midX, y: 140, w: fullW, h: 130, radius: 16)
        pSav.badge("Tổng sổ tiết kiệm VCB", x: pad + 90, y: 98, w: 160, h: 18, style: .plainText, tone: .muted)
        let vcbRateId = pSav.badge("Lãi suất: 5.2%/năm", id: "vcb_sav_rate", x: cw - pad - 72, y: 98, w: 126, h: 22, style: .softPill, tone: .green)
        pSav.badge("250.000.000đ", x: pad + 86, y: 138, w: 156, h: 28, style: .plainText, tone: .accent)
        pSav.badge("Cộng +0.2% khi gửi trực tuyến trên Digibank", x: pad + 150, y: 176, w: 274, h: 17, style: .plainText, tone: .green)

        let terms = [("1 Tháng", "Lãi suất: 3.1%/năm"), ("3 Tháng", "Lãi suất: 3.4%/năm"), ("6 Tháng", "Lãi suất: 4.5%/năm"), ("12 Tháng", "Lãi suất: 5.2%/năm")]
        for (i, t) in terms.enumerated() {
            let tx = pad + 48.0 + Double(i) * 96.0
            pSav.badge(t.0, x: tx, y: 240, w: 88, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vcbRateId, hScroll: "vcb_sav_terms", radio: "vcb_sav_r", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: t.1)
        }
        pSav.badge("Mở Sổ Tiết Kiệm Online", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vcb_sh_confirm", pin: .bottom)
        addVCBDock(pSav, active: 0)

        let pCard = PageCraft(id: "vcb_cards", name: "Thẻ VCB", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVCBTopBar(pCard, title: "Quản lý Thẻ VCB")
        pCard.frame(.bankCard, x: midX, y: 136, w: fullW, h: 126, accent: true, radius: 16)
        pCard.badge("VCB VISA PLATINUM", x: midX + 20, y: 104, w: 176, h: 20, style: .plainText, tone: .neutral)
        pCard.badge("•••• •••• •••• 8821", x: midX, y: 138, w: 200, h: 20, style: .plainText, tone: .neutral)
        pCard.badge("Hạn mức: 200.000.000đ · Hoàn tiền", x: midX, y: 170, w: 236, h: 18, style: .plainText, tone: .neutral)
        pCard.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, radius: 14)
        pCard.icon("lock.fill", x: pad + 24, y: 238, size: 19, tone: .red)
        pCard.badge("Khóa thẻ tạm thời", x: pad + 114, y: 238, w: 144, h: 20, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 238, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)
        pCard.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, radius: 14)
        pCard.icon("globe", x: pad + 24, y: 300, size: 19, tone: .green)
        pCard.badge("Thanh toán Online / Apple Pay", x: pad + 148, y: 300, w: 208, h: 19, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 300, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addVCBDock(pCard, active: 0)

        let pRew = PageCraft(id: "vcb_rewards", name: "VCB Rewards", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pRew.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pRew.badge("VCB Rewards", x: pad + 68, y: 22, w: 128, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pRew.badge("32.800 điểm", x: cw - pad - 54, y: 22, w: 94, h: 22, style: .solidPill, tone: .amber, pin: .top)
        pRew.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm quà tặng VCB Rewards...")

        let rCats = ["Tất cả", "Ăn uống", "Mua sắm", "Dặm bay", "Nạp ĐT"]
        for (i, rc) in rCats.enumerated() {
            let rx = pad + 48.0 + Double(i) * 96.0
            pRew.badge(rc, x: rx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vcb_rew_cats", radio: "vcb_rew_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let rewRows = [("Đổi 1.000 điểm → Thẻ nạp 50K", "Hot"), ("Voucher Phúc Long 100K", "Ăn uống"), ("Đổi 2.000 Dặm Bông Sen Vàng", "VIP")]
        for (i, rw) in rewRows.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pRew.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pRew.badge(rw.0, x: pad + 174, y: vy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pRew.badge(rw.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: .amber)
            pRew.badge("Đổi quà", x: cw - pad - 44, y: vy, w: 68, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã đổi ✓", altTone: .green)
        }
        addVCBDock(pRew, active: 3)

        // 8. LỊCH SỬ & 9. VCB SMART OTP & 10. BIÊN LAI & 11. CÀI ĐẶT
        let pHist = PageCraft(id: "vcb_hist", name: "Sao Kê VCB", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addVCBTopBar(pHist, title: "Lịch sử giao dịch")
        pHist.badge("Thử TB biến động VCB", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "vcb_receipt", altText: "VCB Digibank · +28.500.000đ", altTone: .green, toast: "TK 1018 8821 99 nhận lương Tháng 12 · Số dư 142.9M", pin: .bottom)
        let hFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Hóa đơn"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 48.0 + Double(i) * 96.0
            pHist.badge(hf, x: hx, y: 82, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vcb_hist_flt", radio: "vcb_hist_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        for (i, tx) in homeTxs.enumerated() {
            let hy = 152.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: "vcb_receipt")
            pHist.icon(tx.0, x: pad + 28, y: hy, size: 19, tone: tx.4)
            pHist.badge(tx.1, x: pad + 148, y: hy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pHist.badge(tx.2, x: pad + 136, y: hy + 12, w: 150, h: 16, style: .plainText, tone: .muted)
            pHist.badge(tx.3, x: cw - pad - 50, y: hy, w: 90, h: 20, style: .plainText, tone: tx.4)
        }
        addVCBDock(pHist, active: 0)

        let pOtp = PageCraft(id: "vcb_otp", name: "VCB Smart OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("VCB-Smart OTP", x: midX, y: 28, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)
        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập PIN VCB-Smart OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)
        let vcbPinId = pOtp.frame(.pinCodeRow, id: "vcb_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "vcb_receipt", toast: "Xác thực VCB-Smart OTP thành công ✓")
        pOtp.badge("Thử sai Smart OTP", x: midX, y: 278, w: 142, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: vcbPinId, toast: "Mã VCB-Smart OTP không hợp lệ · Còn 4 lần")
        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "vcb_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        let pRecp = PageCraft(id: "vcb_receipt", name: "Biên Lai VCB", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Chuyển tiền thành công", x: midX, y: 80, w: 214, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("3.000.000đ", x: midX, y: 148, w: 168, h: 30, style: .plainText, tone: .accent)
        pRecp.badge("VCB Digibank · 0đ phí", x: midX, y: 180, w: 168, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người thụ hưởng", x: pad + 64, y: 254, w: 112, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("TRAN HOANG PHUC", x: cw - pad - 82, y: 254, w: 148, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Mã giao dịch", x: pad + 56, y: 294, w: 94, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("VCB2612253310", x: cw - pad - 68, y: 294, w: 118, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã chia sẻ biên lai VCB ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "vcb_home", pin: .bottom)

        let pProf = PageCraft(id: "vcb_profile", name: "Cài Đặt VCB", contentHeight: 720, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("VCB Priority · YouPro", x: pad + 150, y: 64, w: 172, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 154, size: 19, tone: .green)
        pProf.badge("Sinh trắc học Face ID", x: pad + 128, y: 154, w: 162, h: 19, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 154, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        pProf.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "vcb_otp")
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 218, size: 19, tone: .green)
        pProf.badge("Cài đặt VCB-Smart OTP", x: pad + 132, y: 218, w: 172, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 218, size: 14, tone: .muted)
        pProf.badge("Đăng xuất", x: midX, y: 314, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "vcb_home", altText: "Đăng xuất VCB Digibank?", toast: "Xác nhận kết thúc phiên giao dịch.")
        addVCBDock(pProf, active: 4)

        // 3 BẢNG TRƯỢT
        let shConf = PageCraft(id: "vcb_sh_confirm", name: "Xác Nhận VCB", kind: .sheet, sheetHeight: 340)
        shConf.badge("Xác nhận giao dịch VCB", x: pad + 96, y: 34, w: 180, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 122, radius: 14)
        shConf.badge("TK nguồn: 1018 8821 99 (VCB)", x: pad + 122, y: 100, w: 218, h: 19, style: .plainText, tone: .neutral)
        shConf.badge("Số tiền: 3.000.000đ · 0đ phí", x: pad + 118, y: 134, w: 210, h: 20, style: .plainText, tone: .accent)
        shConf.badge("Xác thực VCB-Smart OTP an toàn", x: pad + 126, y: 168, w: 226, h: 17, style: .plainText, tone: .green)
        shConf.badge("Xác nhận & Nhập Smart OTP", x: midX, y: 256, w: fullW - 6, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "vcb_otp", altText: "Đang kết nối VCB-Smart OTP...")

        let shSrc = PageCraft(id: "vcb_sh_source", name: "Nguồn Tiền VCB", kind: .sheet, sheetHeight: 290)
        shSrc.badge("Chọn tài khoản VCB", x: pad + 88, y: 34, w: 164, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs = [("TK 1018 8821 99", "142.900.000đ", true), ("Thẻ Visa Platinum", "HM 200M", false)]
        for (i, s) in srcs.enumerated() {
            let sy = 96.0 + Double(i) * 60.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.0)")
            shSrc.badge(s.0, x: pad + 92, y: sy, w: 150, h: 19, style: .plainText, tone: .neutral)
            shSrc.badge(s.1, x: cw - pad - 92, y: sy, w: 98, h: 18, style: .plainText, tone: .accent)
            shSrc.icon(s.2 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.2 ? .accent : .muted, altSymbol: s.2 ? "circle" : "checkmark.circle.fill", altTone: s.2 ? .muted : .accent, radio: "vcb_src_r", isDefault: s.2)
        }

        let shAll = PageCraft(id: "vcb_sh_all", name: "Tất Cả VCB", kind: .sheet, sheetHeight: 300)
        shAll.badge("Tiện ích VCB Digibank", x: pad + 92, y: 34, w: 174, h: 22, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<2 {
            let sy = 104.0 + Double(r) * 90.0
            for c in 0..<4 {
                let it = vcbSvcs[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "vcb_sh_all" ? "vcb_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("vcb_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pTr.build(), pScan.build(), pQr.build(), pSav.build(),
            pCard.build(), pRew.build(), pHist.build(), pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shAll.build()
        ]
    }
}
