import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // Y. PHANTOM SOLANA WALLET 1-1 — 6 MÀN HÌNH + 2 BẢNG TRƯỢT (SOL · JUPITER SWAP · NFTS · STAKE!)
    // =========================================================================
    static func buildPhantomApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addPhDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("wallet.pass.fill", "Ví", "ph_home"),
                ("photo.stack.fill", "NFTs", "ph_nfts"),
                ("arrow.2.squarepath", "Swap", "ph_swap"),
                ("clock.arrow.circlepath", "Lịch sử", "ph_act"),
                ("globe", "Khám phá", "ph_explore")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. TRANG CHỦ PHANTOM (SỐ DƯ LỚN CHÍNH GIỮA · SPARKLINE · 4 Ô VUÔNG TÍM NHUNG · SOL/JUP!)
        let pHome = PageCraft(id: "ph_home", name: "Phantom · Wallet", contentHeight: 920, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 16, y: 27, w: 32, h: 32, tap: .openSheet, targetPage: "ph_sh_sec", pin: .top)
        pHome.badge("@zero.sol · Main ▾", x: pad + 106, y: 27, w: 136, h: 20, style: .plainText, tone: .onColor, tap: .showToast, toast: "Đã sao chép ví @zero.sol ✓", pin: .top)
        pHome.icon("qrcode.viewfinder", x: cw - pad - 18, y: 27, size: 19, tone: .accent, tap: .openSheet, targetPage: "ph_sh_qr", pin: .top)

        let phBalId = pHome.badge("$18,640.00", id: "ph_bal_val", x: midX - 10, y: 98, w: 196, h: 36, style: .plainText, tone: .onColor, tap: .toggleState, altText: "••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: midX + 94, y: 98, size: 18, tone: .muted, tap: .toggleState, targetPiece: phBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("+$892.40   +5.02%", x: midX, y: 134, w: 162, h: 24, style: .softPill, tone: .green)

        // 4 Ô Vuông Bo Tròn Đặc Trưng Phantom (Nhận · Gửi · Swap · Mua)
        let qGap = 8.0
        let qW = (fullW - qGap * 3) / 4.0
        let phActs: [(String, String, String)] = [
            ("qrcode", "Nhận", "ph_sh_qr"),
            ("paperplane.fill", "Gửi", "ph_send"),
            ("arrow.2.squarepath", "Swap", "ph_swap"),
            ("dollarsign.circle.fill", "Mua", "ph_explore")
        ]
        for (i, a) in phActs.enumerated() {
            let ax = pad + Double(i) * (qW + qGap) + qW / 2.0
            let isSh = a.2.hasPrefix("ph_sh")
            pHome.frame(.shortcutTile, x: ax, y: 196, w: qW, h: 68, radius: 16, tap: isSh ? .openSheet : .navigatePage, targetPage: a.2)
            pHome.icon(a.0, x: ax, y: 184, size: 20, tone: .accent)
            pHome.badge(a.1, x: ax, y: 214, w: qW - 4, h: 15, style: .plainText, tone: .neutral)
        }

        // Đường Giá Danh Mục Solana
        pHome.frame(.sparklineChart, x: midX, y: 294, w: fullW, h: 96, accent: true, radius: 16)

        // Danh Sách Token Hệ Solana
        let solTokens: [(String, String, String, String, Bool)] = [
            ("Solana", "62.4 SOL", "$13,643", "+5.82%", true),
            ("Jupiter", "2,800 JUP", "$2,940", "+8.14%", true),
            ("USD Coin", "1,420 USDC", "$1,420", "+0.00%", true),
            ("Bonk", "22.4M BONK", "$637", "-2.10%", false)
        ]
        for (i, st) in solTokens.enumerated() {
            let sy = 394.0 + Double(i) * 76.0
            pHome.frame(.richRow, x: midX, y: sy, w: fullW, h: 66, radius: 16, tap: .navigatePage, targetPage: "ph_swap")
            pHome.frame(.circleIcon, x: pad + 28, y: sy, w: 42, h: 42, border: .none, surface: .sunken)
            pHome.icon("sparkles", x: pad + 28, y: sy, size: 19, tone: i == 0 ? .accent : .green)
            pHome.badge(st.0, x: pad + 106, y: sy - 11, w: 108, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(st.1, x: pad + 112, y: sy + 11, w: 120, h: 15, style: .plainText, tone: .muted)
            pHome.badge(st.2, x: cw - pad - 48, y: sy - 11, w: 80, h: 18, style: .plainText, tone: .onColor)
            pHome.badge(st.3, x: cw - pad - 42, y: sy + 11, w: 68, h: 16, style: .plainText, tone: st.4 ? .green : .red)
        }
        pHome.badge("Stake SOL nhận +7.4% APY >", x: midX, y: 718, w: fullW, h: 42, style: .softPill, tone: .green, tap: .navigatePage, targetPage: "ph_explore")
        addPhDock(pHome, active: 0)

        // 2. NFTS COLLECTIBLES · 3. JUPITER SWAP · 4. GỬI SOL · 5. HOẠT ĐỘNG · 6. KHÁM PHÁ STAKING
        let pNft = PageCraft(id: "ph_nfts", name: "Collectibles NFT", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        pNft.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pNft.badge("Collectibles (4)", x: pad + 78, y: 27, w: 148, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let nfts = [("Mad Lads #4208", "Floor 48 SOL"), ("Tensorians #892", "Floor 12 SOL"), ("Claynosaurz #104", "Floor 18 SOL"), ("ZERO Pass #001", "Soulbound VIP")]
        for (idx, nf) in nfts.enumerated() {
            let r = idx / 2; let c = idx % 2
            let nx = (c == 0) ? (pad + halfW / 2.0) : (cw - pad - halfW / 2.0)
            let ny = 158.0 + Double(r) * 198.0
            pNft.frame(.mediaSquare, x: nx, y: ny, w: halfW, h: 146, accent: idx == 0, radius: 16, tap: .showToast, toast: "Đang xem NFT \(nf.0)")
            pNft.badge(nf.0, x: nx, y: ny + 88, w: halfW - 6, h: 17, style: .plainText, tone: .onColor)
            pNft.badge(nf.1, x: nx, y: ny + 106, w: halfW - 6, h: 14, style: .plainText, tone: .accent)
        }
        addPhDock(pNft, active: 1)

        let pSwap = PageCraft(id: "ph_swap", name: "Phantom Swap", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSwap.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSwap.badge("Swap · Jupiter Best Price", x: midX, y: 27, w: 204, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSwap.frame(.swapPairBox, x: midX, y: 176, w: fullW, h: 196, accent: true, radius: 18)
        pSwap.badge("Bạn trả · SOL (62.4 SOL)", x: pad + 102, y: 102, w: 186, h: 17, style: .plainText, tone: .muted)
        let phSwapInId = pSwap.frame(.inputField, id: "ph_swap_in", x: midX, y: 134, w: fullW - 28, h: 38, radius: 10, placeholder: "Nhập số SOL (vd: 5.0)...")
        pSwap.badge("Bạn nhận · JUP (Jupiter)", x: pad + 102, y: 204, w: 186, h: 17, style: .plainText, tone: .muted)
        pSwap.badge("1,042.50 JUP", x: pad + 82, y: 238, w: 148, h: 26, style: .plainText, tone: .green)
        pSwap.badge("Test Lỗi Trống", x: pad + halfW / 2, y: 318, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: phSwapInId, toast: "Nhập số lượng SOL cần Swap!")
        pSwap.badge("Swap 0.4s Ngay", x: cw - pad - halfW / 2, y: 318, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ph_act", altText: "Đang xác nhận trên Solana...", toast: "Swap 5 SOL → 1,042.5 JUP xong trong 0.4s ✓")
        addPhDock(pSwap, active: 2)

        let pSend = PageCraft(id: "ph_send", name: "Gửi SOL", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSend.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSend.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSend.badge("Gửi Solana (SOL)", x: midX, y: 27, w: 162, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSend.frame(.inputField, x: midX, y: 98, w: fullW, h: 44, radius: 12, placeholder: "Tên miền .sol hoặc địa chỉ ví Solana...")
        pSend.frame(.inputField, x: midX, y: 156, w: fullW, h: 44, radius: 12, placeholder: "Số lượng SOL (Phí $0.00025)")
        pSend.badge("Gửi SOL Ngay", x: midX, y: 234, w: fullW, h: 46, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ph_act", altText: "Đang gửi trên Solana Mainnet...", toast: "Gửi SOL hoàn tất trong 400ms ✓")
        addPhDock(pSend, active: 0)

        let pAct = PageCraft(id: "ph_act", name: "Hoạt Động SOL", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAct.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAct.badge("Hoạt động gần đây", x: pad + 88, y: 27, w: 168, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pAct.badge("Test TB SOL", x: cw - pad - 50, y: 27, w: 92, h: 26, style: .solidPill, tone: .green, tap: .showPushBanner, targetPage: "ph_home", altText: "Phantom · Nhận +12.5 SOL!", altTone: .green, toast: "Ví @zero.sol vừa nhận +12.5 SOL ($2,733) từ Solscan!", pin: .top)
        pAct.frame(.richRow, x: midX, y: 104, w: fullW, h: 68, radius: 14)
        pAct.badge("Swap SOL → JUP (Jupiter)", x: pad + 126, y: 92, w: 206, h: 18, style: .plainText, tone: .onColor)
        pAct.badge("Confirmed · 0.4s · Phí $0.0002", x: pad + 132, y: 116, w: 218, h: 15, style: .plainText, tone: .green)
        addPhDock(pAct, active: 3)

        let pExp = PageCraft(id: "ph_explore", name: "Staking & Web3", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pExp.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pExp.badge("Khám phá Solana", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pExp.frame(.heroCard, x: midX, y: 136, w: fullW, h: 126, radius: 16)
        pExp.badge("Liquid Staking · JitoSOL", x: pad + 114, y: 96, w: 196, h: 20, style: .plainText, tone: .onColor)
        pExp.badge("+7.4% APY", x: cw - pad - 52, y: 96, w: 86, h: 22, style: .softPill, tone: .green)
        pExp.badge("Stake SOL Ngay", x: midX, y: 162, w: fullW - 28, h: 38, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "ph_home", altText: "Đang Stake vào Jito Validator...", toast: "Stake thành công · Nhận lãi mỗi Epoch ✓")
        addPhDock(pExp, active: 4)

        // 2 BẢNG TRƯỢT
        let shQr = PageCraft(id: "ph_sh_qr", name: "QR Nhận SOL", kind: .sheet, sheetHeight: 330)
        shQr.badge("Nhận Solana (@zero.sol)", x: pad + 104, y: 32, w: 196, h: 20, style: .plainText, tone: .onColor)
        shQr.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shQr.frame(.qrMiniBox, x: midX, y: 136, w: 148, h: 148)
        shQr.badge("7xKp...9Sol (Solana Mainnet)", x: midX, y: 232, w: 214, h: 22, style: .softPill, tone: .accent)
        shQr.badge("Sao chép địa chỉ SOL", x: midX, y: 278, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã sao chép ví @zero.sol ✓")

        let shSec = PageCraft(id: "ph_sh_sec", name: "Bảo Mật Phantom", kind: .sheet, sheetHeight: 260)
        shSec.badge("Quản lý Ví & Seed Phrase", x: pad + 108, y: 32, w: 204, h: 20, style: .plainText, tone: .onColor)
        shSec.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shSec.badge("Xem Secret Recovery Phrase", x: midX, y: 108, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Bảo vệ cụm từ khôi phục!", toast: "Phantom không bao giờ hỏi Seed Phrase qua tin nhắn. Bật Face ID để mở khóa!")
        shSec.badge("Đóng", x: midX, y: 170, w: fullW, h: 40, style: .softPill, tone: .neutral, tap: .goBack)

        return [
            pHome.build(), pNft.build(), pSwap.build(), pSend.build(), pAct.build(), pExp.build(),
            shQr.build(), shSec.build()
        ]
    }
}
