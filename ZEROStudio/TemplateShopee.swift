import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // D. SHOPEE CAM 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    static func buildShopeeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addShopeeDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "sh_home"),
                ("storefront.fill", "Mall", "sh_mall"),
                ("video.fill", "Live", "sh_live"),
                ("bell.fill", "Thông báo", "sh_noti"),
                ("person.fill", "Tôi", "sh_orders")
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

        func addShopeeTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ SHOPEE (CUỘN DỌC 1190pt · 2 DẢI VUỐT NGANG + FLASH SALE LIVE!)
        // =====================================================================
        let pHome = PageCraft(
            id: "sh_home", name: "Shopee · Trang Chủ",
            contentHeight: 1196, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Cam Shopee Ghim Cứng (Tìm Kiếm + Camera + Giỏ Hàng 3 + Chat 5)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm kiếm Shopee...")
        pHome.icon("camera.fill", x: cw - pad - 96, y: 27, size: 16, tone: .muted, tap: .showToast, toast: "Tìm kiếm bằng hình ảnh", pin: .top)
        pHome.icon("cart.fill", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pHome.badge("3", x: cw - pad - 40, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)
        pHome.icon("bubble.right.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_noti", pin: .top)
        pHome.badge("5", x: cw - pad - 7, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // (B) Nền Cam Mở Rộng Liền Khối Xuống Thân (0 Kẽ Hở!)
        pHome.frame(.headerBar, x: midX, y: 80, w: cw, h: 66, accent: true, radius: 18, border: .none)

        // Dải Banner Chiến Dịch Vuốt Ngang (Chồng Nhẹ Lên Mép Cam)
        let banW = 304.0
        let banY = 122.0
        let shBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Siêu Sale 12.12 · Giảm 50%", "Voucher Freeship 0đ toàn sàn", "MALL", .red, "sh_mall"),
            ("Shopee Live · Deal Sốc 1K", "Săn mã giảm đến 100K trực tiếp", "LIVE", .accent, "sh_live"),
            ("Hoàn 15% Shopee Xu", "Thanh toán qua ví ShopeePay", "PAY", .amber, "sh_sh_voucher")
        ]
        for (i, b) in shBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 10.0)
            let isSheet = b.4.hasPrefix("sh_sh")
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 112, accent: i == 0, radius: 14, border: i == 0 ? .none : .thin, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "sh_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 40, y: banY - 28, w: 58, h: 20, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "sh_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "sh_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "sh_home_banners")
        }

        // Thanh ShopeePay · Quét Mã · Shopee Xu
        pHome.frame(.singleRow, x: midX, y: 214, w: fullW, h: 48, radius: 12, surface: .shadow)
        pHome.icon("qrcode.viewfinder", x: pad + 24, y: 214, size: 20, tone: .accent, tap: .showToast, toast: "Quét mã ShopeePay")
        pHome.badge("ShopeePay · 2.45M", x: pad + 116, y: 214, w: 134, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_checkout")
        pHome.badge("18.500 Xu", x: cw - pad - 54, y: 214, w: 84, h: 24, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "sh_sh_voucher")

        // Lưới 4×2 Lối Tắt Shopee (Phẳng Trong 1 Thẻ Trắng)
        pHome.frame(.tallContainer, x: midX, y: 334, w: fullW, h: 170, radius: 14, border: .thin, surface: .flat)
        let svcW = (fullW - 10) / 4.0
        let shSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bolt.fill", "Săn Sale", .amber, "sh_detail"),
                ("box.truck.fill", "Freeship", .green, "sh_sh_voucher"),
                ("ticket.fill", "Mã Giảm", .red, "sh_sh_voucher"),
                ("storefront.fill", "Shopee Mall", .red, "sh_mall")
            ],
            [
                ("video.fill", "Shopee Live", .red, "sh_live"),
                ("play.rectangle.fill", "Video", .accent, "sh_live"),
                ("iphone", "Nạp Thẻ", .green, "sh_checkout"),
                ("sparkles", "Săn Xu", .amber, "sh_orders")
            ]
        ]
        for r in 0..<2 {
            let ry = 294.0 + Double(r) * 74.0
            for c in 0..<4 {
                let it = shSvcs[r][c]
                let tx = pad + 5 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("sh_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 40, h: 40, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 19, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 20, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // (C) FLASH SALE + ĐỒNG HỒ ĐẾM NGƯỢC + DẢI SẢN PHẨM VUỐT NGANG!
        pHome.badge("FLASH SALE", x: pad + 54, y: 448, w: 98, h: 24, style: .solidPill, tone: .red)
        pHome.badge("01:24:59", x: pad + 152, y: 448, w: 84, h: 24, style: .countdown, tone: .red)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 448, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "sh_mall")

        let flW = 148.0
        let flY = 562.0
        let flashItems: [(String, String, String, String)] = [
            ("Sạc Nhanh 65W", "299.000đ", "599K", "-50%"),
            ("Tai Nghe Pro", "489.000đ", "890K", "-45%"),
            ("Quạt Tản Nhiệt", "199.000đ", "350K", "-43%"),
            ("Ốp MagSafe", "89.000đ", "199K", "-55%")
        ]
        for (i, fl) in flashItems.enumerated() {
            let fx = pad + flW / 2.0 + Double(i) * (flW + 8.0)
            pHome.frame(.productCard, x: fx, y: flY, w: flW, h: 184, radius: 12, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_home_flash")
            pHome.badge(fl.3, x: fx + flW / 2.0 - 30, y: flY - 72, w: 48, h: 20, style: .solidPill, tone: .amber, hScroll: "sh_home_flash")
            pHome.badge(fl.0, x: fx, y: flY + 26, w: flW - 10, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_home_flash")
            pHome.badge(fl.1, x: fx - 24, y: flY + 50, w: 82, h: 18, style: .plainText, tone: .accent, hScroll: "sh_home_flash")
            pHome.badge(fl.2, x: fx + 42, y: flY + 50, w: 48, h: 16, style: .strikePrice, tone: .muted, hScroll: "sh_home_flash")
            pHome.frame(.progressThin, x: fx, y: flY + 74, w: flW - 18, h: 10, motion: .progressRun, hScroll: "sh_home_flash")
        }

        // (D) GỢI Ý HÔM NAY (LƯỚI 2×2 SẢN PHẨM CHUẨN SHOPEE!)
        pHome.badge("GỢI Ý HÔM NAY", x: pad + 62, y: 686, w: 122, h: 20, style: .plainText, tone: .accent)
        let gap = 8.0
        let pw = (fullW - gap) / 2.0
        let gridItems: [(String, String, String, String)] = [
            ("Củ Sạc Anker 65W", "299.000đ", "MALL", "4.9"),
            ("Bàn Phím Cơ Mini", "549.000đ", "Yêu thích", "4.9"),
            ("Tai Nghe Chụp Tai", "390.000đ", "MALL", "4.8"),
            ("Giá Đỡ iPhone Nhôm", "119.000đ", "Yêu thích+", "5.0")
        ]
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 812.0 + Double(r) * 214.0
            let gi = gridItems[idx]
            pHome.frame(.productCard, x: px, y: py, w: pw, h: 204, radius: 12, tap: .navigatePage, targetPage: "sh_detail")
            pHome.badge(gi.2, x: px - pw / 2 + 40, y: py - 82, w: 68, h: 20, style: .solidPill, tone: idx % 2 == 0 ? .red : .accent)
            pHome.badge("Freeship", x: px + pw / 2 - 42, y: py - 82, w: 68, h: 18, style: .softPill, tone: .green)
            pHome.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pHome.badge(gi.1, x: px - pw / 2 + 48, y: py + 62, w: 86, h: 20, style: .plainText, tone: .accent)
            pHome.badge(gi.3, x: px + pw / 2 - 48, y: py + 84, w: 88, h: 18, style: .starRating, tone: .amber)
        }

        addShopeeDock(pHome, active: 0)

        // =====================================================================
        // 2. SHOPEE MALL (CHÍNH HÃNG 100% + THƯƠNG HIỆU VUỐT NGANG!)
        // =====================================================================
        let pMall = PageCraft(
            id: "sh_mall", name: "Shopee Mall",
            contentHeight: 840, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pMall.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pMall.badge("Shopee Mall", x: pad + 62, y: 22, w: 118, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMall.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pMall.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm thương hiệu chính hãng...")

        // 3 Cam Kết Mall
        pMall.frame(.singleRow, x: midX, y: 114, w: fullW, h: 38, radius: 10)
        pMall.badge("Chính hãng", x: pad + 56, y: 114, w: 96, h: 22, style: .iconPill, tone: .red, symbol: "checkmark.seal.fill")
        pMall.badge("Đổi trả 15 ngày", x: midX + 6, y: 114, w: 106, h: 20, style: .plainText, tone: .neutral)
        pMall.badge("Freeship", x: cw - pad - 42, y: 114, w: 72, h: 20, style: .softPill, tone: .green)

        // Thương Hiệu Chính Hãng Vuốt Ngang
        pMall.badge("Thương hiệu nổi bật", x: pad + 78, y: 158, w: 150, h: 20, style: .plainText, tone: .neutral)
        let brands = ["Apple Mall", "Anker VN", "Samsung", "Sony Store", "Nike Mall"]
        for (i, br) in brands.enumerated() {
            let bx = pad + 56.0 + Double(i) * 114.0
            pMall.frame(.bentoSquare, x: bx, y: 214, w: 104, h: 74, radius: 12, tap: .navigatePage, targetPage: "sh_detail", hScroll: "sh_mall_brands")
            pMall.icon("storefront.fill", x: bx, y: 202, size: 20, tone: .red, hScroll: "sh_mall_brands")
            pMall.badge(br, x: bx, y: 232, w: 96, h: 17, style: .plainText, tone: .neutral, hScroll: "sh_mall_brands")
        }

        // Lưới Sản Phẩm Mall
        pMall.badge("Siêu phẩm chính hãng", x: pad + 82, y: 278, w: 162, h: 20, style: .plainText, tone: .red)
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 402.0 + Double(r) * 212.0
            let gi = gridItems[idx]
            pMall.frame(.productCard, x: px, y: py, w: pw, h: 200, radius: 12, tap: .navigatePage, targetPage: "sh_detail")
            pMall.badge("MALL", x: px - pw / 2 + 34, y: py - 80, w: 54, h: 20, style: .solidPill, tone: .red)
            pMall.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pMall.badge(gi.1, x: px - pw / 2 + 48, y: py + 62, w: 86, h: 20, style: .plainText, tone: .accent)
            pMall.badge(gi.3, x: px + pw / 2 - 48, y: py + 82, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addShopeeDock(pMall, active: 1)

        // =====================================================================
        // 3. SHOPEE LIVE (PHÒNG LIVE BÁN HÀNG TƯƠNG TÁC!)
        // =====================================================================
        let pLive = PageCraft(id: "sh_live", name: "Shopee Live", builtHeight: ch, topBleed: false, bottomBleed: true)
        let liveStageH = max(720.0, ch + 180.0)
        pLive.frame(.tallContainer, x: midX, y: liveStageH / 2.0 - 40.0, w: cw, h: liveStageH, radius: 0, border: .none, surface: .sunken)

        pLive.frame(.singleRow, x: pad + 92, y: 34, w: 174, h: 38, radius: 19, pin: .top)
        pLive.badge("Anker Official", x: pad + 68, y: 34, w: 94, h: 18, style: .plainText, tone: .neutral, pin: .top)
        pLive.badge("Theo dõi", x: pad + 144, y: 34, w: 62, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green, pin: .top)
        pLive.badge("14.2K LIVE", x: cw - pad - 86, y: 34, w: 88, h: 24, style: .dotPill, tone: .red, motion: .pulse, pin: .top)
        pLive.icon("xmark.circle.fill", x: cw - pad - 20, y: 34, size: 24, tone: .muted, tap: .navigatePage, targetPage: "sh_home", pin: .top)

        // Thẻ Sản Phẩm Đang Ghim Trên Live
        pLive.frame(.richRow, x: midX, y: dockY - 178, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.badge("MALL", x: pad + 90, y: dockY - 196, w: 50, h: 18, style: .solidPill, tone: .red, pin: .bottom)
        pLive.badge("Củ Sạc Anker 65W", x: pad + 144, y: dockY - 176, w: 152, h: 18, style: .plainText, tone: .neutral, pin: .bottom)
        pLive.badge("299.000đ", x: pad + 106, y: dockY - 156, w: 80, h: 19, style: .plainText, tone: .accent, pin: .bottom)
        pLive.badge("Mua ngay", x: cw - pad - 48, y: dockY - 176, w: 78, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)

        pLive.badge("@linh: Săn được mã Freeship rùi!", x: pad + 120, y: dockY - 116, w: 230, h: 26, style: .softPill, tone: .onColor, pin: .bottom)

        pLive.frame(.inputField, x: pad + (fullW - 102) / 2, y: dockY - 64, w: fullW - 102, h: 40, radius: 20, pin: .bottom, placeholder: "Bình luận cùng Shop...")
        pLive.frame(.circleIcon, x: cw - pad - 68, y: dockY - 64, w: 40, h: 40, accent: true, border: .none, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.icon("bag.fill", x: cw - pad - 68, y: dockY - 64, size: 19, tone: .onColor, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pLive.icon("heart", x: cw - pad - 22, y: dockY - 64, size: 26, tone: .red, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .bottom)
        addShopeeDock(pLive, active: 2)

        // =====================================================================
        // 4. CHI TIẾT SẢN PHẨM (CUỘN DỌC + THANH MUA HÀNG GHIM ĐÁY!)
        // =====================================================================
        let pDet = PageCraft(
            id: "sh_detail", name: "Chi Tiết SP",
            contentHeight: 830, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pDet.frame(.media16x9, x: midX, y: 128, w: cw, h: 256, radius: 0, border: .none)
        pDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 62, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .openSheet, targetPage: "sh_sh_share", pin: .top)
        pDet.icon("arrowshape.turn.up.right.fill", x: cw - pad - 62, y: 34, size: 17, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_share", pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pDet.icon("cart.fill", x: cw - pad - 20, y: 34, size: 18, tone: .accent, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pDet.badge("3", x: cw - pad - 8, y: 20, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        // Thẻ Giá & Tên Sản Phẩm
        pDet.frame(.heroCard, x: midX, y: 332, w: fullW, h: 132, radius: 14)
        pDet.badge("299.000đ", x: pad + 62, y: 290, w: 108, h: 28, style: .plainText, tone: .accent)
        pDet.badge("599.000đ", x: pad + 150, y: 290, w: 74, h: 20, style: .strikePrice, tone: .muted)
        pDet.badge("-50%", x: pad + 216, y: 290, w: 50, h: 22, style: .solidPill, tone: .red)
        pDet.icon("heart", x: cw - pad - 24, y: 290, size: 22, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thêm vào Yêu thích ❤️")
        pDet.badge("MALL", x: pad + 38, y: 326, w: 54, h: 20, style: .solidPill, tone: .red)
        pDet.badge("Củ Sạc Nhanh Anker GaN 65W", x: pad + 178, y: 326, w: 212, h: 20, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 368, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Đã bán 12.4k · Chính hãng", x: cw - pad - 92, y: 368, w: 162, h: 18, style: .plainText, tone: .muted)

        // Voucher + Phân Loại + Vận Chuyển
        pDet.frame(.singleRow, x: midX, y: 432, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "sh_sh_voucher")
        pDet.icon("ticket.fill", x: pad + 22, y: 432, size: 18, tone: .amber)
        pDet.badge("Voucher của Shop", x: pad + 106, y: 432, w: 126, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Giảm 30K", x: cw - pad - 68, y: 432, w: 78, h: 22, style: .softPill, tone: .red)
        pDet.icon("chevron.right", x: cw - pad - 16, y: 432, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 490, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.badge("Chọn Phân loại (Đen · Trắng)", x: pad + 114, y: 490, w: 202, h: 19, style: .plainText, tone: .neutral, tap: .openSheet, targetPage: "sh_sh_variant")
        pDet.icon("chevron.right", x: cw - pad - 16, y: 490, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 548, w: fullW, h: 48, radius: 12)
        pDet.icon("box.truck.fill", x: pad + 22, y: 548, size: 18, tone: .green)
        pDet.badge("Freeship Xtra · Giao Nhanh 2h", x: pad + 144, y: 548, w: 198, h: 19, style: .plainText, tone: .green)

        // Thông Tin Shop
        pDet.frame(.singleRow, x: midX, y: 616, w: fullW, h: 66, radius: 14)
        pDet.frame(.avatarStory, x: pad + 32, y: 616, w: 44, h: 44)
        pDet.badge("Anker Official Store", x: pad + 132, y: 604, w: 146, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Shopee Mall · Online", x: pad + 128, y: 628, w: 138, h: 16, style: .plainText, tone: .green)
        pDet.badge("Theo dõi", x: cw - pad - 48, y: 616, w: 78, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã theo dõi", altTone: .green)

        // Đánh Giá
        pDet.frame(.singleRow, x: midX, y: 702, w: fullW, h: 78, radius: 14)
        pDet.badge("Đánh giá sản phẩm (3.2k)", x: pad + 98, y: 684, w: 176, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("4.9", x: pad + 64, y: 716, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Giao siêu nhanh, sạc rất mát!", x: cw - pad - 98, y: 716, w: 184, h: 17, style: .plainText, tone: .muted)

        // Thanh Mua Hàng Ghim Đáy Shopee (Chat · Thêm Giỏ · Mua Ngay)
        pDet.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pDet.icon("bubble.right.fill", x: pad + 24, y: ch - 30, size: 22, tone: .accent, tap: .showToast, toast: "Chat với Anker Official", pin: .bottom)
        pDet.badge("Thêm vào giỏ", x: midX - 18, y: ch - 30, w: 122, h: 38, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)
        pDet.badge("Mua ngay", x: cw - pad - 60, y: ch - 30, w: 108, h: 38, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "sh_sh_variant", pin: .bottom)

        // =====================================================================
        // 5. GIỎ HÀNG SHOPEE (CHECKBOX + STEPPER + THANH THANH TOÁN GHIM ĐÁY!)
        // =====================================================================
        let pCart = PageCraft(
            id: "sh_cart", name: "Giỏ Hàng",
            contentHeight: 680, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addShopeeTopBar(pCart, title: "Giỏ hàng (3)")

        let cartItems = [
            ("Anker Official", "Củ Sạc Nhanh 65W", "Phân loại: Đen", "299.000đ", true),
            ("Keychron Mall", "Bàn Phím Cơ Mini", "Phân loại: Trắng", "549.000đ", true),
            ("Baseus VN", "Cáp Type-C 100W", "Phân loại: 2 mét", "89.000đ", false)
        ]
        for (i, ci) in cartItems.enumerated() {
            let cy = 114.0 + Double(i) * 116.0
            pCart.frame(.heroCard, x: midX, y: cy, w: fullW, h: 104, radius: 14)
            pCart.icon(ci.4 ? "checkmark.square.fill" : "square", x: pad + 20, y: cy, size: 20, tone: ci.4 ? .accent : .muted, tap: .toggleState, altSymbol: ci.4 ? "square" : "checkmark.square.fill", altTone: .accent)
            pCart.badge("MALL", x: pad + 68, y: cy - 30, w: 50, h: 18, style: .solidPill, tone: .red)
            pCart.badge(ci.0, x: pad + 150, y: cy - 30, w: 104, h: 18, style: .plainText, tone: .muted)
            pCart.badge(ci.1, x: pad + 124, y: cy - 4, w: 164, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "sh_detail")
            pCart.badge(ci.2, x: pad + 98, y: cy + 22, w: 112, h: 20, style: .softPill, tone: .muted, tap: .openSheet, targetPage: "sh_sh_variant")
            pCart.badge(ci.3, x: cw - pad - 48, y: cy - 12, w: 80, h: 20, style: .plainText, tone: .accent)
            pCart.frame(.stepperBox, x: cw - pad - 50, y: cy + 22, w: 84, h: 28)
        }

        pCart.frame(.voucherTicket, x: midX, y: 454, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "sh_sh_voucher")
        pCart.badge("Shopee Voucher · Freeship", x: pad + 174, y: 444, w: 180, h: 19, style: .plainText, tone: .neutral)
        pCart.badge("Chọn mã giảm -30K", x: pad + 154, y: 468, w: 142, h: 18, style: .softPill, tone: .amber)
        pCart.icon("chevron.right", x: cw - pad - 16, y: 454, size: 14, tone: .muted)

        // Thanh Chốt Giỏ Hàng Ghim Đáy
        pCart.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pCart.badge("Tổng: 848.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .accent, pin: .bottom)
        pCart.badge("Mua hàng (2)", x: cw - pad - 68, y: ch - 32, w: 122, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout", pin: .bottom)

        // =====================================================================
        // 6. THANH TOÁN & ĐẶT HÀNG
        // =====================================================================
        let pChk = PageCraft(
            id: "sh_checkout", name: "Thanh Toán",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addShopeeTopBar(pChk, title: "Thanh toán")

        pChk.frame(.singleRow, x: midX, y: 102, w: fullW, h: 70, radius: 14)
        pChk.icon("mappin.and.ellipse", x: pad + 22, y: 102, size: 20, tone: .red)
        pChk.badge("Huỳnh Nguyễn · 0988 ••• 686", x: pad + 148, y: 88, w: 206, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Cẩm Giàng, Hải Dương", x: pad + 124, y: 114, w: 158, h: 16, style: .plainText, tone: .muted)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 102, size: 14, tone: .muted)

        pChk.frame(.richRow, x: midX, y: 188, w: fullW, h: 78, radius: 14)
        pChk.badge("MALL", x: pad + 92, y: 168, w: 50, h: 18, style: .solidPill, tone: .red)
        pChk.badge("Củ Sạc Anker 65W × 2", x: pad + 146, y: 192, w: 164, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("598.000đ", x: cw - pad - 48, y: 192, w: 80, h: 20, style: .plainText, tone: .accent)

        pChk.frame(.singleRow, x: midX, y: 266, w: fullW, h: 52, radius: 14)
        pChk.icon("box.truck.fill", x: pad + 24, y: 266, size: 19, tone: .green)
        pChk.badge("Giao Hàng Nhanh", x: pad + 108, y: 266, w: 130, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Freeship 0đ", x: cw - pad - 54, y: 266, w: 88, h: 22, style: .softPill, tone: .green)

        pChk.frame(.singleRow, x: midX, y: 328, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "sh_sh_voucher")
        pChk.icon("ticket.fill", x: pad + 24, y: 328, size: 19, tone: .amber)
        pChk.badge("Shopee Voucher", x: pad + 104, y: 328, w: 122, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("-30.000đ", x: cw - pad - 56, y: 328, w: 74, h: 22, style: .softPill, tone: .red)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 328, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 392, w: fullW, h: 52, radius: 14)
        pChk.icon("wallet.pass.fill", x: pad + 24, y: 392, size: 19, tone: .accent)
        pChk.badge("Ví ShopeePay · 2.45M", x: pad + 124, y: 392, w: 162, h: 19, style: .plainText, tone: .neutral)
        pChk.icon("checkmark.circle.fill", x: cw - pad - 20, y: 392, size: 20, tone: .accent, altSymbol: "circle", altTone: .muted, radio: "sh_pay_m", isDefault: true)

        pChk.frame(.singleRow, x: midX, y: 454, w: fullW, h: 52, radius: 14)
        pChk.icon("banknote.fill", x: pad + 24, y: 454, size: 19, tone: .green)
        pChk.badge("Thanh toán khi nhận hàng (COD)", x: pad + 152, y: 454, w: 214, h: 18, style: .plainText, tone: .neutral)
        pChk.icon("circle", x: cw - pad - 20, y: 454, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .accent, radio: "sh_pay_m", isDefault: false)

        pChk.frame(.sunkenPanel, x: midX, y: 552, w: fullW, h: 112, radius: 14)
        pChk.badge("Tổng tiền hàng", x: pad + 64, y: 520, w: 112, h: 18, style: .plainText, tone: .muted)
        pChk.badge("598.000đ", x: cw - pad - 48, y: 520, w: 80, h: 18, style: .plainText, tone: .neutral)
        pChk.badge("Voucher giảm giá", x: pad + 68, y: 550, w: 120, h: 18, style: .plainText, tone: .muted)
        pChk.badge("-30.000đ", x: cw - pad - 46, y: 550, w: 76, h: 18, style: .plainText, tone: .green)
        pChk.badge("Tổng thanh toán", x: pad + 68, y: 584, w: 122, h: 20, style: .plainText, tone: .neutral)
        pChk.badge("568.000đ", x: cw - pad - 50, y: 584, w: 86, h: 22, style: .plainText, tone: .accent)

        // Thanh Đặt Hàng Ghim Đáy
        pChk.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pChk.badge("Tổng: 568.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .accent, pin: .bottom)
        pChk.badge("Đặt hàng", x: cw - pad - 66, y: ch - 32, w: 118, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "sh_order_done", altText: "Đang tạo đơn Shopee...", toast: "Đặt hàng thành công ✓", pin: .bottom)

        // =====================================================================
        // 7. ĐẶT HÀNG THÀNH CÔNG
        // =====================================================================
        let pDone = PageCraft(id: "sh_order_done", name: "Đặt Thành Công", builtHeight: ch, topBleed: true, bottomBleed: false)
        pDone.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pDone.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pDone.badge("Đặt hàng thành công!", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pDone.frame(.receiptCard, x: midX, y: 254, w: fullW, h: 288, radius: 16)
        pDone.badge("568.000đ", x: midX, y: 152, w: 156, h: 30, style: .plainText, tone: .accent)
        pDone.badge("Freeship 0đ", x: midX, y: 184, w: 94, h: 22, style: .softPill, tone: .green)
        pDone.badge("Mã đơn hàng", x: pad + 58, y: 262, w: 98, h: 18, style: .plainText, tone: .muted)
        pDone.badge("SP26122589", x: cw - pad - 60, y: 262, w: 104, h: 20, style: .plainText, tone: .neutral)
        pDone.badge("Thanh toán", x: pad + 54, y: 298, w: 88, h: 18, style: .plainText, tone: .muted)
        pDone.badge("Ví ShopeePay", x: cw - pad - 62, y: 298, w: 108, h: 20, style: .plainText, tone: .accent)
        pDone.badge("Dự kiến giao", x: pad + 58, y: 334, w: 96, h: 18, style: .plainText, tone: .muted)
        pDone.badge("27/12/2026", x: cw - pad - 56, y: 334, w: 94, h: 20, style: .plainText, tone: .green)

        let halfW = (fullW - 10) / 2.0
        pDone.badge("Xem Đơn mua", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sh_orders", pin: .bottom)
        pDone.badge("Mua tiếp", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_home", pin: .bottom)

        // =====================================================================
        // 8. THÔNG BÁO SHOPEE
        // =====================================================================
        let pNoti = PageCraft(id: "sh_noti", name: "Thông Báo", builtHeight: ch, topBleed: true, bottomBleed: true)
        pNoti.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNoti.badge("Thông báo", x: pad + 56, y: 27, w: 104, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNoti.badge("Thử TB đơn hàng", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "sh_orders", altText: "Shopee · Đơn #SP26122589 đang giao", altTone: .green, toast: "Shipper đang trên đường giao hàng đến bạn · Chạm theo dõi", pin: .bottom)
        pNoti.icon("cart.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)

        let shNotis = [
            ("Đơn #SP26122589 đang giao đến bạn", "10 phút trước · Vận chuyển", "sh_orders"),
            ("Flash Sale 12H mở deal giảm 50%", "1 giờ trước · Khuyến mãi", "sh_home"),
            ("Tặng bạn 2 mã Freeship Xtra 0đ", "Hôm nay · Kho Voucher", "sh_sh_voucher"),
            ("Shopee Mall Sale Đồ Công Nghệ", "Hôm qua · Mall", "sh_mall")
        ]
        for (i, n) in shNotis.enumerated() {
            let ny = 104.0 + Double(i) * 82.0
            let isSheet = n.2.hasPrefix("sh_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pNoti.frame(.richRow, x: midX, y: ny, w: fullW, h: 70, radius: 14, tap: act, targetPage: n.2)
            pNoti.icon("bell.fill", x: pad + 33, y: ny, size: 20, tone: i == 0 ? .green : .accent)
            pNoti.badge(n.0, x: pad + 172, y: ny - 10, w: 214, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: n.2)
            pNoti.badge(n.1, x: pad + 148, y: ny + 14, w: 168, h: 16, style: .plainText, tone: .muted)
        }
        addShopeeDock(pNoti, active: 3)

        // =====================================================================
        // 9. TÔI & ĐƠN MUA (CUỘN DỌC 800pt · HEADER CAM TRÀN VIỀN!)
        // =====================================================================
        let pOrd = PageCraft(
            id: "sh_orders", name: "Tôi · Đơn Mua",
            contentHeight: 800, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pOrd.frame(.headerBar, x: midX, y: 52, w: cw, h: 104, accent: true, radius: 18, border: .none, pin: .top)
        pOrd.frame(.avatarStory, x: pad + 34, y: 52, w: 54, h: 54, pin: .top)
        pOrd.badge("HUYNH NGUYEN", x: pad + 132, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pOrd.badge("Bạch Kim", x: pad + 106, y: 64, w: 74, h: 22, style: .solidPill, tone: .amber, pin: .top)
        pOrd.icon("cart.fill", x: cw - pad - 50, y: 40, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_cart", pin: .top)
        pOrd.icon("bubble.right.fill", x: cw - pad - 16, y: 40, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "sh_noti", pin: .top)

        // 4 Trạng Thái Đơn Mua
        pOrd.frame(.mediumBanner, x: midX, y: 164, w: fullW, h: 88, radius: 14)
        let stItems: [(String, String, StudioSemanticTone)] = [
            ("doc.text.fill", "Chờ xác nhận", .amber),
            ("shippingbox.fill", "Chờ lấy hàng", .cyan),
            ("box.truck.fill", "Đang giao", .green),
            ("star.fill", "Đánh giá", .amber)
        ]
        for (i, st) in stItems.enumerated() {
            let sx = pad + 5 + svcW * (Double(i) + 0.5)
            pOrd.icon(st.0, x: sx, y: 152, size: 22, tone: st.2)
            pOrd.badge(st.1, x: sx, y: 182, w: svcW - 2, h: 14, style: .plainText, tone: .neutral)
        }

        // Thẻ Theo Dõi Đơn Đang Giao
        pOrd.frame(.heroCard, x: midX, y: 294, w: fullW, h: 142, radius: 14)
        pOrd.badge("Đang giao · #SP26122589", x: pad + 102, y: 248, w: 184, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pOrd.badge("Freeship", x: cw - pad - 46, y: 248, w: 74, h: 22, style: .softPill, tone: .green)
        pOrd.frame(.progressThin, x: midX, y: 290, w: fullW - 28, h: 12, motion: .progressRun)
        pOrd.badge("Đã nhận hàng", x: pad + 68, y: 334, w: 112, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Cảm ơn bạn đã xác nhận nhận hàng ✓")
        pOrd.badge("Hủy đơn", x: cw - pad - 52, y: 334, w: 82, h: 30, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "sh_home", altText: "Hủy đơn hàng này?", toast: "Xác nhận gửi yêu cầu hủy đơn #SP26122589.")

        // Tiện Ích Của Tôi
        let shUtils: [(String, String, String, StudioSemanticTone, String)] = [
            ("wallet.pass.fill", "Ví ShopeePay", "2.450.000đ", .accent, "sh_checkout"),
            ("ticket.fill", "Kho Voucher", "12 mã mới", .amber, "sh_sh_voucher"),
            ("sparkles", "Shopee Xu", "18.500 Xu", .amber, "sh_home"),
            ("heart.fill", "Đã thích", "24 sản phẩm", .red, "sh_detail"),
            ("headphones", "Trung tâm Trợ giúp", "24/7", .green, "sh_noti")
        ]
        for (i, u) in shUtils.enumerated() {
            let uy = 414.0 + Double(i) * 62.0
            let isSheet = u.4.hasPrefix("sh_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pOrd.frame(.singleRow, x: midX, y: uy, w: fullW, h: 52, radius: 12, tap: act, targetPage: u.4)
            pOrd.icon(u.0, x: pad + 24, y: uy, size: 19, tone: u.3)
            pOrd.badge(u.1, x: pad + 112, y: uy, w: 136, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: u.4)
            pOrd.badge(u.2, x: cw - pad - 68, y: uy, w: 92, h: 18, style: .plainText, tone: .muted)
            pOrd.icon("chevron.right", x: cw - pad - 16, y: uy, size: 14, tone: .muted)
        }
        addShopeeDock(pOrd, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shVar = PageCraft(id: "sh_sh_variant", name: "Chọn Phân Loại", kind: .sheet, sheetHeight: 340)
        shVar.frame(.iconBoxLarge, x: pad + 34, y: 60, w: 56, h: 56, radius: 10)
        shVar.badge("299.000đ", x: pad + 114, y: 48, w: 94, h: 24, style: .plainText, tone: .accent)
        shVar.badge("Kho: 482 · Còn hàng", x: pad + 138, y: 74, w: 142, h: 18, style: .softPill, tone: .green)
        shVar.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shVar.badge("Màu sắc", x: pad + 42, y: 112, w: 74, h: 18, style: .plainText, tone: .muted)
        shVar.badge("Đen", x: pad + 44, y: 144, w: 68, h: 30, style: .solidPill, tone: .accent, altTone: .neutral, radio: "sh_var_col", isDefault: true, altStyle: .outlinePill)
        shVar.badge("Trắng", x: pad + 122, y: 144, w: 72, h: 30, style: .outlinePill, tone: .neutral, altTone: .accent, radio: "sh_var_col", isDefault: false, altStyle: .solidPill)
        shVar.badge("Xanh (Hết)", x: pad + 216, y: 144, w: 92, h: 30, style: .outlinePill, tone: .muted, tap: .triggerShakeError, toast: "Màu Xanh tạm hết hàng · Vui lòng chọn Đen hoặc Trắng")

        shVar.badge("Số lượng", x: pad + 46, y: 200, w: 80, h: 20, style: .plainText, tone: .neutral)
        shVar.frame(.stepperBox, x: cw - pad - 50, y: 200, w: 90, h: 32)

        shVar.badge("Thêm vào giỏ", x: pad + halfW / 2, y: 274, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "sh_cart", toast: "Đã thêm vào giỏ hàng ✓")
        shVar.badge("Mua ngay", x: cw - pad - halfW / 2, y: 274, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "sh_checkout")

        let shVou = PageCraft(id: "sh_sh_voucher", name: "Shopee Voucher", kind: .sheet, sheetHeight: 350)
        shVou.badge("Chọn Shopee Voucher", x: pad + 90, y: 34, w: 168, h: 22, style: .plainText, tone: .neutral)
        shVou.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let shVous: [(String, String, StudioSemanticTone, Bool)] = [
            ("Freeship Xtra · Giảm 30K ship", "Freeship", .green, true),
            ("Giảm 30K đơn từ 199K", "Voucher", .red, false),
            ("Hoàn 15% Shopee Xu", "Hoàn Xu", .amber, false)
        ]
        for (i, v) in shVous.enumerated() {
            let vy = 98.0 + Double(i) * 74.0
            shVou.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 64, radius: 12)
            shVou.badge(v.0, x: pad + 174, y: vy - 10, w: 176, h: 18, style: .plainText, tone: .neutral)
            shVou.badge(v.1, x: pad + 124, y: vy + 14, w: 76, h: 18, style: .softPill, tone: v.2)
            shVou.icon(v.3 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: vy, size: 20, tone: v.3 ? .accent : .muted, altSymbol: v.3 ? "circle" : "checkmark.circle.fill", altTone: v.3 ? .muted : .accent, radio: "sh_vou_pick", isDefault: v.3)
        }
        shVou.badge("Thử mã hết lượt", x: pad + halfW / 2, y: 298, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Mã giảm giá đã hết lượt", toast: "Mã Freeship 0đ khung giờ 12H đã hết lượt sử dụng. Vui lòng chọn mã khác!", syncText: "Chọn mã khác")
        shVou.badge("Đồng ý", x: cw - pad - halfW / 2, y: 298, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã áp dụng Shopee Voucher ✓")

        let shShare = PageCraft(id: "sh_sh_share", name: "Chia Sẻ SP", kind: .sheet, sheetHeight: 250)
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
            pChk.build(), pDone.build(), pNoti.build(), pOrd.build(),
            shVar.build(), shVou.build(), shShare.build()
        ]
    }

}
