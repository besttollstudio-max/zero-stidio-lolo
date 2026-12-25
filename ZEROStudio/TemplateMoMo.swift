import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // B. VÍ MOMO 1-1 CHUẨN HOÀN THIỆN — 16 MÀN HÌNH + 4 BẢNG TRƯỢT (0 KẼ HỞ · 0 ĐÈ CHỮ · 0 LỖI CUỘN!)
    // =========================================================================
    static func buildMoMoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addMoMoDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "MoMo", "mm_home"),
                ("gift.fill", "Ưu đãi", "mm_deals"),
                ("qrcode.viewfinder", "Quét mã", "mm_scan_qr"),
                ("clock.arrow.circlepath", "Lịch sử", "mm_hist"),
                ("person.fill", "Tôi", "mm_profile")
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

        func addMoMoTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 186, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 36, y: 27, w: 66, h: 22, style: .solidPill, tone: .onColor, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ VÍ MOMO — LIỀN KHỐI KÉO XUỐNG KHÔNG TÁCH · 0 LỘ CHỮ ĐÁY!
        // =====================================================================
        let pHome = PageCraft(
            id: "mm_home", name: "MoMo · Trang Chủ",
            contentHeight: 1068, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) CỨNG TRÊN CÙNG: Thanh Tìm Kiếm + Tai Nghe + Chuông (Màu #A50064 Liền Khối!)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm dịch vụ, tiện ích...")
        pHome.icon("headphones", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Trung tâm Trợ giúp MoMo 24/7", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "mm_noti", pin: .top)
        pHome.badge("3", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) VÙNG CUỘN DỌC: Khối Hồng Mở Rộng + 4 Hộp Trắng Đặc Trưng MoMo!
        pHome.frame(.headerBar, x: midX, y: 101, w: cw, h: 106, accent: true, radius: 24, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("arrow.down.circle.fill", "Nạp/Rút", "mm_topup"),
            ("qrcode", "Nhận tiền", "mm_receive_qr"),
            ("qrcode.viewfinder", "Quét mã", "mm_scan_qr"),
            ("creditcard.fill", "Thanh toán", "mm_sh_confirm")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            let isSheet = q.2.hasPrefix("mm_sh")
            let qTap: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pHome.frame(.iconBoxSmall, x: qx, y: 76, w: 40, h: 40, radius: 12, border: .none, surface: .flat, tap: qTap, targetPage: q.2)
            pHome.icon(q.0, x: qx, y: 76, size: 21, tone: .accent)
            pHome.badge(q.1, x: qx, y: 108, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: qTap, targetPage: q.2)
        }

        // Thẻ Số Dư Ví Nổi Lên Mép Cong Hồng
        pHome.frame(.heroCard, x: midX, y: 178, w: fullW, h: 104, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Ví của tôi", x: pad + 48, y: 146, w: 80, h: 18, style: .plainText, tone: .muted)
        pHome.badge("Đã xác thực", x: cw - pad - 66, y: 146, w: 104, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.seal.fill", tap: .navigatePage, targetPage: "mm_profile")
        let balId = pHome.badge("12.850.000đ", id: "mm_home_bal", x: pad + 78, y: 176, w: 138, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 158, y: 176, size: 19, tone: .muted, tap: .toggleState, targetPiece: balId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+ Nạp tiền", x: cw - pad - 56, y: 176, w: 88, h: 28, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_topup")
        pHome.badge("Túi Thần Tài · 25.4M", x: pad + 88, y: 210, w: 148, h: 22, style: .softPill, tone: .red, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("Ví Trả Sau · 10M", x: cw - pad - 76, y: 210, w: 126, h: 22, style: .softPill, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")

        // Lưới 12 Dịch Vụ Phẳng Trong Mảng Trắng Sạch
        pHome.frame(.tallContainer, x: midX, y: 360, w: fullW, h: 236, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let svcRows: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("arrow.left.arrow.right", "Chuyển tiền", .accent, "mm_transfer"),
                ("iphone", "Nạp ĐT", .accent, "mm_mobile"),
                ("wifi", "Data 4G/5G", .green, "mm_mobile"),
                ("bolt.fill", "Hóa đơn", .amber, "mm_bills")
            ],
            [
                ("wallet.pass.fill", "Ví Trả Sau", .purple, "mm_postpaid"),
                ("heart.circle.fill", "Túi Thần Tài", .red, "mm_tuitai"),
                ("ticket.fill", "Vé phim", .amber, "mm_cinema"),
                ("airplane", "Du lịch", .cyan, "mm_bills")
            ],
            [
                ("banknote.fill", "Trả góp", .green, "mm_bills"),
                ("gift.fill", "Quà của tôi", .red, "mm_deals"),
                ("sparkles", "Heo Đất", .amber, "mm_tuitai"),
                ("ellipsis.circle.fill", "Xem thêm", .muted, "mm_sh_allservices")
            ]
        ]
        for r in 0..<3 {
            let ry = 286.0 + Double(r) * 74.0
            for c in 0..<4 {
                let item = svcRows[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = item.3.hasPrefix("mm_sh")
                let tapAct: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: tapAct, targetPage: item.3)
                pHome.icon(item.0, x: tx, y: ry - 8, size: 20, tone: item.2, tap: tapAct, targetPage: item.3)
                pHome.badge(item.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: tapAct, targetPage: item.3)
            }
        }

        // (C) DẢI BANNER VUỐT NGANG (Dùng .mediumBanner Sạch — KHÔNG Còn Ô Vàng Chip Thẻ!)
        pHome.badge("Khám phá MoMo", x: pad + 62, y: 502, w: 120, h: 20, style: .plainText, tone: .neutral)
        let banW = 288.0
        let banGap = 12.0
        let banY = 574.0
        let banners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Siêu Hội Hoàn Tiền", "Hoàn đến 50% khi quét VietQR", "Hot", .accent, "mm_deals"),
            ("Túi Thần Tài +4.5%", "Nhận tiền lời mỗi ngày · Rút 24/7", "Sinh lời", .green, "mm_tuitai"),
            ("Ví Trả Sau 0% Lãi", "Mua trước trả sau · Miễn lãi 45 ngày", "Miễn lãi", .purple, "mm_postpaid")
        ]
        for (i, b) in banners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + banGap)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 108, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "mm_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 28, w: 72, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "mm_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "mm_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "mm_home_banners")
        }

        // (D) DẢI THẺ QUÀ VOUCHER VUỐT NGANG (Cách Cuống Vé Trái Rõ Ràng, 0 Đè Chữ!)
        pHome.frame(.pagerDots, x: midX, y: 636, w: 60, h: 10, accent: false)
        pHome.badge("Ưu đãi nổi bật", x: pad + 60, y: 658, w: 118, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 654, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_deals")

        let vouW = 296.0
        let vouY = 714.0
        let homeVouchers: [(String, String, StudioSemanticTone)] = [
            ("Giảm 50K Hóa đơn Điện", "Hot", .red),
            ("Hoàn 10% Quét VietQR", "Hoàn tiền", .cyan),
            ("Giảm 30K Vé Xem Phim", "Mới", .amber)
        ]
        for (i, v) in homeVouchers.enumerated() {
            let vx = pad + vouW / 2.0 + Double(i) * (vouW + 10.0)
            pHome.frame(.voucherTicket, x: vx, y: vouY, w: vouW, h: 76, radius: 14, hScroll: "mm_home_vouchers")
            pHome.badge(v.0, x: vx + 34, y: vouY - 14, w: 194, h: 18, style: .plainText, tone: .neutral, hScroll: "mm_home_vouchers")
            pHome.badge(v.1, x: vx - 22, y: vouY + 14, w: 78, h: 20, style: .softPill, tone: v.2, hScroll: "mm_home_vouchers")
            pHome.badge("Thu thập", x: vx + vouW / 2.0 - 44, y: vouY + 14, w: 72, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green, toast: "Đã lưu thẻ quà vào ví ✓", hScroll: "mm_home_vouchers")
        }

        // (E) TÀI CHÍNH THÔNG MINH (2 Cột)
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.badge("Tài chính thông minh", x: pad + 80, y: 784, w: 158, h: 20, style: .plainText, tone: .neutral)

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.icon("heart.circle.fill", x: pad + 26, y: 824, size: 22, tone: .red, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("Sinh lời", x: pad + halfW - 42, y: 824, w: 66, h: 20, style: .softPill, tone: .green)
        pHome.badge("Túi Thần Tài", x: pad + halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_tuitai")
        pHome.badge("+4.5%/năm · 25.4M", x: pad + halfW / 2, y: 882, w: halfW - 14, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_tuitai")

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 854, w: halfW, h: 104, radius: 16, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.icon("wallet.pass.fill", x: cw - pad - halfW + 26, y: 824, size: 22, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.badge("Miễn lãi", x: cw - pad - 42, y: 824, w: 66, h: 20, style: .softPill, tone: .purple)
        pHome.badge("Ví Trả Sau", x: cw - pad - halfW / 2, y: 858, w: halfW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_postpaid")
        pHome.badge("Hạn mức 10.000K", x: cw - pad - halfW / 2, y: 882, w: halfW - 14, h: 18, style: .plainText, tone: .purple, tap: .navigatePage, targetPage: "mm_postpaid")

        // (F) GIAO DỊCH GẦN ĐÂY (Cuộn Thoáng Hẳn Trên Thanh Đáy!)
        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 934, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 934, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "mm_hist")

        pHome.frame(.richRow, x: midX, y: 990, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pHome.icon("arrow.up.right", x: pad + 28, y: 990, size: 20, tone: .red)
        pHome.badge("Chuyển tiền · Minh An", x: pad + 136, y: 978, w: 162, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_receipt")
        pHome.badge("25/12/2026 · Thành công", x: pad + 136, y: 1002, w: 162, h: 16, style: .plainText, tone: .muted)
        pHome.badge("-500.000đ", x: cw - pad - 48, y: 990, w: 82, h: 22, style: .plainText, tone: .red)

        addMoMoDock(pHome, active: 0)

        // =====================================================================
        // 2. CHUYỂN TIỀN (0 ĐÈ PLACEHOLDER · 7 DANH BẠ + 6 MỆNH GIÁ VUỐT NGANG!)
        // =====================================================================
        let pTr = PageCraft(id: "mm_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTr, title: "Chuyển tiền", rightBadge: "Miễn phí")

        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Ví MoMo|Ngân hàng|SĐT")
        pTr.frame(.searchBar, x: midX, y: 134, w: fullW, h: 38, placeholder: "Tìm tên, SĐT, ngân hàng...")

        let contacts = ["Minh An", "Linh Chi", "Tuấn Dev", "Ngọc Hà", "Mẹ", "Hải Nam", "Khánh Ly"]
        for (i, name) in contacts.enumerated() {
            let ax = pad + 32.0 + Double(i) * 72.0
            pTr.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 190, w: 46, h: 46, tap: .showToast, toast: "Người nhận: \(name)", hScroll: "mm_tr_contacts")
            pTr.badge(name, x: ax, y: 224, w: 66, h: 16, style: .plainText, tone: i == 0 ? .accent : .muted, hScroll: "mm_tr_contacts")
        }

        // Thẻ Nhập Số Tiền (SunkenPanel cho số tiền mẫu + InputField sạch cho lời nhắn gõ thật!)
        pTr.frame(.heroCard, x: midX, y: 314, w: fullW, h: 122, radius: 16)
        pTr.badge("Số tiền chuyển (đ)", x: pad + 78, y: 270, w: 136, h: 18, style: .plainText, tone: .muted)
        pTr.frame(.sunkenPanel, x: midX, y: 304, w: fullW - 24, h: 40, radius: 10)
        let mmTrAmtId = pTr.badge("500.000đ", id: "mm_tr_amt_lbl", x: pad + 74, y: 304, w: 124, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nhập lời nhắn chuyển tiền...")

        let amts = [("50K", "50.000đ"), ("100K", "100.000đ"), ("200K", "200.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("2TR", "2.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 42.0 + Double(i) * 84.0
            pTr.badge(a.0, x: cx, y: 402, w: 74, h: 30, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: mmTrAmtId, hScroll: "mm_tr_amts", radio: "mm_tr_amt", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("20TR (Thiếu)", x: pad + 42.0 + 6.0 * 84.0 + 18.0, y: 402, w: 108, h: 30, style: .outlinePill, tone: .red, tap: .openSheet, targetPage: "mm_sh_lowbal", hScroll: "mm_tr_amts")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        pTr.icon("creditcard.fill", x: pad + 24, y: 458, size: 20, tone: .accent)
        pTr.badge("Nguồn tiền", x: pad + 88, y: 458, w: 84, h: 20, style: .plainText, tone: .muted)
        pTr.badge("Ví MoMo · 12.85M", x: cw - pad - 88, y: 458, w: 126, h: 20, style: .plainText, tone: .neutral)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pTr, active: 0)

        // =====================================================================
        // 3. NẠP / RÚT TIỀN (0 ĐÈ PLACEHOLDER!)
        // =====================================================================
        let pTop = PageCraft(id: "mm_topup", name: "Nạp / Rút Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTop, title: "Nạp / Rút tiền")

        pTop.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nạp tiền|Rút tiền")

        pTop.frame(.heroCard, x: midX, y: 198, w: fullW, h: 158, radius: 16)
        pTop.badge("Số dư Ví MoMo: 12.850.000đ", x: pad + 114, y: 140, w: 202, h: 20, style: .plainText, tone: .muted)
        pTop.frame(.sunkenPanel, x: midX, y: 180, w: fullW - 26, h: 44, radius: 10)
        let mmTopAmtId = pTop.badge("1.000.000đ", id: "mm_top_amt_lbl", x: pad + 82, y: 180, w: 132, h: 26, style: .plainText, tone: .accent)

        let topAmts = [("100K", "100.000đ"), ("200K", "200.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ"), ("2TR", "2.000.000đ"), ("5TR", "5.000.000đ")]
        let tw3 = (fullW - 40) / 3.0
        for i in 0..<6 {
            let r = i / 3
            let c = i % 3
            let ax = pad + 14 + Double(c) * (tw3 + 6) + tw3 / 2
            let ay = 226.0 + Double(r) * 32.0
            pTop.badge(topAmts[i].0, x: ax, y: ay, w: tw3, h: 26, style: i == 3 ? .solidPill : .outlinePill, tone: .accent, targetPiece: mmTopAmtId, radio: "mm_top_amt", isDefault: i == 3, altStyle: i == 3 ? .outlinePill : .solidPill, syncText: topAmts[i].1)
        }

        pTop.frame(.bankCard, x: midX, y: 334, w: fullW, h: 82, radius: 16, tap: .openSheet, targetPage: "mm_sh_source")
        pTop.badge("Vietcombank •••• 8821", x: pad + 138, y: 320, w: 164, h: 22, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        pTop.badge("Đã liên kết · Miễn phí", x: pad + 136, y: 346, w: 158, h: 20, style: .softPill, tone: .green)
        pTop.icon("chevron.right", x: cw - pad - 18, y: 334, size: 15, tone: .muted)

        pTop.badge("Đang bảo vệ chuẩn PCI DSS", x: midX, y: dockY - 104, w: 204, h: 24, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill", pin: .bottom)
        pTop.badge("Nạp tiền ngay", x: midX, y: dockY - 60, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pTop, active: 0)

        // =====================================================================
        // 4. QUÉT MÃ QR MOMO (CAMERA TỐI TRÀN VIỀN 100% NHƯ APP THẬT!)
        // =====================================================================
        let pScan = PageCraft(id: "mm_scan_qr", name: "Quét Mã QR", builtHeight: ch, topBleed: false, bottomBleed: true)
        let mmCamH = max(720.0, ch + 180.0)
        pScan.frame(.tallContainer, x: midX, y: mmCamH / 2.0 - 40.0, w: cw, h: mmCamH, radius: 0, border: .none, surface: .sunken)

        pScan.icon("chevron.left", x: pad + 12, y: 28, size: 20, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét mã QR", x: midX, y: 28, w: 132, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 28, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, toast: "Đã bật/tắt đèn Flash", pin: .top)

        pScan.frame(.qrMiniBox, x: midX, y: 196, w: 184, h: 184, radius: 22)
        pScan.frame(.progressThin, x: midX, y: 196, w: 176, h: 6, motion: .progressRun)
        pScan.badge("Đưa mã VietQR / MoMo vào khung", x: midX, y: 318, w: 236, h: 26, style: .softPill, tone: .onColor)

        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 396, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 396, size: 20, tone: .accent)
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 432, w: 72, h: 16, style: .plainText, tone: .onColor)

        pScan.frame(.circleIcon, x: midX, y: 396, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "mm_receive_qr")
        pScan.icon("qrcode", x: midX, y: 396, size: 22, tone: .onColor)
        pScan.badge("Mã của tôi", x: midX, y: 432, w: 84, h: 16, style: .plainText, tone: .onColor)

        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 396, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "mm_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 396, size: 20, tone: .green)
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 432, w: 84, h: 16, style: .plainText, tone: .onColor)

        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pScan, active: 2)

        // =====================================================================
        // 5. NHẬN TIỀN / MÃ VIETQR CỦA TÔI
        // =====================================================================
        let pRec = PageCraft(id: "mm_receive_qr", name: "Mã QR Nhận Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pRec, title: "Nhận tiền · VietQR")

        pRec.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pRec.badge("HUYNH NGUYEN", x: midX, y: 104, w: 170, h: 24, style: .plainText, tone: .neutral)
        pRec.badge("0988 ••• 686 · Ví MoMo", x: midX, y: 128, w: 182, h: 18, style: .plainText, tone: .muted)
        pRec.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pRec.badge("Miễn phí chuyển nhận 24/7", x: midX, y: 334, w: 200, h: 24, style: .softPill, tone: .green)
        pRec.badge("Tải ảnh QR", x: pad + 64, y: 378, w: 100, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu ảnh mã QR vào máy ✓")
        pRec.badge("Sao chép", x: midX, y: 378, w: 86, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép SĐT nhận tiền ✓")
        pRec.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 86, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_share")

        pRec.badge("Mở Camera Quét Mã", x: midX, y: dockY - 62, w: fullW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "mm_scan_qr", pin: .bottom)
        addMoMoDock(pRec, active: 2)

        // =====================================================================
        // 6. THANH TOÁN HÓA ĐƠN
        // =====================================================================
        let pBill = PageCraft(id: "mm_bills", name: "Hóa Đơn", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pBill, title: "Thanh toán hóa đơn")

        pBill.frame(.searchBar, x: midX, y: 84, w: fullW, h: 38, placeholder: "Tìm mã khách hàng, nhà cung cấp...")
        let billCats: [(String, String, StudioSemanticTone)] = [
            ("bolt.fill", "Điện EVN", .amber),
            ("drop.fill", "Nước", .cyan),
            ("wifi", "Internet", .green),
            ("tv.fill", "Truyền hình", .accent)
        ]
        pBill.frame(.mediumBanner, x: midX, y: 156, w: fullW, h: 86, radius: 16)
        for (i, b) in billCats.enumerated() {
            let bx = pad + 6 + svcW * (Double(i) + 0.5)
            pBill.frame(.circleIcon, x: bx, y: 146, w: 40, h: 40, border: .none, surface: .sunken, tap: .showToast, toast: "Danh mục: \(b.1)")
            pBill.icon(b.0, x: bx, y: 146, size: 19, tone: b.2)
            pBill.badge(b.1, x: bx, y: 178, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }

        pBill.frame(.heroCard, x: midX, y: 290, w: fullW, h: 152, radius: 16)
        pBill.icon("bolt.fill", x: pad + 26, y: 242, size: 22, tone: .amber)
        pBill.badge("Hóa đơn Điện · Tháng 12", x: pad + 132, y: 242, w: 170, h: 22, style: .plainText, tone: .neutral)
        pBill.badge("685.000đ", x: pad + 64, y: 282, w: 104, h: 28, style: .softPill, tone: .accent)
        pBill.badge("Đến hạn", x: cw - pad - 48, y: 282, w: 74, h: 24, style: .softPill, tone: .amber)
        pBill.badge("Thanh toán ngay", x: midX, y: 332, w: fullW - 28, h: 40, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")

        pBill.frame(.singleRow, x: midX, y: 402, w: fullW, h: 52, radius: 14)
        pBill.badge("Tự động thanh toán hàng tháng", x: pad + 114, y: 402, w: 196, h: 20, style: .plainText, tone: .neutral)
        pBill.frame(.switchToggle, x: cw - pad - 36, y: 402, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addMoMoDock(pBill, active: 0)

        // =====================================================================
        // 7. NẠP ĐIỆN THOẠI & DATA 4G/5G (0 ĐÈ PLACEHOLDER · NHÀ MẠNG VUỐT NGANG!)
        // =====================================================================
        let pMob = PageCraft(id: "mm_mobile", name: "Nạp ĐT & Data", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pMob, title: "Nạp ĐT · Data 4G")

        pMob.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Nạp ĐT|Data 4G/5G|Thẻ game")
        pMob.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 42, radius: 12)
        pMob.icon("iphone", x: pad + 22, y: 136, size: 18, tone: .accent)
        pMob.badge("0988 ••• 686 · Viettel", x: pad + 118, y: 136, w: 168, h: 22, style: .plainText, tone: .neutral)

        let mmMobCtaId = "mm_mob_cta_btn"
        let telcos = ["Viettel", "VinaPhone", "MobiFone", "Vietnamobile", "Gmobile"]
        for (i, t) in telcos.enumerated() {
            let tx = pad + 52.0 + Double(i) * 106.0
            pMob.badge(t, x: tx, y: 186, w: 96, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mm_mob_telcos", radio: "mm_mob_telco", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let cardsMob = ["20.000đ", "50.000đ", "100.000đ", "200.000đ", "300.000đ", "500.000đ"]
        let mw = (fullW - 16) / 3.0
        for i in 0..<6 {
            let r = i / 3
            let c = i % 3
            let mx = pad + Double(c) * (mw + 8) + mw / 2
            let my = 258.0 + Double(r) * 76.0
            pMob.frame(.bentoSquare, x: mx, y: my, w: mw, h: 64, radius: 14, border: i == 2 ? .bold : .thin, targetPiece: mmMobCtaId, radio: "mm_mob_card", isDefault: i == 2, syncText: "Nạp ngay · \(cardsMob[i])")
            pMob.badge(cardsMob[i], x: mx, y: my - 6, w: mw - 8, h: 22, style: .plainText, tone: .neutral)
            pMob.badge("Hoàn tiền", x: mx, y: my + 16, w: 68, h: 16, style: .softPill, tone: .green)
        }

        pMob.badge("Nạp ngay · 100.000đ", id: mmMobCtaId, x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pMob, active: 0)

        // =====================================================================
        // 8. TÚI THẦN TÀI & HEO ĐẤT MOMO
        // =====================================================================
        let pTui = PageCraft(id: "mm_tuitai", name: "Túi Thần Tài", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pTui, title: "Túi Thần Tài")

        pTui.frame(.heroCard, x: midX, y: 158, w: fullW, h: 158, radius: 16)
        pTui.badge("Tổng tài sản tích lũy", x: pad + 88, y: 102, w: 152, h: 18, style: .plainText, tone: .muted)
        pTui.badge("Sinh lời 4.5%", x: cw - pad - 58, y: 102, w: 94, h: 22, style: .softPill, tone: .green)
        pTui.badge("25.400.000đ", x: pad + 88, y: 138, w: 154, h: 30, style: .plainText, tone: .red)
        pTui.badge("Tiền lời hôm nay: +3.130đ", x: pad + 108, y: 170, w: 192, h: 20, style: .softPill, tone: .green)
        pTui.badge("Nạp tiền", x: pad + halfW / 2, y: 208, w: halfW - 14, h: 34, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")
        pTui.badge("Rút tiền", x: cw - pad - halfW / 2, y: 208, w: halfW - 14, h: 34, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")

        pTui.frame(.singleRow, x: midX, y: 276, w: fullW, h: 56, radius: 14)
        pTui.icon("sparkles", x: pad + 26, y: 276, size: 22, tone: .amber)
        pTui.badge("Heo Đất MoMo · Nuôi Heo Vàng", x: pad + 148, y: 276, w: 202, h: 20, style: .plainText, tone: .neutral)
        pTui.icon("chevron.right", x: cw - pad - 18, y: 276, size: 14, tone: .muted)

        pTui.frame(.singleRow, x: midX, y: 344, w: fullW, h: 52, radius: 14)
        pTui.badge("Tự động nhận tiền lời mỗi ngày", x: pad + 118, y: 344, w: 204, h: 20, style: .plainText, tone: .neutral)
        pTui.frame(.switchToggle, x: cw - pad - 36, y: 344, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pTui.frame(.richRow, x: midX, y: 422, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pTui.icon("arrow.down.left", x: pad + 28, y: 422, size: 20, tone: .green)
        pTui.badge("Tiền lời Tháng 12", x: pad + 124, y: 410, w: 142, h: 20, style: .plainText, tone: .neutral)
        pTui.badge("Cộng trực tiếp vào Túi", x: pad + 126, y: 434, w: 148, h: 16, style: .plainText, tone: .muted)
        pTui.badge("+94.200đ", x: cw - pad - 48, y: 422, w: 80, h: 22, style: .plainText, tone: .green)
        addMoMoDock(pTui, active: 0)

        // =====================================================================
        // 9. VÍ TRẢ SAU
        // =====================================================================
        let pPost = PageCraft(id: "mm_postpaid", name: "Ví Trả Sau", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pPost, title: "Ví Trả Sau")

        pPost.frame(.bankCard, x: midX, y: 158, w: fullW, h: 158, radius: 16)
        pPost.badge("Hạn mức khả dụng", x: pad + 82, y: 104, w: 138, h: 18, style: .plainText, tone: .muted)
        pPost.badge("Miễn lãi 45 ngày", x: cw - pad - 68, y: 104, w: 112, h: 22, style: .softPill, tone: .purple)
        pPost.badge("8.750.000đ", x: pad + 82, y: 140, w: 144, h: 30, style: .plainText, tone: .purple)
        pPost.frame(.progressThin, x: midX, y: 180, w: fullW - 30, h: 12, motion: .progressRun)
        pPost.badge("Đã dùng: 1.250.000đ / 10.000.000đ", x: pad + 124, y: 206, w: 222, h: 18, style: .plainText, tone: .muted)

        pPost.frame(.singleRow, x: midX, y: 278, w: fullW, h: 54, radius: 14)
        pPost.badge("Dư nợ kỳ này: 1.250.000đ", x: pad + 106, y: 278, w: 186, h: 22, style: .plainText, tone: .neutral)
        pPost.badge("Thanh toán", x: cw - pad - 54, y: 278, w: 88, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm")
        pPost.badge("Nâng hạn mức 20TR", x: midX, y: 422, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Chưa đủ điều kiện nâng hạn mức", toast: "Tài khoản cần thêm giao dịch định kỳ và xác thực khuôn mặt để mở gói 20.000.000đ.", syncText: "Xác thực ngay")

        pPost.frame(.richRow, x: midX, y: 356, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
        pPost.icon("wallet.pass.fill", x: pad + 28, y: 356, size: 20, tone: .purple)
        pPost.badge("Thanh toán Siêu thị", x: pad + 132, y: 344, w: 156, h: 20, style: .plainText, tone: .neutral)
        pPost.badge("21/12 · Miễn lãi", x: pad + 114, y: 368, w: 120, h: 16, style: .plainText, tone: .muted)
        pPost.badge("-450.000đ", x: cw - pad - 48, y: 356, w: 80, h: 22, style: .plainText, tone: .purple)
        addMoMoDock(pPost, active: 0)

        // =====================================================================
        // 10. ĐẶT VÉ XEM PHIM (SUẤT CHIẾU VUỐT NGANG!)
        // =====================================================================
        let pCin = PageCraft(id: "mm_cinema", name: "Đặt Vé Phim", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pCin, title: "Mua vé xem phim")

        pCin.frame(.posterCard, x: midX, y: 158, w: fullW, h: 162, accent: true, radius: 16)
        pCin.badge("Avengers: Doomsday · IMAX", x: pad + 124, y: 176, w: 218, h: 22, style: .plainText, tone: .onColor)
        pCin.badge("CGV · Lotte · BHD · 2D Phụ đề", x: pad + 124, y: 202, w: 218, h: 16, style: .plainText, tone: .onColor)
        pCin.badge("HOT", x: pad + 36, y: 96, w: 48, h: 22, style: .solidPill, tone: .red)
        pCin.badge("4.9", x: cw - pad - 64, y: 96, w: 108, h: 22, style: .starRating, tone: .amber)
        pCin.badge("Chọn suất chiếu hôm nay", x: pad + 98, y: 264, w: 174, h: 20, style: .plainText, tone: .neutral)

        let times = ["10:30", "13:15", "15:40", "17:15", "20:00", "22:10"]
        for (i, t) in times.enumerated() {
            let tx = pad + 44.0 + Double(i) * 86.0
            pCin.badge(t, x: tx, y: 304, w: 78, h: 32, style: i == 4 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mm_cin_times", radio: "mm_cin_time", isDefault: i == 4, altStyle: i == 4 ? .outlinePill : .solidPill)
        }

        pCin.frame(.singleRow, x: midX, y: 366, w: fullW, h: 52, radius: 14)
        pCin.icon("ticket.fill", x: pad + 26, y: 366, size: 20, tone: .amber)
        pCin.badge("CGV Vincom · 2D Phụ đề", x: pad + 132, y: 366, w: 174, h: 20, style: .plainText, tone: .neutral)
        pCin.badge("Ghế H7", x: cw - pad - 42, y: 366, w: 64, h: 22, style: .softPill, tone: .accent)

        pCin.badge("Đặt vé · 110.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_confirm", pin: .bottom)
        addMoMoDock(pCin, active: 0)

        // =====================================================================
        // 11. ƯU ĐÃI & QUÀ CỦA TÔI (CUỘN DỌC + 6 CHIP VUỐT NGANG!)
        // =====================================================================
        let pDeals = PageCraft(
            id: "mm_deals", name: "Ưu Đãi",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pDeals.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi & Quà của tôi", x: pad + 92, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm voucher, thương hiệu...")

        let dealCats = ["Tất cả", "Ăn uống", "Mua sắm", "Di chuyển", "Hóa đơn", "Hoàn tiền"]
        for (i, d) in dealCats.enumerated() {
            let dx = pad + 46.0 + Double(i) * 94.0
            pDeals.badge(d, x: dx, y: 116, w: 86, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mm_deal_cats", radio: "mm_deal_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let vouchers: [(String, String, StudioSemanticTone)] = [
            ("Giảm 50K Điện · Nước", "Hot", .red),
            ("Hoàn 10% Quét VietQR", "Hoàn tiền", .cyan),
            ("Giảm 30K Vé Xem Phim", "Mới", .amber),
            ("Miễn phí Nạp ĐT 4G", "Miễn phí", .green),
            ("Giảm 25K Highland/Phúc Long", "Hot", .red)
        ]
        for (i, v) in vouchers.enumerated() {
            let vy = 186.0 + Double(i) * 96.0
            pDeals.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 82, radius: 14)
            pDeals.badge(v.0, x: pad + 174, y: vy - 12, w: 174, h: 20, style: .plainText, tone: .neutral)
            pDeals.badge(v.1, x: pad + 132, y: vy + 16, w: 80, h: 20, style: .softPill, tone: v.2)
            pDeals.badge("Thu thập", x: cw - pad - 44, y: vy, w: 72, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Dùng ngay", altTone: .green, toast: "Đã lưu thẻ quà ✓")
        }
        addMoMoDock(pDeals, active: 1)

        // =====================================================================
        // 12. LỊCH SỬ GIAO DỊCH (CUỘN DỌC + 5 BỘ LỌC VUỐT NGANG!)
        // =====================================================================
        let pHist = PageCraft(
            id: "mm_hist", name: "Lịch Sử",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: pad + 82, y: 22, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm giao dịch, mã GD...")

        let histFilters = ["Tất cả", "Tiền vào", "Tiền ra", "Đang xử lý", "Hoàn tiền"]
        for (i, hf) in histFilters.enumerated() {
            let hx = pad + 46.0 + Double(i) * 94.0
            pHist.badge(hf, x: hx, y: 116, w: 86, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "mm_hist_filters", radio: "mm_hist_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        pHist.frame(.heroCard, x: midX, y: 184, w: fullW, h: 78, radius: 14)
        pHist.badge("Tiền vào: +18.500.000đ", x: pad + 94, y: 168, w: 162, h: 20, style: .plainText, tone: .green)
        pHist.badge("Tiền ra: -5.650.000đ", x: pad + 86, y: 198, w: 148, h: 20, style: .plainText, tone: .red)
        pHist.badge("Tháng 12", x: cw - pad - 44, y: 184, w: 68, h: 24, style: .softPill, tone: .accent)

        let txList: [(String, String, String, String, StudioSemanticTone)] = [
            ("arrow.up.right", "Chuyển tiền · Minh An", "25/12 · Thành công", "-500.000đ", .red),
            ("bolt.fill", "Thanh toán Điện EVN", "24/12 · Thành công", "-685.000đ", .amber),
            ("arrow.down.left", "Nhận tiền · Linh Chi", "23/12 · Thành công", "+2.000.000đ", .green),
            ("iphone", "Nạp ĐT Viettel", "22/12 · Thành công", "-100.000đ", .accent),
            ("heart.circle.fill", "Lời Túi Thần Tài", "22/12 · Hoàn tất", "+3.130đ", .green),
            ("ticket.fill", "Đặt vé CGV Cinema", "20/12 · Thành công", "-110.000đ", .amber)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 278.0 + Double(i) * 82.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "mm_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 136, y: hy - 12, w: 166, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_receipt")
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 48, y: hy, w: 86, h: 22, style: .plainText, tone: t.4)
        }
        addMoMoDock(pHist, active: 3)

        // =====================================================================
        // 13. TÔI / HỒ SƠ & BẢO MẬT (ĐẦY ĐỦ MỌI MỤC, KHÔNG TRỐNG CHÂN TRANG!)
        // =====================================================================
        let pProf = PageCraft(
            id: "mm_profile", name: "Tôi · Cài Đặt",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("0988 ••• 686", x: pad + 114, y: 60, w: 100, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("Hạng Vàng", x: cw - pad - 48, y: 44, w: 78, h: 24, style: .solidPill, tone: .amber, pin: .top)
        pProf.badge("Đã xác thực CCCD", x: pad + 144, y: 84, w: 142, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        pProf.icon("creditcard.fill", x: pad + 26, y: 154, size: 20, tone: .accent)
        pProf.badge("Quản lý Tài khoản / Thẻ", x: pad + 132, y: 154, w: 168, h: 22, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        pProf.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 220, w: fullW, h: 56, radius: 14, tap: .navigatePage, targetPage: "mm_deals")
        pProf.icon("gift.fill", x: pad + 26, y: 220, size: 20, tone: .red)
        pProf.badge("Giới thiệu bạn · Nhận 500K", x: pad + 142, y: 220, w: 186, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_deals")
        pProf.badge("Hot", x: cw - pad - 42, y: 220, w: 46, h: 20, style: .solidPill, tone: .red)

        pProf.frame(.singleRow, x: midX, y: 286, w: fullW, h: 56, radius: 14)
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 286, size: 20, tone: .green)
        pProf.badge("Trung tâm bảo mật", x: pad + 118, y: 286, w: 142, h: 22, style: .plainText, tone: .neutral)
        pProf.badge("Đang bảo vệ", x: cw - pad - 60, y: 286, w: 96, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        pProf.frame(.singleRow, x: midX, y: 352, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 352, size: 20, tone: .green)
        pProf.badge("Xác thực Face ID", x: pad + 112, y: 352, w: 130, h: 22, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 352, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 418, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "mm_otp")
        pProf.icon("lock.fill", x: pad + 26, y: 418, size: 20, tone: .accent)
        pProf.badge("Đổi mã PIN / Smart OTP", x: pad + 132, y: 418, w: 170, h: 22, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "mm_otp")
        pProf.icon("chevron.right", x: cw - pad - 18, y: 418, size: 14, tone: .muted)

        pProf.frame(.singleRow, x: midX, y: 484, w: fullW, h: 54, radius: 14)
        pProf.icon("bell.badge.fill", x: pad + 26, y: 484, size: 20, tone: .amber)
        pProf.badge("Thông báo biến động số dư", x: pad + 142, y: 484, w: 186, h: 22, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 484, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pProf.frame(.singleRow, x: midX, y: 550, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài CSKH MoMo 1900 54 54 41")
        pProf.icon("headphones", x: pad + 26, y: 550, size: 20, tone: .accent)
        pProf.badge("Trung tâm Trợ giúp 24/7", x: pad + 132, y: 550, w: 170, h: 22, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 550, size: 14, tone: .muted)

        pProf.badge("Đăng xuất", x: midX, y: 632, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "mm_home", altText: "Đăng xuất khỏi Ví MoMo?", toast: "Bạn cần nhập lại mật khẩu cho lần đăng nhập tiếp theo.")
        addMoMoDock(pProf, active: 4)

        // =====================================================================
        // 14. THÔNG BÁO
        // =====================================================================
        let pNoti = PageCraft(id: "mm_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        addMoMoTopBar(pNoti, title: "Thông báo")
        pNoti.badge("Thử Banner Đẩy +2TR", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "mm_receipt", altText: "Nhận +2.000.000đ từ Linh Chi", altTone: .green, toast: "Số dư Ví MoMo mới: 14.850.000đ · Chạm xem biên lai", pin: .bottom)

        let notis = [
            ("Nhận +2.000.000đ từ Linh Chi", "Vừa xong · Giao dịch", "mm_receipt"),
            ("Bạn có thẻ quà Giảm 50K mới!", "15 phút trước · Ưu đãi", "mm_deals"),
            ("Túi Thần Tài vừa cộng +3.130đ lời", "Hôm nay · Tài chính", "mm_tuitai"),
            ("Bảo mật tài khoản đang hoạt động", "Hôm qua · Hệ thống", "mm_profile")
        ]
        for (i, n) in notis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: n.2)
            pNoti.icon("bell.badge.fill", x: pad + 28, y: ny, size: 20, tone: i == 0 ? .green : .accent)
            pNoti.badge(n.0, x: pad + 158, y: ny - 10, w: 214, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 136, y: ny + 14, w: 170, h: 16, style: .plainText, tone: .muted)
        }
        addMoMoDock(pNoti, active: 0)

        // =====================================================================
        // 15. NHẬP MÃ PIN / SMART OTP (KHÓA CỨNG · BÀN PHÍM SỐ SÁT ĐÁY!)
        // =====================================================================
        let pOtp = PageCraft(id: "mm_otp", name: "Nhập PIN / OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("Xác thực an toàn", x: midX, y: 28, w: 150, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)

        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .accent)
        pOtp.badge("Nhập mã PIN / Smart OTP", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("Smart OTP", x: midX - 54, y: 164, w: 92, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .accent)

        let mmPinId = pOtp.frame(.pinCodeRow, id: "mm_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "mm_receipt", toast: "Xác thực OTP thành công ✓")
        pOtp.badge("Gửi lại mã", x: midX - 66, y: 278, w: 104, h: 26, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã gửi lại mã Smart OTP mới ✓")
        pOtp.badge("Thử sai PIN", x: midX + 66, y: 278, w: 108, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: mmPinId, toast: "Mã PIN chưa đúng · Còn 4 lần thử")

        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "mm_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        // =====================================================================
        // 16. BIÊN LAI GIAO DỊCH THÀNH CÔNG
        // =====================================================================
        let pRecp = PageCraft(id: "mm_receipt", name: "Biên Lai GD", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pRecp.badge("Giao dịch thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("500.000đ", x: midX, y: 148, w: 160, h: 32, style: .plainText, tone: .accent)
        pRecp.badge("Miễn phí", x: midX, y: 180, w: 76, h: 22, style: .softPill, tone: .green)

        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("NGUYEN MINH AN", x: cw - pad - 76, y: 254, w: 132, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Nguồn tiền", x: pad + 56, y: 290, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("Ví MoMo", x: cw - pad - 48, y: 290, w: 80, h: 20, style: .plainText, tone: .accent)

        pRecp.badge("Mã giao dịch", x: pad + 58, y: 326, w: 96, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("MM2612258891", x: cw - pad - 68, y: 326, w: 118, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Thời gian", x: pad + 50, y: 362, w: 80, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("25/12/2026", x: cw - pad - 56, y: 362, w: 94, h: 20, style: .plainText, tone: .neutral)

        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_share", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_home", pin: .bottom)

        // =====================================================================
        // 4 BẢNG TRƯỢT TƯƠNG TÁC (NATIVE FLUSH BOTTOM SHEETS!)
        // =====================================================================

        let shConf = PageCraft(id: "mm_sh_confirm", name: "Xác Nhận GD", kind: .sheet, sheetHeight: 350)
        shConf.badge("Xác nhận giao dịch", x: pad + 88, y: 34, w: 160, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shConf.frame(.singleRow, x: midX, y: 94, w: fullW, h: 54, radius: 14, tap: .openSheet, targetPage: "mm_sh_source")
        shConf.icon("creditcard.fill", x: pad + 24, y: 94, size: 20, tone: .accent)
        shConf.badge("Ví MoMo · 12.850.000đ", x: pad + 132, y: 94, w: 170, h: 20, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "mm_sh_source")
        shConf.badge("Đổi", x: cw - pad - 36, y: 94, w: 48, h: 24, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_source")

        shConf.frame(.singleRow, x: midX, y: 158, w: fullW, h: 48, radius: 14, tap: .navigatePage, targetPage: "mm_deals")
        shConf.icon("ticket.fill", x: pad + 24, y: 158, size: 19, tone: .amber)
        shConf.badge("Chọn thẻ quà tặng", x: pad + 114, y: 158, w: 146, h: 20, style: .plainText, tone: .neutral)
        shConf.badge("Miễn phí", x: cw - pad - 48, y: 158, w: 72, h: 22, style: .softPill, tone: .green)

        shConf.badge("Tổng thanh toán: 500.000đ", x: pad + 104, y: 214, w: 196, h: 24, style: .plainText, tone: .accent)
        shConf.badge("Đang bảo vệ", x: cw - pad - 58, y: 214, w: 98, h: 22, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill")

        shConf.badge("Xác nhận & Nhập PIN", x: midX, y: 286, w: fullW - 4, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "mm_otp", altText: "Đang kiểm tra giao dịch...")

        let shSrc = PageCraft(id: "mm_sh_source", name: "Chọn Nguồn Tiền", kind: .sheet, sheetHeight: 350)
        shSrc.badge("Chọn nguồn tiền", x: pad + 78, y: 34, w: 140, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let srcs: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("wallet.pass.fill", "Ví MoMo", "12.850.000đ", .accent, true),
            ("sparkles", "Ví Trả Sau", "Hạn mức 8.75M", .purple, false),
            ("building.columns.fill", "Vietcombank", "•••• 8821", .green, false),
            ("creditcard.fill", "Techcombank", "•••• 3309", .red, false)
        ]
        for (i, s) in srcs.enumerated() {
            let sy = 92.0 + Double(i) * 58.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn nguồn: \(s.1)")
            shSrc.icon(s.0, x: pad + 24, y: sy, size: 20, tone: s.3)
            shSrc.badge(s.1, x: pad + 92, y: sy, w: 102, h: 20, style: .plainText, tone: .neutral, tap: .goBack)
            shSrc.badge(s.2, x: cw - pad - 96, y: sy, w: 98, h: 18, style: .plainText, tone: .muted)
            shSrc.icon(s.4 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.4 ? .accent : .muted, altSymbol: s.4 ? "circle" : "checkmark.circle.fill", altTone: s.4 ? .muted : .accent, radio: "mm_src_radio", isDefault: s.4)
        }

        let shAll = PageCraft(id: "mm_sh_allservices", name: "Tất Cả Dịch Vụ", kind: .sheet, sheetHeight: 370)
        shAll.badge("Tất cả dịch vụ", x: pad + 68, y: 34, w: 126, h: 24, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let allItems: [(String, String, StudioSemanticTone, String)] = [
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "mm_transfer"),
            ("arrow.down.circle.fill", "Nạp/Rút", .accent, "mm_topup"),
            ("bolt.fill", "Hóa đơn", .amber, "mm_bills"),
            ("iphone", "Nạp ĐT", .accent, "mm_mobile"),
            ("heart.circle.fill", "Túi Thần Tài", .red, "mm_tuitai"),
            ("wallet.pass.fill", "Ví Trả Sau", .purple, "mm_postpaid"),
            ("ticket.fill", "Vé phim", .amber, "mm_cinema"),
            ("gift.fill", "Ưu đãi", .red, "mm_deals"),
            ("qrcode", "Nhận tiền", .green, "mm_receive_qr"),
            ("qrcode.viewfinder", "Quét mã", .accent, "mm_scan_qr"),
            ("clock.arrow.circlepath", "Lịch sử", .muted, "mm_hist"),
            ("person.fill", "Tài khoản", .neutral, "mm_profile")
        ]
        for (idx, it) in allItems.enumerated() {
            let r = idx / 4
            let c = idx % 4
            let sx = pad + 6 + svcW * (Double(c) + 0.5)
            let sy = 96.0 + Double(r) * 84.0
            shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: .navigatePage, targetPage: it.3)
            shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: .navigatePage, targetPage: it.3)
            shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: it.3)
        }

        let shShare = PageCraft(id: "mm_sh_share", name: "Chia Sẻ", kind: .sheet, sheetHeight: 260)
        shShare.badge("Chia sẻ nhanh", x: pad + 66, y: 34, w: 120, h: 24, style: .plainText, tone: .neutral)
        shShare.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let shActs: [(String, String, StudioSemanticTone)] = [
            ("photo.fill", "Tải ảnh QR", .accent),
            ("doc.on.doc.fill", "Sao chép", .green),
            ("arrowshape.turn.up.right.fill", "Chia sẻ", .cyan),
            ("checkmark.seal.fill", "Lưu biên lai", .amber)
        ]
        let s4 = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let ax = pad + s4 * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: ax, y: 106, w: 48, h: 48, border: .none, surface: .sunken, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: ax, y: 106, size: 21, tone: a.2, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.badge(a.1, x: ax, y: 146, w: s4 - 2, h: 16, style: .plainText, tone: .neutral)
        }
        shShare.badge("Đóng", x: midX, y: 204, w: fullW - 12, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        let shLow = PageCraft(id: "mm_sh_lowbal", name: "Thiếu Số Dư", kind: .sheet, sheetHeight: 310)
        shLow.icon("exclamationmark.octagon.fill", x: pad + 24, y: 36, size: 22, tone: .red)
        shLow.badge("Số dư Ví MoMo không đủ", x: pad + 132, y: 36, w: 196, h: 24, style: .plainText, tone: .red)
        shLow.icon("xmark", x: cw - pad - 16, y: 36, size: 18, tone: .muted, tap: .goBack)
        shLow.frame(.inlineErrorBar, x: midX, y: 102, w: fullW, h: 64, radius: 12)
        shLow.badge("Cần thêm 7.150.000đ để chuyển 20.000.000đ", x: midX, y: 92, w: fullW - 24, h: 19, style: .plainText, tone: .red)
        shLow.badge("Số dư hiện tại: 12.850.000đ", x: midX, y: 116, w: fullW - 24, h: 16, style: .plainText, tone: .muted)
        shLow.badge("Nạp thêm ngay", x: midX, y: 182, w: fullW - 6, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "mm_topup")
        shLow.badge("Đổi nguồn tiền khác", x: midX, y: 240, w: fullW - 6, h: 42, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "mm_sh_source")

        return [
            pHome.build(), pTr.build(), pTop.build(), pScan.build(), pRec.build(),
            pBill.build(), pMob.build(), pTui.build(), pPost.build(), pCin.build(),
            pDeals.build(), pHist.build(), pProf.build(), pNoti.build(), pOtp.build(), pRecp.build(),
            shConf.build(), shSrc.build(), shAll.build(), shShare.build(), shLow.build()
        ]
    }

}
