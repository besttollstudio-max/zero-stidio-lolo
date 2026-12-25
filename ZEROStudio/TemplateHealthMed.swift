import SwiftUI

extension AppTemplateBuilder {
    static func buildHealthMedApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addHealthDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("heart.fill", "Tóm tắt", "hm_home"),
                ("cross.case.fill", "Đặt khám", "hm_book"),
                ("pills.fill", "Thuốc", "hm_meds"),
                ("shield.fill", "Hồ sơ Y tế", "hm_id")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "hm_home", name: "Sức Khỏe · Tóm Tắt", contentHeight: 980, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("Tóm tắt Sức khỏe", x: pad + 88, y: 27, w: 172, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pHome.frame(.avatarStory, x: cw - pad - 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "hm_id", pin: .top)

        pHome.frame(.heroCard, x: midX, y: 132, w: fullW, h: 128, radius: 18)
        pHome.badge("Hoạt động hôm nay", x: pad + 78, y: 86, w: 148, h: 17, style: .plainText, tone: .muted)
        let rings: [(String, String, String, StudioSemanticTone)] = [("84", "520 kcal", "Di chuyển", .red), ("68", "34 phút", "Tập luyện", .green), ("92", "11 giờ", "Đứng lên", .cyan)]
        let rStep = fullW / 3.0
        for (i, rg) in rings.enumerated() {
            let rx = pad + rStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: rx, y: 134, w: 66, h: 66, placeholder: rg.0)
            pHome.badge(rg.1, x: rx, y: 134, w: 54, h: 15, style: .plainText, tone: rg.3)
            pHome.badge(rg.2, x: rx, y: 180, w: rStep - 6, h: 14, style: .plainText, tone: .muted)
        }

