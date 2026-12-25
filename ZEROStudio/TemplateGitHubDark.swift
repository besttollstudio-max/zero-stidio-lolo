import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // J. GITHUB MOBILE iOS 1-1 — 8 MÀN HÌNH + 3 BẢNG TRƯỢT (MY WORK · REPO · CODE · ACTIONS!)
    // =========================================================================
    static func buildGitHubDarkApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addGHDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home", "gh_home"),
                ("tray.full.fill", "Inbox", "gh_inbox"),
                ("magnifyingglass", "Explore", "gh_explore"),
                ("person.fill", "Profile", "gh_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 1 && active != 1 {
                    p.badge("3", x: ix + 12, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .accent, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        func addGHTopBar(_ p: PageCraft, title: String, rightIcon: String = "", rightPage: String = "") {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .accent, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 22, style: .plainText, tone: .onColor, pin: .top)
            if !rightIcon.isEmpty {
                let act: StudioTapActionType = rightPage.hasPrefix("gh_sh") ? .openSheet : (rightPage.isEmpty ? .none : .navigatePage)
                p.icon(rightIcon, x: cw - pad - 16, y: 27, size: 19, tone: .accent, tap: act, targetPage: rightPage, pin: .top)
            }
        }

        // =====================================================================
        // 1. HOME (CHUẨN GITHUB iOS: MY WORK 6 MỤC + FAVORITES + SHORTCUTS!)
        // =====================================================================
        let pHome = PageCraft(
            id: "gh_home", name: "GitHub · Home",
            contentHeight: 960, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Home", x: pad + 34, y: 27, w: 68, h: 26, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 52, y: 27, size: 19, tone: .accent, tap: .navigatePage, targetPage: "gh_explore", pin: .top)
        pHome.icon("plus.circle.fill", x: cw - pad - 16, y: 27, size: 21, tone: .accent, tap: .openSheet, targetPage: "gh_sh_create", pin: .top)

        // Nhóm My Work (6 dòng đặc trưng GitHub iOS Mobile!)
        pHome.badge("My Work", x: pad + 42, y: 78, w: 84, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.tallContainer, x: midX, y: 254, w: fullW, h: 316, radius: 14)
        let myWork: [(String, String, StudioSemanticTone, String, String)] = [
            ("ladybug.fill", "Issues", .green, "gh_issues", "6"),
            ("arrow.triangle.pull", "Pull Requests", .accent, "gh_repo", "2"),
            ("bubble.left.fill", "Discussions", .purple, "gh_inbox", ""),
            ("folder.fill", "Repositories", .neutral, "gh_repo", "14"),
            ("play.circle.fill", "Actions CI/CD", .amber, "gh_actions", "Live"),
            ("person.2.fill", "Organizations", .red, "gh_profile", "")
        ]
        for (i, mw) in myWork.enumerated() {
            let my = 122.0 + Double(i) * 52.0
            pHome.frame(.iconBoxSmall, x: pad + 26, y: my, w: 30, h: 30, accent: false, radius: 8, border: .none, surface: .sunken, tap: .navigatePage, targetPage: mw.3)
            pHome.icon(mw.0, x: pad + 26, y: my, size: 15, tone: mw.2)
            pHome.badge(mw.1, x: pad + 114, y: my, w: 132, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: mw.3)
            if !mw.4.isEmpty {
                pHome.badge(mw.4, x: cw - pad - 54, y: my, w: 48, h: 20, style: .softPill, tone: mw.2)
            }
            pHome.icon("chevron.right", x: cw - pad - 18, y: my, size: 13, tone: .muted)
            if i < myWork.count - 1 {
                pHome.frame(.dividerLine, x: midX + 20, y: my + 26, w: fullW - 56, h: 4)
            }
        }

        // Favorites (Kho Đánh Dấu Sao)
        pHome.badge("Favorites", x: pad + 44, y: 440, w: 86, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Edit", x: cw - pad - 24, y: 440, w: 46, h: 18, style: .plainText, tone: .accent, tap: .showToast, toast: "Chỉnh sửa danh sách Favorites")
        let favs: [(String, String, String)] = [
            ("besttollstudio-max / zero-studio", "Swift · v2.15 · Updated 2m ago", "Private"),
            ("besttollstudio-max / zero-deploy-ios", "Swift · v8 Turbo · Updated 1h ago", "Private"),
            ("besttollstudio-max / admin-core-api", "Python · FastAPI · Live on Render", "Private")
        ]
        for (i, fv) in favs.enumerated() {
            let fy = 496.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: fy, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "gh_repo")
            pHome.icon("lock.fill", x: pad + 26, y: fy, size: 18, tone: .amber)
            pHome.badge(fv.0, x: pad + 158, y: fy - 11, w: 222, h: 18, style: .plainText, tone: .neutral)
            pHome.badge(fv.1, x: pad + 154, y: fy + 11, w: 214, h: 15, style: .plainText, tone: .muted)
            pHome.badge(fv.2, x: cw - pad - 38, y: fy, w: 58, h: 20, style: .outlinePill, tone: .muted)
        }

        // Actions Gần Nhất
        pHome.badge("Recent Workflow Runs", x: pad + 88, y: 744, w: 174, h: 20, style: .plainText, tone: .neutral)
        pHome.frame(.richRow, x: midX, y: 800, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "gh_actions")
        pHome.icon("checkmark.circle.fill", x: pad + 26, y: 800, size: 20, tone: .green)
        pHome.badge("Build Unsigned IPA #142", x: pad + 138, y: 788, w: 184, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("main · ARM64 Fast · 1m 42s", x: pad + 142, y: 812, w: 192, h: 15, style: .plainText, tone: .green)
        pHome.badge("IPA", x: cw - pad - 34, y: 800, w: 46, h: 22, style: .solidPill, tone: .accent)
        addGHDock(pHome, active: 0)

        // =====================================================================
        // 2. CHI TIẾT REPOSITORY (CODE · ISSUES · ACTIONS · STAR TOGGLE!)
        // =====================================================================
        let pRepo = PageCraft(id: "gh_repo", name: "Repository", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        addGHTopBar(pRepo, title: "zero-studio", rightIcon: "arrow.triangle.branch", rightPage: "gh_sh_branch")

        pRepo.frame(.heroCard, x: midX, y: 126, w: fullW, h: 118, radius: 14)
        pRepo.badge("besttollstudio-max / zero-studio", x: pad + 126, y: 88, w: 236, h: 19, style: .plainText, tone: .neutral)
        pRepo.badge("Private", x: cw - pad - 38, y: 88, w: 56, h: 20, style: .outlinePill, tone: .muted)
        pRepo.badge("iOS 16+ SwiftUI Visual App Builder · 120Hz", x: pad + 148, y: 116, w: 280, h: 16, style: .plainText, tone: .muted)
        pRepo.badge("★ Star · 128", x: pad + 64, y: 154, w: 108, h: 28, style: .outlinePill, tone: .amber, tap: .toggleState, altText: "★ Starred · 129", altTone: .green, toast: "Đã Star kho zero-studio ⭐")
        pRepo.badge("main", x: pad + 162, y: 154, w: 72, h: 28, style: .iconPill, tone: .cyan, symbol: "arrow.triangle.branch", tap: .openSheet, targetPage: "gh_sh_branch")
        pRepo.badge("Actions", x: cw - pad - 48, y: 154, w: 78, h: 28, style: .solidPill, tone: .green, tap: .navigatePage, targetPage: "gh_actions")

        let repoFiles: [(String, String, String, StudioSemanticTone, String)] = [
            ("folder.fill", ".github/workflows", "build-ipa.yml", .accent, "gh_actions"),
            ("folder.fill", "ZEROStudio", "32 Swift files", .accent, "gh_code"),
            ("doc.text.fill", "project.yml", "XcodeGen 16.0", .cyan, "gh_code"),
            ("doc.text.fill", "README.md", "v2.15 Guide", .neutral, "gh_code")
        ]
        for (i, rf) in repoFiles.enumerated() {
            let ry = 228.0 + Double(i) * 58.0
            pRepo.frame(.singleRow, x: midX, y: ry, w: fullW, h: 48, radius: 12, tap: .navigatePage, targetPage: rf.4)
            pRepo.icon(rf.0, x: pad + 24, y: ry, size: 18, tone: rf.3)
            pRepo.badge(rf.1, x: pad + 114, y: ry, w: 146, h: 18, style: .plainText, tone: .neutral)
            pRepo.badge(rf.2, x: cw - pad - 68, y: ry, w: 100, h: 15, style: .plainText, tone: .muted)
            pRepo.icon("chevron.right", x: cw - pad - 16, y: ry, size: 13, tone: .muted)
        }
        pRepo.badge("Build & Đúc IPA (Actions)", x: midX, y: 492, w: fullW, h: 44, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "gh_actions", altText: "Triggering workflow_dispatch...", toast: "Đã kích hoạt Build Unsigned IPA ✓")
        addGHDock(pRepo, active: 0)

        // =====================================================================
        // 3. CODE VIEWER (XEM MÃ NGUỒN CÓ SỐ DÒNG!)
        // =====================================================================
        let pCode = PageCraft(id: "gh_code", name: "Code Viewer", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addGHTopBar(pCode, title: "ContentView.swift", rightIcon: "doc.on.doc.fill")
        pCode.badge("main · ZEROStudio/ContentView.swift", x: pad + 132, y: 78, w: 248, h: 22, style: .softPill, tone: .cyan)
        pCode.frame(.codeBlock, x: midX, y: 228, w: fullW, h: 256, accent: true, radius: 14)
        let codeLines: [(String, StudioSemanticTone)] = [
            ("import SwiftUI", .purple),
            ("struct ContentView: View {", .accent),
            ("  @StateObject var store = CanvasStore()", .cyan),
            ("  var body: some View {", .accent),
            ("    ZStack { store.theme.bg }", .green),
            ("  }", .neutral),
            ("}", .neutral)
        ]
        for (i, cl) in codeLines.enumerated() {
            pCode.badge(cl.0, x: pad + 184, y: 120.0 + Double(i) * 32.0, w: fullW - 44, h: 17, style: .plainText, tone: cl.1)
        }
        pCode.badge("Sao chép Raw Code", x: midX, y: 394, w: fullW, h: 42, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã sao chép ContentView.swift ✓")
        addGHDock(pCode, active: 0)

        // =====================================================================
        // 4. GITHUB ACTIONS CI/CD & LOG LỖI
        // =====================================================================
        let pAct = PageCraft(id: "gh_actions", name: "Actions CI/CD", contentHeight: 760, builtHeight: ch, topBleed: true, bottomBleed: true)
        addGHTopBar(pAct, title: "GitHub Actions")
        let runs: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("checkmark.circle.fill", "Build Unsigned IPA #142", "main · 1m 42s · ZEROStudio.ipa", .green, false),
            ("arrow.triangle.2.circlepath", "Build ZERO DEPLOY #88", "main · Running 32s · ARM64", .amber, false),
            ("xmark.circle.fill", "Build Unsigned IPA #141", "main · Exit code 65 · 2 errors", .red, true)
        ]
        for (i, r) in runs.enumerated() {
            let ry = 104.0 + Double(i) * 84.0
            pAct.frame(.richRow, x: midX, y: ry, w: fullW, h: 72, radius: 14, tap: r.4 ? .showErrorAlert : .showLoadingThen, targetPage: "gh_actions", altText: r.4 ? "Build Failed · Exit Code 65" : "Đang tải Artifact .ipa...", toast: r.4 ? "Xcodebuild lỗi 2 dòng tại Template.swift. Bấm Re-run sau khi sửa mã." : "Đã tải xong gói Artifact IPA ✓")
            pAct.icon(r.0, x: pad + 26, y: ry, size: 20, tone: r.3, motion: i == 1 ? .spin : .none)
            pAct.badge(r.1, x: pad + 148, y: ry - 12, w: 204, h: 19, style: .plainText, tone: .neutral)
            pAct.badge(r.2, x: pad + 154, y: ry + 12, w: 216, h: 15, style: .plainText, tone: .muted)
        }
        pAct.frame(.codeBlock, x: midX, y: 418, w: fullW, h: 162, accent: true, radius: 14)
        pAct.badge("✓ xcodegen generate (1.2s)", x: pad + 168, y: 362, w: fullW - 44, h: 17, style: .plainText, tone: .green)
        pAct.badge("✓ xcodebuild -arch arm64 -jobs 4", x: pad + 174, y: 394, w: fullW - 44, h: 17, style: .plainText, tone: .cyan)
        pAct.badge("✓ zip -qry ZEROStudio.ipa Payload", x: pad + 174, y: 426, w: fullW - 44, h: 17, style: .plainText, tone: .green)
        pAct.badge("✓ Upload Artifact v4 (2.98 MB)", x: pad + 170, y: 458, w: fullW - 44, h: 17, style: .plainText, tone: .accent)
        pAct.badge("Re-run All Jobs", x: midX, y: 538, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "gh_actions", altText: "Đang kích hoạt Re-run Jobs...", toast: "Đã bắt đầu chạy lại Workflow ✓")
        addGHDock(pAct, active: 0)

        // =====================================================================
        // 5. ISSUES · 6. INBOX · 7. EXPLORE · 8. PROFILE (CONTRIBUTION GRAPH!)
        // =====================================================================
        let pIss = PageCraft(id: "gh_issues", name: "Issues", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addGHTopBar(pIss, title: "Issues", rightIcon: "plus.circle.fill", rightPage: "gh_sh_create")
        pIss.frame(.segmentedBar, x: midX, y: 84, w: fullW, h: 38, placeholder: "Open (6)|Closed (42)|Mine")
        let issues: [(String, String, String, StudioSemanticTone)] = [
            ("#148 Bổ sung 6 app Admin chuẩn 1-1", "zero-studio · enhancement", "v2.15", .green),
            ("#146 Tối ưu đẩy 6 luồng GitHub API", "zero-deploy-ios · turbo", "Done", .purple),
            ("#144 Kiểm tra tràn viền Dynamic Island", "zero-studio · ui-polish", "bug", .red)
        ]
        for (i, isItem) in issues.enumerated() {
            let iy = 158.0 + Double(i) * 82.0
            pIss.frame(.richRow, x: midX, y: iy, w: fullW, h: 70, radius: 14, tap: .showToast, toast: "Đang mở \(isItem.0)")
            pIss.icon("ladybug.fill", x: pad + 26, y: iy, size: 19, tone: isItem.3)
            pIss.badge(isItem.0, x: pad + 158, y: iy - 12, w: 222, h: 18, style: .plainText, tone: .neutral)
            pIss.badge(isItem.1, x: pad + 138, y: iy + 12, w: 182, h: 15, style: .plainText, tone: .muted)
            pIss.badge(isItem.2, x: cw - pad - 38, y: iy, w: 58, h: 20, style: .softPill, tone: isItem.3)
        }
        addGHDock(pIss, active: 0)

        let pInb = PageCraft(id: "gh_inbox", name: "Inbox", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pInb.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pInb.badge("Inbox", x: pad + 38, y: 27, w: 72, h: 26, style: .plainText, tone: .onColor, pin: .top)
        pInb.badge("Test Push", x: cw - pad - 48, y: 27, w: 86, h: 26, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "gh_actions", altText: "GitHub Actions · Build Succeeded", altTone: .green, toast: "ZEROStudio.ipa đã đúc xong trên main (1m 38s)!", pin: .top)
        let inbChips = ["Inbox", "Focused", "Unread (3)", "Saved", "Done"]
        for (i, ic) in inbChips.enumerated() {
            pInb.badge(ic, x: pad + 50.0 + Double(i) * 98.0, y: 80, w: 90, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "gh_inb_chips", radio: "gh_inb_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let inbRows = [("Build Unsigned IPA #142 Succeeded", "zero-studio · 2m ago", StudioSemanticTone.green, "gh_actions"), ("PR #24: Turbo Build Optimizer", "zero-deploy-ios · 18m ago", .accent, "gh_repo"), ("Security alert: Token rotated", "account · 1h ago", .amber, "gh_profile")]
        for (i, r) in inbRows.enumerated() {
            let ry = 152.0 + Double(i) * 80.0
            pInb.frame(.richRow, x: midX, y: ry, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: r.3)
            pInb.icon("circle.fill", x: pad + 18, y: ry, size: 8, tone: r.2)
            pInb.badge(r.0, x: pad + 156, y: ry - 11, w: 230, h: 18, style: .plainText, tone: .neutral)
            pInb.badge(r.1, x: pad + 124, y: ry + 11, w: 166, h: 15, style: .plainText, tone: .muted)
        }
        addGHDock(pInb, active: 1)

        let pExp = PageCraft(id: "gh_explore", name: "Explore", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pExp.frame(.headerBar, x: midX, y: 44, w: cw, h: 88, accent: true, radius: 0, border: .none, pin: .top)
        pExp.badge("Explore", x: pad + 48, y: 22, w: 92, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pExp.frame(.searchBar, x: midX, y: 60, w: fullW, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Search GitHub repositories, code...")
        pExp.badge("Trending Swift Repositories", x: pad + 104, y: 114, w: 204, h: 20, style: .plainText, tone: .neutral)
        let trends = [("apple / swift-nio", "Event-driven network framework · ★ 8.2K"), ("yonaskolb / XcodeGen", "Generate Xcode projects from YAML · ★ 7.4K"), ("vapor / vapor", "Server-side Swift web framework · ★ 24.5K")]
        for (i, tr) in trends.enumerated() {
            let ty = 176.0 + Double(i) * 86.0
            pExp.frame(.richRow, x: midX, y: ty, w: fullW, h: 74, radius: 14, tap: .navigatePage, targetPage: "gh_repo")
            pExp.badge(tr.0, x: pad + 114, y: ty - 14, w: 200, h: 19, style: .plainText, tone: .accent)
            pExp.badge(tr.1, x: pad + 148, y: ty + 12, w: 268, h: 15, style: .plainText, tone: .muted)
            pExp.icon("star", x: cw - pad - 22, y: ty - 12, size: 19, tone: .muted, tap: .toggleState, altSymbol: "star.fill", altTone: .amber)
        }
        addGHDock(pExp, active: 2)

        let pProf = PageCraft(id: "gh_profile", name: "Profile", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 18, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("besttollstudio-max", x: pad + 146, y: 38, w: 168, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("iOS SwiftUI Builder · Zero Mac Setup", x: pad + 174, y: 64, w: 224, h: 16, style: .plainText, tone: .muted, pin: .top)
        pProf.badge("14 Repos · 128 Stars", x: pad + 142, y: 88, w: 160, h: 18, style: .softPill, tone: .accent, pin: .top)
        pProf.badge("Contributions · 2026", x: pad + 80, y: 136, w: 156, h: 19, style: .plainText, tone: .neutral)
        pProf.frame(.uptimeBars, x: midX, y: 176, w: fullW, h: 44, radius: 12)
        pProf.frame(.singleRow, x: midX, y: 244, w: fullW, h: 52, radius: 14, tap: .navigatePage, targetPage: "gh_repo")
        pProf.icon("folder.fill", x: pad + 24, y: 244, size: 19, tone: .accent)
        pProf.badge("Repositories (14)", x: pad + 114, y: 244, w: 144, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 244, size: 13, tone: .muted)
        pProf.frame(.singleRow, x: midX, y: 306, w: fullW, h: 52, radius: 14, tap: .navigatePage, targetPage: "gh_actions")
        pProf.icon("play.circle.fill", x: pad + 24, y: 306, size: 19, tone: .green)
        pProf.badge("Actions Build Minutes", x: pad + 126, y: 306, w: 168, h: 19, style: .plainText, tone: .neutral)
        pProf.badge("Free · 24%", x: cw - pad - 52, y: 306, w: 84, h: 22, style: .softPill, tone: .green)
        addGHDock(pProf, active: 3)

        // 3 BẢNG TRƯỢT
        let shCreate = PageCraft(id: "gh_sh_create", name: "Tạo Issue / Kho", kind: .sheet, sheetHeight: 310)
        shCreate.badge("Create New Issue", x: pad + 82, y: 34, w: 154, h: 22, style: .plainText, tone: .neutral)
        shCreate.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let ghIssInId = shCreate.frame(.inputField, id: "gh_issue_title", x: midX, y: 102, w: fullW, h: 44, radius: 12, placeholder: "Issue title (e.g. Fix dark header)...")
        shCreate.badge("Bỏ trống (Test lỗi)", x: pad + halfW / 2, y: 178, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: ghIssInId, toast: "Title can't be blank!")
        shCreate.badge("Submit Issue", x: cw - pad - halfW / 2, y: 178, w: halfW, h: 40, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "gh_issues", altText: "Creating issue #149...", toast: "Created Issue #149 ✓")

        let shBranch = PageCraft(id: "gh_sh_branch", name: "Đổi Nhánh Git", kind: .sheet, sheetHeight: 280)
        shBranch.badge("Switch Branch", x: pad + 72, y: 34, w: 132, h: 22, style: .plainText, tone: .neutral)
        shBranch.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let branches = ["main (default)", "dev-v2.15", "release-ipa"]
        for (i, br) in branches.enumerated() {
            let by = 92.0 + Double(i) * 54.0
            shBranch.frame(.singleRow, x: midX, y: by, w: fullW, h: 46, radius: 12, tap: .goBack, toast: "Switched to \(br)")
            shBranch.icon("arrow.triangle.branch", x: pad + 24, y: by, size: 17, tone: .cyan)
            shBranch.badge(br, x: pad + 114, y: by, w: 146, h: 18, style: .plainText, tone: .neutral)
            shBranch.icon(i == 0 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: by, size: 19, tone: i == 0 ? .green : .muted, altSymbol: i == 0 ? "circle" : "checkmark.circle.fill", altTone: i == 0 ? .muted : .green, radio: "gh_br_r", isDefault: i == 0)
        }

        let shFlt = PageCraft(id: "gh_sh_filter", name: "Bộ Lọc", kind: .sheet, sheetHeight: 240)
        shFlt.badge("Filter State", x: pad + 62, y: 34, w: 112, h: 22, style: .plainText, tone: .neutral)
        shFlt.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shFlt.badge("Open only", x: midX, y: 102, w: fullW, h: 40, style: .solidPill, tone: .green, tap: .goBack)
        shFlt.badge("All states", x: midX, y: 156, w: fullW, h: 40, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [
            pHome.build(), pRepo.build(), pCode.build(), pAct.build(),
            pIss.build(), pInb.build(), pExp.build(), pProf.build(),
            shCreate.build(), shBranch.build(), shFlt.build()
        ]
    }
}
