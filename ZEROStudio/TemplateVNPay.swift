import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // H. VÍ VNPAY 1-1 CHUẨN APP GỐC — 16 MÀN HÌNH + 3 BẢNG TRƯỢT (NỀN TRẮNG · XANH TƯƠI · VÒM QR!)
    // =========================================================================
    static func buildVNPayApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 64.0
        let dockY = ch - dockH / 2.0
        let svcW = (fullW - 12) / 4.0

        // Thanh Tab Đáy 5 Nút Chuẩn Ví VNPAY Gốc (Vòm Trắng Ôm Nút QR + Nhãn "Quét mã QR" + Chấm Đỏ 10!)
        func addVNPayDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, surface: .shadow, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "vn_home"),
                ("ticket.fill", "Ưu đãi", "vn_deals"),
                ("qrcode.viewfinder", "Quét mã QR", "vn_scan"),
                ("envelope.fill", "Thông báo", "vn_noti"),
                ("person.fill", "Tài khoản", "vn_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(
                        it.0, x: midX, y: dockY - 19, size: 22,
                        tone: .onColor,
                        tap: active == 2 ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                    p.badge(
                        it.1, x: midX, y: dockY + 21, w: step + 10, h: 14,
                        style: .plainText,
                        tone: active == 2 ? .accent : .neutral,
                        tap: active == 2 ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                } else {
                    if active == idx {
                        p.frame(.pillSingle, x: ix, y: dockY + 9, w: step - 6, h: 42, border: .none, surface: .sunken, pin: .bottom)
                    }
                    p.icon(
                        it.0, x: ix, y: dockY + 1, size: 19,
                        tone: active == idx ? .accent : .muted,
                        tap: active == idx ? .none : .navigatePage,
                        targetPage: it.2,
                        pin: .bottom
                    )
                    if idx == 3 && active != 3 {
                        p.badge("10", x: ix + 13, y: dockY - 7, w: 20, h: 16, style: .counterDot, tone: .red, pin: .bottom)
                    }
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
        // 1. TRANG CHỦ VÍ VNPAY 1-1 CHUẨN ẢNH GỐC (NỀN TRẮNG · HERO XANH · THẺ TRẢ SAU · LƯỚI 4×2 TAG ĐỎ!)
        // =====================================================================
        let pHome = PageCraft(
            id: "vn_home", name: "VNPAY · Trang Chủ",
            contentHeight: 1180, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Thanh Đầu Trang Cứng: Avatar Tròn Trắng Trái + Ô Tìm Kiếm Viên Thuốc Trắng Dài Hết Phải!
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.circleIcon, x: pad + 18, y: 27, w: 36, h: 36, border: .none, surface: .flat, tap: .navigatePage, targetPage: "vn_account", pin: .top)
        pHome.icon("person.fill", x: pad + 18, y: 27, size: 19, tone: .muted, tap: .navigatePage, targetPage: "vn_account", pin: .top)
        pHome.frame(.searchBar, x: pad + 44 + (fullW - 44) / 2.0, y: 27, w: fullW - 44, h: 36, accent: true, border: .none, surface: .flat, pin: .top, placeholder: "Vay nhanh tới 50 triệu")

        // (B) Vùng Banner Xanh Liền Khối Vuốt Ngang (Không Chặn Kéo Xuống · Có Chấm Trượt Trắng!)
        pHome.frame(.headerBar, x: midX, y: 128, w: cw, h: 152, accent: true, radius: 0, border: .none)
        let heroW = fullW
        let heroSlides: [(String, String, String, String)] = [
            ("Đặt sớm vé TÀU - XE", "Về nhà đoàn viên · Giảm tới 150.000đ", "-150K", "vn_travel"),
            ("Quét VNPAY-QR · Giảm 50K", "Áp dụng tại 350.000+ điểm bán toàn quốc", "VNPAY50", "vn_scan"),
            ("VNPAY Taxi · Giảm tới 40%", "Xanh SM · Mai Linh · G7 · Đặt nhanh 24/7", "-40%", "vn_taxi")
        ]
        for (i, sl) in heroSlides.enumerated() {
            let hx = pad + heroW / 2.0 + Double(i) * (heroW + 12.0)
            pHome.frame(.mediumBanner, x: hx, y: 112, w: heroW, h: 98, accent: true, radius: 16, border: .none, tap: .navigatePage, targetPage: sl.3, hScroll: "vn_home_hero")
            pHome.badge(sl.2, x: hx - heroW / 2.0 + 46, y: 86, w: 72, h: 22, style: .solidPill, tone: .red, hScroll: "vn_home_hero")
            pHome.badge(sl.0, x: hx, y: 114, w: heroW - 24, h: 26, style: .plainText, tone: .onColor, hScroll: "vn_home_hero")
            pHome.badge(sl.1, x: hx, y: 140, w: heroW - 24, h: 17, style: .plainText, tone: .onColor, hScroll: "vn_home_hero")
        }
        pHome.frame(.pagerDots, x: midX, y: 170, w: 74, h: 12, accent: true)

        // (C) Dải Thẻ Trắng Nổi Vuốt Ngang Đè Mép Xanh (Dịch Vụ Trả Sau + Ví VNPAY Ló Mép Phải 1-1!)
        let cardY = 216.0
        let c1W = 244.0
        let c1X = pad + c1W / 2.0
        pHome.frame(.singleRow, x: c1X, y: cardY, w: c1W, h: 66, radius: 14, border: .thin, surface: .shadow, tap: .navigatePage, targetPage: "vn_postpaid", hScroll: "vn_home_cards")
        pHome.frame(.circleIcon, x: pad + 26, y: cardY, w: 36, h: 36, border: .none, surface: .sunken, hScroll: "vn_home_cards")
        pHome.icon("creditcard.fill", x: pad + 26, y: cardY, size: 17, tone: .red, hScroll: "vn_home_cards")
        pHome.badge("Dịch vụ Trả sau", x: pad + 106, y: cardY - 11, w: 114, h: 18, style: .plainText, tone: .neutral, hScroll: "vn_home_cards")
        pHome.badge("Miễn lãi 45 ngày", x: pad + 104, y: cardY + 11, w: 110, h: 15, style: .plainText, tone: .muted, hScroll: "vn_home_cards")
        pHome.badge("Kích hoạt", x: pad + c1W - 42, y: cardY, w: 70, h: 28, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "vn_postpaid", hScroll: "vn_home_cards")

        let c2W = 236.0
        let c2Left = pad + c1W + 10.0
        let c2X = c2Left + c2W / 2.0
        pHome.frame(.singleRow, x: c2X, y: cardY, w: c2W, h: 66, radius: 14, border: .thin, surface: .shadow, tap: .navigatePage, targetPage: "vn_wallet", hScroll: "vn_home_cards")
        pHome.frame(.circleIcon, x: c2Left + 26, y: cardY, w: 36, h: 36, border: .none, surface: .sunken, hScroll: "vn_home_cards")
        pHome.icon("wallet.pass.fill", x: c2Left + 26, y: cardY, size: 17, tone: .accent, hScroll: "vn_home_cards")
        pHome.badge("Ví VNPAY · 6.34M", x: c2Left + 114, y: cardY - 11, w: 132, h: 18, style: .plainText, tone: .neutral, hScroll: "vn_home_cards")
        pHome.badge("Ưu đãi không giới hạn", x: c2Left + 120, y: cardY + 11, w: 144, h: 15, style: .plainText, tone: .muted, hScroll: "vn_home_cards")

        let c3W = 224.0
        let c3Left = c2Left + c2W + 10.0
        let c3X = c3Left + c3W / 2.0
        pHome.frame(.singleRow, x: c3X, y: cardY, w: c3W, h: 66, radius: 14, border: .thin, surface: .shadow, tap: .navigatePage, targetPage: "vn_account", hScroll: "vn_home_cards")
        pHome.frame(.circleIcon, x: c3Left + 26, y: cardY, w: 36, h: 36, border: .none, surface: .sunken, hScroll: "vn_home_cards")
        pHome.icon("checkmark.shield.fill", x: c3Left + 26, y: cardY, size: 17, tone: .green, hScroll: "vn_home_cards")
        pHome.badge("Ví Gia Đình · 3 TV", x: c3Left + 114, y: cardY - 11, w: 132, h: 18, style: .plainText, tone: .neutral, hScroll: "vn_home_cards")
        pHome.badge("Chi tiêu chung tiện lợi", x: c3Left + 118, y: cardY + 11, w: 140, h: 15, style: .plainText, tone: .muted, hScroll: "vn_home_cards")

        // (D) Dải Điểm Danh Mỗi Ngày Xanh Nhạt (Bấm Điểm Danh -> Đẩy Banner Quà · Bấm × -> Ẩn Thật!)
        let chkY = 294.0
        let chkIds = "vn_chk_bg,vn_chk_ic_bg,vn_chk_ic,vn_chk_t1,vn_chk_t2,vn_chk_cta,vn_chk_x"
        pHome.frame(.sunkenPanel, id: "vn_chk_bg", x: midX, y: chkY, w: fullW, h: 68, radius: 14, border: .none)
        pHome.frame(.circleIcon, id: "vn_chk_ic_bg", x: pad + 32, y: chkY, w: 42, h: 42, accent: true, border: .none)
        pHome.icon("gift.fill", id: "vn_chk_ic", x: pad + 32, y: chkY, size: 20, tone: .onColor)
        pHome.badge("Điểm danh mỗi ngày, nhận quà liền tay", id: "vn_chk_t1", x: pad + 186, y: chkY - 17, w: 236, h: 17, style: .plainText, tone: .neutral)
        pHome.badge("Tham gia điểm danh để nhận quà mỗi ngày", id: "vn_chk_t2", x: pad + 186, y: chkY + 1, w: 236, h: 14, style: .plainText, tone: .muted)
        pHome.badge("Điểm danh ngay >", id: "vn_chk_cta", x: pad + 122, y: chkY + 20, w: 118, h: 17, style: .plainText, tone: .accent, tap: .showPushBanner, targetPage: "vn_deals", altText: "Điểm danh thành công! +100 Xu 🎉", altTone: .green, toast: "Bạn đã nhận 100 điểm thưởng VNPAY hôm nay. Vào Ưu đãi để đổi quà!")
        pHome.icon("xmark", id: "vn_chk_x", x: cw - pad - 16, y: chkY - 18, size: 13, tone: .muted, tap: .toggleVisibility, targetPiece: chkIds, toast: "Đã ẩn thẻ Điểm danh")

        // (E) LƯỚI 4×2 DỊCH VỤ ĐẶT THẲNG TRÊN NỀN TRẮNG (VUỐT NGANG 2 TRANG · Ô VUÔNG BO PASTEL · TAG ĐỎ GÓC!)
        let vnPage1: [[(String, String, StudioSemanticTone, String, String)]] = [
            [
                ("film.fill", "Vé xem phim", .accent, "vn_cinema", "39K"),
                ("banknote.fill", "Vay nhanh", .green, "vn_postpaid", ""),
                ("arrow.left.arrow.right", "Chuyển tiền", .accent, "vn_transfer", ""),
                ("cart.fill", "VnShop", .accent, "vn_vnshop", "-50%")
            ],
            [
                ("car.fill", "VNPAY Taxi", .accent, "vn_taxi", ""),
                ("airplane", "Vé máy bay", .accent, "vn_travel", "-500K"),
                ("gift.fill", "Quà & Ưu đãi", .red, "vn_deals", ""),
                ("iphone", "Data 4G/5G", .accent, "vn_sh_confirm", "")
            ]
        ]
        let vnPage2: [[(String, String, StudioSemanticTone, String, String)]] = [
            [
                ("bolt.fill", "Hóa đơn", .amber, "vn_sh_confirm", ""),
                ("building.2.fill", "Khách sạn", .accent, "vn_travel", ""),
                ("wallet.pass.fill", "Ví VNPAY", .accent, "vn_wallet", ""),
                ("building.columns.fill", "Liên kết NH", .accent, "vn_sh_source", "")
            ],
            [
                ("shippingbox.fill", "Giao hàng", .green, "vn_taxi", ""),
                ("qrcode", "QR Nhận", .red, "vn_myqr", ""),
                ("checkmark.shield.fill", "Soft OTP", .green, "vn_otp", ""),
                ("ellipsis.circle.fill", "Tất cả", .muted, "vn_sh_all", "")
            ]
        ]
        let gridPages = [vnPage1, vnPage2]
        for (pgIdx, rows) in gridPages.enumerated() {
            let pageOffset = Double(pgIdx) * (cw - 8.0)
            for r in 0..<2 {
                let ry = 378.0 + Double(r) * 90.0
                for c in 0..<4 {
                    let it = rows[r][c]
                    let tx = pageOffset + pad + 6 + svcW * (Double(c) + 0.5)
                    let act: StudioTapActionType = it.3.hasPrefix("vn_sh") ? .openSheet : .navigatePage
                    pHome.frame(.iconBoxSmall, x: tx, y: ry - 6, w: 48, h: 48, radius: 14, border: .none, surface: .sunken, tap: act, targetPage: it.3, hScroll: "vn_home_svc_grid")
                    pHome.icon(it.0, x: tx, y: ry - 6, size: 22, tone: it.2, hScroll: "vn_home_svc_grid")
                    if !it.4.isEmpty {
                        pHome.badge(it.4, x: tx + 14, y: ry - 30, w: it.4.count >= 5 ? 50 : 42, h: 17, style: .solidPill, tone: .red, hScroll: "vn_home_svc_grid")
                    }
                    pHome.badge(it.1, x: tx, y: ry + 29, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, hScroll: "vn_home_svc_grid")
                }
            }
        }
        pHome.frame(.pagerDots, x: midX, y: 518, w: 34, h: 12, accent: false)

        // (F) MỤC ĐẶT VÉ XEM PHIM (THẺ POSTER PHIM TỐI ĐIỆN ẢNH VUỐT NGANG 1-1!)
        pHome.badge("Đặt vé xem phim", x: pad + 72, y: 554, w: 142, h: 22, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 554, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vn_cinema")

        let postW = 148.0
        let postY = 672.0
        let movies: [(String, String, String, String, Bool)] = [
            ("Avengers: Doomsday", "C13 · Hành động", "39K", "9.6", true),
            ("Đào, Phở và Piano", "C13 · Lịch sử", "HOT", "9.4", false),
            ("Lật Mặt 8 · Vòng Tay", "K · Gia đình", "39K", "9.2", false),
            ("Thám Tử Kiên", "C16 · Trinh thám", "Mới", "9.1", false)
        ]
        for (i, mv) in movies.enumerated() {
            let mx = pad + postW / 2.0 + Double(i) * (postW + 10.0)
            pHome.frame(.posterCard, x: mx, y: postY, w: postW, h: 196, accent: mv.4, radius: 14, tap: .navigatePage, targetPage: "vn_cinema", hScroll: "vn_home_movies")
            pHome.badge(mv.2, x: mx - postW / 2.0 + 30, y: postY - 78, w: 46, h: 20, style: .solidPill, tone: .red, hScroll: "vn_home_movies")
            pHome.badge("★ \(mv.3)", x: mx + postW / 2.0 - 30, y: postY - 78, w: 48, h: 20, style: .softPill, tone: .amber, hScroll: "vn_home_movies")
            pHome.badge(mv.0, x: mx, y: postY + 56, w: postW - 14, h: 19, style: .plainText, tone: .onColor, hScroll: "vn_home_movies")
            pHome.badge(mv.1, x: mx, y: postY + 78, w: postW - 14, h: 15, style: .plainText, tone: .onColor, hScroll: "vn_home_movies")
        }

        // (G) DẢI MÃ GIẢM VNPAY-QR VUỐT NGANG
        pHome.badge("Mã giảm VNPAY-QR", x: pad + 72, y: 800, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 800, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vn_deals")

        let vouW = 296.0
        let vouY = 860.0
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

        // (H) GIAO DỊCH GẦN ĐÂY
        pHome.badge("Giao dịch gần đây", x: pad + 72, y: 932, w: 140, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 932, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vn_hist")

        pHome.frame(.richRow, x: midX, y: 990, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "vn_receipt")
        pHome.icon("qrcode.viewfinder", x: pad + 28, y: 990, size: 20, tone: .red)
        pHome.badge("VNPAY-QR · WinMart+", x: pad + 136, y: 978, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("25/12/2026 · Giảm 20K", x: pad + 136, y: 1002, w: 162, h: 16, style: .plainText, tone: .green)
        pHome.badge("-185.000đ", x: cw - pad - 48, y: 990, w: 82, h: 22, style: .plainText, tone: .red)

        pHome.frame(.richRow, x: midX, y: 1070, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "vn_receipt")
        pHome.icon("film.fill", x: pad + 28, y: 1070, size: 20, tone: .accent)
        pHome.badge("Đặt vé phim · CGV Vincom", x: pad + 142, y: 1058, w: 176, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("24/12/2026 · Đồng giá 39K", x: pad + 140, y: 1082, w: 170, h: 16, style: .plainText, tone: .muted)
        pHome.badge("-78.000đ", x: cw - pad - 48, y: 1070, w: 82, h: 22, style: .plainText, tone: .red)

        addVNPayDock(pHome, active: 0)

        // =====================================================================
        // 2. VÍ VNPAY & NGUỒN TIỀN (SỐ DƯ + MẮT ẨN/HIỆN + NẠP/RÚT/CHUYỂN!)
        // =====================================================================
        let pWal = PageCraft(id: "vn_wallet", name: "Ví VNPAY", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pWal, title: "Ví VNPAY của tôi", rightBadge: "eKYC")

        pWal.frame(.headerBar, x: midX, y: 92, w: cw, h: 78, accent: true, radius: 22, border: .none)
        pWal.frame(.heroCard, x: midX, y: 128, w: fullW, h: 112, radius: 16, border: .thin, surface: .shadow)
        pWal.badge("Số dư khả dụng", x: pad + 60, y: 94, w: 108, h: 18, style: .plainText, tone: .muted)
        pWal.badge("Soft OTP", x: cw - pad - 48, y: 94, w: 78, h: 20, style: .iconPill, tone: .green, symbol: "checkmark.shield.fill", tap: .navigatePage, targetPage: "vn_otp")
        let vnBalId = pWal.badge("6.340.000đ", id: "vn_home_bal", x: pad + 74, y: 126, w: 136, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pWal.icon("eye.fill", x: pad + 152, y: 126, size: 19, tone: .muted, tap: .toggleState, targetPiece: vnBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pWal.badge("Nạp ví", x: cw - pad - 54, y: 126, w: 84, h: 28, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm")
        pWal.badge("Ví Gia Đình · 3 thành viên", x: pad + 106, y: 162, w: 194, h: 22, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "vn_account")

        let wActs: [(String, String, StudioSemanticTone, String)] = [
            ("arrow.down.circle.fill", "Nạp ví", .green, "vn_sh_confirm"),
            ("arrow.up.circle.fill", "Rút tiền", .amber, "vn_sh_confirm"),
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "vn_transfer"),
            ("qrcode", "QR Nhận", .red, "vn_myqr")
        ]
        for (i, wa) in wActs.enumerated() {
            let wx = pad + 6 + svcW * (Double(i) + 0.5)
            let act: StudioTapActionType = wa.3.hasPrefix("vn_sh") ? .openSheet : .navigatePage
            pWal.frame(.iconBoxSmall, x: wx, y: 230, w: 48, h: 48, radius: 14, border: .none, surface: .sunken, tap: act, targetPage: wa.3)
            pWal.icon(wa.0, x: wx, y: 230, size: 22, tone: wa.2)
            pWal.badge(wa.1, x: wx, y: 266, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }

        pWal.badge("Ngân hàng liên kết", x: pad + 72, y: 306, w: 144, h: 20, style: .plainText, tone: .neutral)
        pWal.frame(.bankCard, x: midX, y: 364, w: fullW, h: 80, radius: 16, tap: .openSheet, targetPage: "vn_sh_source")
        pWal.badge("VietinBank · •••• 5501", x: pad + 114, y: 350, w: 166, h: 20, style: .plainText, tone: .neutral)
        pWal.badge("Nguồn tiền mặc định · Miễn phí", x: pad + 132, y: 376, w: 202, h: 16, style: .plainText, tone: .green)
        pWal.badge("Đổi NH", x: cw - pad - 42, y: 364, w: 64, h: 26, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_source")

        pWal.frame(.singleRow, x: midX, y: 444, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "vn_hist")
        pWal.icon("clock.arrow.circlepath", x: pad + 26, y: 444, size: 19, tone: .accent)
        pWal.badge("Xem toàn bộ lịch sử giao dịch", x: pad + 148, y: 444, w: 204, h: 19, style: .plainText, tone: .neutral)
        pWal.icon("chevron.right", x: cw - pad - 18, y: 444, size: 14, tone: .muted)
        addVNPayDock(pWal, active: 0)

        // =====================================================================
        // 3. DỊCH VỤ TRẢ SAU & VAY NHANH (MIỄN LÃI 45 NGÀY · KÉO HẠN MỨC!)
        // =====================================================================
        let pPost = PageCraft(id: "vn_postpaid", name: "Dịch Vụ Trả Sau", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pPost, title: "Dịch vụ Trả sau", rightBadge: "0% lãi")

        pPost.frame(.bankCard, x: midX, y: 152, w: fullW, h: 150, radius: 16)
        pPost.badge("Hạn mức duyệt nhanh", x: pad + 82, y: 102, w: 148, h: 18, style: .plainText, tone: .muted)
        pPost.badge("Miễn lãi 45 ngày", x: cw - pad - 66, y: 102, w: 112, h: 22, style: .softPill, tone: .accent)
        pPost.badge("10.000.000đ", x: pad + 84, y: 138, w: 156, h: 30, style: .plainText, tone: .accent)
        pPost.frame(.sliderThin, x: midX, y: 178, w: fullW - 30, h: 22)
        pPost.badge("Kéo điều chỉnh hạn mức từ 2TR đến 50TR", x: pad + 136, y: 206, w: 244, h: 16, style: .plainText, tone: .muted)

        let postPerks = [
            ("checkmark.seal.fill", "Duyệt tự động 2 phút · Không cần giấy tờ"),
            ("qrcode.viewfinder", "Quét VNPAY-QR trả sau tại 350.000+ điểm"),
            ("shield.fill", "Bảo mật 2 lớp Soft OTP & Face ID")
        ]
        for (i, pk) in postPerks.enumerated() {
            let py = 266.0 + Double(i) * 58.0
            pPost.frame(.singleRow, x: midX, y: py, w: fullW, h: 48, radius: 12)
            pPost.icon(pk.0, x: pad + 24, y: py, size: 19, tone: .green)
            pPost.badge(pk.1, x: pad + 162, y: py, w: fullW - 60, h: 18, style: .plainText, tone: .neutral)
        }

        pPost.badge("Thử gói 50TR", x: pad + halfW / 2, y: dockY - 64, w: halfW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Chưa đủ điều kiện gói 50TR", toast: "Tài khoản hiện đủ điều kiện mở ngay hạn mức 10.000.000đ. Hoàn tất eKYC bổ sung để mở 50TR.", syncText: "Mở gói 10TR")
        pPost.badge("Kích hoạt ngay", x: cw - pad - halfW / 2, y: dockY - 64, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "vn_home", altText: "Đang thẩm định hồ sơ Trả sau...", toast: "Kích hoạt Dịch vụ Trả sau 10TR thành công! 🎉")
        addVNPayDock(pPost, active: 0)

        // =====================================================================
        // 4. ĐẶT VÉ XEM PHIM VNPAY (CHỌN SUẤT CHIẾU + BẤM CHỌN GHẾ THẬT!)
        // =====================================================================
        let pCin = PageCraft(
            id: "vn_cinema", name: "Đặt Vé Phim",
            contentHeight: 760, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addVNPayTopBar(pCin, title: "Đặt vé xem phim", rightBadge: "39K")

        pCin.frame(.posterCard, x: midX, y: 146, w: fullW, h: 152, accent: true, radius: 16)
        pCin.badge("Đồng giá 39K", x: pad + 62, y: 92, w: 96, h: 22, style: .solidPill, tone: .red)
        pCin.badge("★ 9.6", x: cw - pad - 44, y: 92, w: 60, h: 22, style: .softPill, tone: .amber)
        pCin.badge("Avengers: Doomsday", x: pad + 114, y: 156, w: 198, h: 24, style: .plainText, tone: .onColor)
        pCin.badge("C13 · 148 phút · 2D Phụ đề Việt", x: pad + 124, y: 184, w: 218, h: 16, style: .plainText, tone: .onColor)

        let cinemas = ["CGV Vincom", "Lotte Cinema", "Beta Mỹ Đình", "BHD Star"]
        for (i, cm) in cinemas.enumerated() {
            let cx = pad + 56.0 + Double(i) * 116.0
            pCin.badge(cm, x: cx, y: 248, w: 106, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vn_cin_chains", radio: "vn_cin_chain", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let vnCinBtnId = "vn_cin_pay_btn"
        pCin.badge("Chọn suất chiếu hôm nay", x: pad + 92, y: 292, w: 176, h: 19, style: .plainText, tone: .neutral)
        let showtimes = [("14:15", "Thanh toán 2 vé · 78.000đ"), ("16:40", "Thanh toán 2 vé · 78.000đ"), ("19:30", "Thanh toán 2 vé · 118.000đ"), ("21:15", "Thanh toán 2 vé · 98.000đ")]
        for (i, st) in showtimes.enumerated() {
            let sx = pad + 44.0 + Double(i) * 86.0
            pCin.badge(st.0, x: sx, y: 332, w: 78, h: 32, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vnCinBtnId, hScroll: "vn_cin_times", radio: "vn_cin_time", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: st.1)
        }

        // Sơ Đồ Chọn Ghế Tương Tác Thật (Bấm Từng Ghế Để Chọn / Bỏ Chọn!)
        pCin.frame(.sunkenPanel, x: midX, y: 454, w: fullW, h: 172, radius: 16)
        pCin.frame(.dividerLine, x: midX, y: 392, w: fullW - 60, h: 8, accent: true)
        pCin.badge("MÀN HÌNH IMAX", x: midX, y: 408, w: 120, h: 15, style: .plainText, tone: .muted)
        let seatRows = [["G4", "G5", "G6", "G7", "G8"], ["H4", "H5", "H6", "H7", "H8"]]
        let seatGap = 8.0
        let seatW = (fullW - 36.0 - seatGap * 4) / 5.0
        for r in 0..<2 {
            let sy = 446.0 + Double(r) * 44.0
            for c in 0..<5 {
                let sLabel = seatRows[r][c]
                let sx = pad + 18.0 + Double(c) * (seatW + seatGap) + seatW / 2.0
                let isPicked = (r == 1 && (c == 2 || c == 3))
                pCin.badge(sLabel, x: sx, y: sy, w: seatW, h: 32, style: isPicked ? .solidPill : .outlinePill, tone: isPicked ? .red : .accent, tap: .toggleState, altText: sLabel, altTone: isPicked ? .accent : .red, toast: "Đã chọn/bỏ ghế \(sLabel)")
            }
        }

        pCin.badge("Thanh toán 2 vé · 78.000đ", id: vnCinBtnId, x: midX, y: 584, w: fullW, h: 46, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "vn_sh_confirm")
        addVNPayDock(pCin, active: 0)

        // =====================================================================
        // 5. QUÉT VNPAY-QR (CAMERA TỐI TRÀN VIỀN 100%!)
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

        pScan.badge("Mô phỏng Quét VNPAY-QR", x: midX, y: dockY - 64, w: fullW, h: 46, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)
        addVNPayDock(pScan, active: 2)

        // =====================================================================
        // 6. MÃ QR NHẬN TIỀN VNPAY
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
        // 7. CHUYỂN TIỀN 24/7 (NHÃN TAB THẬT: VÍ VNPAY | NGÂN HÀNG | SĐT!)
        // =====================================================================
        let pTr = PageCraft(id: "vn_transfer", name: "Chuyển Tiền", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pTr, title: "Chuyển tiền 24/7", rightBadge: "Miễn phí")
        pTr.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Ví VNPAY|Ngân hàng|SĐT")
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
        let vnTrAmtId = pTr.badge("185.000đ", id: "vn_tr_amt_lbl", x: pad + 74, y: 304, w: 124, h: 24, style: .plainText, tone: .accent)
        pTr.frame(.inputField, x: midX, y: 350, w: fullW - 24, h: 36, radius: 10, placeholder: "Nhập nội dung chuyển khoản...")

        let amts = [("50K", "50.000đ"), ("100K", "100.000đ"), ("185K", "185.000đ"), ("500K", "500.000đ"), ("1TR", "1.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 42.0 + Double(i) * 84.0
            pTr.badge(a.0, x: cx, y: 402, w: 74, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .accent, targetPiece: vnTrAmtId, hScroll: "vn_tr_amts", radio: "vn_tr_amt", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pTr.badge("10TR (Thiếu)", x: pad + 42.0 + 5.0 * 84.0 + 18.0, y: 402, w: 108, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "vn_sh_source", altText: "Số dư Ví VNPAY không đủ", toast: "Ví hiện có 6.340.000đ. Chuyển sang nguồn Ngân hàng liên kết để tiếp tục?", hScroll: "vn_tr_amts", syncText: "Đổi ngân hàng")

        pTr.frame(.singleRow, x: midX, y: 458, w: fullW, h: 50, radius: 14, tap: .openSheet, targetPage: "vn_sh_source")
        pTr.icon("building.columns.fill", x: pad + 24, y: 458, size: 20, tone: .accent)
        pTr.badge("Nguồn tiền", x: pad + 88, y: 458, w: 84, h: 20, style: .plainText, tone: .muted)
        pTr.badge("Ví VNPAY · 6.34M", x: cw - pad - 88, y: 458, w: 124, h: 20, style: .plainText, tone: .neutral)
        pTr.icon("chevron.right", x: cw - pad - 16, y: 458, size: 14, tone: .muted)

        pTr.badge("Tiếp tục", x: midX, y: dockY - 64, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)
        addVNPayDock(pTr, active: 0)

        // =====================================================================
        // 8. VNPAY TAXI (FULL-BLEED MAP + CHỌN HÃNG XANH SM / MAI LINH!)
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
            pTaxi.icon("car.fill", x: pad + 26, y: ty, size: 20, tone: .accent, pin: .bottom)
            pTaxi.badge(tx.0, x: pad + 130, y: ty - 10, w: 162, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
            pTaxi.badge(tx.1, x: pad + 124, y: ty + 11, w: 150, h: 15, style: .plainText, tone: .muted, pin: .bottom)
            pTaxi.badge(tx.2, x: cw - pad - 44, y: ty, w: 72, h: 20, style: .plainText, tone: .red, pin: .bottom)
        }
        pTaxi.badge("Mã TAXI40 · Giảm 20K", x: pad + 92, y: ch - 116, w: 166, h: 26, style: .softPill, tone: .red, tap: .navigatePage, targetPage: "vn_deals", pin: .bottom)
        pTaxi.badge("Đặt Xanh SM · 34.000đ", id: vnTaxiBtnId, x: midX, y: ch - 62, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "vn_sh_confirm", pin: .bottom)

        // =====================================================================
        // 9. ĐẶT VÉ MÁY BAY · TÀU · KHÁCH SẠN
        // =====================================================================
        let pTrv = PageCraft(id: "vn_travel", name: "Vé Bay & Tàu Xe", builtHeight: ch, topBleed: true, bottomBleed: true)
        addVNPayTopBar(pTrv, title: "Đặt vé Máy bay · Tàu", rightBadge: "-150K")
        pTrv.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Máy bay|Tàu hỏa|Xe khách")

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
        // 10. VNSHOP MUA SẮM CHÍNH HÃNG
        // =====================================================================
        let pShop = PageCraft(
            id: "vn_vnshop", name: "VnShop",
            contentHeight: 780, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pShop.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pShop.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pShop.badge("VnShop · Chính Hãng", x: midX, y: 22, w: 174, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pShop.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, accent: true, border: .none, surface: .flat, pin: .top, placeholder: "Tìm hàng chính hãng trên VnShop...")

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
            pShop.badge("-50%", x: px - pw / 2 + 34, y: py - 80, w: 50, h: 20, style: .solidPill, tone: .red)
            pShop.badge(shopItems[idx].0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral)
            pShop.badge(shopItems[idx].1, x: px, y: py + 66, w: pw - 12, h: 20, style: .plainText, tone: .accent)
        }
        addVNPayDock(pShop, active: 0)

        // =====================================================================
        // 11. ƯU ĐÃI VNPAY (TAB 2)
        // =====================================================================
        let pDeals = PageCraft(
            id: "vn_deals", name: "Ưu Đãi",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pDeals.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi Ví VNPAY", x: pad + 78, y: 22, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pDeals.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, accent: true, border: .none, surface: .flat, pin: .top, placeholder: "Tìm mã VNPAY-QR, Taxi, Phim 39K...")

        let dealCats = ["Tất cả", "VNPAY-QR", "Vé phim", "Taxi", "VnShop"]
        for (i, d) in dealCats.enumerated() {
            let dx = pad + 48.0 + Double(i) * 96.0
            pDeals.badge(d, x: dx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .red, hScroll: "vn_deal_cats", radio: "vn_deal_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let dealRows: [(String, String, StudioSemanticTone)] = [
            ("Nhập VNPAY50 · Giảm 50K QR", "VNPAY-QR", .red),
            ("Vé xem phim đồng giá 39K", "Vé phim", .accent),
            ("Giảm 40% đặt VNPAY Taxi", "Taxi", .accent),
            ("Giảm 150K Vé Tàu · Xe Tết", "Du lịch", .cyan),
            ("Freeship 0đ VnShop Mall", "VnShop", .green)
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
        // 12. THÔNG BÁO VNPAY (TAB 4 · CHẤM ĐỎ 10 TRÊN THANH ĐÁY!)
        // =====================================================================
        let pNoti = PageCraft(
            id: "vn_noti", name: "Thông Báo",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNoti.badge("Thông báo (10)", x: pad + 72, y: 27, w: 136, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNoti.badge("Thử Banner đẩy", x: cw - pad - 60, y: 27, w: 112, h: 26, style: .solidPill, tone: .onColor, tap: .showPushBanner, targetPage: "vn_receipt", altText: "VNPAY-QR · Thanh toán thành công", altTone: .green, toast: "-185.000đ tại WinMart+ (Đã giảm 20K mã VNPAY50)", pin: .top)

        pNoti.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 40, placeholder: "Tất cả|Biến động|Ưu đãi")

        let notis: [(String, String, String, StudioSemanticTone, String)] = [
            ("qrcode.viewfinder", "Thanh toán -185.000đ tại WinMart+", "Vừa xong · Biến động số dư", .red, "vn_receipt"),
            ("gift.fill", "Điểm danh mỗi ngày nhận +100 Xu", "15 phút trước · Quà tặng", .amber, "vn_deals"),
            ("film.fill", "Deal Hot: Vé Avengers đồng giá 39K!", "1 giờ trước · Đặt vé xem phim", .accent, "vn_cinema"),
            ("car.fill", "Mã TAXI40 giảm 40K sắp hết hạn", "Hôm qua · VNPAY Taxi", .cyan, "vn_taxi"),
            ("checkmark.shield.fill", "Xác thực đăng nhập thiết bị mới", "24/12 · Bảo mật Soft OTP", .green, "vn_account")
        ]
        for (i, n) in notis.enumerated() {
            let ny = 156.0 + Double(i) * 84.0
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: n.4)
            pNoti.icon(n.0, x: pad + 28, y: ny, size: 20, tone: n.3)
            pNoti.badge(n.1, x: pad + 168, y: ny - 12, w: fullW - 84, h: 19, style: .plainText, tone: .neutral)
            pNoti.badge(n.2, x: pad + 148, y: ny + 12, w: 196, h: 15, style: .plainText, tone: .muted)
            if i < 2 {
                pNoti.badge("•", x: cw - pad - 18, y: ny, w: 14, h: 14, style: .counterDot, tone: .red)
            }
        }
        pNoti.badge("Xem Lịch sử giao dịch", x: midX, y: 590, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "vn_hist")
        addVNPayDock(pNoti, active: 3)

        // =====================================================================
        // 13. LỊCH SỬ GIAO DỊCH VNPAY
        // =====================================================================
        let pHist = PageCraft(
            id: "vn_hist", name: "Lịch Sử",
            contentHeight: 770, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pHist.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pHist.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pHist.badge("Lịch sử giao dịch", x: midX, y: 22, w: 156, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHist.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, accent: true, border: .none, surface: .flat, pin: .top, placeholder: "Tìm giao dịch VNPAY...")

        let hFilters = ["Tất cả", "VNPAY-QR", "Vé phim", "Taxi", "VnShop"]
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
            ("film.fill", "Vé phim · CGV Vincom", "24/12 · Thành công", "-78.000đ", .accent),
            ("car.fill", "VNPAY Taxi · Xanh SM", "24/12 · Thành công", "-34.000đ", .accent),
            ("arrow.down.left", "Nạp từ VietinBank", "23/12 · Thành công", "+3.000.000đ", .green),
            ("airplane", "Vé máy bay HAN-SGN", "18/12 · Thành công", "-1.450.000đ", .cyan)
        ]
        for (i, t) in txList.enumerated() {
            let hy = 278.0 + Double(i) * 82.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 70, radius: 14, tap: .navigatePage, targetPage: "vn_receipt")
            pHist.icon(t.0, x: pad + 28, y: hy, size: 20, tone: t.4)
            pHist.badge(t.1, x: pad + 140, y: hy - 12, w: 174, h: 20, style: .plainText, tone: .neutral)
            pHist.badge(t.2, x: pad + 132, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(t.3, x: cw - pad - 48, y: hy, w: 86, h: 22, style: .plainText, tone: t.4)
        }
        addVNPayDock(pHist, active: 0)

        // =====================================================================
        // 14. XÁC THỰC SOFT OTP / PIN (BÀN PHÍM SỐ THẬT -> TỰ NHẢY BIÊN LAI!)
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
        // 15. BIÊN LAI VNPAY-QR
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
        // 16. TÀI KHOẢN & VÍ GIA ĐÌNH (TAB 5)
        // =====================================================================
        let pAcc = PageCraft(
            id: "vn_account", name: "Tài Khoản VNPAY",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Ví Gia Đình · 3 thành viên", x: pad + 160, y: 62, w: 192, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Đã định danh eKYC", x: pad + 146, y: 86, w: 148, h: 20, style: .iconPill, tone: .onColor, symbol: "checkmark.seal.fill", pin: .top)

        pAcc.frame(.singleRow, x: midX, y: 154, w: fullW, h: 56, radius: 14, tap: .navigatePage, targetPage: "vn_wallet")
        pAcc.icon("wallet.pass.fill", x: pad + 26, y: 154, size: 19, tone: .accent)
        pAcc.badge("Ví VNPAY · 6.340.000đ", x: pad + 132, y: 154, w: 170, h: 20, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)

        pAcc.frame(.singleRow, x: midX, y: 220, w: fullW, h: 56, radius: 14, tap: .openSheet, targetPage: "vn_sh_source")
        pAcc.icon("building.columns.fill", x: pad + 26, y: 220, size: 19, tone: .accent)
        pAcc.badge("Ngân hàng liên kết (3)", x: pad + 132, y: 220, w: 168, h: 20, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 220, size: 14, tone: .muted)

        pAcc.frame(.singleRow, x: midX, y: 286, w: fullW, h: 56, radius: 14, tap: .navigatePage, targetPage: "vn_otp")
        pAcc.icon("checkmark.shield.fill", x: pad + 26, y: 286, size: 20, tone: .green)
        pAcc.badge("Cài đặt Soft OTP", x: pad + 114, y: 286, w: 136, h: 20, style: .plainText, tone: .neutral)
        pAcc.badge("Đang bật", x: cw - pad - 54, y: 286, w: 80, h: 22, style: .softPill, tone: .green)

        pAcc.frame(.singleRow, x: midX, y: 352, w: fullW, h: 54, radius: 14)
        pAcc.icon("faceid", x: pad + 26, y: 352, size: 20, tone: .green)
        pAcc.badge("Đăng nhập bằng Face ID", x: pad + 132, y: 352, w: 170, h: 20, style: .plainText, tone: .neutral)
        pAcc.frame(.switchToggle, x: cw - pad - 36, y: 352, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)

        pAcc.frame(.singleRow, x: midX, y: 418, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài VNPAY 1900 5555 77")
        pAcc.icon("headphones", x: pad + 26, y: 418, size: 20, tone: .accent)
        pAcc.badge("Trung tâm hỗ trợ 24/7", x: pad + 130, y: 418, w: 168, h: 20, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 418, size: 14, tone: .muted)

        pAcc.badge("Đăng xuất", x: midX, y: 506, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "vn_home", altText: "Đăng xuất Ví VNPAY?", toast: "Xác nhận đăng xuất khỏi Ví VNPAY.")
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
            ("film.fill", "Vé xem phim", .accent, "vn_cinema"),
            ("qrcode.viewfinder", "VNPAY-QR", .red, "vn_scan"),
            ("car.fill", "VNPAY Taxi", .accent, "vn_taxi"),
            ("airplane", "Vé máy bay", .cyan, "vn_travel"),
            ("cart.fill", "VnShop", .red, "vn_vnshop"),
            ("banknote.fill", "Vay nhanh", .green, "vn_postpaid"),
            ("arrow.left.arrow.right", "Chuyển tiền", .accent, "vn_transfer"),
            ("wallet.pass.fill", "Ví VNPAY", .accent, "vn_wallet"),
            ("bolt.fill", "Hóa đơn", .amber, "vn_sh_confirm"),
            ("iphone", "Data 4G/5G", .accent, "vn_sh_confirm"),
            ("gift.fill", "Ưu đãi", .red, "vn_deals"),
            ("building.columns.fill", "Liên kết NH", .accent, "vn_sh_source")
        ]
        for (idx, it) in vnAllItems.enumerated() {
            let r = idx / 4; let c = idx % 4
            let sy = 96.0 + Double(r) * 84.0
            let sx = pad + 6 + svcW * (Double(c) + 0.5)
            let act: StudioTapActionType = it.3.hasPrefix("vn_sh") ? .openSheet : .navigatePage
            shAll.frame(.iconBoxSmall, x: sx, y: sy - 8, w: 44, h: 44, radius: 13, border: .none, surface: .sunken, tap: act, targetPage: it.3)
            shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2)
            shAll.badge(it.1, x: sx, y: sy + 24, w: svcW - 2, h: 16, style: .plainText, tone: .neutral)
        }

        return [
            pHome.build(), pWal.build(), pPost.build(), pCin.build(),
            pScan.build(), pQr.build(), pTr.build(), pTaxi.build(),
            pTrv.build(), pShop.build(), pDeals.build(), pNoti.build(),
            pHist.build(), pOtp.build(), pRecp.build(), pAcc.build(),
            shConf.build(), shSrc.build(), shAll.build()
        ]
    }
}
