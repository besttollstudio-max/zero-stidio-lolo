import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // O. BE VÀNG ĐEN (SIÊU APP BE & VÍ CAKE) 1-1 TRÀN VIỀN — 9 MÀN HÌNH + 3 BẢNG TRƯỢT
    // =========================================================================
    static func buildBeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addBeDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "be_home"),
                ("list.bullet.rectangle.fill", "Hoạt động", "be_activity"),
                ("tag.fill", "Ưu đãi", "be_deals"),
                ("person.fill", "Tài khoản", "be_account")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 20, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        func addBeTopBar(_ p: PageCraft, title: String, rightIcon: String? = nil, rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let ri = rightIcon {
                p.icon(ri, x: cw - pad - 16, y: 27, size: 20, tone: .accent, tap: rightPage.isEmpty ? .showToast : .navigatePage, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ SIÊU APP BE (VÀNG ĐEN ĐẬM CHẤT + VÍ CAKE + BEVIP!)
        // =====================================================================
        let pHome = PageCraft(
            id: "be_home", name: "Be · Trang Chủ",
            contentHeight: 1096, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.searchBar, x: pad + (fullW - 44) / 2, y: 27, w: fullW - 44, h: 36, border: .none, surface: .flat, tap: .navigatePage, targetPage: "be_route", pin: .top, placeholder: "Bạn muốn đi đâu cùng Be?")
        pHome.icon("qrcode.viewfinder", x: cw - pad - 16, y: 27, size: 22, tone: .accent, tap: .navigatePage, targetPage: "be_cake", pin: .top)

        pHome.frame(.headerBar, x: midX, y: 74, w: cw, h: 52, accent: true, radius: 20, border: .none)

        // Lưới 4×2 Dịch Vụ Be Phẳng Trong 1 Khung Dark Clean
        pHome.frame(.tallContainer, x: midX, y: 170, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let beSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bicycle", "beBike", .accent, "be_route"),
                ("car.fill", "beCar", .accent, "be_route"),
                ("fork.knife", "beFood", .amber, "be_food"),
                ("shippingbox.fill", "beDelivery", .cyan, "be_delivery")
            ],
            [
                ("airplane", "Vé máy bay", .cyan, "be_deals"),
                ("wallet.pass.fill", "Ví Cake", .accent, "be_cake"),
                ("crown.fill", "Gói beVIP", .amber, "be_deals"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "be_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 128.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = beSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("be_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // 2 Thẻ Ví Cake + bePoint
        let gap = 10.0
        let halfW = (fullW - gap) / 2.0
        pHome.frame(.singleRow, x: pad + halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "be_cake")
        pHome.icon("wallet.pass.fill", x: pad + 22, y: 294, size: 20, tone: .accent)
        pHome.badge("Ví Cake", x: pad + 78, y: 282, w: 72, h: 16, style: .plainText, tone: .muted)
        pHome.badge("3.650.000đ", x: pad + 90, y: 304, w: 98, h: 20, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "be_cake")

        pHome.frame(.singleRow, x: cw - pad - halfW / 2, y: 294, w: halfW, h: 56, radius: 14, tap: .navigatePage, targetPage: "be_deals")
        pHome.icon("crown.fill", x: cw - pad - halfW + 22, y: 294, size: 20, tone: .amber)
        pHome.badge("beLoyalty", x: cw - pad - halfW + 84, y: 282, w: 80, h: 16, style: .plainText, tone: .muted)
        pHome.badge("beVIP · 1.850đ", x: cw - pad - halfW + 96, y: 304, w: 108, h: 19, style: .plainText, tone: .amber)

        // Banner Vuốt Ngang
        pHome.badge("Ưu đãi rực lửa cùng Be", x: pad + 88, y: 350, w: 174, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 420.0
        let beBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("Gói beVIP · Tiết Kiệm 500K", "Freeship beFood + Giảm 25% beCar", "beVIP", .amber, "be_deals"),
            ("Ví Cake · Hoàn 20% Mọi Chuyến", "Mở tài khoản Cake miễn phí 2 phút", "CAKE", .cyan, "be_cake"),
            ("beDelivery · Giao Nhanh 25p", "Nhập BEGIAO giảm ngay 15.000đ", "NHANH", .green, "be_delivery")
        ]
        for (i, b) in beBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 106, accent: false, radius: 16, border: i == 0 ? .bold : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "be_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 46, y: banY - 26, w: 68, h: 22, style: .solidPill, tone: b.3, hScroll: "be_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 24, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "be_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 24, h: 17, style: .plainText, tone: .muted, hScroll: "be_home_banners")
        }

        // Quán Ngon beFood Vuốt Ngang
        pHome.badge("beFood · Món ngon giao nhanh", x: pad + 108, y: 500, w: 214, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Tất cả", x: cw - pad - 28, y: 500, w: 54, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "be_food")

        let foodW = 168.0
        let foodY = 614.0
        let beFoods = [("Cơm Gà Xối Mỡ 68", "4.9", "Freeship"), ("Katinat Coffee", "4.8", "Giảm 35K"), ("Bún Bò Huế Ngon", "4.9", "beVIP")]
        for (i, fd) in beFoods.enumerated() {
            let fx = pad + foodW / 2.0 + Double(i) * (foodW + 10.0)
            pHome.frame(.productCard, x: fx, y: foodY, w: foodW, h: 184, radius: 14, tap: .navigatePage, targetPage: "be_food", hScroll: "be_home_food")
            pHome.badge(fd.2, x: fx - foodW / 2.0 + 44, y: foodY - 72, w: 72, h: 20, style: .solidPill, tone: i == 0 ? .green : .amber, hScroll: "be_home_food")
            pHome.badge(fd.0, x: fx, y: foodY + 38, w: foodW - 14, h: 20, style: .plainText, tone: .neutral, hScroll: "be_home_food")
            pHome.badge(fd.1, x: fx - 20, y: foodY + 66, w: 106, h: 20, style: .starRating, tone: .amber, hScroll: "be_home_food")
        }

        // Địa Điểm Lưu & Bản Đồ Đặt Xe
        pHome.badge("Đi đâu cùng Be ngay?", x: pad + 82, y: 734, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.singleRow, x: midX, y: 786, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "be_map")
        pHome.icon("house.fill", x: pad + 24, y: 786, size: 20, tone: .accent)
        pHome.badge("Nhà riêng · 128 Nguyễn Trãi", x: pad + 146, y: 786, w: 196, h: 20, style: .plainText, tone: .neutral)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 786, size: 14, tone: .muted)

        pHome.frame(.singleRow, x: midX, y: 854, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "be_map")
        pHome.icon("building.2.fill", x: pad + 24, y: 854, size: 20, tone: .cyan)
        pHome.badge("Công ty · Keangnam 72", x: pad + 136, y: 854, w: 174, h: 20, style: .plainText, tone: .neutral)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 854, size: 14, tone: .muted)

        pHome.frame(.mapCanvas, x: midX, y: 974, w: fullW, h: 152, radius: 16, tap: .navigatePage, targetPage: "be_map")
        pHome.badge("Đặt Be ngay", x: cw - pad - 60, y: 1024, w: 98, h: 30, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "be_map")

        addBeDock(pHome, active: 0)

        // =====================================================================
        // 2. CHỌN LỘ TRÌNH & 3. BẢN ĐỒ ĐẶT XE BE (RADIO + SYNCTEXT!)
        // =====================================================================
        let pRoute = PageCraft(id: "be_route", name: "Chọn Điểm Đến", builtHeight: ch, topBleed: true, bottomBleed: false)
        addBeTopBar(pRoute, title: "Bạn muốn đi đâu?", rightIcon: "map.fill", rightPage: "be_map")
        pRoute.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pRoute.badge("Vị trí hiện tại · Hoàn Kiếm", x: pad + 138, y: 100, w: 196, h: 20, style: .plainText, tone: .neutral)
        let beRouteInId = pRoute.frame(.inputField, id: "be_route_input", x: pad + 168, y: 154, w: fullW - 96, h: 36, radius: 10, placeholder: "Nhập điểm đến của bạn...")
        pRoute.icon("arrow.up.arrow.down", x: cw - pad - 22, y: 128, size: 18, tone: .muted, tap: .showToast, toast: "Đã đảo điểm đón / đến")

        let savedChips = ["Nhà riêng", "Công ty", "Sân bay Nội Bài", "Vincom", "Aeon Mall"]
        for (i, sc) in savedChips.enumerated() {
            let sx = pad + 56.0 + Double(i) * 116.0
            pRoute.badge(sc, x: sx, y: 214, w: 106, h: 28, style: i == 0 ? .softPill : .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "be_map", hScroll: "be_saved_chips")
        }
        pRoute.badge("Ngoài vùng", x: pad + 56.0 + 5.0 * 116.0, y: 214, w: 106, h: 28, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: beRouteInId, toast: "Điểm đến nằm ngoài vùng hoạt động Be!", hScroll: "be_saved_chips")

        let beRecents = [
            ("Lotte Center Hà Nội", "54 Liễu Giai, Ba Đình"),
            ("Vincom Bà Triệu", "191 Bà Triệu, Hai Bà Trưng"),
            ("Hồ Hoàn Kiếm", "Đinh Tiên Hoàng, Hoàn Kiếm")
        ]
        for (i, r) in beRecents.enumerated() {
            let ry = 278.0 + Double(i) * 68.0
            pRoute.frame(.singleRow, x: midX, y: ry, w: fullW, h: 58, radius: 14, tap: .navigatePage, targetPage: "be_map")
            pRoute.icon("mappin.and.ellipse", x: pad + 24, y: ry, size: 19, tone: .accent)
            pRoute.badge(r.0, x: pad + 132, y: ry - 10, w: 180, h: 20, style: .plainText, tone: .neutral)
            pRoute.badge(r.1, x: pad + 132, y: ry + 12, w: 180, h: 16, style: .plainText, tone: .muted)
            pRoute.icon("chevron.right", x: cw - pad - 16, y: ry, size: 14, tone: .muted)
        }
        pRoute.badge("Chọn trên bản đồ", x: midX, y: ch - 42, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "be_map", pin: .bottom)

        let pMap = PageCraft(id: "be_map", name: "Đặt Xe Be", builtHeight: ch, topBleed: false, bottomBleed: true)
        let mapH = max(620.0, ch + 180.0)
        pMap.frame(.mapCanvas, x: midX, y: mapH / 2.0 - 40.0, w: cw, h: mapH, radius: 0, border: .none)
        pMap.frame(.circleIcon, x: pad + 20, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pMap.icon("chevron.left", x: pad + 20, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pMap.badge("An toàn Be", x: cw - pad - 54, y: 34, w: 98, h: 28, style: .iconPill, tone: .cyan, symbol: "shield.fill", tap: .showToast, toast: "Trung tâm An toàn Be 24/7", pin: .top)
        pMap.frame(.circleIcon, x: cw - pad - 20, y: ch - 404, w: 38, h: 38, border: .none, surface: .shadow, tap: .showToast, toast: "Về vị trí hiện tại", pin: .bottom)
        pMap.icon("scope", x: cw - pad - 20, y: ch - 404, size: 19, tone: .accent, pin: .bottom)

        pMap.frame(.tallContainer, x: midX, y: ch - 190, w: cw, h: 380, radius: 22, border: .thin, surface: .flat, pin: .bottom)
        let beBookBtnId = "be_map_book_btn"
        let vehicles: [(String, String, String, String, Bool)] = [
            ("bicycle", "beBike", "2 phút · Tiết kiệm nhất", "22.000đ", true),
            ("car.fill", "beCar 4 chỗ", "4 phút · Thoải mái", "55.000đ", false),
            ("car.fill", "beCar 7 chỗ", "6 phút · Rộng rãi", "71.000đ", false)
        ]
        for (i, v) in vehicles.enumerated() {
            let vy = ch - 322.0 + Double(i) * 66.0
            pMap.frame(.singleRow, x: midX, y: vy, w: fullW, h: 56, radius: 14, border: v.4 ? .bold : .thin, targetPiece: beBookBtnId, pin: .bottom, radio: "be_veh_pick", isDefault: v.4, syncText: "Đặt \(v.1) · \(v.3)")
            pMap.icon(v.0, x: pad + 24, y: vy, size: 22, tone: .accent, pin: .bottom)
            pMap.badge(v.1, x: pad + 106, y: vy - 10, w: 120, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
            pMap.badge(v.2, x: pad + 118, y: vy + 12, w: 144, h: 15, style: .plainText, tone: .muted, pin: .bottom)
            pMap.badge(v.3, x: cw - pad - 48, y: vy, w: 78, h: 22, style: .plainText, tone: v.4 ? .accent : .neutral, pin: .bottom)
        }
        pMap.badge("Ví Cake", x: pad + 52, y: ch - 118, w: 88, h: 28, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "be_sh_pay", pin: .bottom)
        pMap.badge("Hết xe", x: midX, y: ch - 118, w: 74, h: 28, style: .softPill, tone: .red, tap: .showErrorAlert, altText: "Chưa tìm thấy tài xế Be", toast: "Nhu cầu đặt xe khu vực này đang tăng cao. Bạn muốn thử tìm lại không?", pin: .bottom, syncText: "Tìm lại")
        pMap.badge("beVIP -25%", x: cw - pad - 56, y: ch - 118, w: 98, h: 28, style: .softPill, tone: .amber, tap: .openSheet, targetPage: "be_sh_pay", pin: .bottom)
        pMap.badge("Đặt beBike · 22.000đ", id: beBookBtnId, x: midX, y: ch - 62, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "be_sh_driver", altText: "Đang kết nối tài xế Be gần bạn...", pin: .bottom)

        // =====================================================================
        // 4. BEFOOD & 5. BEDELIVERY & 6. HOẠT ĐỘNG & 7. ƯU ĐÃI & 8. VÍ CAKE & 9. TÀI KHOẢN
        // =====================================================================
        let pFood = PageCraft(id: "be_food", name: "beFood", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        pFood.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pFood.icon("chevron.left", x: pad + 10, y: 22, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pFood.badge("beFood · Giao 15 phút", x: midX, y: 22, w: 186, h: 20, style: .plainText, tone: .accent, pin: .top)
        pFood.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .flat, pin: .top, placeholder: "Tìm quán ngon trên beFood...")

        let fCats = ["Tất cả", "Cơm · Phở", "Trà sữa", "Đồ ăn nhanh", "Freeship"]
        for (i, fc) in fCats.enumerated() {
            let fx = pad + 50.0 + Double(i) * 100.0
            pFood.badge(fc, x: fx, y: 116, w: 92, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "be_food_cats", radio: "be_food_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let foodRows = [("Cơm Gà Xối Mỡ 68", "15 phút · Freeship", "4.9"), ("Katinat Saigon Kafe", "12 phút · Giảm 35K", "4.8"), ("Bún Bò Huế O Xuân", "18 phút · beVIP", "4.9"), ("Pizza 4P's Express", "25 phút · Combo", "4.9")]
        for (i, fr) in foodRows.enumerated() {
            let ry = 186.0 + Double(i) * 92.0
            pFood.frame(.richRow, x: midX, y: ry, w: fullW, h: 78, radius: 14, tap: .openSheet, targetPage: "be_sh_pay")
            pFood.icon("fork.knife", x: pad + 34, y: ry, size: 22, tone: .accent)
            pFood.badge(fr.0, x: pad + 150, y: ry - 14, w: 170, h: 19, style: .plainText, tone: .neutral)
            pFood.badge(fr.1, x: pad + 144, y: ry + 10, w: 158, h: 16, style: .plainText, tone: .muted)
            pFood.badge(fr.2, x: cw - pad - 54, y: ry - 12, w: 92, h: 20, style: .starRating, tone: .amber)
        }
        addBeDock(pFood, active: 0)

        let pDel = PageCraft(id: "be_delivery", name: "beDelivery", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBeTopBar(pDel, title: "beDelivery · Giao Hàng")
        pDel.frame(.routeTrackCard, x: midX, y: 128, w: fullW, h: 112, radius: 16)
        pDel.badge("Lấy hàng · 128 Nguyễn Trãi", x: pad + 142, y: 100, w: 202, h: 20, style: .plainText, tone: .neutral)
        pDel.badge("Giao đến · Cầu Giấy, Hà Nội", x: pad + 142, y: 156, w: 202, h: 20, style: .plainText, tone: .accent)
        let dTypes = ["Siêu tốc 25p", "Tiết kiệm 2h", "Đồ ăn", "Thu hộ COD"]
        for (i, dt) in dTypes.enumerated() {
            let dx = pad + 56.0 + Double(i) * 114.0
            pDel.badge(dt, x: dx, y: 216, w: 104, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "be_del_t", radio: "be_del_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        pDel.frame(.singleRow, x: midX, y: 278, w: fullW, h: 52, radius: 14)
        pDel.icon("banknote.fill", x: pad + 24, y: 278, size: 19, tone: .green)
        pDel.badge("Thu hộ tiền mặt (COD)", x: pad + 124, y: 278, w: 162, h: 20, style: .plainText, tone: .neutral)
        pDel.frame(.switchToggle, x: cw - pad - 36, y: 278, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        pDel.badge("Đặt beDelivery · 28.000đ", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "be_sh_driver", pin: .bottom)
        addBeDock(pDel, active: 0)

        let pAct = PageCraft(id: "be_activity", name: "Hoạt Động Be", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Hoạt động của bạn", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .accent, pin: .top)
        let aFilters = ["Tất cả", "beBike", "beCar", "beFood", "beDelivery"]
        for (i, af) in aFilters.enumerated() {
            let ax = pad + 48.0 + Double(i) * 96.0
            pAct.badge(af, x: ax, y: 80, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "be_act_flt", radio: "be_act_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let trips: [(String, String, String, String, StudioSemanticTone)] = [
            ("bicycle", "beBike · Keangnam 72", "25/12 · Hoàn tất", "22.000đ", .accent),
            ("fork.knife", "beFood · Cơm Gà 68", "24/12 · Hoàn tất", "65.000đ", .amber),
            ("car.fill", "beCar · Sân bay Nội Bài", "20/12 · Hoàn tất", "245.000đ", .cyan)
        ]
        for (i, tr) in trips.enumerated() {
            let ty = 152.0 + Double(i) * 82.0
            pAct.frame(.richRow, x: midX, y: ty, w: fullW, h: 70, radius: 14, tap: .openSheet, targetPage: "be_sh_driver")
            pAct.icon(tr.0, x: pad + 32, y: ty, size: 20, tone: tr.4)
            pAct.badge(tr.1, x: pad + 144, y: ty - 12, w: 162, h: 19, style: .plainText, tone: .neutral)
            pAct.badge(tr.2, x: pad + 132, y: ty + 12, w: 138, h: 16, style: .plainText, tone: .muted)
            pAct.badge(tr.3, x: cw - pad - 46, y: ty, w: 74, h: 20, style: .plainText, tone: tr.4)
        }
        addBeDock(pAct, active: 1)

        let pDeals = PageCraft(id: "be_deals", name: "Ưu Đãi beVIP", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDeals.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDeals.badge("Ưu đãi & Gói beVIP", x: pad + 88, y: 27, w: 170, h: 22, style: .plainText, tone: .accent, pin: .top)
        let dRows = [("Gói beVIP · Giảm 25% mọi chuyến", "beVIP"), ("Freeship beFood đơn từ 45K", "Freeship"), ("Hoàn 20% thanh toán Ví Cake", "Cake")]
        for (i, dr) in dRows.enumerated() {
            let vy = 104.0 + Double(i) * 92.0
            pDeals.frame(.voucherTicket, x: midX, y: vy, w: fullW, h: 78, radius: 14)
            pDeals.badge(dr.0, x: pad + 174, y: vy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pDeals.badge(dr.1, x: pad + 132, y: vy + 16, w: 78, h: 20, style: .softPill, tone: .amber)
            pDeals.badge("Lưu", x: cw - pad - 38, y: vy, w: 58, h: 28, style: .solidPill, tone: .accent, tap: .toggleState, altText: "✓", altTone: .green)
        }
        addBeDock(pDeals, active: 2)

        let pCake = PageCraft(id: "be_cake", name: "Ví Cake", builtHeight: ch, topBleed: true, bottomBleed: true)
        addBeTopBar(pCake, title: "Ví Cake by VPBank")
        pCake.frame(.heroCard, x: midX, y: 138, w: fullW, h: 126, radius: 16)
        pCake.badge("Số dư Tài khoản Cake", x: pad + 86, y: 100, w: 158, h: 18, style: .plainText, tone: .muted)
        let cakeBalId = pCake.badge("3.650.000đ", id: "be_cake_bal", x: pad + 78, y: 136, w: 136, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pCake.icon("eye.fill", x: pad + 154, y: 136, size: 18, tone: .muted, tap: .toggleState, targetPiece: cakeBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pCake.badge("Hoàn 20% khi đặt Be", x: pad + 88, y: 174, w: 156, h: 22, style: .softPill, tone: .green)
        pCake.frame(.bankCard, x: midX, y: 266, w: fullW, h: 86, radius: 16)
        pCake.badge("Cake Mastercard •••• 5509", x: pad + 148, y: 254, w: 188, h: 19, style: .plainText, tone: .neutral)
        pCake.badge("Đang liên kết Be · 0đ phí", x: pad + 144, y: 280, w: 180, h: 18, style: .softPill, tone: .green)
        addBeDock(pCake, active: 0)

        let pAcc = PageCraft(id: "be_account", name: "Tài Khoản Be", contentHeight: 720, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAcc.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pAcc.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pAcc.badge("HUYNH NGUYEN", x: pad + 134, y: 38, w: 140, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAcc.badge("Hội viên beVIP · 1.850 điểm", x: pad + 162, y: 66, w: 196, h: 18, style: .plainText, tone: .accent, pin: .top)
        pAcc.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "be_cake")
        pAcc.icon("wallet.pass.fill", x: pad + 26, y: 154, size: 19, tone: .accent)
        pAcc.badge("Quản lý Ví Cake by VPBank", x: pad + 146, y: 154, w: 196, h: 19, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 154, size: 14, tone: .muted)
        pAcc.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 14, tap: .showToast, toast: "Tổng đài Be 1900 2323 45")
        pAcc.icon("headphones", x: pad + 26, y: 218, size: 19, tone: .cyan)
        pAcc.badge("Trung tâm hỗ trợ 24/7", x: pad + 132, y: 218, w: 170, h: 19, style: .plainText, tone: .neutral)
        pAcc.icon("chevron.right", x: cw - pad - 18, y: 218, size: 14, tone: .muted)
        pAcc.badge("Đăng xuất", x: midX, y: 314, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "be_home", altText: "Đăng xuất Be?", toast: "Xác nhận đăng xuất khỏi tài khoản Be.")
        addBeDock(pAcc, active: 3)

        // 3 BẢNG TRƯỢT
        let shDrv = PageCraft(id: "be_sh_driver", name: "Tài Xế Be", kind: .sheet, sheetHeight: 350)
        shDrv.badge("Tài xế Be đang đến · 2 phút", x: pad + 104, y: 36, w: 196, h: 26, style: .dotPill, tone: .green, tap: .toggleState, altText: "Đang di chuyển", altTone: .cyan, motion: .pulse)
        shDrv.icon("xmark", x: cw - pad - 16, y: 36, size: 18, tone: .muted, tap: .goBack)
        shDrv.frame(.singleRow, x: midX, y: 108, w: fullW, h: 74, radius: 16)
        shDrv.frame(.avatarSmall, x: pad + 32, y: 108, w: 46, h: 46)
        shDrv.badge("Lê Minh Đức · beBike", x: pad + 136, y: 94, w: 158, h: 20, style: .plainText, tone: .neutral)
        shDrv.badge("29D2-668.12 · ★ 4.9", x: pad + 126, y: 118, w: 138, h: 16, style: .plainText, tone: .muted)
        shDrv.icon("phone.fill", x: cw - pad - 56, y: 108, size: 21, tone: .green, tap: .showToast, toast: "Đang gọi tài xế Be...")
        shDrv.icon("bubble.left.fill", x: cw - pad - 22, y: 108, size: 21, tone: .accent, tap: .showToast, toast: "Mở nhắn tin tài xế Be")
        shDrv.badge("TB Tài xế tới", x: pad + 68, y: 182, w: 118, h: 30, style: .softPill, tone: .green, tap: .showPushBanner, targetPage: "be_activity", altText: "Tài xế Be đã đến điểm đón!", altTone: .amber, toast: "Lê Minh Đức · beBike 29D2-668.12 đang chờ bạn")
        shDrv.badge("22.000đ · Ví Cake", x: cw - pad - 74, y: 182, w: 132, h: 26, style: .softPill, tone: .accent)
        shDrv.badge("Hủy chuyến", x: midX, y: 266, w: fullW - 6, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "be_home", altText: "Hủy chuyến Be?", toast: "Xác nhận hủy chuyến hiện tại.")

        let shPay = PageCraft(id: "be_sh_pay", name: "Thanh Toán Be", kind: .sheet, sheetHeight: 310)
        shPay.badge("Phương thức thanh toán", x: pad + 98, y: 34, w: 184, h: 22, style: .plainText, tone: .neutral)
        shPay.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shPay.frame(.singleRow, x: midX, y: 94, w: fullW, h: 48, radius: 14)
        shPay.icon("wallet.pass.fill", x: pad + 24, y: 94, size: 19, tone: .accent)
        shPay.badge("Ví Cake · 3.650.000đ", x: pad + 124, y: 94, w: 162, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("checkmark.circle.fill", x: cw - pad - 20, y: 94, size: 20, tone: .accent, altSymbol: "circle", altTone: .muted, radio: "be_pay_r", isDefault: true)
        shPay.frame(.singleRow, x: midX, y: 152, w: fullW, h: 48, radius: 14)
        shPay.icon("banknote.fill", x: pad + 24, y: 152, size: 19, tone: .green)
        shPay.badge("Tiền mặt", x: pad + 82, y: 152, w: 78, h: 20, style: .plainText, tone: .neutral)
        shPay.icon("circle", x: cw - pad - 20, y: 152, size: 20, tone: .muted, altSymbol: "checkmark.circle.fill", altTone: .accent, radio: "be_pay_r", isDefault: false)
        shPay.badge("Xác nhận", x: midX, y: 234, w: fullW - 6, h: 44, style: .solidPill, tone: .accent, tap: .goBack)

        let shAll = PageCraft(id: "be_sh_all", name: "Tất Cả Be", kind: .sheet, sheetHeight: 300)
        shAll.badge("Tất cả dịch vụ Be", x: pad + 82, y: 34, w: 152, h: 22, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<2 {
            let sy = 104.0 + Double(r) * 90.0
            for c in 0..<4 {
                let it = beSvcs[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "be_sh_all" ? "be_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("be_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pRoute.build(), pMap.build(), pFood.build(), pDel.build(),
            pAct.build(), pDeals.build(), pCake.build(), pAcc.build(),
            shDrv.build(), shPay.build(), shAll.build()
        ]
    }
}
