import SwiftUI

extension AppTemplateBuilder {
    static func buildDuolingoApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addDuoDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String)] = [
                ("house.fill", "duo_path"),
                ("trophy.fill", "duo_league"),
                ("bag.fill", "duo_shop"),
                ("person.fill", "duo_profile"),
                ("bell.badge.fill", "duo_quests")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY, size: 22, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.1, pin: .bottom)
            }
        }

        let pPath = PageCraft(id: "duo_path", name: "Lộ Trình Học", contentHeight: 920, builtHeight: ch, topBleed: false, bottomBleed: true)
        pPath.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pPath.badge("🇺🇸 EN", x: pad + 34, y: 27, w: 66, h: 28, style: .softPill, tone: .accent, tap: .showToast, toast: "Khóa học Tiếng Anh · B1", pin: .top)
        pPath.badge("🔥 128", x: midX - 44, y: 27, w: 72, h: 28, style: .softPill, tone: .amber, tap: .showPushBanner, targetPage: "duo_quiz", altText: "Duolingo · Giữ chuỗi 128 ngày! 🦉", altTone: .green, toast: "Chỉ cần 3 phút hoàn thành 1 bài học để giữ vững chuỗi Streak!", pin: .top)
        pPath.badge("💎 4.2K", x: midX + 46, y: 27, w: 78, h: 28, style: .softPill, tone: .cyan, tap: .navigatePage, targetPage: "duo_shop", pin: .top)
        pPath.badge("❤️ 5", x: cw - pad - 30, y: 27, w: 56, h: 28, style: .softPill, tone: .red, tap: .openSheet, targetPage: "duo_sh_hearts", pin: .top)

        pPath.frame(.mediumBanner, x: midX, y: 108, w: fullW, h: 86, accent: true, radius: 18, border: .none, tap: .openSheet, targetPage: "duo_sh_guide")
        pPath.badge("PHẦN 3 · CỬA 1", x: pad + 68, y: 84, w: 112, h: 16, style: .plainText, tone: .onColor)
        pPath.badge("Giao tiếp công việc & Công nghệ", x: pad + 132, y: 114, w: 238, h: 20, style: .plainText, tone: .onColor)
        pPath.icon("book.fill", x: cw - pad - 28, y: 108, size: 22, tone: .onColor, tap: .openSheet, targetPage: "duo_sh_guide")

        let nodes: [(Double, Double, String, Bool, Bool)] = [
            (midX, 224, "checkmark.circle.fill", true, false),
            (midX + 54, 320, "checkmark.circle.fill", true, false),
            (midX + 18, 418, "star.fill", true, true),
            (midX - 52, 518, "lock.fill", false, false),
            (midX - 24, 616, "lock.fill", false, false),
            (midX + 22, 714, "trophy.fill", false, false)
        ]
        for nd in nodes {
            if nd.4 {
                pPath.badge("BẮT ĐẦU", x: nd.0, y: nd.1 - 50, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "duo_quiz", motion: .pulse)
            }
            pPath.frame(.circleIcon, x: nd.0, y: nd.1, w: nd.4 ? 76 : 66, h: nd.4 ? 76 : 66, accent: nd.3, border: .bold, surface: .shadow, tap: nd.3 ? .navigatePage : .showErrorAlert, targetPage: nd.3 ? "duo_quiz" : "", altText: "Bài học chưa mở khóa", toast: "Hoàn thành bài hiện tại ở Cửa 1 để mở khóa chặng tiếp theo!")
            pPath.icon(nd.2, x: nd.0, y: nd.1, size: nd.4 ? 28 : 24, tone: nd.3 ? .onColor : .muted)
        }
        addDuoDock(pPath, active: 0)

        let pQuiz = PageCraft(id: "duo_quiz", name: "Làm Bài Quiz", builtHeight: ch, topBleed: false, bottomBleed: true)
        pQuiz.icon("xmark", x: pad + 14, y: 28, size: 20, tone: .muted, tap: .goBack, pin: .top)
        pQuiz.frame(.progressThin, x: midX - 8, y: 28, w: fullW - 102, h: 14, pin: .top)
        pQuiz.badge("❤️ 5", x: cw - pad - 24, y: 28, w: 50, h: 24, style: .softPill, tone: .red, pin: .top)

        pQuiz.badge("Chọn nghĩa đúng của câu sau:", x: pad + 114, y: 82, w: 220, h: 20, style: .plainText, tone: .neutral)
        pQuiz.frame(.heroCard, x: midX, y: 148, w: fullW, h: 86, radius: 18)
        pQuiz.icon("speaker.wave.2.fill", x: pad + 32, y: 148, size: 24, tone: .accent, tap: .showToast, toast: "🔊 'Ship your iOS app faster!'")
        pQuiz.badge("\"Ship your iOS app faster!\"", x: pad + 168, y: 148, w: 224, h: 22, style: .plainText, tone: .neutral)

        let ans = [("Phát hành app iOS nhanh hơn!", true), ("Mua một chiếc thuyền mới", false), ("Tắt nguồn điện thoại ngay", false), ("Đặt vé máy bay ngày mai", false)]
        for (i, a) in ans.enumerated() {
            let ay = 236.0 + Double(i) * 68.0
            let aid = "duo_ans_\(i)"
            pQuiz.frame(.singleRow, id: aid, x: midX, y: ay, w: fullW, h: 56, radius: 16, border: .bold, tap: a.1 ? .showLoadingThen : .triggerShakeError, targetPage: a.1 ? "duo_path" : "", targetPiece: a.1 ? "" : aid, altText: a.1 ? "Chính xác! +25 XP 🎉" : "", toast: a.1 ? "Tuyệt vời! Bạn nhận +25 XP & giữ chuỗi 129 ngày 🔥" : "Sai mất rồi! Thử chọn đáp án khác nhé (-1 ❤️)")
            pQuiz.badge(a.0, x: midX, y: ay, w: fullW - 24, h: 19, style: .plainText, tone: .neutral)
        }
        pQuiz.badge("KIỂM TRA", x: midX, y: ch - 44, w: fullW, h: 48, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "duo_path", altText: "Chính xác! +25 XP 🎉", toast: "Hoàn thành bài học · +25 XP 🔥", pin: .bottom)

        let pLg = PageCraft(id: "duo_league", name: "Giải Kim Cương", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pLg.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pLg.badge("💎 Giải Đấu Kim Cương", x: midX, y: 27, w: 196, h: 22, style: .plainText, tone: .cyan, pin: .top)
        let ranks = [("1. Huỳnh Nguyên (Bạn)", "2,480 XP", StudioSemanticTone.amber), ("2. Minh An", "2,120 XP", .neutral), ("3. Thảo Vy", "1,890 XP", .neutral)]
        for (i, r) in ranks.enumerated() {
            let ry = 98.0 + Double(i) * 70.0
            pLg.frame(.richRow, x: midX, y: ry, w: fullW, h: 58, radius: 14)
            pLg.badge(r.0, x: pad + 114, y: ry, w: 196, h: 18, style: .plainText, tone: r.2)
            pLg.badge(r.1, x: cw - pad - 48, y: ry, w: 82, h: 22, style: .softPill, tone: .accent)
        }
        addDuoDock(pLg, active: 1)

        let pShop = PageCraft(id: "duo_shop", name: "Cửa Hàng Gem", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pShop.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pShop.badge("Cửa hàng · 💎 4,250", x: pad + 92, y: 27, w: 176, h: 22, style: .plainText, tone: .cyan, pin: .top)
        pShop.frame(.richRow, x: midX, y: 102, w: fullW, h: 74, radius: 16, tap: .showToast, toast: "Đã mua Đông Băng Chuỗi (-200 💎) ✓")
        pShop.badge("❄️ Đông Băng Chuỗi Streak", x: pad + 126, y: 90, w: 220, h: 19, style: .plainText, tone: .neutral)
        pShop.badge("200 💎", x: cw - pad - 42, y: 102, w: 68, h: 28, style: .solidPill, tone: .cyan)
        addDuoDock(pShop, active: 2)

        let pProf = PageCraft(id: "duo_profile", name: "Hồ Sơ Học", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pProf.badge("Huỳnh Nguyên · 128 Ngày 🔥", x: midX, y: 27, w: 220, h: 20, style: .plainText, tone: .neutral, pin: .top)
        addDuoDock(pProf, active: 3)

        let pQst = PageCraft(id: "duo_quests", name: "Nhiệm Vụ Ngày", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pQst.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pQst.badge("Nhiệm vụ hằng ngày", x: pad + 92, y: 27, w: 176, h: 22, style: .plainText, tone: .neutral, pin: .top)
        addDuoDock(pQst, active: 4)

        let shHrt = PageCraft(id: "duo_sh_hearts", name: "Hồi Phục Trái Tim", kind: .sheet, sheetHeight: 260)
        shHrt.badge("Bạn có 5/5 Trái Tim ❤️", x: midX, y: 32, w: 184, h: 20, style: .plainText, tone: .red)
        shHrt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shHrt.badge("Super Duolingo · Tim Vô Hạn", x: midX, y: 108, w: fullW, h: 44, style: .solidPill, tone: .accent, tap: .goBack, toast: "Mở dùng thử 14 ngày Super Duolingo ✓")
        shHrt.badge("Luyện tập kiếm Tim miễn phí", x: midX, y: 166, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .navigatePage, targetPage: "duo_quiz")

        let shGde = PageCraft(id: "duo_sh_guide", name: "Sổ Tay Ngữ Pháp", kind: .sheet, sheetHeight: 240)
        shGde.badge("Sổ Tay · Phần 3 Cửa 1", x: pad + 102, y: 32, w: 192, h: 20, style: .plainText, tone: .accent)
        shGde.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shGde.badge("Cụm từ mẫu: Ship it · Deploy · Launch", x: midX, y: 106, w: fullW, h: 42, style: .softPill, tone: .accent, tap: .goBack)

        return [pPath.build(), pQuiz.build(), pLg.build(), pShop.build(), pProf.build(), pQst.build(), shHrt.build(), shGde.build()]
    }
}
