import SwiftUI

extension AppTemplateBuilder {
    static func buildNotionApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addNotionDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "nt_home"),
                ("magnifyingglass", "Search", "nt_search"),
                ("bell.badge.fill", "Inbox", "nt_inbox"),
                ("plus.circle.fill", "New Page", "nt_sh_slash")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                let isSh = it.2.hasPrefix("nt_sh")
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .neutral : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .neutral : .muted, tap: active == idx ? .none : (isSh ? .openSheet : .navigatePage), targetPage: it.2, pin: .bottom)
            }
        }

        let pHome = PageCraft(id: "nt_home", name: "Notion · Home", contentHeight: 920, builtHeight: ch, topBleed: false, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pHome.badge("⬜ ZERO Workspace ▾", x: pad + 88, y: 27, w: 172, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .neutral, tap: .showPushBanner, targetPage: "nt_inbox", altText: "Notion · Comment on Roadmap 2026", altTone: .accent, toast: "Minh An mentioned you in 'v2.19 Launch Checklist'!", pin: .top)

        pHome.badge("Jump back in", x: pad + 56, y: 78, w: 108, h: 17, style: .plainText, tone: .muted)
        let recW = 152.0
        let recPages = [("🚀 Roadmap 2026", "Updated 2m ago"), ("✅ Daily Tasks", "4/6 completed"), ("📊 Sprint Board", "Database View")]
        for (i, rp) in recPages.enumerated() {
            let rx = pad + recW / 2.0 + Double(i) * (recW + 10.0)
            pHome.frame(.bentoSquare, x: rx, y: 146, w: recW, h: 98, radius: 12, tap: .navigatePage, targetPage: i == 2 ? "nt_board" : "nt_doc", hScroll: "nt_recent")
            pHome.badge(rp.0, x: rx, y: 132, w: recW - 14, h: 19, style: .plainText, tone: .neutral, hScroll: "nt_recent")
            pHome.badge(rp.1, x: rx, y: 162, w: recW - 14, h: 14, style: .plainText, tone: .muted, hScroll: "nt_recent")
        }

        pHome.badge("PRIVATE PAGES", x: pad + 58, y: 224, w: 112, h: 15, style: .plainText, tone: .muted)
        let tree: [(String, String, String, Double)] = [
            ("doc.text.fill", "🚀 ZERO STUDIO Roadmap 2026", "nt_doc", 0),
            ("checklist", "   ↳ Launch Checklist v2.19", "nt_doc", 14),
            ("tablecells.fill", "📊 Sprint Kanban Database", "nt_board", 0),
            ("folder.fill", "📚 SwiftUI Architecture Wiki", "nt_doc", 0),
            ("sparkles", "🤖 Notion AI Prompt Library", "nt_sh_ai", 0)
        ]
        for (i, tr) in tree.enumerated() {
            let ty = 268.0 + Double(i) * 54.0
            let isSh = tr.2.hasPrefix("nt_sh")
            pHome.frame(.singleRow, x: midX, y: ty, w: fullW, h: 46, radius: 8, tap: isSh ? .openSheet : .navigatePage, targetPage: tr.2)
            pHome.icon(tr.0, x: pad + 22 + tr.3, y: ty, size: 17, tone: i == 4 ? .purple : .neutral)
            pHome.badge(tr.1, x: pad + 148 + tr.3, y: ty, w: fullW - 60, h: 18, style: .plainText, tone: .neutral)
            pHome.icon("chevron.right", x: cw - pad - 16, y: ty, size: 12, tone: .muted)
        }
        addNotionDock(pHome, active: 0)

        let pDoc = PageCraft(id: "nt_doc", name: "Roadmap Doc", contentHeight: 760, builtHeight: ch, topBleed: false, bottomBleed: true)
        pDoc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pDoc.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pDoc.badge("Roadmap 2026", x: midX, y: 27, w: 140, h: 20, style: .plainText, tone: .neutral, pin: .top)
        pDoc.badge("Share", x: cw - pad - 34, y: 27, w: 58, h: 26, style: .softPill, tone: .accent, tap: .showToast, toast: "Copied Notion link ✓", pin: .top)

        pDoc.badge("🚀 ZERO STUDIO v2.19", x: pad + 114, y: 84, w: 220, h: 28, style: .plainText, tone: .neutral)
        pDoc.frame(.sunkenPanel, x: midX, y: 142, w: fullW, h: 64, radius: 10)
        pDoc.badge("💡 Callout: 55 app chuẩn 1-1 · 405 nhãn động 60fps!", x: midX, y: 142, w: fullW - 20, h: 17, style: .plainText, tone: .neutral)

        pDoc.badge("To-do Checklist (Chạm tích hoàn thành)", x: pad + 128, y: 200, w: 252, h: 16, style: .plainText, tone: .muted)
        let checks = [("Hoàn thiện 15/15 MXH & Giải Trí", true), ("Hoàn thiện 14/14 Tài Chính & Crypto", true), ("Tự quét 0 lỗi Swift trước khi xuất zip", false)]
        for (i, ck) in checks.enumerated() {
            let cy = 244.0 + Double(i) * 52.0
            pDoc.frame(.singleRow, x: midX, y: cy, w: fullW, h: 44, radius: 8, tap: .toggleState)
            pDoc.icon(ck.1 ? "checkmark.circle.fill" : "circle", x: pad + 22, y: cy, size: 19, tone: ck.1 ? .accent : .muted, tap: .toggleState, altSymbol: ck.1 ? "circle" : "checkmark.circle.fill", altTone: ck.1 ? .muted : .accent)
            pDoc.badge(ck.0, x: pad + 162, y: cy, w: fullW - 56, h: 17, style: .plainText, tone: .neutral)
        }
        pDoc.badge("+ Gõ / Thêm Block (Slash Command)", x: midX, y: 422, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .openSheet, targetPage: "nt_sh_slash")
        addNotionDock(pDoc, active: 0)

        let pBrd = PageCraft(id: "nt_board", name: "Database Board", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pBrd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pBrd.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pBrd.badge("📊 Sprint Database", x: midX, y: 27, w: 164, h: 20, style: .plainText, tone: .neutral, pin: .top)
        pBrd.frame(.segmentedBar, x: midX, y: 80, w: fullW, h: 36, placeholder: "Board|Table|Timeline")
        pBrd.frame(.richRow, x: midX, y: 146, w: fullW, h: 68, radius: 10, tap: .navigatePage, targetPage: "nt_doc")
        pBrd.badge("Build v2.19 (+22 Apps)", x: pad + 106, y: 136, w: 184, h: 18, style: .plainText, tone: .neutral)
        pBrd.badge("In Progress", x: cw - pad - 54, y: 146, w: 88, h: 22, style: .softPill, tone: .amber)
        addNotionDock(pBrd, active: 0)

        let pSrch = PageCraft(id: "nt_search", name: "Quick Find", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        let ntSId = pSrch.frame(.searchBar, id: "nt_srch_in", x: midX, y: 27, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Quick Find in ZERO Workspace...")
        pSrch.badge("Test Empty Query", x: midX, y: 84, w: fullW, h: 38, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: ntSId, toast: "Enter page title or keyword to search!")
        addNotionDock(pSrch, active: 1)

        let pInb = PageCraft(id: "nt_inbox", name: "Notion Inbox", contentHeight: 740, builtHeight: ch, topBleed: false, bottomBleed: true)
        pInb.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: false, radius: 0, border: .none, pin: .top)
        pInb.badge("Inbox", x: pad + 40, y: 27, w: 78, h: 22, style: .plainText, tone: .neutral, pin: .top)
        pInb.badge("Export PDF (Test Plus Plan)", x: midX, y: 102, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Notion Plus Required", toast: "Xuất toàn bộ Workspace kèm ảnh độ phân giải cao yêu cầu gói Notion Plus!")
        addNotionDock(pInb, active: 2)

        let shSl = PageCraft(id: "nt_sh_slash", name: "Slash / Commands", kind: .sheet, sheetHeight: 280)
        shSl.badge("Insert Block (/)", x: pad + 78, y: 32, w: 146, h: 20, style: .plainText, tone: .neutral)
        shSl.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shSl.badge("✅ To-do Checklist", x: midX, y: 94, w: fullW, h: 40, style: .softPill, tone: .accent, tap: .navigatePage, targetPage: "nt_doc")
        shSl.badge("📊 Database Table", x: midX, y: 148, w: fullW, h: 40, style: .softPill, tone: .green, tap: .navigatePage, targetPage: "nt_board")
        shSl.badge("✨ Ask Notion AI", x: midX, y: 202, w: fullW, h: 40, style: .solidPill, tone: .purple, tap: .openSheet, targetPage: "nt_sh_ai")

        let shAi = PageCraft(id: "nt_sh_ai", name: "Notion AI", kind: .sheet, sheetHeight: 260)
        shAi.badge("✨ Ask Notion AI", x: pad + 78, y: 32, w: 146, h: 20, style: .plainText, tone: .purple)
        shAi.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        shAi.badge("Summarize Roadmap 2026", x: midX, y: 104, w: fullW, h: 44, style: .solidPill, tone: .purple, tap: .showLoadingThen, targetPage: "nt_doc", altText: "Notion AI is writing...", toast: "AI Summary added to page ✓")

        return [pHome.build(), pDoc.build(), pBrd.build(), pSrch.build(), pInb.build(), shSl.build(), shAi.build()]
    }
}
