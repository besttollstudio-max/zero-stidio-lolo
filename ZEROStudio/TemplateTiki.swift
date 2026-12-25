import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // F. TIKI XANH 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · GIAO NHANH 2H!)
    // =========================================================================
    static func buildTikiApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addTikiDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "tk_home"),
                ("square.grid.2x2.fill", "Danh mục", "tk_cat"),
                ("bolt.fill", "TikiNOW", "tk_now"),
                ("bubble.right.fill", "Trò chuyện", "tk_chat"),
                ("person.fill", "Tài khoản", "tk_account")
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

        func addTikiTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 190, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ TIKI (CUỘN DỌC 1196pt · GIAO NHANH 2H + GIÁ SỐC!)
        // =====================================================================
        let pHome = PageCraft(
            id: "tk_home", name: "Tiki · Trang Chủ",
            contentHeight: 1196, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 76) / 2, y: 27, w: fullW - 76, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm sách, điện tử, giao 2H...")
        pHome.icon("cart.fill", x: cw - pad - 50, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tk_cart", pin: .top)
        pHome.badge("2", x: cw - pad - 40, y: 17, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tk_chat", pin: .top)

        // Dải Xanh Liền Khối + Thanh Địa Chỉ Giao 2H
        pHome.frame(.headerBar, x: midX, y: 80, w: cw, h: 66, accent: true, radius: 18, border: .none)
        pHome.icon("mappin.and.ellipse", x: pad + 14, y: 66, size: 15, tone: .onColor, tap: .openSheet, targetPage: "tk_sh_address")
        pHome.badge("Giao đến: Q. Hoàn Kiếm, Hà Nội · Giao 2H", x: pad + 142, y: 66, w: 238, h: 18, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "tk_sh_address")

        // Banner Vuốt Ngang
        let banW = 304.0
        let banY = 136.0
        let tkBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("TikiNOW · Giao Siêu Tốc 2H", "Cam kết hoàn tiền 111% nếu hàng giả", "2H", .second, "tk_now"),
            ("Nhà Sách Tiki · Giảm Đến 40%", "Sách Bestseller + Bọc Bookcare miễn phí", "SÁCH", .accent, "tk_cat"),
            ("Astra Rewards · Tích Điểm Đổi Quà", "Freeship+ không giới hạn mỗi ngày", "ASA", .amber, "tk_sh_voucher")
        ]
        for (i, b) in tkBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 10.0)
            let isSheet = b.4.hasPrefix("tk_sh")
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 108, accent: i == 0, radius: 14, border: i == 0 ? .none : .thin, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "tk_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 40, y: banY - 26, w: 58, h: 20, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "tk_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: b.4, hScroll: "tk_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "tk_home_banners")
        }

        // Lưới 4×2 Tiện Ích Tiki (Phẳng Trong 1 Thẻ Trắng)
        pHome.frame(.tallContainer, x: midX, y: 294, w: fullW, h: 170, radius: 14, border: .thin, surface: .flat)
        let svcW = (fullW - 10) / 4.0
        let tkSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bolt.fill", "TikiNOW 2H", .green, "tk_now"),
                ("book.fill", "Nhà Sách", .accent, "tk_cat"),
                ("storefront.fill", "Tiki Trading", .accent, "tk_now"),
                ("sparkles", "Astra 320", .amber, "tk_account")
            ],
            [
                ("bag.fill", "TikiNGON", .green, "tk_now"),
                ("ticket.fill", "Mã Giảm", .red, "tk_sh_voucher"),
                ("iphone", "Điện Tử", .accent, "tk_cat"),
                ("gift.fill", "Freeship+", .cyan, "tk_sh_voucher")
            ]
        ]
        for r in 0..<2 {
            let ry = 254.0 + Double(r) * 74.0
            for c in 0..<4 {
                let it = tkSvcs[r][c]
                let tx = pad + 5 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("tk_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 40, h: 40, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 19, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 20, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Giá Sốc Hôm Nay + Đếm Ngược Live + Vuốt Ngang
        pHome.badge("GIÁ SỐC", x: pad + 44, y: 408, w: 78, h: 24, style: .solidPill, tone: .red)
        pHome.badge("01:12:40", x: pad + 132, y: 408, w: 84, h: 24, style: .countdown, tone: .red)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 408, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "tk_now")

        let flW = 148.0
        let flY = 522.0
        let flashItems: [(String, String, String, String)] = [
            ("Đắc Nhân Tâm", "68.000đ", "110K", "-38%"),
            ("Kindle Paperwhite", "3.490.000đ", "4.290K", "-19%"),
            ("Apple AirPods 4", "3.190.000đ", "3.690K", "-14%"),
            ("Nhà Giả Kim", "59.000đ", "89K", "-34%")
        ]
        for (i, fl) in flashItems.enumerated() {
            let fx = pad + flW / 2.0 + Double(i) * (flW + 8.0)
            pHome.frame(.productCard, x: fx, y: flY, w: flW, h: 184, radius: 12, tap: .navigatePage, targetPage: "tk_detail", hScroll: "tk_home_flash")
            pHome.badge("2H", x: fx - flW / 2.0 + 24, y: flY - 72, w: 36, h: 20, style: .solidPill, tone: .green, hScroll: "tk_home_flash")
            pHome.badge(fl.3, x: fx + flW / 2.0 - 28, y: flY - 72, w: 46, h: 20, style: .solidPill, tone: .red, hScroll: "tk_home_flash")
            pHome.badge(fl.0, x: fx, y: flY + 26, w: flW - 10, h: 18, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tk_detail", hScroll: "tk_home_flash")
            pHome.badge(fl.1, x: fx - 22, y: flY + 50, w: 86, h: 18, style: .plainText, tone: .accent, hScroll: "tk_home_flash")
            pHome.badge(fl.2, x: fx + 44, y: flY + 50, w: 48, h: 16, style: .strikePrice, tone: .muted, hScroll: "tk_home_flash")
            pHome.frame(.progressThin, x: fx, y: flY + 74, w: flW - 18, h: 10, motion: .progressRun, hScroll: "tk_home_flash")
        }

        // Top Deal · Chính Hãng 100% (Lưới 2×2)
        pHome.badge("TOP DEAL · SIÊU RẺ", x: pad + 78, y: 646, w: 154, h: 20, style: .plainText, tone: .accent)
        let gap = 8.0
        let pw = (fullW - gap) / 2.0
        let gridItems: [(String, String, String, String)] = [
            ("Combo 3 Sách Tư Duy", "189.000đ", "TikiNOW 2H", "5.0"),
            ("iPad Gen 10 Chính Hãng", "8.490.000đ", "Chính hãng", "4.9"),
            ("Bình Giữ Nhiệt Lock&Lock", "269.000đ", "TikiNOW 2H", "4.9"),
            ("Chuột Logitech MX 3S", "2.190.000đ", "Chính hãng", "5.0")
        ]
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 772.0 + Double(r) * 214.0
            let gi = gridItems[idx]
            pHome.frame(.productCard, x: px, y: py, w: pw, h: 204, radius: 12, tap: .navigatePage, targetPage: "tk_detail")
            pHome.badge(gi.2, x: px - pw / 2 + 48, y: py - 82, w: 84, h: 20, style: .solidPill, tone: idx % 2 == 0 ? .green : .accent)
            pHome.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tk_detail")
            pHome.badge(gi.1, x: px - pw / 2 + 52, y: py + 62, w: 94, h: 20, style: .plainText, tone: .accent)
            pHome.badge(gi.3, x: px + pw / 2 - 48, y: py + 84, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addTikiDock(pHome, active: 0)

        // =====================================================================
        // 2. DANH MỤC TIKI (LƯỚI 3×3 + NHÀ SÁCH TIKI)
        // =====================================================================
        let pCat = PageCraft(
            id: "tk_cat", name: "Danh Mục",
            contentHeight: 780, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pCat.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pCat.badge("Danh mục sản phẩm", x: pad + 88, y: 22, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pCat.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tk_cart", pin: .top)
        pCat.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm trong danh mục Tiki...")

        let catChips = ["Nhà Sách", "Điện Tử", "Gia Dụng", "TikiNGON", "Làm Đẹp", "Thể Thao"]
        for (i, cc) in catChips.enumerated() {
            let cx = pad + 48.0 + Double(i) * 96.0
            pCat.badge(cc, x: cx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tk_cat_chips", radio: "tk_cat_c", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let catGrid: [(String, String, StudioSemanticTone)] = [
            ("book.fill", "Nhà Sách Tiki", .accent),
            ("iphone", "Điện Thoại", .cyan),
            ("bolt.fill", "TikiNOW 2H", .green),
            ("bag.fill", "TikiNGON", .green),
            ("storefront.fill", "Tiki Trading", .accent),
            ("gift.fill", "Quà Tặng", .red)
        ]
        let cw3 = (fullW - 16) / 3.0
        for i in 0..<6 {
            let r = i / 3
            let c = i % 3
            let cx = pad + Double(c) * (cw3 + 8) + cw3 / 2
            let cy = 192.0 + Double(r) * 98.0
            pCat.frame(.bentoSquare, x: cx, y: cy, w: cw3, h: 86, radius: 14, tap: .navigatePage, targetPage: "tk_detail")
            pCat.icon(catGrid[i].0, x: cx, y: cy - 12, size: 22, tone: catGrid[i].2)
            pCat.badge(catGrid[i].1, x: cx, y: cy + 18, w: cw3 - 6, h: 17, style: .plainText, tone: .neutral)
        }

        pCat.badge("Sách Bestseller Tiki", x: pad + 78, y: 368, w: 152, h: 20, style: .plainText, tone: .neutral)
        let books = [
            ("Đắc Nhân Tâm (Bản Mới)", "68.000đ · Giao 2H", "5.0"),
            ("Nhà Giả Kim (Tái Bản)", "59.000đ · Giao 2H", "4.9"),
            ("Tư Duy Nhanh Và Chậm", "149.000đ · Chính hãng", "5.0")
        ]
        for (i, bk) in books.enumerated() {
            let by = 430.0 + Double(i) * 86.0
            pCat.frame(.richRow, x: midX, y: by, w: fullW, h: 74, radius: 14, tap: .navigatePage, targetPage: "tk_detail")
            pCat.icon("book.fill", x: pad + 34, y: by, size: 22, tone: .accent)
            pCat.badge(bk.0, x: pad + 150, y: by - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tk_detail")
            pCat.badge(bk.1, x: pad + 138, y: by + 12, w: 150, h: 16, style: .plainText, tone: .green)
            pCat.badge(bk.2, x: cw - pad - 52, y: by, w: 88, h: 20, style: .starRating, tone: .amber)
        }
        addTikiDock(pCat, active: 1)

        // =====================================================================
        // 3. TIKINOW GIAO NHANH 2H
        // =====================================================================
        let pNow = PageCraft(
            id: "tk_now", name: "TikiNOW 2H",
            contentHeight: 840, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pNow.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pNow.badge("TikiNOW · Giao Siêu Tốc 2H", x: pad + 114, y: 22, w: 224, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pNow.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tk_cart", pin: .top)
        pNow.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Tìm sản phẩm giao nhanh 2H...")

        pNow.frame(.singleRow, x: midX, y: 114, w: fullW, h: 42, radius: 12, tap: .openSheet, targetPage: "tk_sh_address")
        pNow.icon("bolt.fill", x: pad + 22, y: 114, size: 18, tone: .green)
        pNow.badge("Giao trước 16:00 hôm nay · Hoàn Kiếm", x: pad + 158, y: 114, w: 230, h: 18, style: .plainText, tone: .green)
        pNow.icon("chevron.right", x: cw - pad - 16, y: 114, size: 14, tone: .muted)

        pNow.badge("Giao nhanh 2H bán chạy", x: pad + 88, y: 162, w: 174, h: 20, style: .plainText, tone: .neutral)
        for idx in 0..<4 {
            let r = idx / 2
            let c = idx % 2
            let px = (c == 0) ? (pad + pw / 2) : (cw - pad - pw / 2)
            let py = 286.0 + Double(r) * 212.0
            let gi = gridItems[idx]
            pNow.frame(.productCard, x: px, y: py, w: pw, h: 200, radius: 12, tap: .navigatePage, targetPage: "tk_detail")
            pNow.badge("NOW 2H", x: px - pw / 2 + 38, y: py - 80, w: 62, h: 20, style: .solidPill, tone: .green)
            pNow.badge(gi.0, x: px, y: py + 34, w: pw - 12, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tk_detail")
            pNow.badge(gi.1, x: px - pw / 2 + 52, y: py + 62, w: 94, h: 20, style: .plainText, tone: .accent)
            pNow.badge(gi.3, x: px + pw / 2 - 48, y: py + 82, w: 88, h: 18, style: .starRating, tone: .amber)
        }
        addTikiDock(pNow, active: 2)

        // =====================================================================
        // 4. CHI TIẾT SẢN PHẨM TIKI
        // =====================================================================
        let pDet = PageCraft(
            id: "tk_detail", name: "Chi Tiết SP",
            contentHeight: 830, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pDet.frame(.media16x9, x: midX, y: 128, w: cw, h: 256, radius: 0, border: .none)
        pDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "tk_cart", pin: .top)
        pDet.icon("cart.fill", x: cw - pad - 20, y: 34, size: 18, tone: .accent, tap: .navigatePage, targetPage: "tk_cart", pin: .top)
        pDet.badge("2", x: cw - pad - 8, y: 20, w: 17, h: 17, style: .counterDot, tone: .red, pin: .top)

        pDet.frame(.heroCard, x: midX, y: 332, w: fullW, h: 132, radius: 14)
        pDet.badge("189.000đ", x: pad + 60, y: 290, w: 104, h: 28, style: .plainText, tone: .accent)
        pDet.badge("289.000đ", x: pad + 148, y: 290, w: 74, h: 20, style: .strikePrice, tone: .muted)
        pDet.badge("-35%", x: pad + 214, y: 290, w: 50, h: 22, style: .solidPill, tone: .red)
        pDet.icon("heart", x: cw - pad - 24, y: 290, size: 22, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
        pDet.badge("Chính hãng", x: pad + 56, y: 326, w: 94, h: 20, style: .iconPill, tone: .accent, symbol: "checkmark.seal.fill")
        pDet.badge("Combo 3 Cuốn Sách Tư Duy", x: pad + 196, y: 326, w: 184, h: 20, style: .plainText, tone: .neutral)
        pDet.badge("5.0", x: pad + 64, y: 368, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Tặng +15 Astra · Giao 2H", x: cw - pad - 88, y: 368, w: 158, h: 18, style: .plainText, tone: .green)

        pDet.frame(.singleRow, x: midX, y: 432, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "tk_sh_address")
        pDet.icon("bolt.fill", x: pad + 22, y: 432, size: 18, tone: .green)
        pDet.badge("TikiNOW 2H · Trước 16:00 hôm nay", x: pad + 150, y: 432, w: 214, h: 19, style: .plainText, tone: .green)
        pDet.icon("chevron.right", x: cw - pad - 16, y: 432, size: 14, tone: .muted)

        pDet.frame(.singleRow, x: midX, y: 490, w: fullW, h: 48, radius: 12, tap: .openSheet, targetPage: "tk_sh_voucher")
        pDet.icon("ticket.fill", x: pad + 22, y: 490, size: 18, tone: .amber)
        pDet.badge("Mã giảm giá · Freeship+", x: pad + 124, y: 490, w: 162, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("Giảm 20K", x: cw - pad - 62, y: 490, w: 74, h: 22, style: .softPill, tone: .accent)

        pDet.frame(.singleRow, x: midX, y: 552, w: fullW, h: 66, radius: 14)
        pDet.frame(.avatarStory, x: pad + 32, y: 552, w: 44, h: 44)
        pDet.badge("Tiki Trading Official", x: pad + 132, y: 540, w: 146, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("100% Chính hãng · 5.0 ★", x: pad + 138, y: 564, w: 158, h: 16, style: .plainText, tone: .accent)
        pDet.badge("Xem Shop", x: cw - pad - 48, y: 552, w: 78, h: 28, style: .outlinePill, tone: .accent)

        pDet.frame(.singleRow, x: midX, y: 640, w: fullW, h: 78, radius: 14)
        pDet.badge("Khách hàng đánh giá (4.1k)", x: pad + 102, y: 622, w: 182, h: 19, style: .plainText, tone: .neutral)
        pDet.badge("5.0", x: pad + 64, y: 654, w: 104, h: 22, style: .starRating, tone: .amber)
        pDet.badge("Giao 2H có ngay, sách rất đẹp!", x: cw - pad - 98, y: 654, w: 186, h: 17, style: .plainText, tone: .muted)

        pDet.frame(.tabBarFlush, x: midX, y: ch - 30, w: cw, h: 60, radius: 0, border: .none, pin: .bottom)
        pDet.icon("bubble.right.fill", x: pad + 24, y: ch - 30, size: 22, tone: .accent, tap: .navigatePage, targetPage: "tk_chat", pin: .bottom)
        pDet.badge("Thêm vào giỏ", x: midX - 18, y: ch - 30, w: 122, h: 38, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "tk_sh_variant", pin: .bottom)
        pDet.badge("Mua ngay", x: cw - pad - 60, y: ch - 30, w: 108, h: 38, style: .solidPill, tone: .red, tap: .openSheet, targetPage: "tk_sh_variant", pin: .bottom)

        // =====================================================================
        // 5. GIỎ HÀNG TIKI
        // =====================================================================
        let pCart = PageCraft(
            id: "tk_cart", name: "Giỏ Hàng",
            contentHeight: 680, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addTikiTopBar(pCart, title: "Giỏ hàng (2)")

        let cartItems = [
            ("Tiki Trading", "Combo 3 Sách Tư Duy", "Giao nhanh 2H", "189.000đ", true),
            ("Tiki Trading", "Bình Lock&Lock 500ml", "Màu Đen Nhám", "269.000đ", true)
        ]
        for (i, ci) in cartItems.enumerated() {
            let cy = 114.0 + Double(i) * 116.0
            pCart.frame(.heroCard, x: midX, y: cy, w: fullW, h: 104, radius: 14)
            pCart.icon(ci.4 ? "checkmark.square.fill" : "square", x: pad + 20, y: cy, size: 20, tone: ci.4 ? .accent : .muted, tap: .toggleState, altSymbol: ci.4 ? "square" : "checkmark.square.fill", altTone: .accent)
            pCart.badge("NOW 2H", x: pad + 72, y: cy - 30, w: 58, h: 18, style: .solidPill, tone: .green)
            pCart.badge(ci.0, x: pad + 150, y: cy - 30, w: 94, h: 18, style: .plainText, tone: .muted)
            pCart.badge(ci.1, x: pad + 128, y: cy - 4, w: 168, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tk_detail")
            pCart.badge(ci.2, x: pad + 98, y: cy + 22, w: 112, h: 20, style: .softPill, tone: .green)
            pCart.badge(ci.3, x: cw - pad - 48, y: cy - 12, w: 80, h: 20, style: .plainText, tone: .accent)
            pCart.frame(.stepperBox, x: cw - pad - 50, y: cy + 22, w: 84, h: 28)
        }

        pCart.frame(.voucherTicket, x: midX, y: 344, w: fullW, h: 74, radius: 14, tap: .openSheet, targetPage: "tk_sh_voucher")
        pCart.badge("Tiki Khuyến Mãi · Freeship+", x: pad + 176, y: 334, w: 184, h: 19, style: .plainText, tone: .neutral)
        pCart.badge("Giảm 20K + 0đ ship 2H", x: pad + 162, y: 358, w: 156, h: 18, style: .softPill, tone: .green)
        pCart.icon("chevron.right", x: cw - pad - 16, y: 344, size: 14, tone: .muted)

        pCart.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pCart.badge("Tổng: 438.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .red, pin: .bottom)
        pCart.badge("Mua hàng (2)", x: cw - pad - 68, y: ch - 32, w: 122, h: 42, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "tk_checkout", pin: .bottom)

        // =====================================================================
        // 6. THANH TOÁN TIKI
        // =====================================================================
        let pChk = PageCraft(
            id: "tk_checkout", name: "Thanh Toán",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        addTikiTopBar(pChk, title: "Xác nhận đơn hàng")

        pChk.frame(.singleRow, x: midX, y: 102, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "tk_sh_address")
        pChk.icon("mappin.and.ellipse", x: pad + 22, y: 102, size: 20, tone: .red)
        pChk.badge("Huỳnh Nguyễn · 0988 ••• 686", x: pad + 148, y: 88, w: 206, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("Q. Hoàn Kiếm, Hà Nội", x: pad + 122, y: 114, w: 154, h: 16, style: .plainText, tone: .muted)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 102, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 178, w: fullW, h: 52, radius: 14)
        pChk.icon("bolt.fill", x: pad + 24, y: 178, size: 19, tone: .green)
        pChk.badge("TikiNOW Giao Siêu Tốc 2H", x: pad + 132, y: 178, w: 178, h: 19, style: .plainText, tone: .green)
        pChk.frame(.switchToggle, x: cw - pad - 36, y: 178, w: 48, h: 26, accent: false, toggled: true, tap: .toggleState)

        pChk.frame(.singleRow, x: midX, y: 242, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "tk_sh_voucher")
        pChk.icon("ticket.fill", x: pad + 24, y: 242, size: 19, tone: .amber)
        pChk.badge("Tiki Khuyến Mãi", x: pad + 104, y: 242, w: 122, h: 19, style: .plainText, tone: .neutral)
        pChk.badge("-20.000đ", x: cw - pad - 56, y: 242, w: 74, h: 22, style: .softPill, tone: .accent)
        pChk.icon("chevron.right", x: cw - pad - 16, y: 242, size: 14, tone: .muted)

        pChk.frame(.singleRow, x: midX, y: 306, w: fullW, h: 52, radius: 14)
        pChk.icon("wallet.pass.fill", x: pad + 24, y: 306, size: 19, tone: .accent)
        pChk.badge("TikiPay · Freeship+", x: pad + 114, y: 306, w: 142, h: 19, style: .plainText, tone: .neutral)
        pChk.icon("checkmark.circle.fill", x: cw - pad - 20, y: 306, size: 20, tone: .accent, altSymbol: "circle", altTone: .muted, radio: "tk_pay_m", isDefault: true)

        pChk.frame(.singleRow, x: midX, y: 368, w: fullW, h: 52, radius: 14)
        pChk.icon("banknote.fill", x: pad + 24, y: 368, size: 19, tone: .green)
        pChk.badge("Thanh toán tiền mặt (COD)", x: pad + 136, y: 368, w: 186, h: 19, style: .plainText, tone: .neutral)
        pChk.icon("circle", x: cw - pad - 20, y: 368, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .accent, radio: "tk_pay_m", isDefault: false)

        pChk.frame(.sunkenPanel, x: midX, y: 468, w: fullW, h: 112, radius: 14)
        pChk.badge("Tạm tính", x: pad + 48, y: 436, w: 78, h: 18, style: .plainText, tone: .muted)
        pChk.badge("458.000đ", x: cw - pad - 48, y: 436, w: 80, h: 18, style: .plainText, tone: .neutral)
        pChk.badge("Giảm giá Tiki", x: pad + 58, y: 466, w: 100, h: 18, style: .plainText, tone: .muted)
        pChk.badge("-20.000đ", x: cw - pad - 46, y: 466, w: 76, h: 18, style: .plainText, tone: .green)
        pChk.badge("Tổng tiền", x: pad + 50, y: 500, w: 82, h: 20, style: .plainText, tone: .neutral)
        pChk.badge("438.000đ", x: cw - pad - 50, y: 500, w: 86, h: 22, style: .plainText, tone: .red)

        pChk.frame(.tabBarFlush, x: midX, y: ch - 32, w: cw, h: 64, radius: 0, border: .none, pin: .bottom)
        pChk.badge("Tổng: 438.000đ", x: pad + 82, y: ch - 32, w: 144, h: 22, style: .plainText, tone: .red, pin: .bottom)
        pChk.badge("Đặt hàng", x: cw - pad - 66, y: ch - 32, w: 118, h: 42, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "tk_done", altText: "Đang xác nhận kho TikiNOW 2H...", toast: "Đặt đơn TikiNOW 2H thành công ✓", pin: .bottom)

        // =====================================================================
        // 7. ĐẶT HÀNG THÀNH CÔNG
        // =====================================================================
        let pDone = PageCraft(id: "tk_done", name: "Đặt Thành Công", builtHeight: ch, topBleed: true, bottomBleed: false)
        pDone.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pDone.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .onColor, pin: .top)
        pDone.badge("Đặt hàng thành công!", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)

        pDone.frame(.receiptCard, x: midX, y: 254, w: fullW, h: 288, radius: 16)
        pDone.badge("438.000đ", x: midX, y: 152, w: 156, h: 30, style: .plainText, tone: .accent)
        pDone.badge("TikiNOW Giao 2H", x: midX, y: 184, w: 118, h: 22, style: .softPill, tone: .green)
        pDone.badge("Mã đơn hàng", x: pad + 58, y: 262, w: 98, h: 18, style: .plainText, tone: .muted)
        pDone.badge("TK26122577", x: cw - pad - 60, y: 262, w: 104, h: 20, style: .plainText, tone: .neutral)
        pDone.badge("Dự kiến nhận", x: pad + 58, y: 298, w: 96, h: 18, style: .plainText, tone: .muted)
        pDone.badge("Trước 16:00 hôm nay", x: cw - pad - 76, y: 298, w: 138, h: 20, style: .plainText, tone: .green)
        pDone.badge("Thưởng Astra", x: pad + 58, y: 334, w: 96, h: 18, style: .plainText, tone: .muted)
        pDone.badge("+15 ASA", x: cw - pad - 44, y: 334, w: 72, h: 20, style: .plainText, tone: .amber)

        let halfW = (fullW - 10) / 2.0
        pDone.badge("Theo dõi đơn", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "tk_account", pin: .bottom)
        pDone.badge("Về Trang chủ", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "tk_home", pin: .bottom)

        // =====================================================================
        // 8. TRÒ CHUYỆN & THÔNG BÁO
        // =====================================================================
        let pChat = PageCraft(id: "tk_chat", name: "Trò Chuyện", builtHeight: ch, topBleed: true, bottomBleed: true)
        pChat.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChat.badge("Trò chuyện & Thông báo", x: pad + 104, y: 27, w: 204, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pChat.badge("Thử TB TikiNOW 2H", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "tk_account", altText: "TikiNOW 2H · Đang giao trước 16:00", altTone: .green, toast: "Đơn #TK26122577 đã rời kho Hoàn Kiếm · Chạm xem", pin: .bottom)

        let tkChats = [
            ("Trợ lý Tiki 24/7", "Đơn #TK26122577 đang đóng gói giao 2H", "tk_account"),
            ("Tiki Trading Official", "Cảm ơn bạn đã mua Combo Sách Tư Duy!", "tk_detail"),
            ("Astra Rewards", "Bạn vừa nhận +15 ASA thưởng đơn mới", "tk_account"),
            ("Ưu đãi Freeship+", "Tặng bạn 3 mã Freeship 2H cuối tuần", "tk_sh_voucher")
        ]
        for (i, c) in tkChats.enumerated() {
            let cy = 104.0 + Double(i) * 82.0
            let isSheet = c.2.hasPrefix("tk_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pChat.frame(.richRow, x: midX, y: cy, w: fullW, h: 70, radius: 14, tap: act, targetPage: c.2)
            pChat.icon("bubble.right.fill", x: pad + 33, y: cy, size: 20, tone: i == 0 ? .green : .accent)
            pChat.badge(c.0, x: pad + 150, y: cy - 10, w: 170, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: c.2)
            pChat.badge(c.1, x: pad + 172, y: cy + 14, w: 214, h: 16, style: .plainText, tone: .muted)
        }
        addTikiDock(pChat, active: 3)

        // =====================================================================
        // 9. TÀI KHOẢN TIKI & ASTRA
        // =====================================================================
        let pAcc = PageCraft(
            id: "tk_account", name: "Tài Khoản",
            contentHeight: 800, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 52, w: cw, h: 104, accent: true, radius: 18, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 52, w: 54, h: 54, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 132, y: 36, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("TikiNOW VIP · 320 ASA", x: pad + 152, y: 64, w: 170, h: 22, style: .solidPill, tone: .amber, pin: .top)

        pAcc.frame(.mediumBanner, x: midX, y: 164, w: fullW, h: 88, radius: 14)
        let stItems: [(String, String, StudioSemanticTone)] = [
            ("doc.text.fill", "Chờ XN", .amber),
            ("shippingbox.fill", "Đóng gói", .cyan),
            ("box.truck.fill", "Đang giao", .green),
            ("star.fill", "Đánh giá", .amber)
        ]
        for (i, st) in stItems.enumerated() {
            let sx = pad + 5 + svcW * (Double(i) + 0.5)
            pAcc.icon(st.0, x: sx, y: 152, size: 22, tone: st.2)
            pAcc.badge(st.1, x: sx, y: 182, w: svcW - 2, h: 14, style: .plainText, tone: .neutral)
        }

        pAcc.frame(.heroCard, x: midX, y: 294, w: fullW, h: 142, radius: 14)
        pAcc.badge("TikiNOW 2H · #TK26122577", x: pad + 106, y: 248, w: 192, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pAcc.badge("Freeship+", x: cw - pad - 48, y: 248, w: 78, h: 22, style: .softPill, tone: .green)
        pAcc.frame(.progressThin, x: midX, y: 290, w: fullW - 28, h: 12, motion: .progressRun)
        pAcc.badge("Đã nhận hàng", x: pad + 68, y: 334, w: 112, h: 30, style: .solidPill, tone: .accent, tap: .showToast, toast: "Xác nhận nhận hàng thành công ✓")
        pAcc.badge("Hủy đơn", x: cw - pad - 52, y: 334, w: 82, h: 30, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "tk_home", altText: "Hủy đơn hàng Tiki?", toast: "Xác nhận gửi yêu cầu hủy đơn #TK26122577.")

        let tkUtils: [(String, String, String, StudioSemanticTone, String)] = [
            ("sparkles", "Astra Rewards", "320 ASA", .amber, "tk_home"),
            ("crown.fill", "Gói TikiNOW VIP", "Đang hoạt động", .green, "tk_now"),
            ("ticket.fill", "Kho Mã Giảm Giá", "6 mã mới", .red, "tk_sh_voucher"),
            ("mappin.and.ellipse", "Sổ địa chỉ giao 2H", "Hà Nội", .accent, "tk_sh_address"),
            ("headphones", "Trung tâm Hỗ trợ", "24/7", .green, "tk_chat")
        ]
        for (i, u) in tkUtils.enumerated() {
            let uy = 414.0 + Double(i) * 62.0
            let isSheet = u.4.hasPrefix("tk_sh")
            let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
            pAcc.frame(.singleRow, x: midX, y: uy, w: fullW, h: 52, radius: 12, tap: act, targetPage: u.4)
            pAcc.icon(u.0, x: pad + 24, y: uy, size: 19, tone: u.3)
            pAcc.badge(u.1, x: pad + 118, y: uy, w: 150, h: 19, style: .plainText, tone: .neutral, tap: act, targetPage: u.4)
            pAcc.badge(u.2, x: cw - pad - 68, y: uy, w: 94, h: 18, style: .plainText, tone: .muted)
            pAcc.icon("chevron.right", x: cw - pad - 16, y: uy, size: 14, tone: .muted)
        }
        addTikiDock(pAcc, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shVar = PageCraft(id: "tk_sh_variant", name: "Chọn Phiên Bản", kind: .sheet, sheetHeight: 330)
        shVar.frame(.iconBoxLarge, x: pad + 34, y: 60, w: 56, h: 56, radius: 10)
        shVar.badge("189.000đ", x: pad + 114, y: 48, w: 94, h: 24, style: .plainText, tone: .accent)
        shVar.badge("TikiNOW 2H · Còn hàng", x: pad + 148, y: 74, w: 158, h: 18, style: .softPill, tone: .green)
        shVar.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shVar.badge("Phiên bản", x: pad + 46, y: 112, w: 80, h: 18, style: .plainText, tone: .muted)
        shVar.badge("Bìa Mềm", x: pad + 54, y: 144, w: 86, h: 30, style: .solidPill, tone: .accent, altTone: .neutral, radio: "tk_var_ed", isDefault: true, altStyle: .outlinePill)
        shVar.badge("Bìa Cứng + Bookcare", x: pad + 178, y: 144, w: 148, h: 30, style: .outlinePill, tone: .neutral, altTone: .accent, radio: "tk_var_ed", isDefault: false, altStyle: .solidPill)

        shVar.badge("Số lượng", x: pad + 46, y: 198, w: 80, h: 20, style: .plainText, tone: .neutral)
        shVar.frame(.stepperBox, x: cw - pad - 50, y: 198, w: 90, h: 32)

        shVar.badge("Thêm vào giỏ", x: pad + halfW / 2, y: 268, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "tk_cart", toast: "Đã thêm vào Giỏ Tiki ✓")
        shVar.badge("Mua ngay", x: cw - pad - halfW / 2, y: 268, w: halfW, h: 44, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "tk_checkout")

        let shVou = PageCraft(id: "tk_sh_voucher", name: "Tiki Voucher", kind: .sheet, sheetHeight: 350)
        shVou.badge("Chọn Mã Giảm Giá Tiki", x: pad + 96, y: 34, w: 178, h: 22, style: .plainText, tone: .neutral)
        shVou.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        let tkVous: [(String, String, StudioSemanticTone, Bool)] = [
            ("Freeship+ · Giảm 25K giao 2H", "TikiNOW", .green, true),
            ("Giảm 20K đơn Sách từ 150K", "Nhà Sách", .accent, false),
            ("Hoàn 15 ASA qua TikiPay", "Astra", .amber, false)
        ]
        for (i, v) in tkVous.enumerated() {
            let vy = 98.0 + Double(i) * 74.0
            shVou.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 64, radius: 12)
            shVou.badge(v.0, x: pad + 174, y: vy - 10, w: 176, h: 18, style: .plainText, tone: .neutral)
            shVou.badge(v.1, x: pad + 124, y: vy + 14, w: 76, h: 18, style: .softPill, tone: v.2)
            shVou.icon(v.3 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: vy, size: 20, tone: v.3 ? .accent : .muted, altSymbol: v.3 ? "circle" : "checkmark.circle.fill", altTone: v.3 ? .muted : .accent, radio: "tk_vou_pick", isDefault: v.3)
        }
        shVou.badge("Mã hết hạn", x: pad + halfW / 2, y: 298, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Mã Freeship+ không khả dụng", toast: "Địa chỉ giao hàng chưa hỗ trợ mã này hoặc mã đã hết hạn.", syncText: "Đổi địa chỉ")
        shVou.badge("Áp dụng", x: cw - pad - halfW / 2, y: 298, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã áp dụng mã giảm giá Tiki ✓")

        let shAddr = PageCraft(id: "tk_sh_address", name: "Địa Chỉ Giao 2H", kind: .sheet, sheetHeight: 280)
        shAddr.badge("Chọn khu vực giao hàng", x: pad + 96, y: 34, w: 178, h: 22, style: .plainText, tone: .neutral)
        shAddr.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shAddr.frame(.singleRow, x: midX, y: 96, w: fullW, h: 52, radius: 12, tap: .goBack, toast: "Đã chọn Q. Hoàn Kiếm (Hỗ trợ 2H)")
        shAddr.icon("mappin.and.ellipse", x: pad + 24, y: 96, size: 19, tone: .green)
        shAddr.badge("Q. Hoàn Kiếm, Hà Nội · Giao 2H", x: pad + 146, y: 96, w: 206, h: 19, style: .plainText, tone: .neutral)
        shAddr.icon("checkmark.circle.fill", x: cw - pad - 20, y: 96, size: 20, tone: .green, altSymbol: "circle", altTone: .muted, radio: "tk_addr_pick", isDefault: true)

        shAddr.frame(.singleRow, id: "tk_addr_far", x: midX, y: 160, w: fullW, h: 52, radius: 12, tap: .triggerShakeError, targetPiece: "tk_addr_far", toast: "Khu vực này chưa hỗ trợ giao nhanh TikiNOW 2H!")
        shAddr.icon("mappin.and.ellipse", x: pad + 24, y: 160, size: 19, tone: .muted)
        shAddr.badge("Cẩm Giàng, Hải Dương", x: pad + 124, y: 160, w: 162, h: 19, style: .plainText, tone: .neutral)
        shAddr.icon("circle", x: cw - pad - 20, y: 160, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .green, radio: "tk_addr_pick", isDefault: false)

        shAddr.badge("Xác nhận địa chỉ", x: midX, y: 228, w: fullW - 8, h: 42, style: .solidPill, tone: .accent, tap: .goBack)

        return [
            pHome.build(), pCat.build(), pNow.build(), pDet.build(), pCart.build(),
            pChk.build(), pDone.build(), pChat.build(), pAcc.build(),
            shVar.build(), shVou.build(), shAddr.build()
        ]
    }
}
