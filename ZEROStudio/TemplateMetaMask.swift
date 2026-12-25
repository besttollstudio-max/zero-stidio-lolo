import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // X. METAMASK WEB3 WALLET 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (MULTI-CHAIN · SWAP · dAPP · GAS!)
    // =========================================================================
    static func buildMetaMaskApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addMMDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("wallet.pass.fill", "Ví", "mmk_home"),
                ("clock.arrow.circlepath", "Hoạt động", "mmk_activity"),
                ("arrow.2.squarepath", "Swap", "mmk_swap"),
                ("compass.drawing", "Trình duyệt", "mmk_browser"),
                ("gearshape.fill", "Cài đặt", "mmk_settings")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. VÍ METAMASK (CHỌN MẠNG ETHEREUM MAINNET · ĐỊA CHỈ 0x · 4 NÚT TRÒN · TOKENS/NFTS!)
        let pHome = PageCraft(id: "mmk_home", name: "MetaMask · Ví", contentHeight: 900, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Ethereum Mainnet ▾", x: pad + 88, y: 27, w: 168, h: 28, style: .dotPill, tone: .green, tap: .openSheet, targetPage: "mmk_sh_net", motion: .pulse, pin: .top)
        pHome.icon("qrcode.viewfinder", x: cw - pad - 18, y: 27, size: 20, tone: .accent, tap: .showToast, toast: "Quét mã WalletConnect dApp", pin: .top)

        // Tài Khoản 0x + Số Dư Chính Giữa
        pHome.badge("Account 1 · 0x71C...9A2F", x: midX, y: 80, w: 204, h: 26, style: .iconPill, tone: .cyan, symbol: "doc.on.doc.fill", tap: .showToast, toast: "Đã sao chép địa chỉ 0x71C...9A2F ✓")
        let mmkBalId = pHome.badge("$24,890.50", id: "mmk_bal_val", x: midX - 10, y: 126, w: 196, h: 36, style: .plainText, tone: .onColor, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: midX + 94, y: 126, size: 18, tone: .muted, tap: .toggleState, targetPiece: mmkBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+$1,240.20 (+5.24%) 24h", x: midX, y: 158, w: 196, h: 18, style: .plainText, tone: .green)

        // 4 Nút Tròn Hành Động Đặc Trưng MetaMask (Mua · Swap · Gửi · Nhận)
        let qStep = fullW / 4.0
        let acts: [(String, String, String)] = [
            ("creditcard.fill", "Mua", "mmk_sh_sign"),
            ("arrow.2.squarepath", "Swap", "mmk_swap"),
            ("arrow.up.right", "Gửi", "mmk_send"),
            ("arrow.down.left", "Nhận", "mmk_sh_net")
        ]
        for (i, a) in acts.enumerated() {
            let ax = pad + qStep * (Double(i) + 0.5)
            let isSh = a.2.hasPrefix("mmk_sh")
            pHome.frame(.circleIcon, x: ax, y: 212, w: 48, h: 48, accent: true, border: .none, tap: isSh ? .openSheet : .navigatePage, targetPage: a.2)
            pHome.icon(a.0, x: ax, y: 212, size: 20, tone: .onColor)
            pHome.badge(a.1, x: ax, y: 250, w: qStep - 4, h: 15, style: .plainText, tone: .neutral)
        }

        pHome.frame(.segmentedBar, x: midX, y: 294, w: fullW, h: 38, placeholder: "Tokens|NFTs|Hoạt động")

        let tokens: [(String, String, String, String, Bool)] = [
            ("Ethereum", "4.82 ETH", "$16,783", "+2.18%", true),
            ("Tether USD", "5,240 USDT", "$5,240", "+0.01%", true),
            ("Arbitrum", "1,850 ARB", "$1,720", "+6.42%", true),
            ("Chainlink", "48.2 LINK", "$1,147", "-0.85%", false)
        ]
        for (i, t) in tokens.enumerated() {
            let ty = 358.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 66, radius: 14, tap: .navigatePage, targetPage: "mmk_send")
            pHome.frame(.circleIcon, x: pad + 28, y: ty, w: 40, h: 40, border: .none, surface: .sunken)
            pHome.icon("cube.transparent.fill", x: pad + 28, y: ty, size: 19, tone: i == 0 ? .cyan : .accent)
            pHome.badge(t.0, x: pad + 114, y: ty - 11, w: 122, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(t.1, x: pad + 112, y: ty + 11, w: 118, h: 15, style: .plainText, tone: .muted)
            pHome.badge(t.2, x: cw - pad - 48, y: ty - 11, w: 80, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(t.3, x: cw - pad - 42, y: ty + 11, w: 68, h: 16, style: .plainText, tone: t.4 ? .green : .red)
        }
        pHome.badge("Gas: 12 Gwei · Đang tối ưu", x: midX, y: 682, w: 204, h: 24, style: .iconPill, tone: .cyan, symbol: "bolt.fill")
        addMMDock(pHome, active: 0)

        // 2. SWAP METAMASK (.swapPairBox + SLIPPAGE + SHAKE LỖI!)
        let pSwap = PageCraft(id: "mmk_swap", name: "MetaMask Swap", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSwap.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSwap.badge("MetaMask Swap", x: midX, y: 27, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pSwap.frame(.swapPairBox, x: midX, y: 176, w: fullW, h: 196, accent: true, radius: 16)
        pSwap.badge("Đổi từ · ETH (Khả dụng 4.82)", x: pad + 114, y: 102, w: 210, h: 17, style: .plainText, tone: .muted)
        let mmkSwapInId = pSwap.frame(.inputField, id: "mmk_swap_in", x: midX, y: 134, w: fullW - 28, h: 38, radius: 10, placeholder: "Nhập số ETH muốn đổi...")
        pSwap.badge("Nhận về · USDC (ERC-20)", x: pad + 102, y: 204, w: 184, h: 17, style: .plainText, tone: .muted)
        pSwap.badge("3,482.10 USDC", x: pad + 92, y: 238, w: 168, h: 26, style: .plainText, tone: .accent)
        pSwap.badge("Test Lỗi Số Dư", x: pad + halfW / 2, y: 318, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: mmkSwapInId, toast: "Nhập số lượng ETH lớn hơn 0!")
        pSwap.badge("Nhận Báo Giá Swap", x: cw - pad - halfW / 2, y: 318, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mmk_sh_sign")
        addMMDock(pSwap, active: 2)

        // 3. GỬI TOKEN & CHỌN PHÍ GAS · 4. TRÌNH DUYỆT dAPP · 5. HOẠT ĐỘNG · 6. CÀI ĐẶT
        let pSend = PageCraft(id: "mmk_send", name: "Gửi ETH", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSend.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSend.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSend.badge("Gửi Ethereum (ETH)", x: midX, y: 27, w: 176, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSend.frame(.inputField, x: midX, y: 96, w: fullW, h: 44, radius: 12, placeholder: "Địa chỉ ví nhận (0x... hoặc tên .eth)")
        pSend.frame(.inputField, x: midX, y: 154, w: fullW, h: 44, radius: 12, placeholder: "Số lượng ETH (vd: 0.5 ETH)")
        let gasBtnId = "mmk_gas_cta"
        let gases = [("Chậm · $0.45", "Ký & Gửi · Gas $0.45"), ("Chuẩn · $0.82", "Ký & Gửi · Gas $0.82"), ("Nhanh · $1.40", "Ký & Gửi · Gas $1.40")]
        for (i, g) in gases.enumerated() {
            let gw = (fullW - 12) / 3.0
            let gx = pad + Double(i) * (gw + 6) + gw / 2.0
            pSend.badge(g.0, x: gx, y: 222, w: gw, h: 32, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, targetPiece: gasBtnId, radio: "mmk_gas_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: g.1)
        }
        pSend.badge("Ký & Gửi · Gas $0.82", id: gasBtnId, x: midX, y: 292, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "mmk_sh_sign")
        addMMDock(pSend, active: 0)

        let pBrw = PageCraft(id: "mmk_browser", name: "dApp Browser", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pBrw.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pBrw.badge("Trình duyệt Web3", x: pad + 82, y: 22, w: 158, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pBrw.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "https://app.uniswap.org...")
        let dapps = [("Uniswap DEX", "app.uniswap.org"), ("OpenSea NFT", "opensea.io"), ("Aave Lending", "app.aave.com"), ("Lido Staking", "stake.lido.fi")]
        for (idx, dp) in dapps.enumerated() {
            let r = idx / 2; let c = idx % 2
            let dx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let dy = 166.0 + Double(r) * 106.0
            pBrw.frame(.bentoSquare, x: dx, y: dy, w: halfW, h: 94, radius: 14, tap: .openSheet, targetPage: "mmk_sh_sign")
            pBrw.icon("globe", x: dx, y: dy - 18, size: 22, tone: .cyan)
            pBrw.badge(dp.0, x: dx, y: dy + 10, w: halfW - 14, h: 18, style: .plainText, tone: .onColor)
            pBrw.badge(dp.1, x: dx, y: dy + 30, w: halfW - 14, h: 14, style: .plainText, tone: .muted)
        }
        addMMDock(pBrw, active: 3)

        let pAct = PageCraft(id: "mmk_activity", name: "Hoạt Động", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Hoạt động On-Chain", x: pad + 92, y: 27, w: 178, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pAct.badge("Test TB Tx", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .green, tap: .showPushBanner, targetPage: "mmk_home", altText: "MetaMask · Giao dịch đã xác nhận ✓", altTone: .green, toast: "Tx 0x9f2a...11b8 thành công trên Ethereum Mainnet (Block #21490822)", pin: .top)
        let txs = [("Swap ETH → USDC", "Đã xác nhận · 2p trước", "-1.0 ETH"), ("Nhận từ Binance", "Đã xác nhận · Hôm qua", "+2.5 ETH")]
        for (i, t) in txs.enumerated() {
            let ty = 104.0 + Double(i) * 78.0
            pAct.frame(.richRow, x: midX, y: ty, w: fullW, h: 68, radius: 14)
            pAct.badge(t.0, x: pad + 106, y: ty - 11, w: 176, h: 18, style: .plainText, tone: .onColor)
            pAct.badge(t.1, x: pad + 108, y: ty + 11, w: 180, h: 15, style: .plainText, tone: .green)
            pAct.badge(t.2, x: cw - pad - 48, y: ty, w: 80, h: 18, style: .plainText, tone: i == 0 ? .amber : .green)
        }
        addMMDock(pAct, active: 1)

        let pSet = PageCraft(id: "mmk_settings", name: "Bảo Mật Ví", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSet.badge("Cài đặt & Seed Phrase", x: pad + 98, y: 27, w: 192, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSet.badge("Hiện 12 từ khóa Seed Phrase", x: midX, y: 112, w: fullW, h: 46, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Cảnh báo bảo mật tuyệt đối!", toast: "Không bao giờ chia sẻ 12 từ Seed Phrase cho bất kỳ ai. Yêu cầu Face ID để xem!")
        addMMDock(pSet, active: 4)

        // 2 BẢNG TRƯỢT
        let shNet = PageCraft(id: "mmk_sh_net", name: "Chọn Mạng EVM", kind: .sheet, sheetHeight: 310)
        shNet.badge("Chọn mạng Blockchain", x: pad + 98, y: 32, w: 186, h: 20, style: .plainText, tone: .onColor)
        shNet.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let evms = ["Ethereum Mainnet", "BNB Smart Chain", "Arbitrum One", "Base Mainnet"]
        for (i, n) in evms.enumerated() {
            let ny = 88.0 + Double(i) * 52.0
            shNet.frame(.singleRow, x: midX, y: ny, w: fullW, h: 44, radius: 12, tap: .goBack, toast: "Đã đổi mạng: \(n)")
            shNet.badge(n, x: pad + 106, y: ny, w: 184, h: 17, style: .plainText, tone: .onColor)
            shNet.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: ny, size: 19, tone: i == 0 ? .green : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .green, radio: "mmk_net_r", isDefault: i == 0)
        }

        let shSign = PageCraft(id: "mmk_sh_sign", name: "Ký Giao Dịch", kind: .sheet, sheetHeight: 300)
        shSign.badge("Xác nhận & Ký Transaction", x: pad + 108, y: 32, w: 204, h: 20, style: .plainText, tone: .accent)
        shSign.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shSign.badge("Phí mạng ước tính: 0.00024 ETH ($0.82)", x: midX, y: 102, w: fullW - 12, h: 26, style: .softPill, tone: .cyan)
        shSign.badge("Từ chối", x: pad + halfW / 2, y: 204, w: halfW, h: 44, style: .outlinePill, tone: .red, tap: .goBack)
        shSign.badge("Ký & Xác Nhận", x: cw - pad - halfW / 2, y: 204, w: halfW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "mmk_activity", altText: "Đang phát sóng lên Ethereum...", toast: "Giao dịch đã được xác nhận On-Chain ✓")

        return [
            pHome.build(), pSwap.build(), pSend.build(), pBrw.build(), pAct.build(), pSet.build(),
            shNet.build(), shSign.build()
        ]
    }
}