        pHome.badge("Được ghim", x: pad + 48, y: 222, w: 92, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("Nhắc uống thuốc", x: cw - pad - 60, y: 222, w: 114, h: 22, style: .softPill, tone: .accent, tap: .showPushBanner, targetPage: "hm_meds", altText: "Sức Khỏe · Đến giờ uống Vitamin D3", altTone: .green, toast: "Nhắc nhở 18:30: Uống 1 viên Vitamin D3 sau bữa ăn!")

        pHome.frame(.heroCard, x: midX, y: 326, w: fullW, h: 162, radius: 18, tap: .openSheet, targetPage: "hm_sh_vitals")
        pHome.icon("heart.fill", x: pad + 24, y: 266, size: 19, tone: .red, motion: .pulse)
        pHome.badge("Nhịp tim", x: pad + 76, y: 266, w: 78, h: 18, style: .plainText, tone: .red)
        pHome.badge("72 BPM · Bình thường", x: cw - pad - 82, y: 266, w: 146, h: 18, style: .softPill, tone: .green)
        pHome.frame(.sparklineChart, x: midX, y: 344, w: fullW - 24, h: 102, accent: true, radius: 12)

        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 472, w: halfW, h: 104, radius: 18)
        pHome.icon("figure.walk", x: pad + 26, y: 444, size: 20, tone: .green)
        pHome.badge("8,420", x: pad + halfW / 2, y: 474, w: halfW - 14, h: 26, style: .plainText, tone: .neutral)
        pHome.badge("Bước chân hôm nay", x: pad + halfW / 2, y: 502, w: halfW - 14, h: 14, style: .plainText, tone: .muted)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 472, w: halfW, h: 104, radius: 18)
        pHome.icon("bed.double.fill", x: cw - pad - halfW + 26, y: 444, size: 20, tone: .purple)
        pHome.badge("7g 42p", x: cw - pad - halfW / 2, y: 474, w: halfW - 14, h: 26, style: .plainText, tone: .neutral)
        pHome.badge("Giấc ngủ sâu 92%", x: cw - pad - halfW / 2, y: 502, w: halfW - 14, h: 14, style: .plainText, tone: .muted)

        pHome.badge("Chăm sóc y tế", x: pad + 62, y: 554, w: 122, h: 19, style: .plainText, tone: .neutral)
        pHome.frame(.richRow, x: midX, y: 616, w: fullW, h: 74, radius: 16, tap: .navigatePage, targetPage: "hm_book")
        pHome.icon("cross.case.fill", x: pad + 28, y: 616, size: 22, tone: .accent)
        pHome.badge("Đặt lịch khám Tổng quát", x: pad + 148, y: 604, w: 196, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("BS. Nguyễn Minh · Vinmec Times City", x: pad + 168, y: 628, w: 236, h: 15, style: .plainText, tone: .muted)
        pHome.icon("chevron.right", x: cw - pad - 18, y: 616, size: 13, tone: .muted)
        addHealthDock(pHome, active: 0)

        let pBook = PageCraft(id: "hm_book", name: "Đặt Lịch Khám", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pBook.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pBook.badge("Đặt lịch khám bác sĩ", x: pad + 96, y: 27, w: 186, h: 22, style: .plainText, tone: .neutral, pin: .top)
        let slots = ["08:30", "09:30", "14:00", "16:30"]
        for (i, sl) in slots.enumerated() {
            pBook.badge(sl, x: pad + 44.0 + Double(i) * 86.0, y: 84, w: 78, h: 30, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, hScroll: "hm_slots", radio: "hm_sl_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill)
        }
        let hmSymId = pBook.frame(.inputField, id: "hm_sym_in", x: midX, y: 148, w: fullW, h: 46, radius: 14, placeholder: "Mô tả triệu chứng hoặc chuyên khoa...")
        pBook.badge("Test Trống", x: pad + halfW / 2, y: 224, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: hmSymId, toast: "Vui lòng nhập triệu chứng trước khi đặt lịch!")
        pBook.badge("Xác Nhận Đặt Khám", x: cw - pad - halfW / 2, y: 224, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "hm_home", altText: "Đang giữ lịch tại Vinmec...", toast: "Đặt lịch khám 09:30 thành công ✓")
        addHealthDock(pBook, active: 1)

        let pMeds = PageCraft(id: "hm_meds", name: "Lịch Uống Thuốc", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pMeds.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pMeds.badge("Thuốc & Vitamin", x: pad + 82, y: 27, w: 158, h: 22, style: .plainText, tone: .neutral, pin: .top)
        let meds = [("Vitamin D3 · 1000 IU", "08:00 · Đã uống", true), ("Omega-3 Fish Oil", "18:30 · Sắp đến giờ", false)]
        for (i, m) in meds.enumerated() {
            let my = 102.0 + Double(i) * 76.0
            pMeds.frame(.richRow, x: midX, y: my, w: fullW, h: 66, radius: 14)
            pMeds.icon("pills.fill", x: pad + 26, y: my, size: 20, tone: m.2 ? .green : .cyan)
            pMeds.badge(m.0, x: pad + 132, y: my - 11, w: 174, h: 18, style: .plainText, tone: .neutral)
            pMeds.badge(m.1, x: pad + 124, y: my + 11, w: 158, h: 15, style: .plainText, tone: m.2 ? .green : .muted)
            pMeds.badge(m.2 ? "Đã uống ✓" : "Đánh dấu", x: cw - pad - 48, y: my, w: 78, h: 28, style: m.2 ? .softPill : .solidPill, tone: m.2 ? .green : .accent, tap: .toggleState, altText: m.2 ? "Đánh dấu" : "Đã uống ✓", altTone: m.2 ? .accent : .green)
        }
        addHealthDock(pMeds, active: 2)

        let pId = PageCraft(id: "hm_id", name: "Hồ Sơ Y Tế", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pId.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pId.badge("Medical ID · Khẩn Cấp", x: pad + 98, y: 27, w: 192, h: 22, style: .plainText, tone: .red, pin: .top)
        pId.frame(.heroCard, x: midX, y: 142, w: fullW, h: 140, radius: 18)
        pId.badge("Nhóm máu: O+  ·  Chiều cao: 1m75", x: pad + 132, y: 108, w: 244, h: 19, style: .plainText, tone: .neutral)
        pId.badge("Dị ứng thuốc: Không ghi nhận", x: pad + 114, y: 142, w: 206, h: 17, style: .plainText, tone: .green)
        pId.badge("Gọi Cấp Cứu 115 (Test Cảnh Báo)", x: midX, y: 256, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .showErrorAlert, altText: "Xác nhận cuộc gọi khẩn cấp 115?", toast: "Hệ thống sẽ gửi kèm vị trí GPS & Hồ sơ Y tế (Nhóm máu O+) khi gọi khẩn cấp!")
        addHealthDock(pId, active: 3)

        let pLog = PageCraft(id: "hm_log", name: "Chi Tiết ECG", builtHeight: ch, topBleed: false, bottomBleed: true)
        pLog.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pLog.badge("Điện tâm đồ ECG", x: midX, y: 27, w: 162, h: 20, style: .plainText, tone: .red, pin: .top)
        addHealthDock(pLog, active: 0)

        let shVit = PageCraft(id: "hm_sh_vitals", name: "Ghi Chỉ Số Mới", kind: .sheet, sheetHeight: 270)
        shVit.badge("Thêm chỉ số Nhịp tim / SpO2", x: pad + 118, y: 32, w: 222, h: 20, style: .plainText, tone: .neutral)
        shVit.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shVit.frame(.inputField, x: midX, y: 98, w: fullW, h: 44, radius: 12, placeholder: "Nhập nhịp tim (vd: 74 BPM)...")
        shVit.badge("Lưu Chỉ Số", x: midX, y: 178, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .goBack, toast: "Đã cập nhật chỉ số sức khỏe ✓")

        let shEmg = PageCraft(id: "hm_sh_emg", name: "Liên Hệ Khẩn Cấp", kind: .sheet, sheetHeight: 230)
        shEmg.badge("Liên hệ khẩn cấp", x: midX, y: 32, w: 152, h: 20, style: .plainText, tone: .red)
        shEmg.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shEmg.badge("Gọi Người Thân (0988 ••• 686)", x: midX, y: 112, w: fullW, h: 44, style: .solidPill, tone: .red, tap: .goBack)

        return [pHome.build(), pBook.build(), pMeds.build(), pId.build(), pLog.build(), shVit.build(), shEmg.build()]
    }
}
