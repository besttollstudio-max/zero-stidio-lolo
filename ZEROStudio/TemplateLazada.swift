import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // E. LAZADA SÀN 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    static func buildLazadaApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addLazadaDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "lz_home"),
                ("storefront.fill", "LazMall", "lz_mall"),
                ("video.fill", "LazLive", "lz_live"),
                ("cart.fill", "Giỏ hàng", "lz_cart"),
                ("person.fill", "Tài khoản", "lz_account")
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
                    it.1, x: ix, y: dockY + 13, w: step - 2, h: 13,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addLazadaTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ LAZADA (CUỘN DỌC 1196pt · 2 DẢI VUỐT NGANG + LAZFLASH!)
        // =====================================================================
        let pHome = PageCraft(
            id: "lz_home", name: "Lazada · Trang Chủ",
            contentHeight: 1196, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // Header Navy Ghim Cứng (Quét QR + Thanh Tìm Kiếm + Camera + Tin Nhắn)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("qrcode.viewfinder", x: pad + 14, y: 27, size: 21, tone: .onColor, tap: .showToast, toast: "Quét mã Lazada QR", pin: .top)
        pHome.frame(.searchBar, x: midX, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm kiếm trên Lazada...")
        pHome.icon("camera.fill", x: cw - pad - 56, y: 27, size: 16, tone: .muted, tap: .showToast, toast: "Tìm sản phẩm bằng hình ảnh", pin: .top)
        pHome.icon("bubble.right.fill", x: cw - pad - 14, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "lz_coins", pin: .top)
        pHome.badge("2", x: cw - pad - 6, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Dải Navy Mở Rộng Liền Khối Xuống Thân (0px Kẽ Hở!)
        pHome.frame(.headerBar, x: midX, y: 80, w: cw, h: 66, accent: true, radius: 18, border: .none)

        // Banner Vuốt Ngang
        let banW = 304.0
        let banY = 122.0
        let lzBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Lazada Sale Lương Về -50%", "Voucher Max giảm đến 400K", "LAZ", .second, "lz_mall"),
            ("LazMall 100% Chính Hãng", "Hoàn tiền gấp đôi nếu hàng giả", "MALL", .red, "lz_mall"),
            ("LazChoice · Đồng Giá 19K", "Freeship Max cho mọi đơn từ 49K", "MAX", .green, "lz_sh_voucher")
        ]
        for (i, b) in lzBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 10.0)
            let isSheet = b.4.hasPrefix("lz_sh")
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 112, accent: i == 0, radius: 14, border: i == 0 ? .none : .thin, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "lz_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 40, y: banY - 28, w: 58, h: 20, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "lz_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "lz_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "lz_home_banners")
        }

        // Thanh Ví Lazada + LazXu
        pHome.frame(.singleRow, x: midX, y: 214, w: fullW, h: 48, radius: 12, surface: .shadow)
        pHome.icon("wallet.pass.fill", x: pad + 24, y: 214, size: 20, tone: .accent, tap: .navigatePage, targetPage: "lz_checkout")
        pHome.badge("Ví Lazada · 1.850K", x: pad + 114, y: 214, w: 132, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lz_checkout")
        pHome.badge("4.200 LazXu", x: cw - pad - 56, y: 214, w: 92, h: 24, style: .softPill, tone: .amber, tap: .navigatePage, targetPage: "lz_coins")

        // Lưới 4×2 Tiện Ích Lazada (Phẳng Trong 1 Mảng Trắng)
        pHome.frame(.tallContainer, x: midX, y: 334, w: fullW, h: 170, radius: 14, border: .thin, surface: .flat)
        let svcW = (fullW - 10) / 4.0
        let lzSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("storefront.fill", "LazMall", .red, "lz_mall"),
                ("bolt.fill", "LazFlash", .amber, "lz_detail"),
                ("ticket.fill", "Voucher Max", .red, "lz_sh_voucher"),
                ("box.truck.fill", "Freeship", .green, "lz_sh_voucher")
            ],
            [
                ("sparkles", "Săn LazXu", .amber, "lz_coins"),
                ("video.fill", "LazLive", .red, "lz_live"),
                ("bag.fill", "LazChoice", .accent, "lz_mall"),
                ("iphone", "Nạp Thẻ", .green, "lz_checkout")
            ]
        ]
        for r in 0..<2 {
            let ry = 294.0 + Double(r) * 74.0
            for c in 0..<4 {
                let it = lzSvcs[r][c]
                let tx = pad + 5 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("lz_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 40, h: 40, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 19, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 20, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // LazFlash Sale + Đếm Ngược Live + Dải Sản Phẩm Vuốt Ngang
        pHome.badge("LAZFLASH", x: pad + 50, y: 448, w: 88, h: 24, style: .solidPill, tone: .red)
        pHome.badge("00:48:15", x: pad + 144, y: 448, w: 84, h: 24, style: .countdown, tone: .red)
        pHome.badge("Xem thêm", x: cw - pad - 42, y: 448, w: 78, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "lz_mall")

        let flW = 148.0
        let flY = 562.0
        let flashItems: [(String, String, String, String)] = [
            ("Tai Nghe Sony", "1.290.000đ", "2.190K", "-41%"),
            ("Pin Sạc 20.000", "349.000đ", "650K", "-46%"),
            ("Loa Bluetooth", "499.000đ", "890K", "-44%"),
            ("Chuột Không Dây", "259.000đ", "499K", "-48%")
        ]
        for (i, fl) in flashItems.enumerated() {
            let fx = pad + flW / 2.0 + Double(i) * (flW + 8.0)
            pHome.frame(.productCard, x: fx, y: flY, w: flW, h: 184, radius: 12, tap: .navigatePage, targetPage: "lz_detail", hScroll: "lz_home_flash")
            pHome.badge(fl.3, x: fx + flW / 2.0 - 30, y: flY - 72, w: 48, h: 20, style: .solidPill, tone: .second, hScroll: "lz_home_flash")
            pHome.badge(fl.0, x: fx, y: flY + 26, w: flW - 10, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lz_detail", hScroll: "lz_home_flash")
            pHome.badge(fl.1, x: fx - 24, y: flY + 50, w: 86, h: 18, style: .plainText, tone: .second, hScroll: "lz_home_flash")
            pHome.badge(fl.2, x: fx + 44, y: flY + 50, w: 48, h: 16, style: .strikePrice, tone: .muted, hScroll: "lz_home_flash")
            pHome.frame(.progressThin, x: fx, y: flY + 74, w: flW - 18, h: 10, motion: .progressRun, hScroll: "lz_home_flash")
        }

        // Dành Riêng Cho Bạn (Lưới 2×2)
        pHome.badge("DÀNH RIÊNG CHO BẠN", x: pad + 82, y: 686, w: 162, h: 20, style: .plainText, tone: .accent)
        let gap = 8.0
        let pw = (fullW - gap) / 2.0
        let gridItems: [(String, String, String, String)] = [
            ("Tai Nghe Sony WH", "1.290.000đ", "LazMall", "4.9"),
            ("Nồi Chiên Không Dầu", "890.000đ", "LazMall", "4.9"),
            ("Bàn Chải Điện Pro", "459.000đ", "Freeship", "4.8"),
            ("Balo Laptop Chống Sốc", "249.000đ", "LazChoice", "5.0")
        ]
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 812.0 + Double(r) * 214.0
            let gi = gridItems[idx]
            pHome.frame(.productCard, x: px, y: py, w: pw, h: 204, radius: 12, tap: .navigatePage, targetPage: "lz_detail")
            pHome.badge(gi.2, x: px - pw / 2 + 40, y: py - 82, w: 68, h: 20, style: .solidPill, tone: idx < 2 ? .red : .accent)
            pHome.badge("Voucher Max", x: px + pw / 2 - 48, y: py - 82, w: 80, h: 18, style: .softPill, tone: .amber)
            pHome.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lz_detail")
            pHome.badge(gi.1, x: px - pw / 2 + 52, y: py + 62, w: 94, h: 20, style: .plainText, tone: .second)
            pHome.badge(gi.3, x: px + pw / 2 - 48, y: py + 84, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addLazadaDock(pHome, active: 0)

        // =====================================================================
        // 2. LAZMALL CHÍNH HÃNG
        // =====================================================================
        let pMall = PageCraft(
            id: "lz_mall", name: "LazMall",
            contentHeight: 840, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pMall.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pMall.badge("LazMall Chính Hãng", x: pad + 88, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMall.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "lz_cart", pin: .top)
        pMall.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm gian hàng LazMall...")

        pMall.frame(.singleRow, x: midX, y: 114, w: fullW, h: 38, radius: 10)
        pMall.badge("Chính hãng", x: pad + 56, y: 114, w: 96, h: 22, style: .iconPill, tone: .red, symbol: "checkmark.seal.fill")
        pMall.badge("Đổi trả 30 ngày", x: midX + 8, y: 114, w: 108, h: 20, style: .plainText, tone: .neutral)
        pMall.badge("Giao 24h", x: cw - pad - 42, y: 114, w: 72, h: 20, style: .softPill, tone: .green)

        pMall.badge("Gian hàng chính hãng", x: pad + 80, y: 158, w: 158, h: 20, style: .plainText, tone: .neutral)
        let brands = ["Sony Mall", "Samsung", "Lock&Lock", "Adidas VN", "Anker Mall"]
        for (i, br) in brands.enumerated() {
            let bx = pad + 56.0 + Double(i) * 114.0
            pMall.frame(.bentoSquare, x: bx, y: 214, w: 104, h: 74, radius: 12, tap: .navigatePage, targetPage: "lz_detail", hScroll: "lz_mall_brands")
            pMall.icon("storefront.fill", x: bx, y: 202, size: 20, tone: .red, hScroll: "lz_mall_brands")
            pMall.badge(br, x: bx, y: 232, w: 96, h: 17, style: .plainText, tone: .neutral, hScroll: "lz_mall_brands")
        }

        pMall.badge("Ưu đãi LazMall hôm nay", x: pad + 88, y: 278, w: 174, h: 20, style: .plainText, tone: .accent)
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 402.0 + Double(r) * 212.0
            let gi = gridItems[idx]
            pMall.frame(.productCard, x: px, y: py, w: pw, h: 200, radius: 12, tap: .navigatePage, targetPage: "lz_detail")
            pMall.badge("LazMall", x: px - pw / 2 + 38, y: py - 80, w: 62, h: 20, style: .solidPill, tone: .red)
            pMall.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lz_detail")
            pMall.badge(gi.1, x: px - pw / 2 + 52, y: py + 62, w: 94, h: 20, style: .plainText, tone: .second)
            pMall.badge(gi.3, x: px + pw / 2 - 48, y: py + 82, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addLazadaDock(pMall, active: 1)

        // =====================================================================
        // 3. LAZLIVE MUA SẮM TRỰC TIẾP
        // =====================================================================
        let pLive = PageCraft(id: "lz_live", name: "LazLive", builtHeight: ch, topBleed: false, bottomBleed: true)
        let liveStageH = max(720.0, ch + 180.0)
        pLive.frame(.tallContainer, x: midX, y: liveStageH / 2.0 - 40.0, w: cw, h: liveStageH, radius: 0, border: .none, surface: .sunken)

        pLive.frame(.singleRow, x: pad + 92, y: 34, w: 174, h: 38, radius: 19, pin: .top)
        pLive.badge("Sony Official", x: pad + 68, y: 34, w: 94, h: 18, style: .plainText, tone: .neutral, pin: .top)
        pLive.badge("Theo dõi", x: pad + 144, y: 34, w: 62, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green, pin: .top)
        pLive.badge("9.6K LIVE", x: cw - pad - 86, y: 34, w: 86, h: 24, style: .dotPill, tone: .red, motion: .pulse, pin: .top)
        pLive.icon("xmark.circle.fill", x: cw - pad - 20, y: 34, size: 24, tone: .muted, tap: .navigatePage, targetPage: "lz_home", pin: .top)

        pLive.frame(.richRow, x: midX, y: dockY - 178, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)
        pLive.badge("LazMall", x: pad + 94, y: dockY - 196, w: 58, h: 18, style: .solidPill, tone: .red, pin: .bottom)
        pLive.badge("Tai Nghe Sony WH-1000", x: pad + 150, y: dockY - 176, w: 164, h: 18, style: .plainText, tone: .neutral, pin: .bottom)
        pLive.badge("1.290.000đ", x: pad + 112, y: dockY - 156, w: 92, h: 19, style: .plainText, tone: .second, pin: .bottom)
        pLive.badge("Mua ngay", x: cw - pad - 48, y: dockY - 176, w: 78, h: 30, style: .solidPill, tone: .second, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)

        pLive.badge("@minh: Áp Voucher Max giảm thêm 100K!", x: pad + 132, y: dockY - 116, w: 256, h: 26, style: .softPill, tone: .onColor, pin: .bottom)
        pLive.frame(.inputField, x: pad + (fullW - 102) / 2, y: dockY - 64, w: fullW - 102, h: 40, radius: 20, pin: .bottom, placeholder: "Trò chuyện cùng LazLive...")
        pLive.frame(.circleIcon, x: cw - pad - 68, y: dockY - 64, w: 40, h: 40, accent: true, border: .none, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)
        pLive.icon("bag.fill", x: cw - pad - 68, y: dockY - 64, size: 19, tone: .onColor, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)
        pLive.icon("heart", x: cw - pad - 22, y: dockY - 64, size: 26, tone: .red, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .bottom)
        addLazadaDock(pLive, active: 2)

        // =====================================================================
        // 4. CHI TIẾT SẢN PHẨM LAZADA
        // =====================================================================
        let pDet = PageCraft(
            id: "lz_detail", name: "Chi Tiết SP",
            contentHeight: 830, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pDet.frame(.media16x9, x: midX, y: 128, w: cw, h: 256, radius: 0, border: .none)
        pDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 62, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .openSheet, targetPage: "lz_sh_share", pin: .top)
        pDet.icon("arrowshape.turn.up.right.fill", x: cw - pad - 62, y: 34, size: 17, tone: .neutral, tap: .openSheet, targetPage: "lz_sh_share", pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "lz_cart", pin: .top)
        pDet.icon("cart.fill", x: cw - pad - 20, y: 34, size: 18, tone: .accent, tap: .navigatePage, targetPage: "lz_cart", pin: .top)
        pDet.badge("2", x: cw - pad - 8, y: 20, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        pDet.frame(.heroCard, x: midX, y: 332, w: fullW, h: 132, radius: 14)
        pDet.badge("1.290.000đ", x: pad + 68, y: 290, w: 118, h: 28, style: .plainText, tone: .second)
        pDet.badge("2.190K", x: pad + 162, y: 290, w: 66, h: 20, style: .strikePrice, tone: .muted)
        pDet.badge("-41%", x: pad + 222, y: 290, w: 50, h: 22, style: .solidPill, tone: .red)
        pDet.icon("heart", x: cw - pad - 24, y: 290, size: 22, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
        pDet.badge("LazMall", x: pad + 42, y: 326, w: 62, h: 20, style: .solidPill, tone: .red)
        pDet.badge("Tai Nghe Chống Ồn Sony WH", x: pad + 186, y: 326, w: 206, h: 20, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 368, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Chính hãng · Đổi trả 30 ngày", x: cw - pad - 98, y: 368, w: 174, h: 18, style: .plainText, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 432, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "lz_sh_voucher")
        pDet.icon("ticket.fill", x: pad + 22, y: 432, size: 18, tone: .red)
        pDet.badge("Voucher Max · Giảm 100K", x: pad + 128, y: 432, w: 172, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Thu thập", x: cw - pad - 60, y: 432, w: 72, h: 24, style: .solidPill, tone: .second, tap: .toggleState, altText: "Đã lưu", altTone: .green)

        pDet.frame(.singleRow, x: midX, y: 490, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "lz_sh_variant")
        pDet.badge("Phân loại (Đen · Bạc · Xanh)", x: pad + 114, y: 490, w: 202, h: 19, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "lz_sh_variant")
        pDet.icon("chevron.right", x: cw - pad - 16, y: 490, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 548, w: fullW, h: 48, radius: 12)
        pDet.icon("box.truck.fill", x: pad + 22, y: 548, size: 18, tone: .green)
        pDet.badge("Freeship Max · Giao Hỏa Tốc", x: pad + 142, y: 548, w: 196, h: 19, style: .plainText, tone: .green)

        pDet.frame(.singleRow, x: midX, y: 616, w: fullW, h: 66, radius: 14)
        pDet.frame(.avatarStory, x: pad + 32, y: 616, w: 44, h: 44)
        pDet.badge("Sony Official Flagship", x: pad + 138, y: 604, w: 158, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("LazMall · Phản hồi 99%", x: pad + 132, y: 628, w: 146, h: 16, style: .plainText, tone: .green)
        pDet.badge("Theo dõi", x: cw - pad - 48, y: 616, w: 78, h: 28, style: .outlinePill, tone: .accent, tap: .toggleState, altText: "Đã theo dõi", altTone: .green)

        pDet.frame(.singleRow, x: midX, y: 702, w: fullW, h: 78, radius: 14)
        pDet.badge("Đánh giá sản phẩm (1.8k)", x: pad + 98, y: 684, w: 176, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 716, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Âm bass cực êm, đóng gói kỹ!", x: cw - pad - 96, y: 716, w: 172, h: 17, style: .plainText, tone: .muted)

        pDet.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pDet.icon("bubble.right.fill", x: pad + 24, y: ch - 30, size: 22, tone: .accent, tap: .showToast, toast: "Chat với Sony Official", pin: .bottom)
        pDet.badge("Thêm vào giỏ", x: midX - 18, y: ch - 30, w: 122, h: 38, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)
        pDet.badge("Mua ngay", x: cw - pad - 60, y: ch - 30, w: 108, h: 38, style: .solidPill, tone: .second, tap: .openSheet, targetPage: "lz_sh_variant", pin: .bottom)

        // =====================================================================
        // 5. GIỎ HÀNG LAZADA
        // =====================================================================
        let pCart = PageCraft(
            id: "lz_cart", name: "Giỏ Hàng",
            contentHeight: 680, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addLazadaTopBar(pCart, title: "Giỏ hàng (2)")

        let cartItems = [
            ("Sony Official", "Tai Nghe Sony WH", "Phân loại: Đen", "1.290.000đ", true),
            ("Lock&Lock Mall", "Nồi Chiên Không Dầu", "Phân loại: 5.5 Lít", "890.000đ", true)
        ]
        for (i, ci) in cartItems.enumerated() {
            let cy = 114.0 + Double(i) * 116.0
            pCart.frame(.heroCard, x: midX, y: cy, w: fullW, h: 104, radius: 14)
            pCart.icon(ci.4 ? "checkmark.square.fill" : "square", x: pad + 20, y: cy, size: 20, tone: ci.4 ? .accent : .muted, tap: .toggleState, altSymbol: ci.4 ? "square" : "checkmark.square.fill", altTone: .accent)
            pCart.badge("LazMall", x: pad + 72, y: cy - 30, w: 58, h: 18, style: .solidPill, tone: .red)
            pCart.badge(ci.0, x: pad + 156, y: cy - 30, w: 102, h: 18, style: .plainText, tone: .muted)
            pCart.badge(ci.1, x: pad + 126, y: cy - 4, w: 164, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "lz_detail")
            pCart.badge(ci.2, x: pad + 100, y: cy + 22, w: 116, h: 20, style: .softPill, tone: .muted, tap: .openSheet, targetPage: "lz_sh_variant")
            pCart.badge(ci.3, x: cw - pad - 50, y: cy - 12, w: 86, h: 20, style: .plainText, tone: .second)
            pCart.frame(.stepperBox, x: cw - pad - 50, y: cy + 22, w: 84, h: 28)
        }

        pCart.frame(.voucherTicket, x: midX, y: 344, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "lz_sh_voucher")
        pCart.badge("Voucher Max · Giảm 100K", x: pad + 174, y: 334, w: 180, h: 19, style: .plainText, tone: .neutral)
        pCart.badge("Freeship Max 0đ", x: pad + 148, y: 358, w: 128, h: 18, style: .softPill, tone: .green)
        pCart.icon("chevron.right", x: cw - pad - 16, y: 344, size: 14, tone: .muted)

        pCart.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pCart.badge("Tổng: 2.080.000đ", x: pad + 88, y: ch - 32, w: 156, h: 22, style: .plainText, tone: .second, pin: .bottom)
        pCart.badge("Thanh toán (2)", x: cw - pad - 68, y: ch - 32, w: 124, h: 42, style: .solidPill, tone: .second, tap: .navigatePage, targetPage: "lz_checkout", pin: .bottom)

        // =====================================================================
        // 6. THANH TOÁN LAZADA
        // =====================================================================
        let pChk = PageCraft(
            id: "lz_checkout", name: "Thanh Toán",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addLazadaTopBar(pChk, title: "Thanh toán")

        pChk.frame(.singleRow, x: midX, y: 102, w: fullW, h: 70, radius: 14)
        pChk.icon("mappin.and.ellipse", x: pad + 22, y: 102, size: 20, tone: .red)
        pChk.badge("Huỳnh Nguyễn · 0988 ••• 686", x: pad + 148, y: 88, w: 206, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Cẩm Giàng, Hải Dương", x: pad + 124, y: 114, w: 158, h: 16, style: .plainText, tone: .muted)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 102, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 178, w: fullW, h: 52, radius: 14)
        pChk.icon("box.truck.fill", x: pad + 24, y: 178, size: 19, tone: .green)
        pChk.badge("Lazada Express · Giao 24h", x: pad + 134, y: 178, w: 180, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("0đ", x: cw - pad - 34, y: 178, w: 46, h: 22, style: .softPill, tone: .green)

        pChk.frame(.singleRow, x: midX, y: 242, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "lz_sh_voucher")
        pChk.icon("ticket.fill", x: pad + 24, y: 242, size: 19, tone: .red)
        pChk.badge("Voucher Max", x: pad + 96, y: 242, w: 106, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("-100.000đ", x: cw - pad - 58, y: 242, w: 80, h: 22, style: .softPill, tone: .red)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 242, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 306, w: fullW, h: 52, radius: 14)
        pChk.icon("wallet.pass.fill", x: pad + 24, y: 306, size: 19, tone: .accent)
        pChk.badge("Ví Lazada · 1.850.000đ", x: pad + 128, y: 306, w: 170, h: 19, style: .plainText, tone: .neutral)
        pChk.icon("checkmark.circle.fill", x: cw - pad - 20, y: 306, size: 20, tone: .accent, altSymbol: "circle", altTone: .muted, radio: "lz_pay_m", isDefault: true)

        pChk.frame(.singleRow, x: midX, y: 368, w: fullW, h: 52, radius: 14)
        pChk.icon("banknote.fill", x: pad + 24, y: 368, size: 19, tone: .green)
        pChk.badge("Thanh toán khi nhận hàng (COD)", x: pad + 152, y: 368, w: 214, h: 18, style: .plainText, tone: .neutral)
        pChk.icon("circle", x: cw - pad - 20, y: 368, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .accent, radio: "lz_pay_m", isDefault: false)

        pChk.frame(.sunkenPanel, x: midX, y: 468, w: fullW, h: 112, radius: 14)
        pChk.badge("Tạm tính (2 SP)", x: pad + 64, y: 436, w: 112, h: 18, style: .plainText, tone: .muted)
        pChk.badge("2.180.000đ", x: cw - pad - 52, y: 436, w: 88, h: 18, style: .plainText, tone: .neutral)
        pChk.badge("Voucher Max", x: pad + 58, y: 466, w: 100, h: 18, style: .plainText, tone: .muted)
        pChk.badge("-100.000đ", x: cw - pad - 50, y: 466, w: 84, h: 18, style: .plainText, tone: .green)
        pChk.badge("Tổng thanh toán", x: pad + 68, y: 500, w: 122, h: 20, style: .plainText, tone: .neutral)
        pChk.badge("2.080.000đ", x: cw - pad - 54, y: 500, w: 94, h: 22, style: .plainText, tone: .second)

        pChk.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pChk.badge("Tổng: 2.080.000đ", x: pad + 88, y: ch - 32, w: 156, h: 22, style: .plainText, tone: .second, pin: .bottom)
        pChk.badge("Đặt hàng", x: cw - pad - 66, y: ch - 32, w: 118, h: 42, style: .solidPill, tone: .second, tap: .showLoadingThen, targetPage: "lz_done", altText: "Đang xử lý đơn Lazada...", toast: "Đặt đơn Lazada thành công ✓", pin: .bottom)

        // =====================================================================
        // 7. ĐẶT HÀNG THÀNH CÔNG
        // =====================================================================
        let pDone = PageCraft(id: "lz_done", name: "Đặt Thành Công", builtHeight: ch, topBleed: true, bottomBleed: false)
        pDone.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pDone.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pDone.badge("Đặt hàng thành công!", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pDone.frame(.receiptCard, x: midX, y: 254, w: fullW, h: 288, radius: 16)
        pDone.badge("2.080.000đ", x: midX, y: 152, w: 164, h: 30, style: .plainText, tone: .second)
        pDone.badge("Freeship Max 0đ", x: midX, y: 184, w: 116, h: 22, style: .softPill, tone: .green)
        pDone.badge("Mã đơn hàng", x: pad + 58, y: 262, w: 98, h: 18, style: .plainText, tone: .muted)
        pDone.badge("LZ26122591", x: cw - pad - 60, y: 262, w: 104, h: 20, style: .plainText, tone: .neutral)
        pDone.badge("Vận chuyển", x: pad + 54, y: 298, w: 88, h: 18, style: .plainText, tone: .muted)
        pDone.badge("Lazada Express", x: cw - pad - 66, y: 298, w: 116, h: 20, style: .plainText, tone: .accent)
        pDone.badge("Dự kiến giao", x: pad + 58, y: 334, w: 96, h: 18, style: .plainText, tone: .muted)
        pDone.badge("Ngày mai 26/12", x: cw - pad - 64, y: 334, w: 112, h: 20, style: .plainText, tone: .green)

        let halfW = (fullW - 10) / 2.0
        pDone.badge("Xem Đơn hàng", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "lz_account", pin: .bottom)
        pDone.badge("Tiếp tục mua", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .second, tap: .navigatePage, targetPage: "lz_home", pin: .bottom)

        // =====================================================================
        // 8. SĂN LAZXU & ĐIỂM DANH 7 NGÀY
        // =====================================================================
        let pCoins = PageCraft(id: "lz_coins", name: "Săn LazXu", builtHeight: ch, topBleed: true, bottomBleed: true)
        addLazadaTopBar(pCoins, title: "Săn LazXu mỗi ngày")
        pCoins.badge("Thử TB đẩy LazMall", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .second, tap: .showPushBanner, targetPage: "lz_account", altText: "Lazada · Đơn #LZ26122591 đang giao", altTone: .green, toast: "Lazada Express giao trong hôm nay · Chạm theo dõi", pin: .bottom)

        pCoins.frame(.heroCard, x: midX, y: 122, w: fullW, h: 108, radius: 16)
        pCoins.icon("sparkles", x: pad + 26, y: 94, size: 22, tone: .amber)
        pCoins.badge("4.200 LazXu", x: pad + 106, y: 94, w: 120, h: 26, style: .plainText, tone: .amber)
        pCoins.badge("Điểm danh +100 Xu", x: cw - pad - 76, y: 94, w: 132, h: 30, style: .solidPill, tone: .second, tap: .toggleState, altText: "Đã nhận ✓", altTone: .green, toast: "Đã cộng +100 LazXu hôm nay ✓")
        pCoins.badge("Quy đổi giảm trực tiếp đến 50% đơn hàng", x: pad + 150, y: 146, w: 274, h: 18, style: .plainText, tone: .muted)

        let days = ["N1 · +20", "N2 · +40", "N3 · +60", "N4 · +80", "N5 · +100", "N6 · +150", "N7 · +300"]
        for (i, d) in days.enumerated() {
            let dx = pad + 44.0 + Double(i) * 86.0
            pCoins.badge(d, x: dx, y: 208, w: 78, h: 30, style: i < 3 ? .solidPill : .outlinePill, tone: i < 3 ? .amber : .accent, hScroll: "lz_coin_days")
        }

        pCoins.badge("Đổi LazXu lấy Voucher", x: pad + 82, y: 256, w: 162, h: 20, style: .plainText, tone: .neutral)
        let coinVouchers = [
            ("Giảm 50K đơn từ 299K", "Đổi 500 Xu"),
            ("Freeship Max 0đ toàn sàn", "Đổi 200 Xu"),
            ("Giảm 100K LazMall", "Đổi 1.000 Xu")
        ]
        for (i, cv) in coinVouchers.enumerated() {
            let vy = 318.0 + Double(i) * 82.0
            pCoins.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 70, radius: 12)
            pCoins.badge(cv.0, x: pad + 174, y: vy - 10, w: 174, h: 19, style: .plainText, tone: .neutral)
            pCoins.badge(cv.1, x: pad + 134, y: vy + 14, w: 94, h: 18, style: .softPill, tone: .amber)
            pCoins.badge("Đổi ngay", x: cw - pad - 44, y: vy, w: 72, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã đổi ✓", altTone: .green)
        }
        addLazadaDock(pCoins, active: 0)

        // =====================================================================
        // 9. TÀI KHOẢN & ĐƠN HÀNG LAZADA
        // =====================================================================
        let pAcc = PageCraft(
            id: "lz_account", name: "Tài Khoản",
            contentHeight: 800, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 52, w: cw, h: 104, accent: true, radius: 18, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 52, w: 54, h: 54, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 132, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("4.200 LazXu · VIP", x: pad + 134, y: 64, w: 132, h: 22, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "lz_coins", pin: .top)

        pAcc.frame(.mediumBanner, x: midX, y: 164, w: fullW, h: 88, radius: 14)
        let stItems: [(String, String, StudioSemanticTone)] = [
            ("doc.text.fill", "Chờ TT", .amber),
            ("shippingbox.fill", "Chờ giao", .cyan),
            ("box.truck.fill", "Đang giao", .green),
            ("star.fill", "Đánh giá", .amber)
        ]
        for (i, st) in stItems.enumerated() {
            let sx = pad + 5 + svcW * (Double(i) + 0.5)
            pAcc.icon(st.0, x: sx, y: 152, size: 22, tone: st.2)
            pAcc.badge(st.1, x: sx, y: 182, w: svcW - 2, h: 14, style: .plainText, tone: .neutral)
        }

        pAcc.frame(.heroCard, x: midX, y: 294, w: fullW, h: 142, radius: 14)
        pAcc.badge("Đang giao · #LZ26122591", x: pad + 102, y: 248, w: 184, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pAcc.badge("Giao 24h", x: cw - pad - 46, y: 248, w: 74, h: 22, style: .softPill, tone: .green)
        pAcc.frame(.progressThin, x: midX, y: 290, w: fullW - 28, h: 12, motion: .progressRun)
        pAcc.badge("Đã nhận hàng", x: pad + 68, y: 334, w: 112, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Xác nhận nhận hàng thành công ✓")
        pAcc.badge("Hủy đơn", x: cw - pad - 52, y: 334, w: 82, h: 30, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "lz_home", altText: "Hủy đơn hàng Lazada?", toast: "Xác nhận gửi yêu cầu hủy đơn #LZ26122591.")

        let lzUtils: [(String, String, String, StudioSemanticTone, String)] = [
            ("wallet.pass.fill", "Ví Lazada (LazWallet)", "1.850.000đ", .accent, "lz_checkout"),
            ("sparkles", "Săn LazXu mỗi ngày", "4.200 Xu", .amber, "lz_coins"),
            ("ticket.fill", "Kho Voucher Max", "8 mã mới", .red, "lz_sh_voucher"),
            ("heart.fill", "Sản phẩm yêu thích", "16 SP", .red, "lz_detail"),
            ("headphones", "Trung tâm Trợ giúp", "24/7", .green, "lz_home")
        ]
        for (i, u) in lzUtils.enumerated() {
            let uy = 414.0 + Double(i) * 62.0
            let isSheet = u.4.hasPrefix("lz_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pAcc.frame(.singleRow, x: midX, y: uy, w: fullW, h: 52, radius: 12, tap: act, targetPage: u.4)
            pAcc.icon(u.0, x: pad + 24, y: uy, size: 19, tone: u.3)
            pAcc.badge(u.1, x: pad + 128, y: uy, w: 168, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: u.4)
            pAcc.badge(u.2, x: cw - pad - 68, y: uy, w: 92, h: 18, style: .plainText, tone: .muted)
            pAcc.icon("chevron.right", x: cw - pad - 16, y: uy, size: 14, tone: .muted)
        }
        addLazadaDock(pAcc, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shVar = PageCraft(id: "lz_sh_variant", name: "Chọn Phân Loại", kind: .sheet, sheetHeight: 340)
        shVar.frame(.iconBoxLarge, x: pad + 34, y: 60, w: 56, h: 56, radius: 10)
        shVar.badge("1.290.000đ", x: pad + 122, y: 48, w: 110, h: 24, style: .plainText, tone: .second)
        shVar.badge("LazMall · Còn hàng", x: pad + 138, y: 74, w: 142, h: 18, style: .softPill, tone: .green)
        shVar.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shVar.badge("Màu sắc", x: pad + 42, y: 112, w: 74, h: 18, style: .plainText, tone: .muted)
        shVar.badge("Đen", x: pad + 44, y: 144, w: 68, h: 30, style: .solidPill, tone: .accent, altTone: .neutral, radio: "lz_var_col", isDefault: true, altStyle: .outlinePill)
        shVar.badge("Bạc", x: pad + 122, y: 144, w: 68, h: 30, style: .outlinePill, tone: .neutral, altTone: .accent, radio: "lz_var_col", isDefault: false, altStyle: .solidPill)
        shVar.badge("Navy (Hết)", x: pad + 216, y: 144, w: 94, h: 30, style: .outlinePill, tone: .muted, tap: .triggerShakeError, toast: "Phiên bản Xanh Navy tạm hết hàng trong kho LazMall")

        shVar.badge("Số lượng", x: pad + 46, y: 200, w: 80, h: 20, style: .plainText, tone: .neutral)
        shVar.frame(.stepperBox, x: cw - pad - 50, y: 200, w: 90, h: 32)

        shVar.badge("Thêm vào giỏ", x: pad + halfW / 2, y: 274, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "lz_cart", toast: "Đã thêm vào Giỏ Lazada ✓")
        shVar.badge("Mua ngay", x: cw - pad - halfW / 2, y: 274, w: halfW, h: 44, style: .solidPill, tone: .second, tap: .navigatePage, targetPage: "lz_checkout")

        let shVou = PageCraft(id: "lz_sh_voucher", name: "Voucher Max", kind: .sheet, sheetHeight: 350)
        shVou.badge("Chọn Voucher Max", x: pad + 82, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shVou.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let lzVous: [(String, String, StudioSemanticTone, Bool)] = [
            ("Voucher Max · Giảm 100K", "LazMall", .red, true),
            ("Freeship Max · Giảm 40K ship", "Freeship", .green, false),
            ("Hoàn 10% LazXu đơn từ 200K", "LazXu", .amber, false)
        ]
        for (i, v) in lzVous.enumerated() {
            let vy = 98.0 + Double(i) * 74.0
            shVou.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 64, radius: 12)
            shVou.badge(v.0, x: pad + 174, y: vy - 10, w: 176, h: 18, style: .plainText, tone: .neutral)
            shVou.badge(v.1, x: pad + 124, y: vy + 14, w: 76, h: 18, style: .softPill, tone: v.2)
            shVou.icon(v.3 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: vy, size: 20, tone: v.3 ? .accent : .muted, altSymbol: v.3 ? "circle" : "checkmark.circle.fill", altTone: v.3 ? .muted : .accent, radio: "lz_vou_pick", isDefault: v.3)
        }
        shVou.badge("Mã lỗi", x: pad + halfW / 2, y: 298, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Voucher Max chưa đủ điều kiện", toast: "Mua thêm 120.000đ sản phẩm LazMall để áp dụng mã giảm 100K.", syncText: "Mua thêm")
        shVou.badge("Áp dụng", x: cw - pad - halfW / 2, y: 298, w: halfW, h: 42, style: .solidPill, tone: .second, tap: .goBack, toast: "Đã áp dụng Voucher Max ✓")

        let shShare = PageCraft(id: "lz_sh_share", name: "Chia Sẻ SP", kind: .sheet, sheetHeight: 250)
        shShare.badge("Chia sẻ sản phẩm", x: pad + 78, y: 34, w: 146, h: 22, style: .plainText, tone: .neutral)
        shShare.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let shActs: [(String, String, StudioSemanticTone)] = [
            ("doc.on.doc.fill", "Sao chép link", .accent),
            ("paperplane.fill", "Gửi bạn bè", .cyan),
            ("bubble.right.fill", "Tin nhắn", .green),
            ("arrowshape.turn.up.right.fill", "Khác", .amber)
        ]
        let s4 = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let ax = pad + s4 * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: ax, y: 102, w: 46, h: 46, border: .none, surface: .sunken, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: ax, y: 102, size: 20, tone: a.2, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.badge(a.1, x: ax, y: 142, w: s4 - 2, h: 16, style: .plainText, tone: .neutral)
        }
        shShare.badge("Đóng", x: midX, y: 196, w: fullW - 10, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [
            pHome.build(), pMall.build(), pLive.build(), pDet.build(), pCart.build(),
            pChk.build(), pDone.build(), pCoins.build(), pAcc.build(),
            shVar.build(), shVou.build(), shShare.build()
        ]
    }
}
