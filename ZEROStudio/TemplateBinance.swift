import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // U. BINANCE PRO 1-1 — 6 MÀN HÌNH + 3 BẢNG TRƯỢT (SPOT · SỔ LỆNH · NẾN OHLC · FUTURES 20x!)
    // =========================================================================
    static func buildBinanceApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addBinanceDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "bn_home"),
                ("chart.line.uptrend.xyaxis", "Thị trường", "bn_markets"),
                ("arrow.left.arrow.right", "Giao dịch", "bn_trade"),
                ("flame.fill", "Futures", "bn_futures"),
                ("wallet.pass.fill", "Tài sản", "bn_assets")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ BINANCE PRO (TÌM COIN · TỔNG TÀI SẢN + NẠP VÀNG · LƯỚI 4 LỐI TẮT · TOP COIN!)
        // =====================================================================
        let pHome = PageCraft(
            id: "bn_home", name: "Binance · Home",
            contentHeight: 1120, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.icon("bitcoinsign.circle.fill", x: pad + 14, y: 27, size: 22, tone: .accent, pin: .top)
        pHome.frame(.searchBar, x: pad + 38 + (fullW - 118) / 2.0, y: 27, w: fullW - 118, h: 34, border: .none, surface: .sunken, pin: .top, placeholder: "🔥 BTC · ETH · SOL")
        pHome.icon("qrcode.viewfinder", x: cw - pad - 52, y: 27, size: 19, tone: .neutral, tap: .openSheet, targetPage: "bn_sh_deposit", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 19, tone: .neutral, tap: .showPushBanner, targetPage: "bn_chart", altText: "Binance · BTC vượt mốc $96,500!", altTone: .green, toast: "BTC/USDT +3.42% trong 24h · Chạm để xem biểu đồ nến", pin: .top)
        pHome.badge("3", x: cw - pad - 8, y: 17, w: 16, h: 16, style: .counterDot, tone: .red, pin: .top)

        // Tổng Giá Trị Ước Tính (BTC/USD) + Nút Nạp Vàng Đặc Trưng Binance!
        pHome.frame(.heroCard, x: midX, y: 122, w: fullW, h: 112, radius: 14)
        pHome.badge("Tổng giá trị ước tính (USDT)", x: pad + 106, y: 88, w: 194, h: 16, style: .plainText, tone: .muted)
        let bnBalId = pHome.badge("$128,450.20", id: "bn_home_bal", x: pad + 88, y: 120, w: 162, h: 28, style: .plainText, tone: .neutral, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 178, y: 120, size: 18, tone: .muted, tap: .toggleState, targetPiece: bnBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("Nạp tiền", x: cw - pad - 50, y: 118, w: 86, h: 32, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bn_sh_deposit")
        pHome.badge("PNL hôm nay: +$4,120.50 (+3.31%)", x: pad + 124, y: 154, w: 236, h: 18, style: .plainText, tone: .green)

        // Lưới 4 Lối Tắt Nhanh Binance
        let qStep = fullW / 4.0
        let bnShort: [(String, String, StudioSemanticTone, String)] = [
            ("arrow.down.circle.fill", "Nạp Crypto", .accent, "bn_sh_deposit"),
            ("person.2.fill", "P2P VNĐ", .green, "bn_trade"),
            ("sparkles", "Simple Earn", .amber, "bn_assets"),
            ("chart.bar.fill", "Biểu đồ", .cyan, "bn_chart")
        ]
        for (i, s) in bnShort.enumerated() {
            let sx = pad + qStep * (Double(i) + 0.5)
            let isSh = s.3.hasPrefix("bn_sh")
            pHome.frame(.iconBoxSmall, x: sx, y: 214, w: 46, h: 46, radius: 13, border: .none, surface: .sunken, tap: isSh ? .openSheet : .navigatePage, targetPage: s.3)
            pHome.icon(s.0, x: sx, y: 214, size: 20, tone: s.2)
            pHome.badge(s.1, x: sx, y: 248, w: qStep - 2, h: 15, style: .plainText, tone: .neutral)
        }

        // Thẻ Biểu Đồ Nến Mini BTC/USDT
        pHome.badge("BTC / USDT · $96,420.50", x: pad + 98, y: 286, w: 192, h: 20, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "bn_chart")
        pHome.badge("+3.42%", x: cw - pad - 40, y: 286, w: 68, h: 22, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "bn_chart")
        pHome.frame(.candleChart, x: midX, y: 382, w: fullW, h: 156, radius: 14, tap: .navigatePage, targetPage: "bn_chart")

        // Tab Lọc Coin Hot / Tăng Giá / Khối Lượng
        let mTabs = ["Phổ biến", "Tăng mạnh", "Mới niêm yết", "Vol 24h"]
        for (i, mt) in mTabs.enumerated() {
            pHome.badge(mt, x: pad + 52.0 + Double(i) * 102.0, y: 486, w: 94, h: 26, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "bn_h_tabs", radio: "bn_ht_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        let coins: [(String, String, String, String, Bool)] = [
            ("BTC / USDT", "Vol 42.8B", "96,420.5", "+3.42%", true),
            ("ETH / USDT", "Vol 18.4B", "3,482.10", "+2.18%", true),
            ("BNB / USDT", "Vol 2.9B", "712.40", "+4.85%", true),
            ("SOL / USDT", "Vol 6.1B", "218.65", "-1.24%", false),
            ("TON / USDT", "Vol 890M", "6.420", "+5.60%", true)
        ]
        for (i, c) in coins.enumerated() {
            let cy = 544.0 + Double(i) * 72.0
            pHome.frame(.richRow, x: midX, y: cy, w: fullW, h: 62, radius: 12, tap: .navigatePage, targetPage: "bn_chart")
            pHome.badge(c.0, x: pad + 62, y: cy - 10, w: 108, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(c.1, x: pad + 52, y: cy + 11, w: 86, h: 14, style: .plainText, tone: .muted)
            pHome.badge(c.2, x: midX + 26, y: cy, w: 88, h: 19, style: .plainText, tone: .neutral)
            pHome.badge(c.3, x: cw - pad - 44, y: cy, w: 72, h: 28, style: .solidPill, tone: c.4 ? .green : .red)
        }
        pHome.badge("Xem toàn bộ Thị trường >", x: midX, y: 924, w: fullW, h: 40, style: .outlinePill, tone: .accent, tap: .navigatePage, targetPage: "bn_markets")
        addBinanceDock(pHome, active: 0)

        // =====================================================================
        // 2. GIAO DỊCH SPOT 1-1 (SỔ LỆNH TRÁI .orderBookCard + KHUNG ĐẶT LỆNH MUA/BÁN PHẢI!)
        // =====================================================================
        let pTrade = PageCraft(id: "bn_trade", name: "Spot Trade", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTrade.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTrade.badge("BTC/USDT ▾", x: pad + 66, y: 27, w: 124, h: 22, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "bn_sh_pairs", pin: .top)
        pTrade.badge("+3.42%", x: pad + 158, y: 27, w: 62, h: 22, style: .softPill, tone: .green, pin: .top)
        pTrade.icon("chart.bar.fill", x: cw - pad - 20, y: 27, size: 19, tone: .accent, tap: .navigatePage, targetPage: "bn_chart", pin: .top)

        // Trái: Sổ Lệnh Mua/Bán Thật (.orderBookCard)
        let leftW = fullW * 0.44
        let rightW = fullW - leftW - 10.0
        let leftX = pad + leftW / 2.0
        let rightX = cw - pad - rightW / 2.0

        pTrade.frame(.orderBookCard, x: leftX, y: 224, w: leftW, h: 312, radius: 12)

        // Phải: Bảng Đặt Lệnh Spot (Mua | Bán · Limit · Giá · SL · Slider % · Nút Mua BTC!)
        let bnOrderBtnId = "bn_spot_btn"
        let halfR = (rightW - 6.0) / 2.0
        pTrade.badge("Mua", x: rightX - rightW / 2.0 + halfR / 2.0, y: 84, w: halfR, h: 32, style: .solidPill, tone: .green, targetPiece: bnOrderBtnId, altTone: .muted, radio: "bn_side_r", isDefault: true, altStyle: .softPill, syncText: "Mua BTC")
        pTrade.badge("Bán", x: rightX + rightW / 2.0 - halfR / 2.0, y: 84, w: halfR, h: 32, style: .softPill, tone: .red, targetPiece: bnOrderBtnId, altTone: .red, radio: "bn_side_r", isDefault: false, altStyle: .solidPill, syncText: "Bán BTC")

        pTrade.frame(.segmentedBar, x: rightX, y: 128, w: rightW, h: 34, placeholder: "Limit|Market")
        let bnPriceInId = pTrade.frame(.inputField, id: "bn_price_in", x: rightX, y: 174, w: rightW, h: 38, radius: 9, placeholder: "Giá: 96,420.5")
        pTrade.frame(.inputField, x: rightX, y: 220, w: rightW, h: 38, radius: 9, placeholder: "Số lượng (BTC)")
        pTrade.frame(.sliderThin, x: rightX, y: 262, w: rightW, h: 22)
        pTrade.badge("Khả dụng: 24,500 USDT", x: rightX, y: 292, w: rightW, h: 16, style: .plainText, tone: .muted)
        pTrade.badge("Mua BTC", id: bnOrderBtnId, x: rightX, y: 332, w: rightW, h: 42, style: .solidPill, tone: .green, tap: .openSheet, targetPage: "bn_sh_confirm")
        pTrade.badge("Thử giá sai", x: rightX, y: 374, w: rightW, h: 24, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: bnPriceInId, toast: "Giá đặt lệnh vượt biên độ ±10% cho phép!")

        // Lệnh Đang Mở
        pTrade.badge("Lệnh đang mở (1)", x: pad + 72, y: 424, w: 140, h: 19, style: .plainText, tone: .neutral)
        pTrade.frame(.richRow, x: midX, y: 482, w: fullW, h: 74, radius: 12)
        pTrade.badge("MUA LIMIT · BTC/USDT", x: pad + 102, y: 464, w: 184, h: 18, style: .plainText, tone: .green)
        pTrade.badge("Giá: 94,500 · SL: 0.15 BTC · 0%", x: pad + 124, y: 492, w: 228, h: 15, style: .plainText, tone: .muted)
        pTrade.badge("Hủy", x: cw - pad - 34, y: 482, w: 52, h: 26, style: .outlinePill, tone: .red, tap: .showToast, toast: "Đã hủy lệnh Limit BTC/USDT ✓")
        addBinanceDock(pTrade, active: 2)

        // =====================================================================
        // 3. BIỂU ĐỒ NẾN OHLC FULL (.candleChart + CHỌN KHUNG GIỜ NHẢY GIÁ!)
        // =====================================================================
        let pChart = PageCraft(id: "bn_chart", name: "Biểu Đồ Nến", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        pChart.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChart.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pChart.badge("BTC / USDT", x: midX, y: 27, w: 132, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pChart.icon("star", x: cw - pad - 18, y: 27, size: 19, tone: .muted, tap: .toggleState, altSymbol: "star.fill", altTone: .amber, pin: .top)

        let bnPxId = "bn_chart_px"
        pChart.badge("96,420.50", id: bnPxId, x: pad + 78, y: 84, w: 152, h: 30, style: .plainText, tone: .green)
        pChart.badge("≈ $96,420 · +3.42%", x: pad + 88, y: 112, w: 168, h: 16, style: .plainText, tone: .green)
        pChart.badge("Cao 24h: 97,180", x: cw - pad - 68, y: 82, w: 128, h: 15, style: .plainText, tone: .muted)
        pChart.badge("Thấp 24h: 92,840", x: cw - pad - 68, y: 104, w: 128, h: 15, style: .plainText, tone: .muted)

        let tfs = [("15m", "96,420.50"), ("1H", "96,485.00"), ("4H", "96,610.20"), ("1D", "96,420.50"), ("1W", "96,950.00")]
        for (i, tf) in tfs.enumerated() {
            pChart.badge(tf.0, x: pad + 34.0 + Double(i) * 68.0, y: 146, w: 58, h: 26, style: i == 1 ? .solidPill : .softPill, tone: .accent, targetPiece: bnPxId, hScroll: "bn_tfs", radio: "bn_tf_r", isDefault: i == 1, altStyle: i == 1 ? .softPill : .solidPill, syncText: tf.1)
        }
        pChart.frame(.candleChart, x: midX, y: 288, w: fullW, h: 234, radius: 12)
        pChart.frame(.orderBookCard, x: midX, y: 526, w: fullW, h: 196, radius: 12)

        pChart.badge("Mua BTC", x: pad + halfW / 2, y: dockY - 56, w: halfW, h: 44, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "bn_trade", pin: .bottom)
        pChart.badge("Bán BTC", x: cw - pad - halfW / 2, y: dockY - 56, w: halfW, h: 44, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "bn_trade", pin: .bottom)
        addBinanceDock(pChart, active: 1)

        // =====================================================================
        // 4. THỊ TRƯỜNG · 5. FUTURES 20x · 6. TÀI SẢN VÍ
        // =====================================================================
        let pMkt = PageCraft(id: "bn_markets", name: "Thị Trường", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pMkt.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pMkt.badge("Thị trường", x: pad + 56, y: 22, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pMkt.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm cặp BTC, ETH, SOL, PEPE...")
        pMkt.frame(.segmentedBar, x: midX, y: 112, w: fullW, h: 38, placeholder: "Yêu thích|Spot|Futures")
        for (i, c) in coins.enumerated() {
            let cy = 182.0 + Double(i) * 76.0
            pMkt.frame(.richRow, x: midX, y: cy, w: fullW, h: 64, radius: 12, tap: .navigatePage, targetPage: "bn_chart")
            pMkt.badge(c.0, x: pad + 62, y: cy - 10, w: 108, h: 18, style: .plainText, tone: .neutral)
            pMkt.badge(c.1, x: pad + 52, y: cy + 11, w: 86, h: 14, style: .plainText, tone: .muted)
            pMkt.badge(c.2, x: midX + 26, y: cy, w: 88, h: 19, style: .plainText, tone: .neutral)
            pMkt.badge(c.3, x: cw - pad - 44, y: cy, w: 72, h: 28, style: .solidPill, tone: c.4 ? .green : .red)
        }
        addBinanceDock(pMkt, active: 1)

        let pFut = PageCraft(id: "bn_futures", name: "Futures 20x", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pFut.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pFut.badge("BTCUSDT Vĩnh cửu", x: pad + 88, y: 27, w: 170, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pFut.badge("Cross 20x", x: cw - pad - 48, y: 27, w: 84, h: 24, style: .softPill, tone: .amber, pin: .top)

        pFut.frame(.heroCard, x: midX, y: 162, w: fullW, h: 184, radius: 14)
        pFut.badge("LONG 20x · BTCUSDT", x: pad + 88, y: 94, w: 162, h: 22, style: .solidPill, tone: .green)
        pFut.badge("+$2,840.50 (+142.8%)", x: pad + 118, y: 134, w: 218, h: 24, style: .plainText, tone: .green)
        pFut.badge("Giá vào: 89,600  |  Giá đánh dấu: 96,420", x: pad + 148, y: 166, w: fullW - 28, h: 16, style: .plainText, tone: .muted)
        pFut.badge("Chốt lời / Cắt lỗ", x: pad + halfW / 2, y: 214, w: halfW - 10, h: 36, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã đặt TP: $102,000 · SL: $92,000 ✓")
        pFut.badge("Đóng Vị Thế", x: cw - pad - halfW / 2, y: 214, w: halfW - 10, h: 36, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "bn_assets", altText: "Đang chốt lãi +$2,840.50...", toast: "Đã đóng vị thế LONG BTCUSDT ✓")
        pFut.frame(.candleChart, x: midX, y: 374, w: fullW, h: 186, radius: 14)
        addBinanceDock(pFut, active: 3)

        let pAss = PageCraft(id: "bn_assets", name: "Tài Sản Ví", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAss.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAss.badge("Ví Tài Sản", x: pad + 56, y: 27, w: 108, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAss.frame(.segmentedBar, x: midX, y: 80, w: fullW, h: 36, placeholder: "Tổng quan|Spot|Futures|Earn")
        pAss.frame(.heroCard, x: midX, y: 166, w: fullW, h: 112, radius: 14)
        pAss.badge("$128,450.20", x: pad + 88, y: 142, w: 164, h: 28, style: .plainText, tone: .neutral)
        pAss.badge("Nạp", x: pad + 44, y: 188, w: 72, h: 30, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "bn_sh_deposit")
        pAss.badge("Rút", x: pad + 126, y: 188, w: 72, h: 30, style: .outlinePill, tone: .neutral, tap: .showErrorAlert, altText: "Xác thực 2FA Google Authenticator", toast: "Vui lòng nhập mã 2FA và Email OTP để rút tài sản khỏi ví Spot!")
        pAss.badge("Chuyển", x: pad + 212, y: 188, w: 80, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Chuyển nội bộ Spot ↔ Futures 0đ phí")
        let bals = [("BTC · Bitcoin", "0.9500 BTC · $91,599"), ("USDT · Tether", "24,500.00 USDT"), ("BNB · Build", "17.34 BNB · $12,351")]
        for (i, b) in bals.enumerated() {
            let by = 264.0 + Double(i) * 72.0
            pAss.frame(.richRow, x: midX, y: by, w: fullW, h: 62, radius: 12, tap: .navigatePage, targetPage: "bn_trade")
            pAss.badge(b.0, x: pad + 88, y: by - 10, w: 158, h: 18, style: .plainText, tone: .neutral)
            pAss.badge(b.1, x: pad + 114, y: by + 11, w: 204, h: 15, style: .plainText, tone: .accent)
        }
        addBinanceDock(pAss, active: 4)

        // 3 BẢNG TRƯỢT
        let shDep = PageCraft(id: "bn_sh_deposit", name: "Nạp USDT QR", kind: .sheet, sheetHeight: 330)
        shDep.badge("Nạp USDT · Mạng TRC20", x: pad + 104, y: 32, w: 196, h: 20, style: .plainText, tone: .neutral)
        shDep.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shDep.frame(.qrMiniBox, x: midX, y: 136, w: 148, h: 148)
        shDep.badge("TQx9...8aK4 (TRC20)", x: midX, y: 232, w: 184, h: 22, style: .softPill, tone: .accent)
        shDep.badge("Sao chép địa chỉ ví", x: midX, y: 278, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã sao chép địa chỉ ví USDT TRC20 ✓")

        let shConf = PageCraft(id: "bn_sh_confirm", name: "Xác Nhận Lệnh", kind: .sheet, sheetHeight: 300)
        shConf.badge("Xác nhận lệnh Spot", x: pad + 86, y: 32, w: 160, h: 20, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shConf.badge("MUA 0.15 BTC @ $96,420.50", x: midX, y: 94, w: fullW - 12, h: 26, style: .softPill, tone: .green)
        shConf.badge("Thử lỗi thiếu số dư", x: pad + halfW / 2, y: 178, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Số dư USDT không đủ", toast: "Cần thêm 1,463 USDT trong ví Spot để khớp lệnh 0.15 BTC!")
        shConf.badge("Khớp Lệnh Ngay", x: cw - pad - halfW / 2, y: 178, w: halfW, h: 42, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "bn_assets", altText: "Đang khớp lệnh trên sàn...", toast: "Đã khớp lệnh MUA 0.15 BTC thành công ✓")

        let shPairs = PageCraft(id: "bn_sh_pairs", name: "Chọn Cặp Coin", kind: .sheet, sheetHeight: 280)
        shPairs.badge("Chọn cặp giao dịch", x: pad + 86, y: 32, w: 162, h: 20, style: .plainText, tone: .neutral)
        shPairs.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let pairs = ["BTC / USDT · $96,420", "ETH / USDT · $3,482", "SOL / USDT · $218.65"]
        for (i, pr) in pairs.enumerated() {
            let py = 92.0 + Double(i) * 54.0
            shPairs.frame(.singleRow, x: midX, y: py, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Đã chọn cặp \(pr)")
            shPairs.badge(pr, x: pad + 114, y: py, w: 196, h: 18, style: .plainText, tone: .neutral)
            shPairs.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: py, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "bn_pr_r", isDefault: i == 0)
        }

        return [
            pHome.build(), pTrade.build(), pChart.build(), pMkt.build(), pFut.build(), pAss.build(),
            shDep.build(), shConf.build(), shPairs.build()
        ]
    }
}
