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

                        Button(action: {
                            store.loadBlankZeroWireframe()
                            dismiss()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "square.grid.2x2.fill").font(.system(size: 11.5, weight: .bold))
                                Text("Nạp Bộ Khung Trống (3 Trang · Đã Nối Hiệu Ứng)")
                                    .font(.system(size: 10.8, weight: .bold, design: .monospaced))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .foregroundColor(ZeroTheme.amber)
                            .frame(maxWidth: .infinity).frame(height: 36)
                            .background(ZeroTheme.badgeAmberBg.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.amber.opacity(0.5), lineWidth: 1))
                        }
                        .buttonStyle(ZeroScaleButtonStyle())

                        // VISUAL FLOW MAP: SƠ ĐỒ NỐI TRANG
                        let allEdges = store.allNavigationEdges
                        if !allEdges.isEmpty {
                            flowMapCard(edges: allEdges)
                        } else {
                            HStack(spacing: 8) {
                                Image(systemName: "point.topleft.down.curvedto.point.bottomright.up")
                                    .font(.system(size: 13))
                                    .foregroundColor(ZeroTheme.cyan)
                                Text("Chưa nối trang nào · Chạm 1 ô trên màn hình → bấm Bấm → chọn trang muốn mở.")
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textMuted)
                            }
                            .padding(11)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(ZeroTheme.bgInner)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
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
                        Text("TRANG & SƠ ĐỒ NỐI (\(store.pages.count))")
                            .font(.system(size: 11.2, weight: .bold, design: .monospaced))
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

    private func flowMapCard(edges: [PageLinkEdge]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "point.topleft.down.curvedto.point.bottomright.up")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(ZeroTheme.green)
                Text("SƠ ĐỒ NỐI TRANG (\(edges.count))")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                Spacer()
                Text("Chạm để nhảy tới")
                    .font(.system(size: 9.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
            }

            VStack(spacing: 6) {
                ForEach(edges) { edge in
                    HStack(spacing: 6) {
                        Button(action: {
                            store.switchEditPage(edge.fromPage.id)
                            store.selectedId = edge.piece.id
                            dismiss()
                        }) {
                            HStack(spacing: 4) {
                                Text(edge.fromPage.name)
                                    .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textWhite)
                                Text("[\(store.pieceDisplayName(edge.piece))]")
                                    .font(.system(size: 9.5, design: .monospaced))
                                    .foregroundColor(ZeroTheme.cyan)
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)

                        Spacer(minLength: 4)

                        if edge.isBroken {
                            Button(action: {
                                store.unlinkPieceOnAnyPage(pageId: edge.fromPage.id, pieceId: edge.piece.id)
                            }) {
                                Text("⚠ Gỡ lỗi")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.red)
                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                    .background(ZeroTheme.badgeRedBg)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        } else if let target = edge.targetPage {
                            Button(action: {
                                store.switchEditPage(target.id)
                                dismiss()
                            }) {
                                Text(edge.actionLabel)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(target.kind == .sheet ? ZeroTheme.cyan : ZeroTheme.green)
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(target.kind == .sheet ? ZeroTheme.badgeCyanBg : ZeroTheme.badgeGreenBg)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        } else {
                            Text(edge.actionLabel)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.amber)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(ZeroTheme.badgeAmberBg)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 9).padding(.vertical, 7)
                    .background(ZeroTheme.bgInput)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .padding(11)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(ZeroTheme.green.opacity(0.35), lineWidth: 1))
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(ZeroTheme.textMuted)
    }

    private func pageRow(_ pg: StudioPage) -> some View {
        let isCurrent = store.currentPageId == pg.id
        let isEditing = editingPageId == pg.id
        let incoming = store.incomingNavEdges(to: pg.id)
        let outgoing = store.outgoingNavEdges(from: pg)

        return VStack(alignment: .leading, spacing: 8) {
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
                            HStack(spacing: 6) {
                                Text(pg.name)
                                    .font(.system(size: 13, weight: isCurrent ? .bold : .semibold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textWhite)
                                    .lineLimit(1)
                                if isCurrent {
                                    Text("Đang mở")
                                        .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.cyan)
                                        .padding(.horizontal, 6).padding(.vertical, 1.5)
                                        .background(ZeroTheme.badgeCyanBg)
                                        .clipShape(Capsule())
                                }
                            }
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

            // Show clear Incoming & Outgoing link chips right inside each Page card!
            if !incoming.isEmpty || !outgoing.isEmpty {
                Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                VStack(alignment: .leading, spacing: 5) {
                    if !incoming.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                Text("Mở từ:")
                                    .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textMuted)
                                ForEach(incoming) { inc in
                                    Button(action: {
                                        store.switchEditPage(inc.fromPage.id)
                                        store.selectedId = inc.piece.id
                                        dismiss()
                                    }) {
                                        Text("\(inc.fromPage.name) · \(store.pieceDisplayName(inc.piece))")
                                            .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                                            .foregroundColor(ZeroTheme.cyan)
                                            .padding(.horizontal, 7).padding(.vertical, 3)
                                            .background(ZeroTheme.badgeCyanBg)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    if !outgoing.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                Text("Nối đi:")
                                    .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textMuted)
                                ForEach(outgoing) { out in
                                    Button(action: {
                                        if let target = out.targetPage {
                                            store.switchEditPage(target.id)
                                            dismiss()
                                        }
                                    }) {
                                        Text("\(store.pieceDisplayName(out.piece)) \(out.actionLabel)")
                                            .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                                            .foregroundColor(out.isBroken ? ZeroTheme.red : (out.isBack ? ZeroTheme.amber : ZeroTheme.green))
                                            .padding(.horizontal, 7).padding(.vertical, 3)
                                            .background(out.isBroken ? ZeroTheme.badgeRedBg : (out.isBack ? ZeroTheme.badgeAmberBg : ZeroTheme.badgeGreenBg))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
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
