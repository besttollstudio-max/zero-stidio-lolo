import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // W. TRADINGVIEW iOS 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (WATCHLIST · SUPERCHART · ALERTS · IDEAS!)
    // =========================================================================
    static func buildTradingViewApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addTVDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("star.fill", "Theo dõi", "tv_watch"),
                ("chart.line.uptrend.xyaxis", "Biểu đồ", "tv_chart"),
                ("sparkles", "Ý tưởng", "tv_ideas"),
                ("bell.badge.fill", "Cảnh báo", "tv_alerts"),
                ("slider.horizontal.3", "Lọc mã", "tv_screener")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. DANH SÁCH THEO DÕI (CHUẨN TRADINGVIEW WATCHLIST!)
        let pWatch = PageCraft(id: "tv_watch", name: "Watchlist", contentHeight: 940, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pWatch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pWatch.badge("Watchlist chính ▾", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pWatch.icon("plus.circle.fill", x: cw - pad - 18, y: 27, size: 21, tone: .accent, tap: .openSheet, targetPage: "tv_sh_alert", pin: .top)

        let wTabs = ["Crypto", "Vàng XAU", "Chứng khoán", "VN30", "Forex"]
        for (i, wt) in wTabs.enumerated() {
            pWatch.badge(wt, x: pad + 52.0 + Double(i) * 102.0, y: 78, w: 94, h: 26, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tv_w_tabs", radio: "tv_wt_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        // Thẻ Chỉ Số Nhanh (VN-INDEX · BTC · XAU)
        let idxW = (fullW - 16) / 3.0
        let miniIdx = [("BTCUSD", "96,420", "+3.4%", true), ("XAUUSD", "2,648", "+0.8%", true), ("NVDA", "142.8", "-0.6%", false)]
        for (i, mi) in miniIdx.enumerated() {
            let ix = pad + Double(i) * (idxW + 8) + idxW / 2.0
            pWatch.frame(.kpiThirdTile, x: ix, y: 140, w: idxW, h: 68, radius: 10, tap: .navigatePage, targetPage: "tv_chart")
            pWatch.badge(mi.0, x: ix, y: 120, w: idxW - 8, h: 15, style: .plainText, tone: .muted)
            pWatch.badge(mi.1, x: ix, y: 140, w: idxW - 8, h: 18, style: .plainText, tone: .onColor)
            pWatch.badge(mi.2, x: ix, y: 160, w: idxW - 14, h: 15, style: .plainText, tone: mi.3 ? .green : .red)
        }

        let watchRows: [(String, String, String, String, Bool)] = [
            ("BTCUSDT", "BINANCE · Crypto", "96,420.5", "+3.42%", true),
            ("XAUUSD", "OANDA · Gold Spot", "2,648.40", "+0.84%", true),
            ("ETHUSDT", "BINANCE · Crypto", "3,482.10", "+2.18%", true),
            ("AAPL", "NASDAQ · Stock", "254.60", "+1.12%", true),
            ("EURUSD", "FXCM · Forex", "1.0428", "-0.31%", false),
            ("SOLUSDT", "BINANCE · Crypto", "218.65", "-1.24%", false)
        ]
        for (i, wr) in watchRows.enumerated() {
            let wy = 228.0 + Double(i) * 76.0
            pWatch.frame(.richRow, x: midX, y: wy, w: fullW, h: 66, radius: 10, tap: .navigatePage, targetPage: "tv_chart")
            pWatch.badge(wr.0, x: pad + 54, y: wy - 10, w: 94, h: 18, style: .plainText, tone: .onColor)
            pWatch.badge(wr.1, x: pad + 72, y: wy + 11, w: 130, h: 14, style: .plainText, tone: .muted)
            pWatch.badge(wr.2, x: midX + 34, y: wy, w: 84, h: 18, style: .plainText, tone: .onColor)
            pWatch.badge(wr.3, x: cw - pad - 42, y: wy, w: 68, h: 28, style: .solidPill, tone: wr.4 ? .green : .red)
        }
        addTVDock(pWatch, active: 0)

        // 2. SUPERCHART TOÀN MÀN HÌNH (BUY/SELL SPREAD · NẾN LỚN · CHỈ BÁO EMA/RSI · TIMEFRAMES!)
        let pChart = PageCraft(id: "tv_chart", name: "Superchart", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pChart.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pChart.badge("BTCUSDT · 1H", x: pad + 68, y: 27, w: 128, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pChart.badge("Chỉ báo (3)", x: cw - pad - 96, y: 27, w: 84, h: 24, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "tv_sh_ind", pin: .top)
        pChart.icon("bell.badge.fill", x: cw - pad - 20, y: 27, size: 19, tone: .amber, tap: .openSheet, targetPage: "tv_sh_alert", pin: .top)

        // Floating Sell / Buy Paper Trading Spread Buttons (Đặc Trưng TradingView!)
        pChart.badge("SELL · 96,419", x: pad + halfW / 2, y: 82, w: halfW, h: 36, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "tv_chart", altText: "Vào lệnh SHORT Paper...", toast: "Khớp SHORT BTCUSDT @ 96,419 ✓")
        pChart.badge("BUY · 96,421", x: cw - pad - halfW / 2, y: 82, w: halfW, h: 36, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "tv_chart", altText: "Vào lệnh LONG Paper...", toast: "Khớp LONG BTCUSDT @ 96,421 ✓")

        pChart.badge("EMA 20: 95,840   ·   RSI(14): 64.2   ·   Vol: 42.8K", x: midX, y: 120, w: fullW, h: 16, style: .plainText, tone: .cyan)
        pChart.frame(.candleChart, x: midX, y: 292, w: fullW, h: 312, radius: 10)

        let tvTfs = ["1m", "5m", "15m", "1H", "4H", "1D", "1W"]
        for (i, tf) in tvTfs.enumerated() {
            pChart.badge(tf, x: pad + 28.0 + Double(i) * 52.0, y: 474, w: 44, h: 26, style: i == 3 ? .solidPill : .softPill, tone: .accent, hScroll: "tv_c_tfs", radio: "tv_ctf_r", isDefault: i == 3, altStyle: i == 3 ? .softPill : .solidPill)
        }
        pChart.frame(.sparklineChart, x: midX, y: 552, w: fullW, h: 86, accent: true, radius: 10)
        addTVDock(pChart, active: 1)

        // 3. Ý TƯỞNG PHÂN TÍCH · 4. CẢNH BÁO GIÁ · 5. BỘ LỌC MÃ · 6. PRO PLAN
        let pIdeas = PageCraft(id: "tv_ideas", name: "Ý Tưởng", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pIdeas.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pIdeas.badge("Ý tưởng giao dịch", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let ideas = [("BTCUSDT · Phá vỡ tam giác tăng", "LONG · Mục tiêu $104,000", true), ("XAUUSD · Hỗ trợ khung 4H", "LONG · Vàng tích lũy mạnh", true), ("DXY · Kháng cự vùng 108.5", "SHORT · Áp lực điều chỉnh", false)]
        for (i, idItem) in ideas.enumerated() {
            let iy = 114.0 + Double(i) * 102.0
            pIdeas.frame(.heroCard, x: midX, y: iy, w: fullW, h: 90, radius: 12, tap: .navigatePage, targetPage: "tv_chart")
            pIdeas.badge(idItem.2 ? "LONG" : "SHORT", x: pad + 44, y: iy - 22, w: 62, h: 20, style: .solidPill, tone: idItem.2 ? .green : .red)
            pIdeas.badge(idItem.0, x: pad + 178, y: iy - 22, w: 196, h: 18, style: .plainText, tone: .onColor)
            pIdeas.badge(idItem.1, x: pad + 132, y: iy + 14, w: 244, h: 16, style: .plainText, tone: .muted)
        }
        addTVDock(pIdeas, active: 2)

        let pAlerts = PageCraft(id: "tv_alerts", name: "Cảnh Báo Giá", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAlerts.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAlerts.badge("Cảnh báo giá (3)", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAlerts.badge("Test Chuông", x: cw - pad - 54, y: 27, w: 96, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "tv_chart", altText: "TradingView · BTCUSDT cắt lên 96,500!", altTone: .green, toast: "Cảnh báo giá BTCUSDT khung 1H vừa kích hoạt!", pin: .top)
        let alRows = [("BTCUSDT > 96,500", "Đang chạy · 1H"), ("XAUUSD > 2,660", "Đang chạy · 4H"), ("ETHUSDT < 3,300", "Tạm dừng · 1D")]
        for (i, ar) in alRows.enumerated() {
            let ay = 104.0 + Double(i) * 76.0
            pAlerts.frame(.richRow, x: midX, y: ay, w: fullW, h: 66, radius: 12)
            pAlerts.badge(ar.0, x: pad + 92, y: ay - 10, w: 164, h: 19, style: .plainText, tone: .onColor)
            pAlerts.badge(ar.1, x: pad + 82, y: ay + 12, w: 144, h: 15, style: .plainText, tone: .muted)
            pAlerts.frame(.switchToggle, x: cw - pad - 36, y: ay, w: 48, h: 26, accent: i < 2, toggled: i < 2, tap: .toggleState)
        }
        pAlerts.badge("+ Tạo Cảnh Báo Giá Mới", x: midX, y: 348, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "tv_sh_alert")
        addTVDock(pAlerts, active: 3)

        let pScr = PageCraft(id: "tv_screener", name: "Bộ Lọc Mã", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pScr.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScr.badge("Bộ lọc Crypto / Cổ phiếu", x: pad + 108, y: 27, w: 208, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pScr.badge("Gói TradingView Pro+", x: midX, y: 102, w: fullW, h: 44, style: .outlinePill, tone: .amber, tap: .showErrorAlert, altText: "Giới hạn 3 chỉ báo gói Miễn phí", toast: "Nâng cấp TradingView Essential để mở 5 chỉ báo trên 1 biểu đồ và 20 cảnh báo giá!")
        addTVDock(pScr, active: 4)

        let pPro = PageCraft(id: "tv_pro", name: "Tài Khoản", builtHeight: ch, topBleed: true, bottomBleed: true)
        pPro.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pPro.badge("TradingView Pro", x: midX, y: 27, w: 150, h: 20, style: .plainText, tone: .onColor, pin: .top)
        addTVDock(pPro, active: 4)

        // 2 BẢNG TRƯỢT
        let shInd = PageCraft(id: "tv_sh_ind", name: "Chỉ Báo Kỹ Thuật", kind: .sheet, sheetHeight: 300)
        shInd.badge("Indicators & Strategies", x: pad + 102, y: 32, w: 192, h: 20, style: .plainText, tone: .onColor)
        shInd.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let inds = ["EMA 20 / 50 / 200 Ribbon", "RSI (14) Divergence", "MACD Histogram"]
        for (i, ind) in inds.enumerated() {
            let iy = 92.0 + Double(i) * 54.0
            shInd.frame(.singleRow, x: midX, y: iy, w: fullW, h: 46, radius: 10)
            shInd.badge(ind, x: pad + 114, y: iy, w: 204, h: 17, style: .plainText, tone: .onColor)
            shInd.frame(.switchToggle, x: cw - pad - 36, y: iy, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        }

        let shAl = PageCraft(id: "tv_sh_alert", name: "Tạo Cảnh Báo", kind: .sheet, sheetHeight: 300)
        shAl.badge("Tạo Cảnh Báo BTCUSDT", x: pad + 102, y: 32, w: 192, h: 20, style: .plainText, tone: .onColor)
        shAl.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let tvAlInId = shAl.frame(.inputField, id: "tv_alert_px", x: midX, y: 98, w: fullW, h: 44, radius: 10, placeholder: "Mức giá kích hoạt (vd: 98,000)...")
        shAl.badge("Trống (Test lỗi)", x: pad + halfW / 2, y: 178, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: tvAlInId, toast: "Nhập mức giá hợp lệ để đặt cảnh báo!")
        shAl.badge("Lưu Cảnh Báo", x: cw - pad - halfW / 2, y: 178, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã lưu cảnh báo giá BTCUSDT ✓")

        return [
            pWatch.build(), pChart.build(), pIdeas.build(), pAlerts.build(), pScr.build(), pPro.build(),
            shInd.build(), shAl.build()
        ]
    }
}
