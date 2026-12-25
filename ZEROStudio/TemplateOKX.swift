import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // V. OKX WEB3 & EXCHANGE 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (SÀN | WEB3 · DEX SWAP · COPY TRADE!)
    // =========================================================================
    static func buildOKXApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addOKXDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "OKX", "okx_home"),
                ("sparkles", "Khám phá", "okx_discover"),
                ("arrow.2.squarepath", "Giao dịch", "okx_swap"),
                ("chart.bar.fill", "Thị trường", "okx_trade"),
                ("wallet.pass.fill", "Tài sản", "okx_assets")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. TRANG CHỦ OKX (ĐEN TUYỀN · CÔNG TẮC SÀN | WEB3 TRÊN ĐẦU · ĐƯỜNG GIÁ SPARKLINE!)
        let pHome = PageCraft(id: "okx_home", name: "OKX · Home", contentHeight: 1060, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarSmall, x: pad + 16, y: 27, w: 32, h: 32, tap: .openSheet, targetPage: "okx_sh_net", pin: .top)
        pHome.frame(.segmentedBar, x: midX, y: 27, w: 172, h: 32, pin: .top, placeholder: "Sàn OKX|Ví Web3")
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "okx_swap", altText: "OKX Web3 · Swap 0% phí Gas!", altTone: .green, toast: "Khuyến mãi Swap DEX đa chuỗi Solana & Base miễn phí Gas hôm nay", pin: .top)

        pHome.badge("Tổng tài sản (USD)", x: pad + 78, y: 82, w: 148, h: 16, style: .plainText, tone: .muted)
        let okxBalId = pHome.badge("$54,820.90", id: "okx_bal_val", x: pad + 88, y: 114, w: 168, h: 32, style: .plainText, tone: .onColor, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 182, y: 114, size: 18, tone: .muted, tap: .toggleState, targetPiece: okxBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+$1,920.40 (+3.63%) hôm nay", x: pad + 114, y: 146, w: 220, h: 17, style: .plainText, tone: .accent)

        // 3 Nút Viên Thuốc Đen-Trắng-Neon Chuẩn OKX
        let b3 = (fullW - 16) / 3.0
        pHome.badge("Nạp tiền", x: pad + b3 / 2.0, y: 194, w: b3, h: 38, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "okx_sh_buy")
        pHome.badge("DEX Swap", x: midX, y: 194, w: b3, h: 38, style: .outlinePill, tone: .onColor, tap: .navigatePage, targetPage: "okx_swap")
        pHome.badge("Earn 12%", x: cw - pad - b3 / 2.0, y: 194, w: b3, h: 38, style: .outlinePill, tone: .onColor, tap: .navigatePage, targetPage: "okx_earn")

        // Biểu Đồ Sparkline Danh Mục
        pHome.frame(.sparklineChart, x: midX, y: 288, w: fullW, h: 112, accent: true, radius: 14, tap: .navigatePage, targetPage: "okx_trade")

        // Dải Copy Trading Top Lead Traders (Vuốt Ngang)
        pHome.badge("Copy Trading nổi bật", x: pad + 82, y: 374, w: 162, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Tất cả >", x: cw - pad - 34, y: 374, w: 64, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "okx_discover")
        let traders = [("AlphaQuant_VN", "+284% ROI · 30D"), ("SolWhale_Pro", "+196% ROI · 30D"), ("ZeroScalp_AI", "+142% ROI · 30D")]
        for (i, tr) in traders.enumerated() {
            let tx = pad + 92.0 + Double(i) * 194.0
            pHome.frame(.bentoSquare, x: tx, y: 452, w: 184, h: 108, radius: 14, tap: .navigatePage, targetPage: "okx_discover", hScroll: "okx_traders")
            pHome.badge(tr.0, x: tx, y: 422, w: 168, h: 18, style: .plainText, tone: .onColor, hScroll: "okx_traders")
            pHome.badge(tr.1, x: tx, y: 450, w: 168, h: 19, style: .plainText, tone: .accent, hScroll: "okx_traders")
            pHome.badge("Sao chép", x: tx, y: 484, w: 120, h: 26, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đang Follow ✓", altTone: .green, hScroll: "okx_traders")
        }

        // Bảng Giá Token Web3 & CEX
        pHome.badge("Thị trường nổi bật", x: pad + 72, y: 536, w: 142, h: 20, style: .plainText, tone: .neutral)
        let okxCoins = [("BTC", "Bitcoin", "$96,420", "+3.4%", true), ("OKB", "OKB Token", "$54.80", "+6.2%", true), ("ETH", "Ethereum", "$3,482", "+2.1%", true), ("SOL", "Solana", "$218.6", "-1.2%", false)]
        for (i, c) in okxCoins.enumerated() {
            let cy = 594.0 + Double(i) * 74.0
            pHome.frame(.richRow, x: midX, y: cy, w: fullW, h: 64, radius: 14, tap: .navigatePage, targetPage: "okx_trade")
            pHome.badge(c.0, x: pad + 38, y: cy - 10, w: 56, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(c.1, x: pad + 52, y: cy + 11, w: 84, h: 14, style: .plainText, tone: .muted)
            pHome.badge(c.2, x: midX + 26, y: cy, w: 84, h: 19, style: .plainText, tone: .onColor)
            pHome.badge(c.3, x: cw - pad - 42, y: cy, w: 68, h: 26, style: .softPill, tone: c.4 ? .green : .red)
        }
        addOKXDock(pHome, active: 0)

        // 2. OKX WEB3 DEX SWAP (.swapPairBox + SLIPPAGE + SHAKE VALIDATION!)
        let pSwap = PageCraft(id: "okx_swap", name: "Web3 DEX Swap", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSwap.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSwap.badge("OKX DEX Swap", x: pad + 72, y: 27, w: 138, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pSwap.badge("Solana ▾", x: cw - pad - 50, y: 27, w: 88, h: 26, style: .softPill, tone: .accent, tap: .openSheet, targetPage: "okx_sh_net", pin: .top)

        pSwap.frame(.swapPairBox, x: midX, y: 176, w: fullW, h: 196, accent: true, radius: 16)
        pSwap.badge("Bán · ETH (Ethereum)", x: pad + 92, y: 102, w: 164, h: 17, style: .plainText, tone: .muted)
        let okxAmtId = pSwap.frame(.inputField, id: "okx_swap_in", x: midX, y: 134, w: fullW - 28, h: 38, radius: 10, placeholder: "Nhập số lượng ETH (vd: 1.5)...")
        pSwap.badge("Nhận · USDT (Ước tính)", x: pad + 98, y: 204, w: 176, h: 17, style: .plainText, tone: .muted)
        pSwap.badge("5,223.15 USDT", x: pad + 88, y: 238, w: 160, h: 26, style: .plainText, tone: .accent)

        pSwap.frame(.singleRow, x: midX, y: 314, w: fullW, h: 48, radius: 12)
        pSwap.badge("Độ trượt giá: 0.5%  |  Phí Gas: $0.12", x: midX, y: 314, w: fullW - 24, h: 17, style: .plainText, tone: .muted)

        pSwap.badge("Test Lỗi Trống", x: pad + halfW / 2, y: 392, w: halfW, h: 44, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: okxAmtId, toast: "Nhập số lượng token cần Swap!")
        pSwap.badge("Swap Ngay", x: cw - pad - halfW / 2, y: 392, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "okx_assets", altText: "Đang định tuyến X Routing DEX...", toast: "Swap 1.5 ETH → 5,223 USDT hoàn tất ✓")
        addOKXDock(pSwap, active: 2)

        // 3. THỊ TRƯỜNG & NẾN · 4. KHÁM PHÁ COPY TRADE · 5. EARN · 6. TÀI SẢN
        let pTrd = PageCraft(id: "okx_trade", name: "Biểu Đồ OKX", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTrd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTrd.badge("BTC-USDT · $96,420", x: pad + 92, y: 27, w: 176, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pTrd.badge("+3.42%", x: cw - pad - 42, y: 27, w: 68, h: 22, style: .softPill, tone: .green, pin: .top)
        pTrd.frame(.candleChart, x: midX, y: 184, w: fullW, h: 220, radius: 14)
        pTrd.frame(.orderBookCard, x: midX, y: 416, w: fullW, h: 204, radius: 14)
        addOKXDock(pTrd, active: 3)

        let pDisc = PageCraft(id: "okx_discover", name: "Copy Trading", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDisc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDisc.badge("Copy Trading Pro", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        for (i, tr) in traders.enumerated() {
            let dy = 112.0 + Double(i) * 92.0
            pDisc.frame(.richRow, x: midX, y: dy, w: fullW, h: 80, radius: 14)
            pDisc.frame(.avatarStory, x: pad + 30, y: dy, w: 46, h: 46)
            pDisc.badge(tr.0, x: pad + 136, y: dy - 14, w: 158, h: 19, style: .plainText, tone: .onColor)
            pDisc.badge(tr.1, x: pad + 136, y: dy + 12, w: 158, h: 16, style: .plainText, tone: .accent)
            pDisc.badge("Sao chép", x: cw - pad - 48, y: dy, w: 80, h: 30, style: .solidPill, tone: .accent, tap: .toggleState, altText: "Đã Copy ✓", altTone: .green)
        }
        addOKXDock(pDisc, active: 1)

        let pEarn = PageCraft(id: "okx_earn", name: "Simple Earn", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pEarn.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pEarn.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pEarn.badge("OKX Simple Earn", x: midX, y: 27, w: 160, h: 20, style: .plainText, tone: .onColor, pin: .top)
        let earns = [("USDT · Linh hoạt", "APY 12.50%"), ("SOL · Staking", "APY 7.80%"), ("ETH · Staking", "APY 4.20%")]
        for (i, e) in earns.enumerated() {
            let ey = 112.0 + Double(i) * 82.0
            pEarn.frame(.richRow, x: midX, y: ey, w: fullW, h: 70, radius: 14, tap: .showLoadingThen, targetPage: "okx_assets", altText: "Đang đăng ký gói Earn...", toast: "Đã gửi \(e.0) sinh lời ✓")
            pEarn.badge(e.0, x: pad + 92, y: ey - 10, w: 166, h: 19, style: .plainText, tone: .onColor)
            pEarn.badge(e.1, x: pad + 72, y: ey + 13, w: 124, h: 17, style: .softPill, tone: .accent)
            pEarn.badge("Gửi ngay", x: cw - pad - 46, y: ey, w: 76, h: 28, style: .solidPill, tone: .accent)
        }
        addOKXDock(pEarn, active: 4)

        let pAss = PageCraft(id: "okx_assets", name: "Tài Sản OKX", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAss.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAss.badge("Tài sản · $54,820", x: pad + 88, y: 27, w: 168, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAss.frame(.sparklineChart, x: midX, y: 126, w: fullW, h: 112, accent: true, radius: 14)
        pAss.badge("Rút On-Chain (Test khóa bảo mật)", x: midX, y: 224, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Chưa bật Passkey bảo mật", toast: "OKX yêu cầu xác thực Passkey / Face ID để mở khóa rút On-Chain!")
        addOKXDock(pAss, active: 4)

        // 2 BẢNG TRƯỢT
        let shNet = PageCraft(id: "okx_sh_net", name: "Chọn Mạng Web3", kind: .sheet, sheetHeight: 300)
        shNet.badge("Chọn mạng đa chuỗi (100+)", x: pad + 114, y: 32, w: 214, h: 20, style: .plainText, tone: .onColor)
        shNet.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let nets = ["Solana · Siêu nhanh", "Ethereum Mainnet", "Arbitrum · Phí rẻ"]
        for (i, n) in nets.enumerated() {
            let ny = 92.0 + Double(i) * 54.0
            shNet.frame(.singleRow, x: midX, y: ny, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Đã chuyển sang mạng \(n)")
            shNet.badge(n, x: pad + 114, y: ny, w: 196, h: 18, style: .plainText, tone: .onColor)
            shNet.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: ny, size: 19, tone: i == 0 ? .accent : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .accent, radio: "okx_net_r", isDefault: i == 0)
        }

        let shBuy = PageCraft(id: "okx_sh_buy", name: "Mua Nhanh Crypto", kind: .sheet, sheetHeight: 270)
        shBuy.badge("Mua nhanh bằng VNĐ (P2P)", x: pad + 114, y: 32, w: 214, h: 20, style: .plainText, tone: .onColor)
        shBuy.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shBuy.badge("Mua 500 USDT · 12.750.000đ", x: midX, y: 104, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "okx_assets", altText: "Đang khớp thương nhân P2P...", toast: "Đã tạo đơn P2P 500 USDT ✓")
        shBuy.badge("Nạp Crypto từ ví ngoài", x: midX, y: 164, w: fullW, h: 42, style: .outlinePill, tone: .onColor, tap: .goBack, toast: "Đã mở mã QR nhận ví OKX")

        return [
            pHome.build(), pSwap.build(), pTrd.build(), pDisc.build(), pEarn.build(), pAss.build(),
            shNet.build(), shBuy.build()
        ]
    }
}
