import SwiftUI
import UIKit

// MARK: - Edge Dock Modes (True 100% Full-Bleed Edge Snapping)

enum StudioEdgeDock: String, CaseIterable, Identifiable, Codable {
    case none   = "none"
    case top    = "top"
    case bottom = "bottom"
    case full   = "full"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:   return "Tự do"
        case .top:    return "Dính đỉnh"
        case .bottom: return "Dính đáy"
        case .full:   return "Tràn full"
        }
    }

    var uiRectCorners: UIRectCorner {
        switch self {
        case .none:   return .allCorners
        case .top:    return [.bottomLeft, .bottomRight]
        case .bottom: return [.topLeft, .topRight]
        case .full:   return []
        }
    }
}

// MARK: - 4 Apple iPhone Touch / Interaction Feel Presets

enum StudioTouchFXMode: String, CaseIterable, Identifiable, Codable {
    case liquidRipple = "liquid_ripple"
    case springBounce = "spring_bounce"
    case prismFlash   = "prism_flash"
    case minimal      = "minimal"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .liquidRipple: return "Kính Gợn Sóng"
        case .springBounce: return "Lò Xo Apple"
        case .prismFlash:   return "Tia Sáng 18"
        case .minimal:      return "Nhẹ Êm"
        }
    }

    var subtitle: String {
        switch self {
        case .liquidRipple: return "Chạm nhún đàn hồi + gợn sáng kính lỏng"
        case .springBounce: return "Nhún sâu kiểu iOS + nghiêng 3D khi kéo"
        case .prismFlash:   return "Vệt cầu vồng lướt ngang khi chạm bấm"
        case .minimal:      return "Chuyển động tinh tế, không vệt sáng"
        }
    }

    var icon: String {
        switch self {
        case .liquidRipple: return "drop.fill"
        case .springBounce: return "hand.tap.fill"
        case .prismFlash:   return "sparkles"
        case .minimal:      return "circle.dashed"
        }
    }
}

// MARK: - 8 Curated Apple & iPhone 18 Surface Styles ("Kho Phong Cách")

enum StudioSurfaceStyle: String, CaseIterable, Identifiable, Codable {
    case liquidGlass   = "liquid_glass"
    case frostedPearl  = "frosted_pearl"
    case prismGlass    = "prism_glass"
    case visionSpatial = "vision_spatial"
    case titaniumPro   = "titanium_pro"
    case dynamicIsland = "dynamic_island"
    case appleSystem   = "apple_system"
    case zeroClassic   = "zero_classic"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .liquidGlass:   return "Kính Lỏng"
        case .frostedPearl:  return "Sương Băng"
        case .prismGlass:    return "Lăng Kính 18"
        case .visionSpatial: return "VisionOS"
        case .titaniumPro:   return "Titanium Pro"
        case .dynamicIsland: return "Đảo Động OLED"
        case .appleSystem:   return "Apple Chuẩn"
        case .zeroClassic:   return "ZERO Gốc"
        }
    }

    var subtitle: String {
        switch self {
        case .liquidGlass:   return "iOS 26 · Kính trong suốt khúc xạ ánh sáng"
        case .frostedPearl:  return "Ngọc băng trắng mờ · Viền sáng tinh khiết"
        case .prismGlass:    return "iPhone 18 · Kính lỏng viền cầu vồng 7 sắc"
        case .visionSpatial: return "Kính không gian · Nổi khối êm sâu 3D"
        case .titaniumPro:   return "Kim loại phay xước · Viền satin sang trọng"
        case .dynamicIsland: return "Đen tuyền OLED · Đảo nổi siêu tương phản"
        case .appleSystem:   return "Hệ thống iOS · Gọn gàng bo mượt chuẩn Apple"
        case .zeroClassic:   return "ZERO Studio · Nền tối kỹ thuật nguyên bản"
        }
    }

    var badgeTag: String {
        switch self {
        case .liquidGlass:   return "iOS 26"
        case .frostedPearl:  return "AIR"
        case .prismGlass:    return "iPhone 18"
        case .visionSpatial: return "SPATIAL"
        case .titaniumPro:   return "PRO"
        case .dynamicIsland: return "OLED"
        case .appleSystem:   return "APPLE"
        case .zeroClassic:   return "ZERO"
        }
    }

    var isGlassFamily: Bool {
        switch self {
        case .liquidGlass, .frostedPearl, .prismGlass, .visionSpatial:
            return true
        default:
            return false
        }
    }

    var prefersRoundedFont: Bool {
        self != .zeroClassic
    }

    var recommendedBackdrop: StudioBackdropTheme {
        switch self {
        case .liquidGlass:   return .auroraDark
        case .frostedPearl:  return .oceanGlass
        case .prismGlass:    return .prismNebula
        case .visionSpatial: return .oceanGlass
        case .titaniumPro:   return .titaniumDusk
        case .dynamicIsland: return .oledBlack
        case .appleSystem:   return .oledBlack
        case .zeroClassic:   return .zeroClassic
        }
    }

    var previewAccent: Color {
        switch self {
        case .liquidGlass:   return Color(red: 118/255, green: 224/255, blue: 255/255)
        case .frostedPearl:  return Color(red: 215/255, green: 236/255, blue: 255/255)
        case .prismGlass:    return Color(red: 196/255, green: 132/255, blue: 255/255)
        case .visionSpatial: return Color(red: 140/255, green: 235/255, blue: 210/255)
        case .titaniumPro:   return Color(red: 224/255, green: 204/255, blue: 170/255)
        case .dynamicIsland: return Color(red: 64/255,  green: 232/255, blue: 148/255)
        case .appleSystem:   return Color(red: 10/255,  green: 132/255, blue: 255/255)
        case .zeroClassic:   return ZeroTheme.cyan
        }
    }
}

