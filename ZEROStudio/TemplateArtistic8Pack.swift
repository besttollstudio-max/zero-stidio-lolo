import SwiftUI

extension AppTemplateBuilder {
    // A1. ESPRESSO (CÀ PHÊ TRẦM) — APP ĐẶT CÀ PHÊ & TÍCH ĐIỂM
    static func buildCafeOrderApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("house.fill", "Quán", "cf_home"), ("cup.and.saucer.fill", "Thực đơn", "cf_menu"), ("bag.fill", "Giỏ", "cf_cart"), ("star.fill", "Thành viên", "cf_vip")]
            for (i, it) in items.enumerated() {
                let ix = cw / 4.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 4.0 - 4, h: 14, style: .plainText, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "cf_home", name: "Cafe · Trang Chủ", contentHeight: 860, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Roastery · Xin chào", x: pad + 88, y: 27, w: 170, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("420 Bean", x: cw - pad - 48, y: 27, w: 84, h: 24, style: .softPill, tone: .amber, tap: .showPushBanner, targetPage: "cf_menu", altText: "Roastery · Tặng 1 ly Cold Brew!", altTone: .amber, toast: "Bạn đã đủ 400 Bean đổi 1 ly Cold Brew Cam Sả miễn phí ☕", pin: .top)
        pHome.frame(.heroCard, x: midX, y: 126, w: fullW, h: 112, radius: 18, tap: .navigatePage, targetPage: "cf_vip")
        pHome.badge("Hạng Vàng · 420 / 500 Bean", x: pad + 114, y: 94, w: 204, h: 19, style: .plainText, tone: .amber)
        pHome.frame(.progressThin, x: midX, y: 132, w: fullW - 28, h: 10)
        pHome.badge("Giao tận nơi", x: pad + halfW / 2, y: 214, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "cf_menu")
        pHome.badge("Đến lấy (0đ)", x: cw - pad - halfW / 2, y: 214, w: halfW, h: 42, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "cf_menu")
        let drinks = [("Cà Phê Muối Kem", "45.000đ"), ("Cold Brew Cam Sả", "55.000đ"), ("Matcha Latte Nhật", "52.000đ"), ("Bánh Croissant Bơ", "39.000đ")]
        for (idx, dr) in drinks.enumerated() {
            let r = idx / 2; let c = idx % 2
            let dx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2); let dy = 332.0 + Double(r) * 194.0
            pHome.frame(.mediaSquare, x: dx, y: dy, w: halfW, h: 138, accent: idx == 0, radius: 16, tap: .openSheet, targetPage: "cf_sh_opt")
            pHome.badge(dr.0, x: dx, y: dy + 82, w: halfW - 6, h: 17, style: .plainText, tone: .neutral)
            pHome.badge(dr.1, x: dx, y: dy + 100, w: halfW - 6, h: 15, style: .plainText, tone: .amber)
        }
        addDock(pHome, active: 0)

        let pMenu = PageCraft(id: "cf_menu", name: "Thực Đơn", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pMenu.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pMenu.badge("Thực Đơn Quán", x: midX, y: 27, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let cfSId = pMenu.frame(.searchBar, id: "cf_srch", x: midX, y: 80, w: fullW, h: 36, placeholder: "Tìm Cà phê, Trà sữa, Bánh...")
        pMenu.badge("Test Trống", x: midX, y: 132, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: cfSId, toast: "Nhập tên món đồ uống cần tìm!")
        addDock(pMenu, active: 1)

        let pCart = PageCraft(id: "cf_cart", name: "Giỏ Đồ Uống", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pCart.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pCart.badge("Giỏ Hàng (2 ly)", x: midX, y: 27, w: 150, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pCart.badge("Đặt Hàng · 100.000đ", x: midX, y: 120, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "cf_home", altText: "Đang gửi đơn cho Barista...", toast: "Barista đang pha chế · Xong trong 8 phút ☕")
        addDock(pCart, active: 2)

        let pVip = PageCraft(id: "cf_vip", name: "Thẻ Thành Viên", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pVip.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pVip.badge("Thẻ Bean Member", x: midX, y: 27, w: 164, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pVip.badge("Đổi Voucher 500 Bean (Test thiếu)", x: midX, y: 108, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Chưa đủ 500 Bean", toast: "Bạn cần tích thêm 80 Bean nữa để đổi gói Coffee Pass tháng!")
        addDock(pVip, active: 3)

        let shOpt = PageCraft(id: "cf_sh_opt", name: "Chọn Size & Đường", kind: .sheet, sheetHeight: 280)
        shOpt.badge("Cà Phê Muối · Tùy chọn", x: pad + 104, y: 32, w: 196, h: 20, style: .plainText, tone: .neutral)
        shOpt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let szs = ["Size S", "Size M (+6K)", "Size L (+12K)"]
        for (i, s) in szs.enumerated() {
            shOpt.badge(s, x: pad + 56.0 + Double(i) * 114.0, y: 102, w: 104, h: 32, style: i == 1 ? .solidPill : .outlinePill, tone: .amber, radio: "cf_sz_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill)
        }
        shOpt.badge("Thêm Vào Giỏ · 51.000đ", x: midX, y: 196, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "cf_cart", toast: "Đã thêm Cà Phê Muối Size M ✓")
        return [pHome.build(), pMenu.build(), pCart.build(), pVip.build(), shOpt.build()]
    }

    // A2. FOREST_DARK (RỪNG SÂU) — POMODORO FOCUS & THIỀN THIÊN NHIÊN
    static func buildFocusEcoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("timer", "Tập trung", "ec_home"), ("leaf.fill", "Rừng cây", "ec_forest"), ("speaker.wave.2.fill", "Âm thanh", "ec_sound")]
            for (i, it) in items.enumerated() {
                let ix = cw / 3.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .green : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 3.0 - 4, h: 14, style: .plainText, tone: active == i ? .green : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "ec_home", name: "Focus · Pomodoro", contentHeight: 820, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("🌲 Forest Focus", x: pad + 72, y: 27, w: 138, h: 22, style: .plainText, tone: .green, pin: .top)
        pHome.badge("24 Cây", x: cw - pad - 44, y: 27, w: 72, h: 24, style: .softPill, tone: .green, tap: .showPushBanner, targetPage: "ec_forest", altText: "Forest · Trồng xong 1 cây Thông 🌲", altTone: .green, toast: "Chúc mừng bạn đã tập trung trọn vẹn 25 phút không chạm điện thoại!", pin: .top)
        pHome.frame(.ringGauge, x: midX, y: 204, w: 192, h: 192, placeholder: "75")
        pHome.badge("25:00", x: midX, y: 204, w: 112, h: 36, style: .countdown, tone: .green)
        pHome.badge("Bắt Đầu Trồng Cây", x: midX, y: 344, w: fullW, h: 48, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "ec_forest", altText: "Đang bật chế độ Không Làm Phiền...", toast: "Phiên tập trung 25 phút đã bắt đầu 🌲")
        let ecTagId = pHome.frame(.inputField, id: "ec_tag_in", x: midX, y: 416, w: fullW, h: 44, radius: 14, placeholder: "Nhãn phiên (vd: Học SwiftUI, Đọc sách)...")
        pHome.badge("Test Trống", x: pad + halfW / 2, y: 480, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: ecTagId, toast: "Nhập mục tiêu cho phiên tập trung!")
        pHome.badge("Bỏ Cuộc (Test Lỗi)", x: cw - pad - halfW / 2, y: 480, w: halfW, h: 40, style: .outlinePill, tone: .amber, tap: .showErrorAlert, altText: "Cây sẽ bị héo nếu thoát sớm!", toast: "Bạn chắc chắn muốn dừng phiên Pomodoro trước khi hết giờ?")
        addDock(pHome, active: 0)

        let pFor = PageCraft(id: "ec_forest", name: "Khu Rừng", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pFor.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pFor.badge("Khu Rừng Của Bạn (24 Cây)", x: midX, y: 27, w: 224, h: 20, style: .plainText, tone: .green, pin: .top)
        pFor.frame(.metricChart, x: midX, y: 152, w: fullW, h: 146, radius: 16)
        addDock(pFor, active: 1)

        let pSnd = PageCraft(id: "ec_sound", name: "Âm Thanh Rừng", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSnd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSnd.badge("Âm Thanh Thiên Nhiên", x: midX, y: 27, w: 190, h: 20, style: .plainText, tone: .onColor, pin: .top)
        let snds = ["🌧️ Mưa Rừng Thông", "🔥 Lửa Trại Đêm", "🌊 Suối Chảy Êm"]
        for (i, s) in snds.enumerated() {
            let sy = 102.0 + Double(i) * 68.0
            pSnd.frame(.singleRow, x: midX, y: sy, w: fullW, h: 56, radius: 14)
            pSnd.badge(s, x: pad + 104, y: sy, w: 184, h: 18, style: .plainText, tone: .onColor)
            pSnd.frame(.switchToggle, x: cw - pad - 36, y: sy, w: 48, h: 26, accent: i == 0, toggled: i == 0, tap: .toggleState)
        }
        addDock(pSnd, active: 2)
        return [pHome.build(), pFor.build(), pSnd.build()]
    }

    // A3. SUNSET (HOÀNG HÔN) — APP DU LỊCH · ĐẶT VÉ BAY & KHÁCH SẠN
    static func buildTravelSunsetApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("airplane", "Khám phá", "tr_home"), ("building.2.fill", "Khách sạn", "tr_hotel"), ("calendar", "Chuyến đi", "tr_trips")]
            for (i, it) in items.enumerated() {
                let ix = cw / 3.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 3.0 - 4, h: 14, style: .plainText, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "tr_home", name: "Travel · Sunset", contentHeight: 860, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Sunset Travel ✈️", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .amber, tap: .showPushBanner, targetPage: "tr_trips", altText: "Sunset · Cổng bay A12 sẵn sàng!", altTone: .amber, toast: "Chuyến bay VN215 HAN → PQC sẽ khởi hành sau 45 phút ✈️", pin: .top)
        let trSId = pHome.frame(.searchBar, id: "tr_srch", x: midX, y: 80, w: fullW, h: 38, placeholder: "Bạn muốn đi đâu? (Phú Quốc, Đà Lạt, Tokyo)...")
        let places = [("Phú Quốc · Hoàng Hôn", "2.450.000đ / đêm"), ("Đà Lạt · Săn Mây", "1.680.000đ / đêm"), ("Tokyo · Mùa Thu", "6.900.000đ / đêm")]
        for (i, pl) in places.enumerated() {
            let px = pad + 114.0 + Double(i) * 238.0
            pHome.frame(.posterCard, x: px, y: 234, w: 224, h: 224, accent: i == 0, radius: 18, tap: .navigatePage, targetPage: "tr_hotel", hScroll: "tr_pl")
            pHome.badge(pl.0, x: px, y: 288, w: 204, h: 20, style: .plainText, tone: .onColor, hScroll: "tr_pl")
            pHome.badge(pl.1, x: px, y: 314, w: 204, h: 16, style: .plainText, tone: .amber, hScroll: "tr_pl")
        }
        pHome.badge("Đặt Phòng Ngay", x: midX, y: 404, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "tr_trips", altText: "Đang xác nhận phòng Resort...", toast: "Đã giữ phòng Sunset Beach Resort ✓")
        pHome.badge("Test Điểm Đến Trống", x: midX, y: 462, w: fullW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: trSId, toast: "Nhập điểm đến du lịch bạn muốn tìm!")
        addDock(pHome, active: 0)

        let pHot = PageCraft(id: "tr_hotel", name: "Khách Sạn", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pHot.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHot.badge("Sunset Beach Resort 5★", x: midX, y: 27, w: 204, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHot.badge("Hủy Phòng (Test Lỗi Phí)", x: midX, y: 112, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Phòng không hoàn hủy", toast: "Gói phòng giá ưu đãi Flash Sale chỉ hỗ trợ đổi ngày nhận phòng miễn phí!")
        addDock(pHot, active: 1)

        let pTr = PageCraft(id: "tr_trips", name: "Chuyến Đi", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTr.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTr.badge("Vé & Lịch Trình", x: midX, y: 27, w: 164, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pTr.frame(.voucherTicket, x: midX, y: 126, w: fullW, h: 92, radius: 16)
        pTr.badge("HAN ✈ PQC · VN215 · Cổng A12", x: pad + 178, y: 126, w: 214, h: 19, style: .plainText, tone: .onColor)
        addDock(pTr, active: 2)
        return [pHome.build(), pHot.build(), pTr.build()]
    }

    // A4. TET_LUNAR (TẾT ĐỎ VÀNG) — LỊCH VẠN NIÊN & GỬI LÌ XÌ TẾT
    static func buildTetLunarApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("calendar", "Lịch Tết", "tet_home"), ("gift.fill", "Lì Xì", "tet_lixi"), ("sparkles", "Chúc Tết", "tet_wish")]
            for (i, it) in items.enumerated() {
                let ix = cw / 3.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 3.0 - 4, h: 14, style: .plainText, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "tet_home", name: "Lịch Vạn Niên · Tết", contentHeight: 860, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("🏮 Lịch Tết Đinh Mùi 2027", x: midX, y: 27, w: 214, h: 22, style: .plainText, tone: .amber, pin: .top)
        pHome.frame(.heroCard, x: midX, y: 172, w: fullW, h: 196, accent: true, radius: 20)
        pHome.badge("ĐẾM NGƯỢC GIAO THỪA 🎆", x: midX, y: 102, w: 204, h: 20, style: .solidPill, tone: .amber)
        pHome.badge("42 Ngày · Đinh Mùi", x: midX, y: 156, w: 224, h: 34, style: .plainText, tone: .onColor)
        pHome.badge("25/12 Dương  ·  17/11 Âm Lịch (Ngày Hoàng Đạo)", x: midX, y: 204, w: fullW - 24, h: 16, style: .plainText, tone: .onColor)
        pHome.badge("Gửi Bao Lì Xì May Mắn 🧧", x: midX, y: 318, w: fullW, h: 48, style: .solidPill, tone: .amber, tap: .navigatePage, targetPage: "tet_lixi")
        pHome.badge("Bắn Thông Báo Lì Xì", x: midX, y: 378, w: fullW, h: 40, style: .outlinePill, tone: .red, tap: .showPushBanner, targetPage: "tet_lixi", altText: "🧧 Nhận Lì Xì +888.888đ!", altTone: .red, toast: "Chúc Mừng Năm Mới · An Khang Thịnh Vượng · Vạn Sự Như Ý!")
        addDock(pHome, active: 0)

        let pLixi = PageCraft(id: "tet_lixi", name: "Gửi Lì Xì", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pLixi.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pLixi.badge("🧧 Bao Lì Xì May Mắn", x: midX, y: 27, w: 196, h: 22, style: .plainText, tone: .amber, pin: .top)
        let lxId = pLixi.frame(.inputField, id: "tet_lx_in", x: midX, y: 98, w: fullW, h: 44, radius: 14, placeholder: "Nhập lời chúc năm mới...")
        pLixi.badge("Test Trống", x: pad + halfW / 2, y: 168, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: lxId, toast: "Viết 1 câu chúc Tết thật hay trước khi gửi lì xì nhé!")
        pLixi.badge("Gửi 888.888đ", x: cw - pad - halfW / 2, y: 168, w: halfW, h: 42, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "tet_home", altText: "Đang niêm phong Bao Lì Xì...", toast: "Đã gửi Bao Lì Xì 888.888đ 🧧✓")
        addDock(pLixi, active: 1)

        let pWish = PageCraft(id: "tet_wish", name: "Lời Chúc Tết", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pWish.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pWish.badge("Thiệp Chúc Tết AI", x: midX, y: 27, w: 176, h: 22, style: .plainText, tone: .amber, pin: .top)
        pWish.badge("Rút Quẻ Đầu Năm (Test Lượt)", x: midX, y: 108, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Đã hết lượt gieo quẻ hôm nay", toast: "Quay lại vào sáng Mùng 1 để nhận thêm 3 lượt gieo quẻ may mắn nhé!")
        addDock(pWish, active: 2)
        return [pHome.build(), pLixi.build(), pWish.build()]
    }

    // A5. NEUMORPH_SOFT & CLAY_3D — 3D SMART WIDGET HUB
    static func buildWidget3DApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 12.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("sun.max.fill", "Widgets", "w3_home"), ("gearshape.fill", "Tùy biến", "w3_set")]
            for (i, it) in items.enumerated() {
                let ix = cw / 2.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 2.0 - 4, h: 14, style: .plainText, tone: active == i ? .accent : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "w3_home", name: "3D Widget Hub", contentHeight: 820, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("3D Soft Widgets", x: pad + 82, y: 27, w: 158, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .accent, tap: .showPushBanner, targetPage: "w3_home", altText: "3D Hub · Đã đồng bộ Widget 120Hz", altTone: .accent, toast: "Toàn bộ Widget nổi khối 3D đã cập nhật trên Màn hình chính!", pin: .top)
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 142, w: halfW, h: 136, radius: 24, surface: .shadow)
        pHome.icon("sun.max.fill", x: pad + halfW / 2, y: 114, size: 32, tone: .amber)
        pHome.badge("23°C", x: pad + halfW / 2, y: 162, w: halfW - 12, h: 28, style: .plainText, tone: .neutral)
        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 142, w: halfW, h: 136, radius: 24, surface: .shadow)
        pHome.frame(.ringGauge, x: cw - pad - halfW / 2, y: 132, w: 72, h: 72, placeholder: "88")
        pHome.badge("88% Pin", x: cw - pad - halfW / 2, y: 184, w: halfW - 12, h: 16, style: .plainText, tone: .green)
        pHome.frame(.miniPlayerBar, x: midX, y: 266, w: fullW, h: 62, radius: 20, tap: .showLoadingThen, targetPage: "w3_home", altText: "Đang phát Chill Lo-Fi...", toast: "Playing Lo-Fi 3D Audio ✓")
        let w3InId = pHome.frame(.inputField, id: "w3_note_in", x: midX, y: 344, w: fullW, h: 46, radius: 18, placeholder: "Ghi chú nhanh trên Widget 3D...")
        pHome.badge("Test Trống", x: pad + halfW / 2, y: 410, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: w3InId, toast: "Nhập ghi chú trước khi ghim lên Widget!")
        pHome.badge("Xuất Widget (Test Pro)", x: cw - pad - halfW / 2, y: 410, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .showErrorAlert, altText: "Cần iOS 16+ WidgetKit", toast: "Nhấn giữ màn hình chính iPhone để thêm bộ 3D Widget này!")
        addDock(pHome, active: 0)

        let pSet = PageCraft(id: "w3_set", name: "Tùy Biến 3D", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pSet.badge("Độ Nổi Khối 3D", x: midX, y: 27, w: 164, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pSet.frame(.sliderThin, x: midX, y: 108, w: fullW, h: 24)
        addDock(pSet, active: 1)
        return [pHome.build(), pSet.build()]
    }

    // A6. BLUEPRINT_CAD (BẢN VẼ CAD) — TECHNICAL ENGINEERING BLUEPRINT STUDIO
    static func buildBlueprintCADApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let items = [("ruler.fill", "Bản Vẽ", "cad_home"), ("square.3.layers.3d", "Layers", "cad_layers")]
            for (i, it) in items.enumerated() {
                let ix = cw / 2.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .onColor : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 2.0 - 4, h: 14, style: .plainText, tone: active == i ? .onColor : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "cad_home", name: "CAD · Blueprint", contentHeight: 820, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("CAD // SPEC DWG-04", x: pad + 92, y: 27, w: 178, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("1:100", x: cw - pad - 34, y: 27, w: 56, h: 22, style: .outlinePill, tone: .onColor, tap: .showPushBanner, targetPage: "cad_home", altText: "CAD · Xuất file .DXF hoàn tất", altTone: .cyan, toast: "Bản vẽ kỹ thuật DWG-04 tỷ lệ 1:100 đã lưu thành công!", pin: .top)
        pHome.frame(.codeBlock, x: midX, y: 176, w: fullW, h: 204, accent: true, radius: 4)
        pHome.badge("AXIS X: 390.0mm  |  AXIS Y: 844.0mm", x: pad + 178, y: 112, w: fullW - 44, h: 16, style: .plainText, tone: .onColor)
        pHome.badge("TOLERANCE: ±0.02mm  |  GRID: 8.0pt", x: pad + 178, y: 148, w: fullW - 44, h: 16, style: .plainText, tone: .cyan)
        pHome.badge("LAYERS: 04 ACTIVE  |  STATUS: LOCKED", x: pad + 178, y: 184, w: fullW - 44, h: 16, style: .plainText, tone: .green)
        let cadInId = pHome.frame(.inputField, id: "cad_dim_in", x: midX, y: 314, w: fullW, h: 42, radius: 4, placeholder: "Nhập kích thước mm (vd: 120.5)...")
        pHome.badge("Test Sai Số", x: pad + halfW / 2, y: 376, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: cadInId, toast: "Sai số vượt quá ±0.02mm tiêu chuẩn CAD!")
        pHome.badge("Render 3D CAD", x: cw - pad - halfW / 2, y: 376, w: halfW, h: 40, style: .solidPill, tone: .onColor, tap: .showLoadingThen, targetPage: "cad_layers", altText: "Rendering Wireframe...", toast: "CAD Wireframe ready ✓")
        addDock(pHome, active: 0)

        let pLay = PageCraft(id: "cad_layers", name: "CAD Layers", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pLay.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pLay.badge("CAD LAYERS (4)", x: midX, y: 27, w: 150, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pLay.badge("Xuất DWG Pro (Test License)", x: midX, y: 108, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "CAD License Required", toast: "Xuất định dạng AutoCAD .DWG yêu cầu kích hoạt khóa kỹ sư!")
        addDock(pLay, active: 1)
        return [pHome.build(), pLay.build()]
    }

    // A7. BRUTAL (NEO-BRUTALIST) — CREATOR DIGITAL SHOP VIỀN ĐEN ĐẬM VÀNG CHÓI!
    static func buildBrutalistApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0; let fullW = cw - pad * 2; let midX = cw / 2.0; let halfW = (fullW - 10.0) / 2.0; let dockH = 56.0; let dockY = ch - dockH / 2.0
        func addDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .bold, pin: .bottom)
            let items = [("bolt.fill", "DROP", "br_home"), ("bag.fill", "SHOP", "br_shop")]
            for (i, it) in items.enumerated() {
                let ix = cw / 2.0 * (Double(i) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == i ? .neutral : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: cw / 2.0 - 4, h: 14, style: .plainText, tone: active == i ? .neutral : .muted, tap: active == i ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }
        let pHome = PageCraft(id: "br_home", name: "BRUTAL · DROP", contentHeight: 820, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .bold, pin: .top)
        pHome.badge("BRUTAL // SHOP", x: pad + 78, y: 27, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pHome.badge("LIVE DROP", x: cw - pad - 48, y: 27, w: 86, h: 24, style: .solidPill, tone: .red, tap: .showPushBanner, targetPage: "br_shop", altText: "BRUTAL · LIMITED DROP #09!", altTone: .amber, toast: "Chỉ còn 12 suất UI Kit Neo-Brutalist giá ưu đãi!", pin: .top)
        pHome.frame(.heroCard, x: midX, y: 152, w: fullW, h: 156, accent: true, radius: 4, border: .bold, tap: .navigatePage, targetPage: "br_shop")
        pHome.badge("NEO-BRUTALIST UI PACK", x: midX, y: 122, w: fullW - 24, h: 26, style: .plainText, tone: .neutral)
        pHome.badge("BUY NOW · $29", x: midX, y: 184, w: 164, h: 38, style: .solidPill, tone: .neutral, tap: .showLoadingThen, targetPage: "br_shop", altText: "PROCESSING ORDER...", toast: "ORDER CONFIRMED ✓")
        let brInId = pHome.frame(.inputField, id: "br_code_in", x: midX, y: 274, w: fullW, h: 44, radius: 4, border: .bold, placeholder: "MÃ GIẢM GIÁ (VD: BRUTAL50)...")
        pHome.badge("TEST MÃ LỖI", x: pad + halfW / 2, y: 336, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: brInId, toast: "MÃ GIẢM GIÁ KHÔNG HỢP LỆ!")
        pHome.badge("HẾT HÀNG (TEST)", x: cw - pad - halfW / 2, y: 336, w: halfW, h: 42, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "SOLD OUT #09!", toast: "Phiên bản giới hạn #09 đã bán hết sạch trong 2 phút!")
        addDock(pHome, active: 0)

        let pShop = PageCraft(id: "br_shop", name: "BRUTAL STORE", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pShop.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .bold, pin: .top)
        pShop.badge("ALL DROPS", x: midX, y: 27, w: 120, h: 22, style: .plainText, tone: .neutral, pin: .top)
        addDock(pShop, active: 1)
        return [pHome.build(), pShop.build()]
    }
}
