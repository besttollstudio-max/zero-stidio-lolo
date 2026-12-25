import SwiftUI

struct PagesSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var editingPageId: String? = nil
    @State private var draftName: String = ""

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Quick Add Buttons: + Trang Màn Hình & + Bảng Trượt
                        HStack(spacing: 8) {
                            Button(action: {
                                _ = store.addPage(kind: .screen, switchToIt: true)
                                dismiss()
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "plus.rectangle.fill").font(.system(size: 12, weight: .bold))
                                    Text("Trang Mới").font(.system(size: 12, weight: .bold))
                                }
                                .foregroundColor(store.theme.accentText)
                                .frame(maxWidth: .infinity).frame(height: 38)
                                .background(store.theme.accent)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            }
                            .buttonStyle(StudioTapScaleStyle())

                            Button(action: {
                                _ = store.addPage(kind: .sheet, switchToIt: true)
                                dismiss()
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "rectangle.bottomhalf.inset.filled").font(.system(size: 12, weight: .bold))
                                    Text("Bảng Trượt Mới").font(.system(size: 12, weight: .bold))
                                }
                                .foregroundColor(store.theme.primaryText)
                                .frame(maxWidth: .infinity).frame(height: 38)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.accent.opacity(0.55), lineWidth: 1))
                            }
                            .buttonStyle(StudioTapScaleStyle())
                        }

                        // Screen Pages Section
                        sectionTitle("TRANG MÀN HÌNH (\(store.screenPages.count))")
                        VStack(spacing: 8) {
                            ForEach(store.screenPages) { pg in
                                pageRow(pg)
                            }
                        }

                        // Bottom Sheets Section
                        if !store.sheetPages.isEmpty {
                            sectionTitle("BẢNG TRƯỢT / POPUP (\(store.sheetPages.count))")
                            VStack(spacing: 8) {
                                ForEach(store.sheetPages) { pg in
                                    pageRow(pg)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(store.theme.accent).frame(width: 7.5, height: 7.5)
                        Text("TRANG & BẢNG (\(store.pages.count))")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.primaryText)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") {
                        StudioHaptics.light()
                        dismiss()
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(store.theme.accent)
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9.8, weight: .bold, design: .monospaced))
            .foregroundColor(store.theme.mutedText)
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
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(isCurrent ? store.theme.accent : store.theme.mutedText)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(pg.name)
                                .font(.system(size: 13.5, weight: isCurrent ? .bold : .semibold))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                            Text("\(pg.pieces.count) phần tử" + (pg.kind == .sheet ? " · Cao \(Int(pg.sheetHeight))pt" : ""))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(store.theme.mutedText)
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
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(isEditing ? store.theme.second : store.theme.mutedText)
                        .frame(width: 28, height: 28)
                        .background(store.theme.sunken)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Button(action: { store.duplicatePage(pg.id) }) {
                    Image(systemName: "plus.square.on.square")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.mutedText)
                        .frame(width: 28, height: 28)
                        .background(store.theme.sunken)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                if pg.kind == .sheet || store.screenPages.count > 1 {
                    Button(action: { store.deletePage(pg.id) }) {
                        Image(systemName: "trash")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(Color(studioHex: "#F8525E"))
                            .frame(width: 28, height: 28)
                            .background(store.theme.sunken)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }

            if isEditing {
                HStack(spacing: 8) {
                    TextField("Tên trang...", text: $draftName)
                        .font(.system(size: 12.5))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 10).frame(height: 34)
                        .background(store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Button("Lưu") {
                        store.renamePage(pg.id, name: draftName)
                        editingPageId = nil
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(store.theme.accentText)
                    .padding(.horizontal, 12).frame(height: 34)
                    .background(store.theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                if pg.kind == .sheet {
                    HStack(spacing: 8) {
                        Text("Cao").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.mutedText)
                        Slider(
                            value: Binding(
                                get: { pg.sheetHeight },
                                set: { store.updateSheetHeight(pg.id, height: $0) }
                            ),
                            in: 220...520, step: 10
                        ).tint(store.theme.accent)
                        Text("\(Int(pg.sheetHeight))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.accent)
                    }
                }
            }
        }
        .padding(11)
        .background(isCurrent ? store.theme.accent.opacity(store.theme.isLight ? 0.08 : 0.12) : store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(isCurrent ? store.theme.accent : store.theme.border, lineWidth: isCurrent ? 1.4 : 0.9)
        )
    }
}
