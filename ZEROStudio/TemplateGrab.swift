import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // C. GRAB XANH 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT (0 KẼ HỞ · CUỘN DỌC + VUỐT NGANG!)
    // =========================================================================
    static func buildGrabApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addGrabDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "gr_home"),
                ("list.bullet.rectangle.fill", "Hoạt động", "gr_activity"),
                ("wallet.pass.fill", "Thanh toán", "gr_pay"),
                ("person.fill", "Tài khoản", "gr_account")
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
                    it.1, x: ix, y: dockY + 13, w: step - 4, h: 14,
                    style: .plainText,
                    tone: active == idx ? .accent : .muted,
                    tap: active == idx ? .none : .navigatePage,
                    targetPage: it.2,
                    pin: .bottom
                )
            }
        }

        func addGrabTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ GRAB (CUỘN DỌC 1090pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pHome = PageCraft(
            id: "gr_home", name: "Grab · Trang Chủ",
            contentHeight: 1096, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        // (A) Header Xanh Grab Ghim Cứng Trên Cùng
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 44) / 2, y: 27, w: fullW - 44, h: 36, border: .none, surface: .shadow, tap: .navigatePage, targetPage: "gr_route", pin: .top, placeholder: "Bạn muốn đi đâu hôm nay?")
        pHome.icon("qrcode.viewfinder", x: cw - pad - 16, y: 27, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "gr_pay", pin: .top)

        // (B) Vùng Xanh Nối Liền Khối Xuống Thân (0 Kẽ Hở Khi Kéo Xuống!)
        pHome.frame(.headerBar, x: midX, y: 74, w: cw, h: 52, accent: true, radius: 20, border: .none)

        // Lưới 4×2 Dịch Vụ Grab Phẳng Trong Mảng Trắng Sạch
        pHome.frame(.tallContainer, x: midX, y: 170, w: fullW, h: 174, radius: 16, border: .thin, surface: .shadow)
        let svcW = (fullW - 12) / 4.0
        let grabSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("car.fill", "Ô tô", .green, "gr_route"),
                ("bicycle", "Xe máy", .green, "gr_route"),
                ("fork.knife", "Đồ ăn", .amber, "gr_food"),
                ("shippingbox.fill", "Giao hàng", .green, "gr_express")
            ],
            [
                ("bag.fill", "Đi chợ", .green, "gr_food"),
                ("wallet.pass.fill", "Thanh toán", .accent, "gr_pay"),
                ("tag.fill", "Ưu đãi", .red, "gr_sh_pay"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "gr_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 128.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = grabSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("gr_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Hai Thẻ Ví Grab & Điểm Thưởng
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.frame(.singleRow, x: pad + halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "gr_pay")
        pHome.icon("wallet.pass.fill", x: pad + 22, y: 294, size: 20, tone: .accent)
        pHome.badge("Ví Grab", x: pad + 78, y: 282, w: 72, h: 16, style: .plainText, tone: .muted)
        pHome.badge("1.250.000đ", x: pad + 90, y: 304, w: 98, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_pay")

        pHome.frame(.singleRow, x: cw - pad - halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "gr_account")
        pHome.icon("crown.fill", x: cw - pad - halfW + 22, y: 294, size: 20, tone: .amber)
        pHome.badge("Điểm thưởng", x: cw - pad - halfW + 90, y: 282, w: 92, h: 16, style: .plainText, tone: .muted)
        pHome.badge("2.450 điểm", x: cw - pad - halfW + 86, y: 304, w: 88, h: 20, style: .plainText, tone: .amber, tap: .navigatePage, targetPage: "gr_account")

        // (C) DẢI BANNER ƯU ĐÃI VUỐT NGANG (hScroll: "gr_home_banners")
        pHome.badge("Khám phá cùng Grab", x: pad + 78, y: 350, w: 154, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 420.0
        let grBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Giảm 25% GrabCar & Bike", "Áp dụng khung giờ cao điểm", "Ưu đãi", .accent, "gr_map"),
            ("GrabFood Freeship 0đ", "Đặt quán ngon gần bạn giao 15p", "Freeship", .green, "gr_food"),
            ("GrabExpress Siêu Tốc", "Giao nội thành chỉ từ 19.000đ", "Nhanh", .cyan, "gr_express")
        ]
        for (i, b) in grBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 106, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "gr_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 48, y: banY - 26, w: 72, h: 22, style: .solidPill, tone: i == 0 ? .onColor : b.3, hScroll: "gr_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 22, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "gr_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 18, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "gr_home_banners")
        }

        // (D) DẢI QUÁN NGON GRABFOOD VUỐT NGANG (hScroll: "gr_home_food")
        pHome.badge("Quán ngon gần bạn", x: pad + 72, y: 500, w: 142, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Xem tất cả", x: cw - pad - 42, y: 500, w: 80, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "gr_food")

        let foodW = 168.0
        let foodY = 614.0
        let grFoods: [(String, String, String)] = [
            ("Phở Thìn 13 Lò Đúc", "4.9", "Freeship"),
            ("Highlands Coffee", "4.8", "Giảm 30K"),
            ("Bún Chả Hương Liên", "4.9", "Bán chạy")
        ]
        for (i, fd) in grFoods.enumerated() {
            let fx = pad + foodW / 2.0 + Double(i) * (foodW + 10.0)
            pHome.frame(.productCard, x: fx, y: foodY, w: foodW, h: 184, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_home_food")
            pHome.badge(fd.2, x: fx - foodW / 2.0 + 44, y: foodY - 72, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .green : .red, hScroll: "gr_home_food")
            pHome.badge(fd.0, x: fx, y: foodY + 38, w: foodW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_home_food")
            pHome.badge(fd.1, x: fx - 20, y: foodY + 66, w: 106, h: 20, style: .starRating, tone: .amber, hScroll: "gr_home_food")
        }

        // (E) ĐỊA ĐIỂM ĐÃ LƯU & ĐẶT XE NHANH
        pHome.badge("Đặt xe nhanh từ vị trí của bạn", x: pad + 112, y: 734, w: 222, h: 20, style: .plainText, tone: .neutral)

        pHome.frame(.singleRow, x: midX, y: 786, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
        pHome.icon("house.fill", x: pad + 24, y: 786, size: 20, tone: .accent)
        pHome.badge("Nhà riêng", x: pad + 92, y: 774, w: 86, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("128 Nguyễn Trãi, Thanh Xuân", x: pad + 148, y: 798, w: 196, h: 16, style: .plainText, tone: .muted)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 786, size: 14, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 854, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
        pHome.icon("building.2.fill", x: pad + 24, y: 854, size: 20, tone: .cyan)
        pHome.badge("Công ty", x: pad + 86, y: 842, w: 74, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("Keangnam Landmark 72", x: pad + 136, y: 866, w: 174, h: 16, style: .plainText, tone: .muted)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 854, size: 14, tone: .muted)

        // Bản Đồ Mini
        pHome.frame(.mapCanvas, x: midX, y: 974, w: fullW, h: 152, radius: 16, tap: .navigatePage, targetPage: "gr_map")
        pHome.badge("Đặt xe ngay", x: cw - pad - 60, y: 1024, w: 98, h: 30, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map")

        addGrabDock(pHome, active: 0)

        // =====================================================================
        // 2. CHỌN LỘ TRÌNH A → B (HARD-LOCKED)
        // =====================================================================
        let pRoute = PageCraft(id: "gr_route", name: "Chọn Điểm Đến", builtHeight: ch, topBleed: true, bottomBleed: false)
        addGrabTopBar(pRoute, title: "Chọn điểm đón & đến", rightIcon: "map.fill", rightPage: "gr_map")

        pRoute.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pRoute.badge("Vị trí hiện tại · Hoàn Kiếm", x: pad + 138, y: 100, w: 196, h: 20, style: .plainText, tone: .neutral)
        let grRouteInId = pRoute.frame(.inputField, id: "gr_route_input", x: pad + 168, y: 154, w: fullW - 96, h: 36, radius: 10, placeholder: "Nhập địa chỉ điểm đến...")
        pRoute.icon("arrow.up.arrow.down", x: cw - pad - 22, y: 128, size: 18, tone: .muted, tap: .showToast, toast: "Đã đảo điểm đón / đến")

        // Dải Địa Điểm Lưu Vuốt Ngang
        let savedChips = ["Nhà riêng", "Công ty", "Sân bay Nội Bài", "Hồ Gươm", "Vincom"]
        for (i, sc) in savedChips.enumerated() {
            let sx = pad + 56.0 + Double(i) * 116.0
            pRoute.badge(sc, x: sx, y: 214, w: 106, h: 28, style: i == 0 ? .softPill : .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "gr_map", hScroll: "gr_saved_chips")
        }
        pRoute.badge("Ngoài vùng", x: pad + 56.0 + 5.0 * 116.0, y: 214, w: 106, h: 28, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: grRouteInId, toast: "Địa chỉ nằm ngoài vùng phục vụ Grab!", hScroll: "gr_saved_chips")

        let recents = [
            ("Keangnam Landmark 72", "Phạm Hùng, Nam Từ Liêm"),
            ("Aeon Mall Long Biên", "27 Cổ Linh, Long Biên"),
            ("Ga Hà Nội", "120 Lê Duẩn, Hoàn Kiếm")
        ]
        for (i, r) in recents.enumerated() {
            let ry = 278.0 + Double(i) * 68.0
            pRoute.frame(.singleRow, x: midX, y: ry, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "gr_map")
            pRoute.icon("mappin.and.ellipse", x: pad + 24, y: ry, size: 19, tone: .red)
            pRoute.badge(r.0, x: pad + 132, y: ry - 10, w: 180, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_map")
            pRoute.badge(r.1, x: pad + 132, y: ry + 12, w: 180, h: 16, style: .plainText, tone: .muted)
            pRoute.icon("chevron.right", x: cw - pad - 16, y: ry, size: 14, tone: .muted)
        }

        pRoute.badge("Chọn trực tiếp trên bản đồ", x: midX, y: ch - 42, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "gr_map", pin: .bottom)

        // =====================================================================
        // 3. ĐẶT XE TRÊN BẢN ĐỒ (FULL-BLEED MAP + BOTTOM BOOKING PANEL!)
        // =====================================================================
        let pMap = PageCraft(id: "gr_map", name: "Đặt Xe Bản Đồ", builtHeight: ch, topBleed: false, bottomBleed: true)

        // Bản Đồ Tràn Kín Từ Đỉnh Tới Sau Bảng Chọn Xe (0 Kẽ Hở Mọi Cỡ iPhone!)
        let mapH = max(620.0, ch + 180.0)
        pMap.frame(.mapCanvas, x: midX, y: mapH / 2.0 - 40.0, w: cw, h: mapH, radius: 0, border: .none)
        pMap.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pMap.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pMap.badge("An toàn", x: cw - pad - 48, y: 34, w: 86, h: 28, style: .iconPill, tone: .cyan, symbol: "shield.fill", tap: .showToast, toast: "Trung tâm An toàn Grab", pin: .top)
        pMap.frame(.circleIcon, x: cw - pad - 20, y: ch - 404, w: 38, h: 38, border: .none, surface: .shadow, tap: .showToast, toast: "Định vị GPS chính xác", pin: .bottom)
        pMap.icon("scope", x: cw - pad - 20, y: ch - 404, size: 19, tone: .accent, tap: .showToast, toast: "Định vị GPS chính xác", pin: .bottom)

        // Bảng Chọn Xe Trắng Liền Khối Bên Dưới
        pMap.frame(.tallContainer, x: midX, y: ch - 190, w: cw, h: 380, radius: 22, border: .thin, surface: .flat, pin: .bottom)
        let grBookBtnId = "gr_map_book_btn"
        let vehicles: [(String, String, String, String, Bool)] = [
            ("car.fill", "GrabCar 4 chỗ", "4 phút · Tiêu chuẩn", "58.000đ", true),
            ("bicycle", "GrabBike", "2 phút · Tiết kiệm", "24.000đ", false),
            ("car.fill", "GrabCar 7 chỗ", "6 phút · Rộng rãi", "74.000đ", false)
        ]
        for (i, v) in vehicles.enumerated() {
            let vy = ch - 322.0 + Double(i) * 66.0
            pMap.frame(.singleRow, x: midX, y: vy, w: fullW, h: 56, accent: false, radius: 14, border: v.4 ? .bold : .thin, targetPiece: grBookBtnId, pin: .bottom, radio: "gr_veh_pick", isDefault: v.4, syncText: "Đặt \(v.1) · \(v.3)")
            pMap.icon(v.0, x: pad + 24, y: vy, size: 22, tone: .green, pin: .bottom)
            pMap.badge(v.1, x: pad + 114, y: vy - 10, w: 132, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
            pMap.badge(v.2, x: pad + 118, y: vy + 12, w: 140, h: 15, style: .plainText, tone: .muted, pin: .bottom)
            pMap.badge(v.3, x: cw - pad - 48, y: vy, w: 78, h: 22, style: .plainText, tone: v.4 ? .accent : .neutral, pin: .bottom)
        }

        // Thanh Ví + Khuyến Mãi + Nút Đặt Xe Sát Đáy
        pMap.badge("Ví Grab", x: pad + 52, y: ch - 118, w: 88, h: 28, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)
        pMap.badge("Cao điểm", x: midX, y: ch - 118, w: 82, h: 28, style: .softPill, tone: .red, tap: .showErrorAlert, altText: "Khu vực đang cao điểm", toast: "Tất cả tài xế quanh đây đang bận. Vui lòng thử chọn GrabBike hoặc thử lại sau 1 phút.", pin: .bottom, syncText: "Thử lại")
        pMap.badge("Ưu đãi -15K", x: cw - pad - 58, y: ch - 118, w: 102, h: 28, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)
        pMap.badge("Đặt GrabCar 4 chỗ · 58.000đ", id: grBookBtnId, x: midX, y: ch - 62, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "gr_sh_driver", altText: "Đang tìm tài xế Grab gần bạn...", pin: .bottom)

        // =====================================================================
        // 4. GRABFOOD ĐỒ ĂN (CUỘN DỌC 900pt · 2 DẢI VUỐT NGANG!)
        // =====================================================================
        let pFood = PageCraft(
            id: "gr_food", name: "GrabFood",
            contentHeight: 900, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pFood.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pFood.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pFood.badge("Giao đến: 128 Nguyễn Trãi", x: midX, y: 22, w: 204, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pFood.icon("cart.fill", x: cw - pad - 16, y: 22, size: 20, tone: .onColor, tap: .openSheet, targetPage: "gr_sh_pay", pin: .top)
        pFood.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .shadow, pin: .top, placeholder: "Bạn đang thèm món gì?")

        let foodCats = ["Tất cả", "Cơm · Phở", "Trà sữa", "Gà rán", "Ăn vặt", "Freeship"]
        for (i, fc) in foodCats.enumerated() {
            let fx = pad + 48.0 + Double(i) * 96.0
            pFood.badge(fc, x: fx, y: 116, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "gr_food_cats", radio: "gr_food_cat", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        // Quán Nổi Bật Vuốt Ngang
        pFood.badge("Quán đối tác Freeship", x: pad + 82, y: 158, w: 162, h: 20, style: .plainText, tone: .neutral)
        for (i, fd) in grFoods.enumerated() {
            let fx = pad + foodW / 2.0 + Double(i) * (foodW + 10.0)
            pFood.frame(.productCard, x: fx, y: 272, w: foodW, h: 184, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_food_deals")
            pFood.badge(fd.2, x: fx - foodW / 2.0 + 44, y: 200, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .green : .red, hScroll: "gr_food_deals")
            pFood.badge(fd.0, x: fx, y: 310, w: foodW - 14, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail", hScroll: "gr_food_deals")
            pFood.badge(fd.1, x: fx - 20, y: 338, w: 106, h: 20, style: .starRating, tone: .amber, hScroll: "gr_food_deals")
        }

        // Danh Sách Quán Dọc
        pFood.badge("Đề xuất quanh bạn", x: pad + 72, y: 394, w: 142, h: 20, style: .plainText, tone: .neutral)
        let foodRows = [
            ("Phở Thìn 13 Lò Đúc", "15 phút · 1.2 km · Freeship", "4.9"),
            ("Cơm Tấm Sài Gòn 88", "20 phút · 1.8 km · Giảm 25K", "4.8"),
            ("Trà Sữa Gong Cha", "12 phút · 0.9 km · Freeship", "4.9"),
            ("Lotteria Gà Rán", "22 phút · 2.1 km · Combo -35%", "4.7")
        ]
        for (i, fr) in foodRows.enumerated() {
            let ry = 456.0 + Double(i) * 92.0
            pFood.frame(.richRow, x: midX, y: ry, w: fullW, h: 78, radius: 14, tap: .navigatePage, targetPage: "gr_food_detail")
            pFood.icon("fork.knife", x: pad + 35, y: ry, size: 22, tone: .amber)
            pFood.badge(fr.0, x: pad + 150, y: ry - 16, w: 168, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "gr_food_detail")
            pFood.badge(fr.1, x: pad + 154, y: ry + 8, w: 176, h: 16, style: .plainText, tone: .muted)
            pFood.badge(fr.2, x: cw - pad - 56, y: ry - 14, w: 96, h: 20, style: .starRating, tone: .amber)
        }
        addGrabDock(pFood, active: 0)

        // =====================================================================
        // 5. CHI TIẾT QUÁN & CHỌN MÓN
        // =====================================================================
        let pFdDet = PageCraft(
            id: "gr_food_detail", name: "Chi Tiết Quán",
            contentHeight: 740, builtHeight: ch,
            topBleed: false, bottomBleed: true
        )
        pFdDet.frame(.media16x9, x: midX, y: 96, w: cw, h: 192, radius: 0, border: .none)
        pFdDet.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pFdDet.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pFdDet.frame(.circleIcon, x: cw - pad - 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .toggleState, pin: .top)
        pFdDet.icon("heart", x: cw - pad - 20, y: 34, size: 19, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, pin: .top)

        pFdDet.frame(.heroCard, x: midX, y: 226, w: fullW, h: 98, radius: 16, surface: .shadow)
        pFdDet.badge("Phở Thìn 13 Lò Đúc", x: pad + 102, y: 202, w: 178, h: 22, style: .plainText, tone: .neutral)
        pFdDet.badge("Freeship", x: cw - pad - 48, y: 202, w: 74, h: 22, style: .softPill, tone: .green)
        pFdDet.badge("4.9", x: pad + 68, y: 242, w: 108, h: 22, style: .starRating, tone: .amber)
        pFdDet.badge("Giao 15 phút · 1.2 km", x: cw - pad - 82, y: 242, w: 142, h: 18, style: .plainText, tone: .muted)

        pFdDet.badge("Thực đơn bán chạy", x: pad + 72, y: 302, w: 142, h: 20, style: .plainText, tone: .neutral)
        let menuItems = [
            ("Phở Tái Lăn Đặc Biệt", "65.000đ"),
            ("Quẩy Nóng Giòn (Đĩa)", "10.000đ"),
            ("Trà Đá Chanh Tươi", "5.000đ")
        ]
        for (i, mi) in menuItems.enumerated() {
            let my = 362.0 + Double(i) * 86.0
            pFdDet.frame(.richRow, x: midX, y: my, w: fullW, h: 74, radius: 14)
            pFdDet.icon("fork.knife", x: pad + 34, y: my, size: 20, tone: .amber)
            pFdDet.badge(mi.0, x: pad + 146, y: my - 12, w: 158, h: 19, style: .plainText, tone: .neutral)
            pFdDet.badge(mi.1, x: pad + 108, y: my + 14, w: 82, h: 20, style: .plainText, tone: .accent)
            pFdDet.frame(.stepperBox, x: cw - pad - 50, y: my, w: 84, h: 30)
        }

        // Thanh Giỏ Hàng Ghim Đáy
        pFdDet.frame(.tabBarFlush, x: midX, y: ch - 34, w: cw, h: 68, radius: 0, border: .none, pin: .bottom)
        pFdDet.badge("Giỏ hàng · 75.000đ", x: midX, y: ch - 34, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_pay", pin: .bottom)

        // =====================================================================
        // 6. GRABEXPRESS GIAO HÀNG
        // =====================================================================
        let pExp = PageCraft(id: "gr_express", name: "GrabExpress", builtHeight: ch, topBleed: true, bottomBleed: true)
        addGrabTopBar(pExp, title: "GrabExpress · Giao nhanh")

        pExp.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pExp.badge("Người gửi · 128 Nguyễn Trãi", x: pad + 142, y: 100, w: 202, h: 20, style: .plainText, tone: .neutral)
        pExp.badge("Người nhận · Duy Tân, Cầu Giấy", x: pad + 148, y: 156, w: 214, h: 20, style: .plainText, tone: .accent)

        let expTypes = ["Siêu tốc 30p", "Tiết kiệm 2h", "Tài liệu", "Đồ ăn", "Dễ vỡ"]
        for (i, et) in expTypes.enumerated() {
            let ex = pad + 56.0 + Double(i) * 114.0
            pExp.badge(et, x: ex, y: 216, w: 104, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "gr_exp_types", radio: "gr_exp_type", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        pExp.frame(.singleRow, x: midX, y: 278, w: fullW, h: 52, radius: 14)
        pExp.icon("banknote.fill", x: pad + 24, y: 278, size: 19, tone: .green)
        pExp.badge("Thu hộ tiền mặt (COD)", x: pad + 124, y: 278, w: 162, h: 20, style: .plainText, tone: .neutral)
        pExp.frame(.switchToggle, x: cw - pad - 36, y: 278, w: 48, h: 26, accent: true, toggled: false, tap: .toggleState)

        pExp.frame(.singleRow, x: midX, y: 344, w: fullW, h: 52, radius: 14, tap: .openSheet, targetPage: "gr_sh_pay")
        pExp.icon("wallet.pass.fill", x: pad + 24, y: 344, size: 19, tone: .accent)
        pExp.badge("Thanh toán: Ví Grab", x: pad + 118, y: 344, w: 150, h: 20, style: .plainText, tone: .neutral)
        pExp.badge("32.000đ", x: cw - pad - 44, y: 344, w: 72, h: 22, style: .softPill, tone: .green)

        pExp.badge("Giao hàng ngay · 32.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver", pin: .bottom)
        addGrabDock(pExp, active: 0)

        // =====================================================================
        // 7. HOẠT ĐỘNG & LỊCH SỬ CHUYẾN
        // =====================================================================
        let pAct = PageCraft(
            id: "gr_activity", name: "Hoạt Động",
            contentHeight: 740, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Hoạt động của tôi", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)

        let actFilters = ["Đang diễn ra", "Ô tô", "Xe máy", "Đồ ăn", "Giao hàng"]
        for (i, af) in actFilters.enumerated() {
            let ax = pad + 52.0 + Double(i) * 104.0
            pAct.badge(af, x: ax, y: 80, w: 96, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "gr_act_filters", radio: "gr_act_flt", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        // Chuyến Đang Diễn Ra
        pAct.badge("Tài xế đang đến · 2 phút", x: pad + 92, y: 122, w: 178, h: 24, style: .dotPill, tone: .green, motion: .pulse)
        pAct.frame(.routeTrackCard, x: midX, y: 196, w: fullW, h: 108, radius: 16, tap: .openSheet, targetPage: "gr_sh_driver")
        pAct.badge("128 Nguyễn Trãi", x: pad + 110, y: 170, w: 138, h: 19, style: .plainText, tone: .neutral)
        pAct.badge("Keangnam Landmark 72", x: pad + 128, y: 222, w: 172, h: 19, style: .plainText, tone: .accent)
        pAct.badge("Chi tiết", x: cw - pad - 44, y: 196, w: 68, h: 26, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "gr_sh_driver")

        // Lịch Sử Đã Đi
        pAct.badge("Lịch sử gần đây", x: pad + 64, y: 278, w: 126, h: 20, style: .plainText, tone: .neutral)
        let pastTrips: [(String, String, String, String, StudioSemanticTone)] = [
            ("car.fill", "GrabCar · Aeon Mall", "24/12 · Hoàn tất", "62.000đ", .green),
            ("fork.knife", "GrabFood · Phở Thìn", "23/12 · Hoàn tất", "75.000đ", .amber),
            ("bicycle", "GrabBike · Hồ Gươm", "21/12 · Hoàn tất", "22.000đ", .green),
            ("shippingbox.fill", "GrabExpress · Cầu Giấy", "19/12 · Đã hủy", "0đ", .red)
        ]
        for (i, tr) in pastTrips.enumerated() {
            let ty = 338.0 + Double(i) * 82.0
            pAct.frame(.richRow, x: midX, y: ty, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "gr_sh_driver")
            pAct.icon(tr.0, x: pad + 33, y: ty, size: 20, tone: tr.4)
            pAct.badge(tr.1, x: pad + 144, y: ty - 12, w: 160, h: 19, style: .plainText, tone: .neutral)
            pAct.badge(tr.2, x: pad + 132, y: ty + 12, w: 136, h: 16, style: .plainText, tone: .muted)
            pAct.badge(tr.3, x: cw - pad - 46, y: ty, w: 74, h: 20, style: .plainText, tone: tr.4)
        }
        addGrabDock(pAct, active: 1)

        // =====================================================================
        // 8. THANH TOÁN / VÍ GRAB
        // =====================================================================
        let pPay = PageCraft(
            id: "gr_pay", name: "Thanh Toán",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pPay.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pPay.badge("Thanh toán", x: pad + 56, y: 27, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pPay.icon("qrcode.viewfinder", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .showToast, toast: "Quét mã thanh toán GrabPay", pin: .top)

        pPay.frame(.headerBar, x: midX, y: 74, w: cw, h: 52, accent: true, radius: 20, border: .none)

        pPay.frame(.heroCard, x: midX, y: 138, w: fullW, h: 122, radius: 16, surface: .shadow)
        pPay.badge("Số dư Ví Grab", x: pad + 60, y: 102, w: 108, h: 18, style: .plainText, tone: .muted)
        let grBalId = pPay.badge("1.250.000đ", id: "gr_pay_bal", x: pad + 76, y: 134, w: 132, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pPay.icon("eye.fill", x: pad + 150, y: 134, size: 18, tone: .muted, tap: .toggleState, targetPiece: grBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pPay.badge("Nạp tiền", x: pad + 58, y: 174, w: 94, h: 28, style: .solidPill, tone: .accent, tap: .showToast, toast: "Mở nạp tiền Ví Grab")
        pPay.badge("Chuyển tiền", x: pad + 164, y: 174, w: 102, h: 28, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Chuyển tiền miễn phí")

        pPay.badge("Thẻ đã liên kết", x: pad + 60, y: 228, w: 118, h: 20, style: .plainText, tone: .neutral)
        pPay.frame(.bankCard, x: midX, y: 286, w: fullW, h: 82, radius: 16)
        pPay.badge("Visa •••• 4912", x: pad + 122, y: 272, w: 126, h: 20, style: .plainText, tone: .neutral)
        pPay.badge("Đã liên kết", x: pad + 114, y: 298, w: 102, h: 20, style: .iconPill, tone: .green, symbol: "checkmark.circle.fill")

        pPay.badge("Giao dịch Ví Grab", x: pad + 72, y: 356, w: 142, h: 20, style: .plainText, tone: .neutral)
        let payRows = [
            ("arrow.up.right", "GrabCar · 24/12", "-62.000đ", StudioSemanticTone.red),
            ("arrow.up.right", "GrabFood · 23/12", "-75.000đ", .red),
            ("arrow.down.left", "Nạp tiền từ Visa", "+500.000đ", .green)
        ]
        for (i, pr) in payRows.enumerated() {
            let py = 414.0 + Double(i) * 76.0
            pPay.frame(.richRow, x: midX, y: py, w: fullW, h: 64, radius: 14)
            pPay.icon(pr.0, x: pad + 30, y: py, size: 19, tone: pr.3)
            pPay.badge(pr.1, x: pad + 136, y: py, w: 152, h: 20, style: .plainText, tone: .neutral)
            pPay.badge(pr.2, x: cw - pad - 48, y: py, w: 82, h: 22, style: .plainText, tone: pr.3)
        }
        addGrabDock(pPay, active: 2)

        // =====================================================================
        // 9. TÀI KHOẢN GRAB
        // =====================================================================
        let pAcc = PageCraft(
            id: "gr_account", name: "Tài Khoản Grab",
            contentHeight: 720, builtHeight: ch,
            topBleed: true, bottomBleed: true
        )
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 38, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Hạng Bạch Kim · 2.450đ", x: pad + 154, y: 66, w: 180, h: 18, style: .plainText, tone: .onColor, pin: .top)

        let grAccRows: [(String, String, StudioSemanticTone, String)] = [
            ("Ưu đãi của tôi", "tag.fill", .red, "gr_sh_pay"),
            ("Địa điểm đã lưu", "mappin.and.ellipse", .green, "gr_route"),
            ("Thanh toán & Thẻ", "creditcard.fill", .accent, "gr_pay"),
            ("Trung tâm An toàn", "shield.fill", .cyan, "gr_sh_driver"),
            ("Hỗ trợ khách hàng 24/7", "headphones", .accent, "gr_home"),
            ("Cài đặt ứng dụng", "gearshape.fill", .muted, "gr_home")
        ]
        for (i, r) in grAccRows.enumerated() {
            let ry = 152.0 + Double(i) * 62.0
            let isSheet = r.3.hasPrefix("gr_sh")
            pAcc.frame(.singleRow, x: midX, y: ry, w: fullW, h: 52, radius: 14, tap: isSheet ? .openSheet : .navigatePage, targetPage: r.3)
            pAcc.icon(r.1, x: pad + 24, y: ry, size: 19, tone: r.2)
            pAcc.badge(r.0, x: pad + 132, y: ry, w: 172, h: 20, style: .plainText, tone: .neutral, tap: isSheet ? .openSheet : .navigatePage, targetPage: r.3)
            pAcc.icon("chevron.right", x: cw - pad - 18, y: ry, size: 14, tone: .muted)
        }
        pAcc.badge("Đăng xuất", x: midX, y: 556, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "gr_home", altText: "Đăng xuất Grab?", toast: "Xác nhận đăng xuất khỏi tài khoản Grab.")
        addGrabDock(pAcc, active: 3)

        // =====================================================================
        // 3 BẢNG TRƯỢT TƯƠNG TÁC
        // =====================================================================
        let shDrv = PageCraft(id: "gr_sh_driver", name: "Tài Xế Grab", kind: .sheet, sheetHeight: 350)
        shDrv.badge("Tài xế đang đến · 2 phút", x: pad + 98, y: 36, w: 184, h: 26, style: .dotPill, tone: .green, tap: .toggleState, altText: "Đang di chuyển", altTone: .cyan, motion: .pulse)
        shDrv.icon("xmark", x: cw - pad - 16, y: 36, size: 18, tone: .muted, tap: .goBack)

        shDrv.frame(.singleRow, x: midX, y: 108, w: fullW, h: 74, radius: 16)
        shDrv.frame(.avatarSmall, x: pad + 32, y: 108, w: 46, h: 46)
        shDrv.badge("Nguyễn Văn Hùng", x: pad + 124, y: 94, w: 132, h: 20, style: .plainText, tone: .neutral)
        shDrv.badge("29E1-889.24 · ★ 4.9", x: pad + 126, y: 118, w: 136, h: 16, style: .plainText, tone: .muted)
        shDrv.icon("phone.fill", x: cw - pad - 56, y: 108, size: 21, tone: .green, tap: .showToast, toast: "Đang gọi tài xế...")
        shDrv.icon("bubble.left.fill", x: cw - pad - 22, y: 108, size: 21, tone: .accent, tap: .showToast, toast: "Mở nhắn tin tài xế")

        shDrv.badge("TB Tài xế tới", x: pad + 68, y: 182, w: 118, h: 30, style: .softPill, tone: .green, tap: .showPushBanner, targetPage: "gr_activity", altText: "Tài xế Grab đã tới điểm đón!", altTone: .green, toast: "Nguyễn Văn Hùng · Biển số 29E1-889.24 đang đợi bạn")
        shDrv.badge("58.000đ · Ví Grab", x: cw - pad - 74, y: 182, w: 130, h: 26, style: .softPill, tone: .green)

        shDrv.badge("Hủy chuyến", x: midX, y: 266, w: fullW - 6, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "gr_home", altText: "Hủy chuyến xe?", toast: "Xác nhận hủy chuyến GrabCar hiện tại.")

        let shPay = PageCraft(id: "gr_sh_pay", name: "Thanh Toán & Ưu Đãi", kind: .sheet, sheetHeight: 350)
        shPay.badge("Phương thức thanh toán", x: pad + 98, y: 34, w: 184, h: 22, style: .plainText, tone: .neutral)
        shPay.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)

        shPay.frame(.singleRow, x: midX, y: 92, w: fullW, h: 48, radius: 14)
        shPay.icon("wallet.pass.fill", x: pad + 24, y: 92, size: 19, tone: .accent)
        shPay.badge("Ví Grab · 1.250.000đ", x: pad + 124, y: 92, w: 162, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("checkmark.circle.fill", x: cw - pad - 20, y: 92, size: 20, tone: .accent, altSymbol: "circle", altTone: .muted, radio: "gr_pay_src", isDefault: true)

        shPay.frame(.singleRow, x: midX, y: 148, w: fullW, h: 48, radius: 14)
        shPay.icon("banknote.fill", x: pad + 24, y: 148, size: 19, tone: .green)
        shPay.badge("Tiền mặt", x: pad + 82, y: 148, w: 78, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("circle", x: cw - pad - 20, y: 148, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .accent, radio: "gr_pay_src", isDefault: false)

        shPay.frame(.voucherTicket, x: midX, y: 218, w: fullW, h: 68, radius: 14)
        shPay.badge("Giảm 15K chuyến GrabCar", x: pad + 174, y: 218, w: 174, h: 19, style: .plainText, tone: .neutral)
        shPay.badge("Dùng", x: cw - pad - 34, y: 218, w: 50, h: 24, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green)

        shPay.badge("Xác nhận", x: midX, y: 292, w: fullW - 6, h: 44, style: .solidPill, tone: .accent, tap: .goBack)

        let shAll = PageCraft(id: "gr_sh_all", name: "Tất Cả Dịch Vụ", kind: .sheet, sheetHeight: 300)
        shAll.badge("Tất cả dịch vụ Grab", x: pad + 86, y: 34, w: 158, h: 22, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<2 {
            let sy = 104.0 + Double(r) * 90.0
            for c in 0..<4 {
                let it = grabSvcs[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "gr_sh_all" ? "gr_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("gr_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pRoute.build(), pMap.build(), pFood.build(), pFdDet.build(),
            pExp.build(), pAct.build(), pPay.build(), pAcc.build(),
            shDrv.build(), shPay.build(), shAll.build()
        ]
    }

}