// MARK: - 6 Ambient Space Backdrops (So Liquid Glass Truly Refracts!)

enum StudioBackdropTheme: String, CaseIterable, Identifiable, Codable {
    case auroraDark   = "aurora_dark"
    case oceanGlass   = "ocean_glass"
    case prismNebula  = "prism_nebula"
    case titaniumDusk = "titanium_dusk"
    case oledBlack    = "oled_black"
    case zeroClassic  = "zero_classic"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auroraDark:   return "Cực Quang"
        case .oceanGlass:   return "Đại Dương"
        case .prismNebula:  return "Lăng Kính"
        case .titaniumDusk: return "Titan Đêm"
        case .oledBlack:    return "OLED Đen"
        case .zeroClassic:  return "ZERO Gốc"
        }
    }

    var swatchColors: [Color] {
        switch self {
        case .auroraDark:
            return [Color(red: 7/255, green: 16/255, blue: 32/255), Color(red: 18/255, green: 72/255, blue: 96/255), Color(red: 22/255, green: 28/255, blue: 62/255)]
        case .oceanGlass:
            return [Color(red: 9/255, green: 24/255, blue: 48/255), Color(red: 22/255, green: 92/255, blue: 140/255), Color(red: 14/255, green: 42/255, blue: 76/255)]
        case .prismNebula:
            return [Color(red: 18/255, green: 10/255, blue: 34/255), Color(red: 82/255, green: 34/255, blue: 118/255), Color(red: 18/255, green: 78/255, blue: 112/255)]
        case .titaniumDusk:
            return [Color(red: 16/255, green: 15/255, blue: 18/255), Color(red: 52/255, green: 46/255, blue: 40/255), Color(red: 22/255, green: 24/255, blue: 30/255)]
        case .oledBlack:
            return [Color.black, Color(red: 10/255, green: 11/255, blue: 14/255)]
        case .zeroClassic:
            return [ZeroTheme.bgOuter, ZeroTheme.bgInner]
        }
    }
}

struct StudioBackdropView: View {
    let theme: StudioBackdropTheme

