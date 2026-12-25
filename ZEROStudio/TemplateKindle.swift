import SwiftUI

extension AppTemplateBuilder {
    static func buildKindleApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addKindleDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Đang đọc", "kd_home"),
                ("book.fill", "Kệ sách", "kd_shelf"),
                ("bag.fill", "Hiệu sách", "kd_store"),
                ("bookmark.fill", "Ghi chú", "kd_notes")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. ĐANG ĐỌC & MỤC TIÊU ĐỌC HẰNG NGÀY (NỀN SEPIA ẤM ÊM MẮT!)
        let pHome = PageCraft(id: "kd_home", name: "Kindle · Đang Đọc", contentHeight: 920, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("Đang đọc", x: pad + 52, y: 27, w: 100, h: 26, style: .plainText, tone: .neutral, pin: .top)
        pHome.badge("🔥 42 ngày", x: cw - pad - 54, y: 27, w: 94, h: 24, style: .softPill, tone: .amber, tap: .showPushBanner, targetPage: "kd_reader", altText: "Kindle · Đạt mục tiêu 25 phút/ngày!", altTone: .green, toast: "Chuỗi đọc sách của bạn đã đạt 42 ngày liên tiếp 📖", pin: .top)

        // Thẻ Sách Đang Đọc Dở + Thanh % Tiến Độ
        pHome.frame(.heroCard, x: midX, y: 158, w: fullW, h: 172, radius: 16, tap: .navigatePage, targetPage: "kd_reader")
        pHome.frame(.posterCard, x: pad + 54, y: 158, w: 86, h: 130, accent: true, radius: 10)
        pHome.badge("Atomic Habits", x: pad + 178, y: 108, w: 156, h: 21, style: .plainText, tone: .neutral)
        pHome.badge("James Clear · Chương 12", x: pad + 188, y: 134, w: 174, h: 15, style: .plainText, tone: .muted)
        pHome.frame(.progressThin, x: pad + 210, y: 168, w: fullW - 144, h: 8)
        pHome.badge("64% · Còn 1g 18p", x: pad + 168, y: 190, w: 134, h: 14, style: .plainText, tone: .accent)
        pHome.badge("Đọc tiếp >", x: cw - pad - 56, y: 214, w: 92, h: 30, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "kd_reader")

        // Mục Tiêu Đọc Hôm Nay (Vòng % 25 phút)
        pHome.frame(.richRow, x: midX, y: 294, w: fullW, h: 74, radius: 14)
        pHome.frame(.ringGauge, x: pad + 34, y: 294, w: 48, h: 48, placeholder: "80")
        pHome.badge("20 / 25 phút hôm nay", x: pad + 158, y: 282, w: 178, h: 18, style: .plainText, tone: .neutral)
        pHome.badge("Còn 5 phút nữa để giữ chuỗi 42 ngày", x: pad + 182, y: 306, w: 226, h: 14, style: .plainText, tone: .muted)

        // Kệ Sách Gần Đây Vuốt Ngang
        pHome.badge("Từ kệ sách của bạn", x: pad + 82, y: 360, w: 162, h: 19, style: .plainText, tone: .neutral)
        let bW = 114.0
        let books = [("Atomic Habits", "64%"), ("Deep Work", "100%"), ("Zero to One", "28%"), ("Tư Duy Nhanh", "12%")]
        for (i, b) in books.enumerated() {
            let bx = pad + bW / 2.0 + Double(i) * (bW + 10.0)
            pHome.frame(.posterCard, x: bx, y: 462, w: bW, h: 158, accent: i == 0, radius: 10, tap: .navigatePage, targetPage: "kd_reader", hScroll: "kd_books")
            pHome.badge(b.0, x: bx, y: 556, w: bW, h: 16, style: .plainText, tone: .neutral, hScroll: "kd_books")
            pHome.badge(b.1, x: bx, y: 574, w: bW, h: 13, style: .plainText, tone: .muted, hScroll: "kd_books")
        }
        addKindleDock(pHome, active: 0)

        // 2. TRANG ĐỌC SÁCH FULL-SCREEN (THANH CỠ CHỮ Aa · ĐỘ SÁNG · ĐÁNH DẤU TRANG!)
        let pRead = PageCraft(id: "kd_reader", name: "Trang Đọc Sách", builtHeight: ch, topBleed: false, bottomBleed: false)
        pRead.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pRead.badge("Chương 12 · Quy Luật Nỗ Lực Tối Thiểu", x: midX, y: 28, w: 224, h: 16, style: .plainText, tone: .muted, pin: .top)
        pRead.icon("textformat.size", x: cw - pad - 54, y: 28, size: 19, tone: .neutral, tap: .openSheet, targetPage: "kd_sh_font", pin: .top)
        pRead.icon("bookmark", x: cw - pad - 18, y: 28, size: 19, tone: .neutral, tap: .toggleState, altSymbol: "bookmark.fill", altTone: .amber, toast: "Đã đánh dấu trang 184 🔖", pin: .top)

        pRead.badge("Quy Luật Nỗ Lực Tối Thiểu", x: pad + 128, y: 94, w: 248, h: 24, style: .plainText, tone: .neutral)
        let paras = [
            "Con người luôn có xu hướng chọn con đường tốn ít năng lượng nhất.",
            "Hãy thiết kế môi trường xung quanh sao cho việc đúng trở nên dễ dàng.",
            "Chỉ cần cải thiện 1% mỗi ngày, sau một năm bạn tốt hơn gấp 37 lần.",
            "Thói quen là lãi kép của quá trình tự hoàn thiện bản thân."
        ]
        for (i, pr) in paras.enumerated() {
            pRead.badge(pr, x: midX, y: 158.0 + Double(i) * 58.0, w: fullW - 8, h: 46, style: .plainText, tone: .neutral)
        }
        pRead.frame(.sliderThin, x: midX, y: ch - 78, w: fullW, h: 22, pin: .bottom)
        pRead.badge("Trang 184 / 288 · 64%", x: midX, y: ch - 44, w: 180, h: 16, style: .plainText, tone: .muted, pin: .bottom)

        // 3. KỆ SÁCH · 4. HIỆU SÁCH · 5. GHI CHÚ & HIGHLIGHT
        let pShelf = PageCraft(id: "kd_shelf", name: "Kệ Sách", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pShelf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pShelf.badge("Kệ sách (24 cuốn)", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .neutral, pin: .top)
        let kdSId = pShelf.frame(.searchBar, id: "kd_srch_in", x: midX, y: 80, w: fullW, h: 36, placeholder: "Tìm tên sách, tác giả...")
        pShelf.badge("Test Tìm Sách Trống", x: midX, y: 132, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: kdSId, toast: "Nhập tên cuốn sách bạn muốn tìm trên kệ!")
        addKindleDock(pShelf, active: 1)

        let pStore = PageCraft(id: "kd_store", name: "Hiệu Sách", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pStore.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pStore.badge("Hiệu sách Ebook", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pStore.badge("Mua Ebook (Test Khóa iOS)", x: midX, y: 102, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Chưa hỗ trợ mua trực tiếp", toast: "Vui lòng mua sách trên web cửa hàng rồi bấm Đồng bộ để đọc ngay trên app!")
        addKindleDock(pStore, active: 2)

        let pNotes = PageCraft(id: "kd_notes", name: "Ghi Chú Đọc", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pNotes.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pNotes.badge("Highlight & Ghi chú", x: pad + 92, y: 27, w: 178, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pNotes.frame(.richRow, x: midX, y: 108, w: fullW, h: 76, radius: 14, tap: .navigatePage, targetPage: "kd_reader")
        pNotes.badge("Atomic Habits · Trang 184", x: pad + 114, y: 94, w: 196, h: 17, style: .plainText, tone: .accent)
        pNotes.badge("Cải thiện 1% mỗi ngày = gấp 37 lần sau 1 năm", x: pad + 158, y: 120, w: fullW - 36, h: 16, style: .plainText, tone: .neutral)
        addKindleDock(pNotes, active: 3)

        let shFont = PageCraft(id: "kd_sh_font", name: "Cỡ Chữ & Nền Giấy", kind: .sheet, sheetHeight: 280)
        shFont.badge("Giao diện đọc (Aa)", x: pad + 88, y: 32, w: 164, h: 20, style: .plainText, tone: .neutral)
        shFont.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shFont.frame(.sliderThin, x: midX, y: 96, w: fullW, h: 24)
        let themes = ["Trắng", "Sepia Ấm", "Tối Đêm"]
        let t3 = (fullW - 12) / 3.0
        for (i, t) in themes.enumerated() {
            shFont.badge(t, x: pad + Double(i) * (t3 + 6) + t3 / 2, y: 164, w: t3, h: 34, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, radio: "kd_th_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill)
        }
        shFont.badge("Áp dụng", x: midX, y: 228, w: fullW, h: 40, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "kd_reader", altText: "Đang căn lại trang sách...", toast: "Đã cập nhật cỡ chữ & nền Sepia ✓")

        return [pHome.build(), pRead.build(), pShelf.build(), pStore.build(), pNotes.build(), shFont.build()]
    }
}
