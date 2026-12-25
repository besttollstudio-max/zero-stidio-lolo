import SwiftUI

extension AppTemplateBuilder {
    static func buildAppleStoreApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addASDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("sparkles", "Hôm nay", "as_today"),
                ("gamecontroller.fill", "Trò chơi", "as_games"),
                ("square.grid.2x2.fill", "Ứng dụng", "as_apps"),
                ("trophy.fill", "Arcade", "as_arcade"),
                ("magnifyingglass", "Tìm kiếm", "as_search")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. APP STORE TODAY (GIANT EDITORIAL HERO CARD + "APP CỦA NGÀY" + NÚT "NHẬN"!)
        let pToday = PageCraft(id: "as_today", name: "App Store · Hôm Nay", contentHeight: 1020, builtHeight: ch, topBleed: false, bottomBleed: true)
        pToday.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pToday.badge("Hôm nay", x: pad + 52, y: 27, w: 102, h: 28, style: .plainText, tone: .neutral, pin: .top)
        pToday.badge("25 THG 12", x: pad + 138, y: 31, w: 72, h: 15, style: .plainText, tone: .muted, pin: .top)
        pToday.frame(.avatarStory, x: cw - pad - 18, y: 27, w: 34, h: 34, tap: .openSheet, targetPage: "as_sh_acc", pin: .top)

        // Giant App of the Day Story Card (Chuẩn App Store iOS 1-1!)
        pToday.frame(.posterCard, x: midX, y: 256, w: fullW, h: 356, accent: true, radius: 22, tap: .navigatePage, targetPage: "as_detail")
        pToday.badge("ỨNG DỤNG CỦA NGÀY", x: pad + 88, y: 106, w: 148, h: 20, style: .softPill, tone: .onColor)
        pToday.badge("ZERO STUDIO Pro", x: pad + 114, y: 326, w: 206, h: 26, style: .plainText, tone: .onColor)
        pToday.badge("Thiết kế 55 app iOS 120Hz không cần Mac", x: pad + 158, y: 354, w: fullW - 36, h: 16, style: .plainText, tone: .onColor)
        pToday.frame(.singleRow, x: midX, y: 400, w: fullW - 20, h: 54, radius: 14)
        pToday.frame(.iconBoxSmall, x: pad + 36, y: 400, w: 38, h: 38, accent: true, radius: 10)
        pToday.icon("sparkles", x: pad + 36, y: 400, size: 19, tone: .onColor)
        pToday.badge("ZERO STUDIO", x: pad + 118, y: 392, w: 112, h: 17, style: .plainText, tone: .neutral)
        pToday.badge("Đồ họa & Thiết kế", x: pad + 124, y: 410, w: 124, h: 13, style: .plainText, tone: .muted)
        pToday.badge("NHẬN", x: cw - pad - 48, y: 400, w: 68, h: 28, style: .softPill, tone: .accent, tap: .showLoadingThen, targetPage: "as_detail", altText: "Đang tải ZERO STUDIO...", toast: "Đã cài đặt ZERO STUDIO ✓")

        // Danh Sách Ứng Dụng Nổi Bật (Hàng App + Nút NHẬN/MỞ!)
        pToday.badge("Ứng dụng nổi bật tuần này", x: pad + 106, y: 468, w: 206, h: 20, style: .plainText, tone: .neutral)
        let apps = [("ZERO Deploy v8", "Đúc IPA từ GitHub Actions", "MỞ", true), ("ServerCat Pro", "Giám sát Linux & Docker", "NHẬN", false), ("Notion Mobile", "Ghi chú & Quản lý dự án", "NHẬN", false)]
        for (i, a) in apps.enumerated() {
            let ay = 528.0 + Double(i) * 78.0
            pToday.frame(.richRow, x: midX, y: ay, w: fullW, h: 68, radius: 16, tap: .navigatePage, targetPage: "as_detail")
            pToday.frame(.iconBoxSmall, x: pad + 30, y: ay, w: 46, h: 46, accent: i == 0, radius: 12, border: .none, surface: .sunken)
            pToday.icon("square.grid.2x2.fill", x: pad + 30, y: ay, size: 20, tone: i == 0 ? .onColor : .accent)
            pToday.badge(a.0, x: pad + 132, y: ay - 11, w: 146, h: 18, style: .plainText, tone: .neutral)
            pToday.badge(a.1, x: pad + 154, y: ay + 11, w: 190, h: 14, style: .plainText, tone: .muted)
            pToday.badge(a.2, x: cw - pad - 42, y: ay, w: 68, h: 28, style: .softPill, tone: .accent, tap: .toggleState, altText: "MỞ", altTone: .green)
        }
        addASDock(pToday, active: 0)