    var body: some View {
        ZStack {
            switch theme {
            case .zeroClassic:
                ZeroTheme.bgOuter

            case .oledBlack:
                Color.black

            case .auroraDark:
                LinearGradient(
                    colors: [
                        Color(red: 5/255, green: 9/255, blue: 18/255),
                        Color(red: 8/255, green: 15/255, blue: 28/255),
                        Color(red: 6/255, green: 10/255, blue: 18/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(red: 36/255, green: 164/255, blue: 214/255).opacity(0.32), .clear],
                    center: UnitPoint(x: 0.16, y: 0.16),
                    startRadius: 10,
                    endRadius: 320
                )
                RadialGradient(
                    colors: [Color(red: 52/255, green: 218/255, blue: 168/255).opacity(0.22), .clear],
                    center: UnitPoint(x: 0.88, y: 0.44),
                    startRadius: 10,
                    endRadius: 310
                )
                RadialGradient(
                    colors: [Color(red: 112/255, green: 86/255, blue: 240/255).opacity(0.24), .clear],
                    center: UnitPoint(x: 0.25, y: 0.88),
                    startRadius: 10,
                    endRadius: 300
                )

            case .oceanGlass:
                LinearGradient(
                    colors: [
                        Color(red: 6/255, green: 18/255, blue: 38/255),
                        Color(red: 10/255, green: 34/255, blue: 64/255),
                        Color(red: 6/255, green: 16/255, blue: 32/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                RadialGradient(
                    colors: [Color(red: 88/255, green: 205/255, blue: 255/255).opacity(0.34), .clear],
                    center: UnitPoint(x: 0.82, y: 0.14),
                    startRadius: 12,
                    endRadius: 330
                )
                RadialGradient(
                    colors: [Color(red: 38/255, green: 112/255, blue: 245/255).opacity(0.28), .clear],
                    center: UnitPoint(x: 0.18, y: 0.72),
                    startRadius: 12,
                    endRadius: 320
                )

            case .prismNebula:
                LinearGradient(
                    colors: [
                        Color(red: 12/255, green: 8/255, blue: 24/255),
                        Color(red: 18/255, green: 12/255, blue: 34/255),
                        Color(red: 8/255, green: 12/255, blue: 22/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(red: 210/255, green: 78/255, blue: 245/255).opacity(0.30), .clear],
                    center: UnitPoint(x: 0.22, y: 0.20),
                    startRadius: 10,
                    endRadius: 310
                )
                RadialGradient(
                    colors: [Color(red: 62/255, green: 212/255, blue: 255/255).opacity(0.26), .clear],
                    center: UnitPoint(x: 0.85, y: 0.34),
                    startRadius: 10,
                    endRadius: 290
                )
                RadialGradient(
                    colors: [Color(red: 255/255, green: 105/255, blue: 158/255).opacity(0.22), .clear],
                    center: UnitPoint(x: 0.55, y: 0.86),
                    startRadius: 10,
                    endRadius: 300
                )

            case .titaniumDusk:
                LinearGradient(
                    colors: [
                        Color(red: 14/255, green: 14/255, blue: 16/255),
                        Color(red: 24/255, green: 22/255, blue: 20/255),
                        Color(red: 12/255, green: 12/255, blue: 15/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(red: 214/255, green: 186/255, blue: 146/255).opacity(0.20), .clear],
                    center: UnitPoint(x: 0.78, y: 0.20),
                    startRadius: 10,
                    endRadius: 320
                )
                RadialGradient(
                    colors: [Color(red: 132/255, green: 148/255, blue: 175/255).opacity(0.16), .clear],
                    center: UnitPoint(x: 0.20, y: 0.82),
                    startRadius: 10,
                    endRadius: 300
                )
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Apple Liquid Touch Shimmer & Ripple Overlay (Triggers Smoothly On Tap!)

struct AppleTouchFlashOverlay: View {
    let triggerCount: Int
    let mode: StudioTouchFXMode
    let accent: Color
    let radius: CGFloat
    let corners: UIRectCorner

    @State private var rippleScale: CGFloat = 0.25
    @State private var rippleOpacity: Double = 0.0
    @State private var sweepOffset: CGFloat = -1.2

    var body: some View {
        let shape = StudioCornerRoundedShape(radius: radius, corners: corners)
        GeometryReader { geo in
            ZStack {
                if mode == .liquidRipple || mode == .springBounce {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.45), accent.opacity(0.22), .clear],
                                center: .center,
                                startRadius: 2,
                                endRadius: max(geo.size.width, geo.size.height) * 0.65
                            )
                        )
                        .scaleEffect(rippleScale)
                        .opacity(rippleOpacity)
                }

                if mode == .prismFlash || mode == .liquidRipple {
                    LinearGradient(
                        colors: mode == .prismFlash
                            ? [.clear, Color(red: 110/255, green: 232/255, blue: 255/255).opacity(0.45), Color.white.opacity(0.65), Color(red: 210/255, green: 120/255, blue: 255/255).opacity(0.42), .clear]
                            : [.clear, Color.white.opacity(0.38), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(width: max(50, geo.size.width * 0.55))
                    .offset(x: sweepOffset * geo.size.width)
                    .opacity(rippleOpacity > 0.01 ? 1.0 : 0.0)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipShape(shape)
        }
        .allowsHitTesting(false)
        .onChange(of: triggerCount) { _ in
            guard mode != .minimal else { return }
            rippleScale = 0.22
            rippleOpacity = 0.92
            sweepOffset = -0.95
            withAnimation(.easeOut(duration: 0.42)) {
                rippleScale = 1.65
                sweepOffset = 1.05
                rippleOpacity = 0.0
            }
        }
    }
}

// MARK: - Reusable Apple Liquid Glass / Surface Renderer (iOS 16 Pure SwiftUI!)

struct StudioSurfaceBackground: View {
    let style: StudioSurfaceStyle
    let accent: Color
    let radius: CGFloat
    var edgeDock: StudioEdgeDock = .none
    var hideBorder: Bool = false
    var isEmphasized: Bool = false

    private var effectiveRadius: CGFloat {
        edgeDock == .full ? 0 : radius
    }

    private var surfaceShape: StudioCornerRoundedShape {
        StudioCornerRoundedShape(radius: effectiveRadius, corners: edgeDock.uiRectCorners)
    }

    var body: some View {
        ZStack {
            switch style {
            case .liquidGlass:
                surfaceShape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        surfaceShape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isEmphasized ? 0.22 : 0.16),
                                    accent.opacity(isEmphasized ? 0.14 : 0.06),
                                    Color.white.opacity(0.03)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        VStack(spacing: 0) {
                            LinearGradient(
                                colors: [Color.white.opacity(0.26), Color.white.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: 18)
                            Spacer(minLength: 0)
                        }
                        .clipShape(surfaceShape)
                    )

            case .frostedPearl:
                surfaceShape
                    .fill(.thinMaterial)
                    .overlay(
                        surfaceShape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.30),
                                    Color(red: 210/255, green: 232/255, blue: 255/255).opacity(0.14),
                                    Color.white.opacity(0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )

            case .prismGlass:
                surfaceShape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        surfaceShape.fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 118/255, green: 224/255, blue: 255/255).opacity(0.18),
                                    Color(red: 196/255, green: 124/255, blue: 255/255).opacity(0.12),
                                    Color(red: 255/255, green: 120/255, blue: 182/255).opacity(0.09)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(
                        VStack(spacing: 0) {
                            LinearGradient(
                                colors: [Color.white.opacity(0.30), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: 16)
                            Spacer(minLength: 0)
                        }
                        .clipShape(surfaceShape)
                    )

            case .visionSpatial:
                surfaceShape
                    .fill(.thinMaterial)
                    .overlay(
                        surfaceShape.fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.18), Color.white.opacity(0.04)],
                                center: .topLeading,
                                startRadius: 4,
                                endRadius: 240
                            )
                        )
                    )

            case .titaniumPro:
                surfaceShape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 46/255, green: 45/255, blue: 48/255),
                                Color(red: 28/255, green: 28/255, blue: 31/255),
                                Color(red: 20/255, green: 20/255, blue: 23/255)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

            case .dynamicIsland:
                surfaceShape
                    .fill(Color(red: 10/255, green: 11/255, blue: 14/255))

            case .appleSystem:
                surfaceShape
                    .fill(Color(red: 28/255, green: 28/255, blue: 30/255))

            case .zeroClassic:
                surfaceShape
                    .fill(ZeroTheme.bgInner)
            }

            if !hideBorder {
                borderOverlay
            }
        }
        .shadow(
            color: style.isGlassFamily ? Color.black.opacity(0.32) : .clear,
            radius: style.isGlassFamily ? 12 : 0,
            y: style.isGlassFamily ? 6 : 0
        )
    }

    @ViewBuilder
    private var borderOverlay: some View {
        switch style {
        case .liquidGlass:
            surfaceShape
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.62),
                            Color.white.opacity(0.16),
                            accent.opacity(0.32),
                            Color.white.opacity(0.28)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.05
                )

        case .frostedPearl:
            surfaceShape
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.78),
                            Color.white.opacity(0.24),
                            Color(red: 175/255, green: 222/255, blue: 255/255).opacity(0.45)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.15
                )

        case .prismGlass:
            surfaceShape
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 110/255, green: 232/255, blue: 255/255).opacity(0.85),
                            Color.white.opacity(0.50),
                            Color(red: 205/255, green: 120/255, blue: 255/255).opacity(0.75),
                            Color(red: 255/255, green: 126/255, blue: 185/255).opacity(0.75)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )

