import SwiftUI

extension AppTemplateBuilder {
    static func buildPinterestApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 12.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let colGap = 10.0
        let colW = (fullW - colGap) / 2.0
        let leftX = pad + colW / 2.0
        let rightX = cw - pad - colW / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addPinDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String)] = [
                ("house.fill", "pin_home"),
                ("magnifyingglass", "pin_search"),
                ("plus", "pin_sh_create"),
                ("bubble.right.fill", "pin_inbox"),
                ("person.fill", "pin_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                let isSh = it.1.hasPrefix("pin_sh")
                p.icon(it.0, x: ix, y: dockY, size: 21, tone: active == idx ? .neutral : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.1, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "pin_home", name: "Pinterest · Home", contentHeight: 1020, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        let pTabs = ["Tất cả", "UI / App", "Nội thất", "Thời trang", "Ảnh đẹp"]
        for (i, pt) in pTabs.enumerated() {
            pHome.badge(pt, x: pad + 44.0 + Double(i) * 86.0, y: 27, w: 78, h: 28, style: i == 0 ? .solidPill : .plainText, tone: i == 0 ? .neutral : .muted, pin: .top, hScroll: "pin_tabs", radio: "pin_t_r", isDefault: i == 0, altStyle: i == 0 ? .plainText : .solidPill)
        }

        pHome.frame(.posterCard, x: leftX, y: 186, w: colW, h: 232, accent: true, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("iOS 26 Dark UI Kit", x: leftX - 12, y: 318, w: colW - 26, h: 16, style: .plainText, tone: .neutral)
        pHome.icon("ellipsis", x: leftX + colW / 2 - 12, y: 318, size: 13, tone: .muted)
        pHome.frame(.mediaSquare, x: leftX, y: 422, w: colW, h: 164, accent: false, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("Minimal Desk Setup", x: leftX - 12, y: 518, w: colW - 26, h: 16, style: .plainText, tone: .neutral)
        pHome.frame(.posterCard, x: leftX, y: 658, w: colW, h: 230, accent: false, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("Fintech Mobile Concept", x: leftX - 12, y: 788, w: colW - 26, h: 16, style: .plainText, tone: .neutral)

        pHome.frame(.mediaSquare, x: rightX, y: 152, w: colW, h: 164, accent: false, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("Neon Badge Pack", x: rightX - 12, y: 248, w: colW - 26, h: 16, style: .plainText, tone: .neutral)
        pHome.frame(.posterCard, x: rightX, y: 396, w: colW, h: 240, accent: true, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("Dashboard Server Pro", x: rightX - 12, y: 530, w: colW - 26, h: 16, style: .plainText, tone: .neutral)
        pHome.frame(.mediaSquare, x: rightX, y: 644, w: colW, h: 172, accent: false, radius: 18, tap: .navigatePage, targetPage: "pin_detail")
        pHome.badge("Color Palette 2026", x: rightX - 12, y: 744, w: colW - 26, h: 16, style: .plainText, tone: .neutral)
        addPinDock(pHome, active: 0)

        let pDet = PageCraft(id: "pin_detail", name: "Chi Tiết Ghim", contentHeight: 820, builtHeight: ch, topBleed: false, bottomBleed: true)
        pDet.frame(.posterCard, x: midX, y: 212, w: fullW, h: 368, accent: true, radius: 22)
        pDet.frame(.circleIcon, x: pad + 22, y: 34, w: 38, h: 38, border: .none, surface: .shadow, tap: .goBack, pin: .top)
        pDet.icon("chevron.left", x: pad + 22, y: 34, size: 17, tone: .neutral, tap: .goBack, pin: .top)
        pDet.badge("iOS 26 Glassmorphism App Concept", x: pad + 148, y: 422, w: fullW - 12, h: 22, style: .plainText, tone: .neutral)
        pDet.badge("Truy cập", x: pad + 72, y: 472, w: 120, h: 44, style: .softPill, tone: .neutral, tap: .showToast, toast: "Mở liên kết nguồn ý tưởng")
        pDet.badge("Lưu", x: cw - pad - 72, y: 472, w: 120, h: 44, style: .solidPill, tone: .accent, tap: .openSheet, targetPage: "pin_sh_board")
        pDet.icon("heart", x: midX, y: 472, size: 24, tone: .neutral, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
        addPinDock(pDet, active: 0)

        let pSrch = PageCraft(id: "pin_search", name: "Tìm Ý Tưởng", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        let pinSId = pSrch.frame(.searchBar, id: "pin_srch_in", x: midX, y: 27, w: fullW, h: 38, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm ý tưởng UI, nội thất, màu sắc...")
        pSrch.badge("Thử tìm ảnh trống (Lắc lỗi)", x: midX, y: 84, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: pinSId, toast: "Nhập từ khóa hoặc chọn ảnh để tìm Ghim tương tự!")
        addPinDock(pSrch, active: 1)

        let pInb = PageCraft(id: "pin_inbox", name: "Cập Nhật", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pInb.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pInb.badge("Cập nhật", x: pad + 52, y: 27, w: 100, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pInb.badge("Test TB Ghim", x: cw - pad - 54, y: 27, w: 98, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "pin_detail", altText: "Pinterest · 14 Ghim mới về iOS UI", altTone: .red, toast: "Có 14 ý tưởng giao diện mới phù hợp bảng của bạn!", pin: .top)
        addPinDock(pInb, active: 3)

        let pProf = PageCraft(id: "pin_profile", name: "Bảng Của Bạn", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pProf.badge("Bảng đã lưu", x: midX, y: 27, w: 120, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pProf.frame(.mediaSquare, x: leftX, y: 146, w: colW, h: 140, accent: true, radius: 16, tap: .navigatePage, targetPage: "pin_detail")
        pProf.badge("UI App 2026 (48)", x: leftX, y: 232, w: colW, h: 17, style: .plainText, tone: .neutral)
        pProf.frame(.mediaSquare, x: rightX, y: 146, w: colW, h: 140, accent: false, radius: 16, tap: .navigatePage, targetPage: "pin_detail")
        pProf.badge("Color Kits (24)", x: rightX, y: 232, w: colW, h: 17, style: .plainText, tone: .neutral)
        pProf.badge("Xuất bảng PDF (Test lỗi)", x: midX, y: 294, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Bảng bí mật chưa cấp quyền", toast: "Vui lòng chuyển bảng sang công khai để chia sẻ hoặc xuất bộ sưu tập!")
        addPinDock(pProf, active: 4)

        let shBoard = PageCraft(id: "pin_sh_board", name: "Lưu Vào Bảng", kind: .sheet, sheetHeight: 280)
        shBoard.badge("Lưu vào Bảng", x: midX, y: 32, w: 132, h: 20, style: .plainText, tone: .neutral)
        shBoard.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let boards = ["UI App 2026 · 48 Ghim", "Color Kits · 24 Ghim", "Dashboard Dark · 19 Ghim"]
        for (i, b) in boards.enumerated() {
            let by = 90.0 + Double(i) * 54.0
            shBoard.frame(.singleRow, x: midX, y: by, w: fullW, h: 46, radius: 12, tap: .showLoadingThen, targetPage: "pin_profile", altText: "Đang lưu Ghim...", toast: "Đã lưu vào bảng \(b) ✓")
            shBoard.badge(b, x: pad + 114, y: by, w: 196, h: 17, style: .plainText, tone: .neutral)
        }

        let shCreate = PageCraft(id: "pin_sh_create", name: "Tạo Ghim Mới", kind: .sheet, sheetHeight: 240)
        shCreate.badge("Bắt đầu sáng tạo", x: midX, y: 32, w: 152, h: 20, style: .plainText, tone: .neutral)
        shCreate.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shCreate.badge("Tạo Ghim mới", x: midX, y: 98, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "pin_home", altText: "Đang tải Ghim lên...", toast: "Đã đăng Ghim mới ✓")
        shCreate.badge("Tạo Bảng bộ sưu tập", x: midX, y: 156, w: fullW, h: 42, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [pHome.build(), pDet.build(), pSrch.build(), pInb.build(), pProf.build(), shBoard.build(), shCreate.build()]
    }
}
