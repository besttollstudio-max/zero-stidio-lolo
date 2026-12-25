import SwiftUI

struct PagesSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var editingPageId: String? = nil
    @State private var draftName: String = ""

    var body: some View {
        NavigationView {
            ZStack {
                ZeroTheme.bgOuter.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) {
                            Button(action: {
                                _ = store.addPage(kind: .screen, switchToIt: true)
                                dismiss()
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "plus.rectangle.fill").font(.system(size: 12, weight: .bold))
                                    Text("Trang Mới").font(.system(size: 12, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(ZeroTheme.cyan)
                                .frame(maxWidth: .infinity).frame(height: 38)
                                .background(ZeroTheme.bgBtnPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.cyan.opacity(0.55), lineWidth: 1))
                            }
                            .buttonStyle(ZeroScaleButtonStyle())

                            Button(action: {
                                _ = store.addPage(kind: .sheet, switchToIt: true)
                                dismiss()
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "rectangle.bottomhalf.inset.filled").font(.system(size: 12, weight: .bold))
                                    Text("Bảng Trượt").font(.system(size: 12, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(ZeroTheme.green)
                                .frame(maxWidth: .infinity).frame(height: 38)
                                .background(ZeroTheme.badgeGreenBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.green.opacity(0.45), lineWidth: 1))
                            }
                            .buttonStyle(ZeroScaleButtonStyle())
                        }

                        sectionTitle("TRANG MÀN HÌNH (\(store.screenPages.count))")
                        VStack(spacing: 8) {
                            ForEach(store.screenPages) { pg in pageRow(pg) }
                        }

                        if !store.sheetPages.isEmpty {
                            sectionTitle("BẢNG TRƯỢT (\(store.sheetPages.count))")
                            VStack(spacing: 8) {
                                ForEach(store.sheetPages) { pg in pageRow(pg) }
                            }
                        }
                    }
                    .padding(14)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(ZeroTheme.cyan).frame(width: 7.5, height: 7.5)
                        Text("TRANG & BẢNG (\(store.pages.count))")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") {
                        StudioHaptics.light()
                        dismiss()
                    }
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(ZeroTheme.textMuted)
    }

    private func pageRow(_ pg: StudioPage) -> some View {
        let isCurrent = store.currentPageId == pg.id
        let isEditing = editingPageId == pg.id

        return VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button(action: {
                    store.switchEditPage(pg.id)
                    dismiss()
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: pg.kind == .screen ? "iphone" : "rectangle.bottomhalf.inset.filled")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isCurrent ? ZeroTheme.cyan : ZeroTheme.textMuted)
                            .frame(width: 22)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(pg.name)
                                .font(.system(size: 13, weight: isCurrent ? .bold : .semibold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                                .lineLimit(1)
                            Text("\(pg.pieces.count) phần tử" + (pg.kind == .sheet ? " · Cao \(Int(pg.sheetHeight))pt" : ""))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)

                Button(action: {
                    if isEditing {
                        store.renamePage(pg.id, name: draftName)
                        editingPageId = nil
                    } else {
                        draftName = pg.name
                        editingPageId = pg.id
                    }
                }) {
                    Image(systemName: isEditing ? "checkmark" : "pencil")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isEditing ? ZeroTheme.green : ZeroTheme.textMuted)
                        .frame(width: 28, height: 28)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Button(action: { store.duplicatePage(pg.id) }) {
                    Image(systemName: "plus.square.on.square")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 28, height: 28)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                if pg.kind == .sheet || store.screenPages.count > 1 {
                    Button(action: { store.deletePage(pg.id) }) {
                        Image(systemName: "trash")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(ZeroTheme.red)
                            .frame(width: 28, height: 28)
                            .background(ZeroTheme.badgeRedBg)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }

            if isEditing {
                HStack(spacing: 8) {
                    TextField("Tên trang...", text: $draftName)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 10).frame(height: 34)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Button("Lưu") {
                        store.renamePage(pg.id, name: draftName)
                        editingPageId = nil
                    }
                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .padding(.horizontal, 12).frame(height: 34)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                if pg.kind == .sheet {
                    HStack(spacing: 8) {
                        Text("Cao").font(.system(size: 10, design: .monospaced)).foregroundColor(ZeroTheme.textMuted)
                        Slider(
                            value: Binding(
                                get: { pg.sheetHeight },
                                set: { store.updateSheetHeight(pg.id, height: $0) }
                            ),
                            in: 220...520, step: 10
                        ).tint(ZeroTheme.cyan)
                        Text("\(Int(pg.sheetHeight))").font(.system(size: 10, design: .monospaced)).foregroundColor(ZeroTheme.cyan)
                    }
                }
            }
        }
        .padding(11)
        .background(isCurrent ? ZeroTheme.bgBtnPrimary.opacity(0.45) : ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isCurrent ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: isCurrent ? 1.2 : 1)
        )
    }
}
