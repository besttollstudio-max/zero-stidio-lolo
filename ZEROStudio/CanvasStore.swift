import SwiftUI
import UIKit

@MainActor
final class CanvasStore: ObservableObject {
    @Published var pieces: [CanvasPiece] = []
    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 780)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []
    @Published var spawnEmptyShellByDefault: Bool = true

    // Undo (20 steps)
    private var undoStack: [[CanvasPiece]] = []
    var canUndo: Bool { !undoStack.isEmpty }

    // Clean Full-Screen Preview
    @Published var isPreviewMode: Bool = false
    @Published var previewToggledIds: Set<String> = []
    @Published var previewExpandedIds: Set<String> = []
    @Published var previewChipIndex: [String: Int] = [:]
    @Published var previewInputText: [String: String] = [:]
    @Published var previewEnteredAt: Date = Date()

    private let storageKey = "zero_studio_v4_minimal_canvas"
    private let customBadgesKey = "zero_studio_v3_custom_badges"
    private var toastTask: Task<Void, Never>? = nil

    var sortedPieces: [CanvasPiece] {
        pieces.sorted { $0.zIndex < $1.zIndex }
    }

    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    init() {
        load()
        loadCustomBadges()
    }

    func pieceDisplayName(_ piece: CanvasPiece) -> String {
        let raw = piece.titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !raw.isEmpty {
            let clean = raw.replacingOccurrences(of: "|", with: " / ").replacingOccurrences(of: "\n", with: " ")
            return clean.count > 18 ? String(clean.prefix(17)) + "…" : clean
        }
        return piece.displayTitle
    }

    // MARK: - Undo

    func recordUndoCheckpoint() {
        if let last = undoStack.last, last == pieces { return }
        undoStack.append(pieces)
        if undoStack.count > 20 { undoStack.removeFirst(undoStack.count - 20) }
    }

    func undo() {
        guard let prev = undoStack.popLast() else { return }
        StudioHaptics.medium()
        pieces = prev
        if let sid = selectedId, !pieces.contains(where: { $0.id == sid }) {
            selectedId = nil
        }
        save()
        showToast("↩ Đã hoàn tác")
    }

    // MARK: - Preview Mode

    func enterPreview() {
        StudioHaptics.medium()
        selectedId = nil
        dismissKeyboard()
        previewToggledIds = []
        previewExpandedIds = []
        previewChipIndex = [:]
        previewInputText = [:]
        previewEnteredAt = Date()
        withAnimation(.easeInOut(duration: 0.2)) {
            isPreviewMode = true
        }
    }

    func exitPreview() {
        StudioHaptics.light()
        dismissKeyboard()
        withAnimation(.easeInOut(duration: 0.18)) {
            isPreviewMode = false
        }
    }

    func resolvedPieceForPreview(_ piece: CanvasPiece) -> CanvasPiece {
        var p = piece
        if previewToggledIds.contains(piece.id) {
            p.isToggledOn.toggle()
        }
        return p
    }

    func togglePreviewItem(_ id: String) {
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.76)) {
            if previewToggledIds.contains(id) {
                previewToggledIds.remove(id)
            } else {
                previewToggledIds.insert(id)
            }
        }
    }

    func togglePreviewExpanded(_ id: String) {
        StudioHaptics.light()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
            if previewExpandedIds.contains(id) {
                previewExpandedIds.remove(id)
            } else {
                previewExpandedIds.insert(id)
            }
        }
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: - Spawn Items (Widgets · Icons · Badges · Frames · Text)

    private var boundsW: Double { max(320, Double(canvasSize.width)) }
    private var boundsH: Double { max(580, Double(canvasSize.height)) }

    func addText(initialText: String = "Tiêu đề mới") {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let step = Double(pieces.count % 6) * 14.0
        let p = CanvasPiece(
            pieceType: .text,
            x: boundsW / 2.0,
            y: min(boundsH - 40, max(40, boundsH * 0.34 + step)),
            width: min(220.0, boundsW - 32.0),
            height: 28.0,
            zIndex: max(350, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: initialText,
            tone: .onColor,
            fontSize: 15,
            isBoldText: true,
            textAlign: .leading,
            useMonoFont: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Text")
    }

    func addWidget(_ kind: StudioWidgetKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let w = min(Double(sz.width), boundsW - 20)
        let h = min(Double(sz.height), boundsH - 28)
        let step = Double(pieces.count % 7) * 14.0
        let p = CanvasPiece(
            pieceType: .widget,
            widgetKind: kind,
            x: boundsW / 2.0,
            y: min(boundsH - h / 2 - 20, max(h / 2 + 20, boundsH * 0.36 + step)),
            width: w,
            height: h,
            zIndex: max(360, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: kind.defaultTitleText,
            tone: kind.defaultTone,
            isToggledOn: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addFrame(_ kind: StudioFrameKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let w = min(Double(sz.width), boundsW - 16)
        let h = min(Double(sz.height), boundsH - 28)
        let step = Double(pieces.count % 6) * 14.0
        let zBase = kind.defaultZLayer
        let maxSame = pieces.filter { $0.zIndex >= zBase && $0.zIndex < zBase + 80 }.map(\.zIndex).max() ?? zBase

        let p = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: boundsW / 2.0,
            y: min(boundsH - h / 2 - 20, max(h / 2 + 16, boundsH * 0.34 + step)),
            width: w,
            height: h,
            zIndex: maxSame + 1,
            cornerRadius: kind.defaultRadius,
            titleText: spawnEmptyShellByDefault ? "" : kind.defaultTitleText,
            subText: spawnEmptyShellByDefault ? "" : kind.defaultSubText,
            tone: kind.defaultTone,
            isToggledOn: true,
            isCleanEmptyFrame: spawnEmptyShellByDefault,
            motionEffect: (kind == .statusStrip2Tier || kind == .coloredBanner) ? .pulse : .none
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let step = Double(pieces.count % 7) * 14.0
        let p = CanvasPiece(
            pieceType: .icon,
            x: min(boundsW - 28, max(28, boundsW / 2.0 + step - 42)),
            y: min(boundsH - 28, max(28, boundsH * 0.38 + step - 20)),
            width: 30,
            height: 30,
            zIndex: max(300, (pieces.map(\.zIndex).max() ?? 300) + 1),
            iconSymbol: preset.symbol,
            tone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Icon: \(preset.title)")
    }

    func addStaticBadge(_ preset: StudioBadgePreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let step = Double(pieces.count % 7) * 14.0
        let estW: Double
        let estH: Double
        switch preset.style {
        case .counterDot:
            estW = preset.text.count <= 1 ? 20.0 : (preset.text.count == 2 ? 28.0 : 36.0)
            estH = 20.0
        case .starRating:
            estW = 112.0; estH = 26.0
        case .countdown:
            estW = 92.0; estH = 26.0
        case .strikePrice:
            estW = max(62.0, Double(preset.text.count) * 8.2 + 12.0); estH = 22.0
        default:
            estW = max(54.0, min(190.0, Double(preset.text.count) * 8.4 + (preset.style == .iconPill || preset.style == .dotPill ? 40.0 : 26.0)))
            estH = 28.0
        }

        let p = CanvasPiece(
            pieceType: .badge,
            x: min(boundsW - estW / 2 - 10, max(estW / 2 + 10, boundsW / 2.0 + step - 36)),
            y: min(boundsH - 32, max(32, boundsH * 0.38 + step - 10)),
            width: estW,
            height: estH,
            zIndex: max(320, (pieces.map(\.zIndex).max() ?? 320) + 1),
            titleText: preset.text,
            iconSymbol: preset.symbol,
            badgeStyle: preset.style,
            tone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn: \(preset.text)")
    }

    func addFxBadge(_ spec: ZeroBadgeSpec) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let step = Double(pieces.count % 7) * 14.0
        let estW: Double = (spec.shape == .iconOnly) ? 34.0 : max(66.0, min(240.0, Double(spec.text.count) * 8.6 + (spec.icon.isEmpty ? 30.0 : 48.0)))
        let estH: Double = (spec.shape == .iconOnly) ? 34.0 : 28.0

        let p = CanvasPiece(
            pieceType: .badge,
            x: min(boundsW - estW / 2 - 10, max(estW / 2 + 10, boundsW / 2.0 + step - 36)),
            y: min(boundsH - 32, max(32, boundsH * 0.38 + step - 10)),
            width: estW,
            height: estH,
            zIndex: max(340, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: spec.text.isEmpty ? spec.name : spec.text,
            iconSymbol: spec.icon,
            badgeStyle: .solidPill,
            tone: .cyan,
            fxBadge: spec
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn FX: \(spec.text.isEmpty ? spec.name : spec.text)")
    }

    // MARK: - Custom Badges (Preserved across updates)

    func saveCustomBadge(_ spec: ZeroBadgeSpec) {
        StudioHaptics.success()
        var saved = spec
        if saved.id.isEmpty {
            saved.id = "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        }
        customBadges.removeAll { $0.id == saved.id }
        customBadges.insert(saved, at: 0)
        if let data = try? JSONEncoder().encode(customBadges) {
            UserDefaults.standard.set(data, forKey: customBadgesKey)
        }
        showToast("✓ Đã lưu nhãn riêng")
    }

    func deleteCustomBadge(_ id: String) {
        StudioHaptics.light()
        customBadges.removeAll { $0.id == id }
        if let data = try? JSONEncoder().encode(customBadges) {
            UserDefaults.standard.set(data, forKey: customBadgesKey)
        }
        showToast("Đã xóa nhãn tự tạo")
    }

    private func loadCustomBadges() {
        if let data = UserDefaults.standard.data(forKey: customBadgesKey),
           let decoded = try? JSONDecoder().decode([ZeroBadgeSpec].self, from: data) {
            customBadges = decoded
        }
    }

    // MARK: - Piece Manipulation

    func commitPosition(id: String, x: Double, y: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        let hw = pieces[idx].width / 2
        let hh = pieces[idx].height / 2
        pieces[idx].x = max(hw, min(boundsW - hw, (x * 2.0).rounded() / 2.0))
        pieces[idx].y = max(hh, min(boundsH - hh, (y * 2.0).rounded() / 2.0))
        save()
    }

    func centerHorizontally(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        withAnimation(.easeOut(duration: 0.14)) {
            pieces[idx].x = boundsW / 2.0
        }
        save()
    }

    func updatePiece(_ id: String, mutate: (inout CanvasPiece) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        mutate(&pieces[idx])
        save()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(boundsW - 4, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(boundsH - 12, height))
        save()
    }

    func togglePieceLock(_ id: String) {
        StudioHaptics.medium()
        var nowLocked = false
        updatePiece(id) {
            $0.isLocked.toggle()
            nowLocked = $0.isLocked
        }
        showToast(nowLocked ? "🔒 Đã khóa ô này" : "🔓 Đã mở khóa")
    }

    func bringToFront(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        pieces[idx].zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        save()
        showToast("Đã đưa lên trên")
    }

    func sendToBack(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        pieces[idx].zIndex = (pieces.map(\.zIndex).min() ?? 10) - 1
        save()
        showToast("Đã đưa xuống dưới")
    }

    func duplicate(_ id: String) {
        guard let orig = pieces.first(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(boundsW - copy.width / 2 - 4, orig.x + 14)
        copy.y = min(boundsH - copy.height / 2 - 12, orig.y + 14)
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        pieces.remove(at: idx)
        if selectedId == id { selectedId = nil }
        save()
    }

    func clearAll() {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        save()
        showToast("Đã xóa sạch màn hình")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) { toastText = nil }
            }
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(pieces) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([CanvasPiece].self, from: data) {
            pieces = decoded
        }
    }
}