        // 2. CHI TIẾT APP · 3. TRÒ CHƠI · 4. ỨNG DỤNG · 5. ARCADE & TÌM KIẾM
        let pDet = PageCraft(id: "as_detail", name: "Chi Tiết Ứng Dụng", contentHeight: 820, builtHeight: ch, topBleed: false, bottomBleed: true)
        pDet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pDet.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .accent, tap: .goBack, pin: .top)
        pDet.frame(.iconBoxSmall, x: pad + 50, y: 112, w: 86, h: 86, accent: true, radius: 22)
        pDet.icon("sparkles", x: pad + 50, y: 112, size: 36, tone: .onColor)
        pDet.badge("ZERO STUDIO Pro", x: pad + 188, y: 84, w: 168, h: 22, style: .plainText, tone: .neutral)
        pDet.badge("55 App 1-1 · 405 Nhãn Động", x: pad + 196, y: 110, w: 184, h: 15, style: .plainText, tone: .muted)
        pDet.badge("NHẬN", x: pad + 140, y: 142, w: 76, h: 30, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "as_today", altText: "Xác thực Face ID & Tải về...", toast: "Đã tải xong ZERO STUDIO Pro ✓")

        pDet.badge("★ 4.9 (12.4K)", x: pad + 56, y: 192, w: 106, h: 20, style: .softPill, tone: .amber)
        pDet.badge("#1 Đồ Họa", x: midX, y: 192, w: 94, h: 20, style: .softPill, tone: .accent)
        pDet.badge("14.2 MB · 4+", x: cw - pad - 54, y: 192, w: 98, h: 20, style: .softPill, tone: .neutral)
        for i in 0..<3 {
            pDet.frame(.posterCard, x: pad + 88.0 + Double(i) * 184.0, y: 342, w: 174, h: 248, accent: i == 0, radius: 18, hScroll: "as_shots")
        }
        addASDock(pDet, active: 2)

        let pGames = PageCraft(id: "as_games", name: "Trò Chơi", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pGames.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pGames.badge("Trò chơi", x: pad + 48, y: 27, w: 96, h: 26, style: .plainText, tone: .neutral, pin: .top)
        pGames.frame(.posterCard, x: midX, y: 176, w: fullW, h: 204, accent: true, radius: 18, tap: .navigatePage, targetPage: "as_detail")
        addASDock(pGames, active: 1)

        let pApps = PageCraft(id: "as_apps", name: "Bảng Xếp Hạng", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pApps.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pApps.badge("Ứng dụng", x: pad + 54, y: 27, w: 106, h: 26, style: .plainText, tone: .neutral, pin: .top)
        pApps.badge("Thử TB Cập Nhật App", x: cw - pad - 72, y: 27, w: 136, h: 26, style: .softPill, tone: .accent, tap: .showPushBanner, targetPage: "as_detail", altText: "App Store · 3 Bản Cập Nhật Mới", altTone: .accent, toast: "ZERO STUDIO v2.19 đã sẵn sàng cập nhật!", pin: .top)
        addASDock(pApps, active: 2)

        let pArc = PageCraft(id: "as_arcade", name: "Apple Arcade", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pArc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pArc.badge("Arcade", x: pad + 44, y: 27, w: 86, h: 26, style: .plainText, tone: .neutral, pin: .top)
        pArc.badge("Dùng thử Apple Arcade (Test lỗi)", x: midX, y: 102, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Cần liên kết Apple ID Billing", toast: "Thêm phương thức thanh toán MoMo hoặc Thẻ để kích hoạt 1 tháng Apple Arcade miễn phí!")
        addASDock(pArc, active: 3)

        let pSrch = PageCraft(id: "as_search", name: "Tìm App Store", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: false, radius: 0, border: .none, pin: .top)
        pSrch.badge("Tìm kiếm", x: pad + 52, y: 22, w: 100, h: 24, style: .plainText, tone: .neutral, pin: .top)
        let asSId = pSrch.frame(.searchBar, id: "as_srch_in", x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Trò chơi, ứng dụng, câu chuyện...")
        pSrch.badge("Test Từ Khóa Trống", x: midX, y: 118, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: asSId, toast: "Nhập tên ứng dụng cần tìm trên App Store!")
        addASDock(pSrch, active: 4)

        let shAcc = PageCraft(id: "as_sh_acc", name: "Tài Khoản Apple", kind: .sheet, sheetHeight: 280)
        shAcc.badge("Tài khoản · Apple ID", x: pad + 92, y: 32, w: 174, h: 20, style: .plainText, tone: .neutral)
        shAcc.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shAcc.badge("Cập nhật tất cả (3 ứng dụng)", x: midX, y: 102, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "as_today", altText: "Đang cập nhật 3 ứng dụng...", toast: "Tất cả ứng dụng đã là bản mới nhất ✓")
        shAcc.badge("Đổi thẻ quà tặng / Mã", x: midX, y: 162, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .goBack)

        return [pToday.build(), pDet.build(), pGames.build(), pApps.build(), pArc.build(), pSrch.build(), shAcc.build()]
    }
}