        case .visionSpatial:
            surfaceShape
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.12), Color.white.opacity(0.30)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.1
                )

        case .titaniumPro:
            surfaceShape
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 224/255, green: 204/255, blue: 172/255).opacity(0.52),
                            Color.white.opacity(0.14),
                            Color(red: 140/255, green: 136/255, blue: 130/255).opacity(0.28)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )

        case .dynamicIsland:
            surfaceShape
                .stroke(Color.white.opacity(0.16), lineWidth: 0.9)

        case .appleSystem:
            surfaceShape
                .stroke(Color.white.opacity(0.12), lineWidth: 0.85)

        case .zeroClassic:
            surfaceShape
                .stroke(ZeroTheme.borderOuter.opacity(0.82), lineWidth: 1.0)
        }
    }
}

// MARK: - 6 Ready-to-Drop Apple iPhone 18 Liquid Glass Accessories

enum StudioAppleAccessoryPreset: String, CaseIterable, Identifiable {
    case dynamicIsland = "dynamic_island"
    case liquidDock    = "liquid_dock"
    case liquidHeader  = "liquid_header"
    case controlTile   = "control_tile"
    case spatialPill   = "spatial_pill"
    case aiGlowBar     = "ai_glow_bar"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dynamicIsland: return "Dynamic Island 18"
        case .liquidDock:    return "Thanh Dock Dính Đáy"
        case .liquidHeader:  return "Header Kính Dính Đỉnh"
        case .controlTile:   return "Ô Control Center"
        case .spatialPill:   return "Thanh Nổi VisionOS"
        case .aiGlowBar:     return "Thanh Apple AI"
        }
    }

    var subtitle: String {
        switch self {
        case .dynamicIsland: return "Đảo động đen bóng trên đỉnh"
        case .liquidDock:    return "Tràn viền 100% sát thanh Home"
        case .liquidHeader:  return "Tràn viền 100% phủ thanh giờ"
        case .controlTile:   return "Ô kính lỏng bo tròn chuẩn iOS"
        case .spatialPill:   return "Viên thuốc kính không gian"
        case .aiGlowBar:     return "Thanh kính lăng kính cầu vồng"
        }
    }

    var icon: String {
        switch self {
        case .dynamicIsland: return "capsule.portrait.tophalf.filled"
        case .liquidDock:    return "dock.rectangle"
        case .liquidHeader:  return "menubar.rectangle"
        case .controlTile:   return "square.grid.2x2.fill"
        case .spatialPill:   return "sparkles.rectangle.stack.fill"
        case .aiGlowBar:     return "apple.logo"
        }
    }

    var accent: Color {
        switch self {
        case .dynamicIsland: return ZeroTheme.green
        case .liquidDock:    return ZeroTheme.cyan
        case .liquidHeader:  return Color(red: 150/255, green: 224/255, blue: 255/255)
        case .controlTile:   return ZeroTheme.amber
        case .spatialPill:   return Color(red: 140/255, green: 235/255, blue: 210/255)
        case .aiGlowBar:     return ZeroTheme.purple
        }
    }
}
