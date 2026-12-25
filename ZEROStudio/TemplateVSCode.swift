import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // M. VS CODE MOBILE IDE 1-1 — 7 MÀN HÌNH + 2 BẢNG TRƯỢT (EDITOR · EXPLORER · GIT · TERMINAL!)
    // =========================================================================
    static func buildVSCodeApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addVSDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("folder.fill", "Files", "vs_files"),
                ("chevron.left.forwardslash.chevron.right", "Code", "vs_editor"),
                ("arrow.triangle.branch", "Git", "vs_git"),
                ("terminal.fill", "Terminal", "vs_terminal")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                if idx == 2 && active != 2 {
                    p.badge("3", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .accent, pin: .bottom)
                }
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. CODE EDITOR (FILE TABS + CODEBLOCK + BLUE STATUS BAR CHUẨN VS CODE!)
        let pEd = PageCraft(id: "vs_editor", name: "VS Code · Editor", contentHeight: 740, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pEd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pEd.badge("ZEROStudio", x: pad + 54, y: 27, w: 102, h: 20, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "vs_files", pin: .top)
        pEd.icon("magnifyingglass", x: cw - pad - 88, y: 27, size: 18, tone: .muted, tap: .navigatePage, targetPage: "vs_search", pin: .top)
        pEd.icon("command", x: cw - pad - 52, y: 27, size: 18, tone: .cyan, tap: .openSheet, targetPage: "vs_sh_cmd", pin: .top)
        pEd.icon("play.fill", x: cw - pad - 16, y: 27, size: 19, tone: .green, tap: .showLoadingThen, targetPage: "vs_terminal", altText: "Compiling Swift 5 ARM64...", toast: "Build Succeeded (0 errors) ✓", pin: .top)

        // File Tabs Vuốt Ngang
        let tabs = ["AdminAPI.swift", "ContentView.swift", "project.yml", "build-ipa.yml"]
        for (i, tb) in tabs.enumerated() {
            pEd.badge(tb, x: pad + 64.0 + Double(i) * 130.0, y: 78, w: 122, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "vs_ed_tabs", radio: "vs_tab_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }

        // Khung Code Editor Chuyên Nghiệp
        pEd.frame(.codeBlock, x: midX, y: 266, w: fullW, h: 320, accent: true, radius: 10)
        let lines: [(String, StudioSemanticTone)] = [
            ("import Foundation", .purple),
            ("final class AdminServerAPI {", .accent),
            ("  static let base = \"/api/v4\"", .green),
            ("  func fetchOnline() async -> Int {", .cyan),
            ("    return await get(\"/realtime\")", .neutral),
            ("  }", .neutral),
            ("  func setMaintenance(_ on: Bool) {", .cyan),
            ("    post(\"/ops/maint\", on)", .amber),
            ("  }", .neutral),
            ("}", .neutral)
        ]
        for (i, ln) in lines.enumerated() {
            pEd.badge(ln.0, x: pad + 184, y: 126.0 + Double(i) * 30.0, w: fullW - 44, h: 16, style: .plainText, tone: ln.1)
        }

        // VS Code Signature Blue Status Strip + Quick Actions
        pEd.frame(.singleRow, x: midX, y: 454, w: fullW, h: 38, accent: true, radius: 8, border: .none)
        pEd.badge("main* · 0 Err · 1 Warn", x: pad + 92, y: 454, w: 164, h: 17, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "vs_git")
        pEd.badge("Swift 5 · UTF-8", x: cw - pad - 60, y: 454, w: 104, h: 16, style: .plainText, tone: .onColor)

        pEd.badge("Test Compile Err", x: pad + halfW / 2, y: 512, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Swift Compiler Error (Line 05)", toast: "Cannot find 'get' in scope. Check AdminServerAPI.swift:5!", syncText: "Mở Terminal")
        pEd.badge("Run & Build", x: cw - pad - halfW / 2, y: 512, w: halfW, h: 40, style: .solidPill, tone: .green, tap: .showLoadingThen, targetPage: "vs_terminal", altText: "Running swift build...", toast: "Build Succeeded in 4.2s ✓")
        addVSDock(pEd, active: 1)

        // 2. EXPLORER FILE TREE
        let pFiles = PageCraft(id: "vs_files", name: "Explorer", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pFiles.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pFiles.badge("EXPLORER · ZERO", x: pad + 78, y: 27, w: 148, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pFiles.icon("plus.circle.fill", x: cw - pad - 50, y: 27, size: 19, tone: .accent, tap: .openSheet, targetPage: "vs_sh_newfile", pin: .top)
        pFiles.icon("puzzlepiece.extension.fill", x: cw - pad - 16, y: 27, size: 18, tone: .cyan, tap: .navigatePage, targetPage: "vs_ext", pin: .top)
        let fItems: [(String, String, String, StudioSemanticTone)] = [
            ("folder.fill", "ZEROStudio/", "", .amber),
            ("doc.text.fill", "  AdminAPI.swift", "M", .amber),
            ("doc.text.fill", "  ContentView.swift", "M", .amber),
            ("doc.text.fill", "  TemplateAdminDark.swift", "U", .green),
            ("doc.text.fill", "project.yml", "", .cyan),
            ("doc.text.fill", "build-ipa.yml", "", .cyan)
        ]
        for (i, fi) in fItems.enumerated() {
            let fy = 86.0 + Double(i) * 52.0
            pFiles.frame(.singleRow, x: midX, y: fy, w: fullW, h: 44, radius: 8, tap: .navigatePage, targetPage: "vs_editor")
            pFiles.icon(fi.0, x: pad + 22, y: fy, size: 17, tone: fi.3)
            pFiles.badge(fi.1, x: pad + 132, y: fy, w: 196, h: 18, style: .plainText, tone: .neutral)
            if !fi.2.isEmpty {
                pFiles.badge(fi.2, x: cw - pad - 22, y: fy, w: 24, h: 20, style: .softPill, tone: fi.3)
            }
        }
        pFiles.badge("Editor Settings", x: midX, y: 422, w: fullW, h: 40, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "vs_settings")
        addVSDock(pFiles, active: 0)

        // 3. SOURCE CONTROL (GIT COMMIT + SHAKE VALIDATION!)
        let pGit = PageCraft(id: "vs_git", name: "Source Control", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pGit.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pGit.badge("SOURCE CONTROL (3)", x: pad + 88, y: 27, w: 170, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pGit.badge("main", x: cw - pad - 38, y: 27, w: 62, h: 22, style: .softPill, tone: .cyan, pin: .top)
        let gitMsgId = pGit.frame(.inputField, id: "vs_git_msg", x: midX, y: 88, w: fullW, h: 44, radius: 10, placeholder: "Commit message (e.g. feat: add admin)...")
        pGit.badge("Trống (Test lỗi)", x: pad + halfW / 2, y: 146, w: halfW, h: 40, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: gitMsgId, toast: "Please enter a commit message!")
        pGit.badge("Commit & Push", x: cw - pad - halfW / 2, y: 146, w: halfW, h: 40, style: .solidPill, tone: .accent, tap: .showPushBanner, targetPage: "vs_editor", altText: "Git Push · origin/main ✓", altTone: .green, toast: "Pushed 3 changed files to besttollstudio-max/zero-studio!")
        let changes = [("AdminAPI.swift", "+42 -8 · M"), ("ContentView.swift", "+16 -4 · M"), ("TemplateAdminDark.swift", "+280 · U")]
        for (i, chg) in changes.enumerated() {
            let cy = 222.0 + Double(i) * 62.0
            pGit.frame(.singleRow, x: midX, y: cy, w: fullW, h: 52, radius: 10)
            pGit.badge(chg.0, x: pad + 102, y: cy - 10, w: 184, h: 18, style: .plainText, tone: .neutral)
            pGit.badge(chg.1, x: pad + 78, y: cy + 11, w: 136, h: 15, style: .plainText, tone: i == 2 ? .green : .amber)
            pGit.icon("plus.circle.fill", x: cw - pad - 22, y: cy, size: 20, tone: .accent, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green, toast: "Staged \(chg.0) ✓")
        }
        addVSDock(pGit, active: 2)

        // 4. INTEGRATED TERMINAL
        let pTerm = PageCraft(id: "vs_terminal", name: "Terminal", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTerm.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTerm.badge("TERMINAL · zsh", x: pad + 72, y: 27, w: 138, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pTerm.frame(.segmentedBar, x: midX, y: 82, w: fullW, h: 36, placeholder: "TERMINAL|PROBLEMS|OUTPUT")
        pTerm.frame(.codeBlock, x: midX, y: 214, w: fullW, h: 210, accent: true, radius: 10)
        let tLines: [(String, StudioSemanticTone)] = [
            ("$ xcodegen generate", .cyan),
            ("Created ZEROStudio.xcodeproj", .green),
            ("$ swift build -c release", .cyan),
            ("Compiling 32 Swift files...", .neutral),
            ("Build complete! (4.21s)", .green)
        ]
        for (i, tl) in tLines.enumerated() {
            pTerm.badge(tl.0, x: pad + 178, y: 130.0 + Double(i) * 34.0, w: fullW - 44, h: 17, style: .plainText, tone: tl.1)
        }
        let quickCmds = ["xcodegen", "git status", "git push", "clear"]
        for (i, qc) in quickCmds.enumerated() {
            pTerm.badge(qc, x: pad + 48.0 + Double(i) * 96.0, y: 348, w: 88, h: 28, style: .outlinePill, tone: .cyan, tap: .showToast, toast: "$ \(qc) executed ✓", hScroll: "vs_t_cmds")
        }
        addVSDock(pTerm, active: 3)

        // 5. SEARCH · 6. EXTENSIONS · 7. SETTINGS
        let pSrch = PageCraft(id: "vs_search", name: "Search", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSrch.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSrch.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSrch.badge("Search Workspace", x: midX, y: 27, w: 164, h: 20, style: .plainText, tone: .onColor, pin: .top)
        pSrch.frame(.searchBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "Search across 32 files...")
        pSrch.badge("AdminAPI.swift · 4 matches", x: pad + 104, y: 132, w: 194, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "vs_editor")
        addVSDock(pSrch, active: 1)

        let pExt = PageCraft(id: "vs_ext", name: "Extensions", builtHeight: ch, topBleed: true, bottomBleed: true)
        pExt.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pExt.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pExt.badge("Extensions", x: midX, y: 27, w: 120, h: 20, style: .plainText, tone: .onColor, pin: .top)
        let exts = [("Swift Language Pro", "Apple · Installed", true), ("GitLens Supercharged", "GitKraken · 32M", true), ("Docker & Render Ops", "Cloud · 14M", false)]
        for (i, ex) in exts.enumerated() {
            let ey = 104.0 + Double(i) * 76.0
            pExt.frame(.richRow, x: midX, y: ey, w: fullW, h: 64, radius: 10)
            pExt.badge(ex.0, x: pad + 104, y: ey - 10, w: 184, h: 18, style: .plainText, tone: .neutral)
            pExt.badge(ex.1, x: pad + 88, y: ey + 11, w: 152, h: 15, style: .plainText, tone: .muted)
            pExt.badge(ex.2 ? "Installed" : "Install", x: cw - pad - 46, y: ey, w: 74, h: 26, style: ex.2 ? .softPill : .solidPill, tone: ex.2 ? .green : .accent, tap: .toggleState, altText: ex.2 ? "Install" : "Installed", altTone: ex.2 ? .accent : .green)
        }
        addVSDock(pExt, active: 0)

        let pSet = PageCraft(id: "vs_settings", name: "IDE Settings", builtHeight: ch, topBleed: true, bottomBleed: true)
        pSet.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSet.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pSet.badge("Editor Settings", x: midX, y: 27, w: 150, h: 20, style: .plainText, tone: .onColor, pin: .top)
        let setOpts = ["Word Wrap", "Format On Save", "Auto Save (1s)"]
        for (i, so) in setOpts.enumerated() {
            let sy = 102.0 + Double(i) * 62.0
            pSet.frame(.singleRow, x: midX, y: sy, w: fullW, h: 52, radius: 10)
            pSet.badge(so, x: pad + 84, y: sy, w: 146, h: 19, style: .plainText, tone: .neutral)
            pSet.frame(.switchToggle, x: cw - pad - 36, y: sy, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        }
        addVSDock(pSet, active: 0)

        // 2 BẢNG TRƯỢT: COMMAND PALETTE & NEW FILE
        let shCmd = PageCraft(id: "vs_sh_cmd", name: "Command Palette", kind: .sheet, sheetHeight: 310)
        shCmd.badge("> Command Palette", x: pad + 88, y: 34, w: 164, h: 20, style: .plainText, tone: .cyan)
        shCmd.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shCmd.frame(.searchBar, x: midX, y: 82, w: fullW, h: 38, placeholder: "> Type a command...")
        let cmds = [("Build Unsigned IPA (XcodeGen)", "vs_terminal"), ("Git: Commit & Push to main", "vs_git"), ("Open Extensions Marketplace", "vs_ext")]
        for (i, cm) in cmds.enumerated() {
            let cy = 142.0 + Double(i) * 48.0
            shCmd.frame(.singleRow, x: midX, y: cy, w: fullW, h: 40, radius: 8, tap: .navigatePage, targetPage: cm.1)
            shCmd.badge(cm.0, x: pad + 132, y: cy, w: 244, h: 17, style: .plainText, tone: .neutral)
        }

        let shNew = PageCraft(id: "vs_sh_newfile", name: "New File", kind: .sheet, sheetHeight: 250)
        shNew.badge("New Swift / YAML File", x: pad + 92, y: 34, w: 174, h: 20, style: .plainText, tone: .neutral)
        shNew.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shNew.frame(.inputField, x: midX, y: 96, w: fullW, h: 42, radius: 10, placeholder: "FileName.swift...")
        shNew.badge("Create File", x: midX, y: 172, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "vs_editor", toast: "Created new file ✓")

        return [
            pEd.build(), pFiles.build(), pGit.build(), pTerm.build(),
            pSrch.build(), pExt.build(), pSet.build(),
            shCmd.build(), shNew.build()
        ]
    }
}
