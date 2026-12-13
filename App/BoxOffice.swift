import SwiftUI

/// A cinema program with a marquee and tear-off ticket stubs.
struct BoxOffice<MenuContent: View>: View {
    let games: [Novel]
    let wide: Bool
    let showPosters: Bool
    let showFeature: Bool
    let open: (Novel) -> Void
    let play: (Novel) -> Void
    let menu: (Novel) -> MenuContent

    private enum Program: String, CaseIterable {
        case all = "All", pinned = "Pinned", new = "Unplayed"
    }
    @State private var program = Program.all
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var selection: [Novel] {
        switch program {
        case .all: games
        case .pinned: games.filter { $0.isPinned == true }
        case .new: games.filter { $0.lastPlayed == nil }
        }
    }

    var body: some View {
        let lineup = selection
        let feature = lineup.filter { $0.lastPlayed != nil }.max {
            ($0.lastPlayed ?? .distantPast) < ($1.lastPlayed ?? .distantPast)
        } ?? lineup.first
        VStack(spacing: 12) {
            Picker("Program", selection: $program) {
                ForEach(Program.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 18)
            if let feature {
                if wide && showFeature {
                    GeometryReader { frame in
                        HStack(spacing: 2) {
                            marquee(feature)
                                .frame(width: frame.size.width * 0.40)
                                .padding(.leading, 16)
                            ScrollView { tickets(lineup) }
                        }
                    }
                } else {
                    ScrollView {
                        if showFeature && !typeSize.isAccessibilitySize {
                            marquee(feature).frame(height: 222)
                                .padding(.horizontal, 16).padding(.bottom, 8)
                        }
                        tickets(lineup)
                    }
                }
            } else {
                ContentUnavailableView(
                    program == .pinned ? "No pinned games" : "No unplayed games",
                    systemImage: "ticket",
                    description: Text(program == .pinned ? "Hold a ticket and choose Pin Favorite." : "Switch to All to replay a game.")
                )
            }
        }
        .fontDesign(.rounded)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: program)
    }

    private func marquee(_ game: Novel) -> some View {
        Button { open(game) } label: {
            ZStack(alignment: .bottomLeading) {
                CoverArt(url: showPosters ? game.cover : nil, tint: amber, locked: game.isLocked == true)
                LinearGradient(colors: [.black.opacity(0.07), .black.opacity(0.88)],
                               startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.lastPlayed == nil ? "FEATURE PRESENTATION" : "LAST PLAYED")
                        .font(.caption2.monospaced().bold()).tracking(1.5)
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .background(Color(red: 0.68, green: 0.12, blue: 0.07))
                    Text(game.title).font(.title.bold()).fontWidth(.condensed).lineLimit(2)
                        .minimumScaleFactor(0.65)
                }
                .foregroundStyle(.white)
                .padding(18)
            }
            .clipShape(.rect(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 6).inset(by: 6)
                    .stroke(.white.opacity(0.84), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [0.1, 7]))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .contextMenu { menu(game) }
    }

    private func tickets(_ lineup: [Novel]) -> some View {
        LazyVStack(spacing: 12) {
            ForEach(Array(lineup.enumerated()), id: \.element.id) { number, game in
                HStack(spacing: 0) {
                    Button { open(game) } label: {
                        HStack(spacing: 12) {
                            if !typeSize.isAccessibilitySize {
                                VStack(spacing: 6) {
                                    Text(String(format: "%02d", number + 1)).font(.caption.monospaced().bold())
                                    if showPosters {
                                        CoverArt(url: game.cover, tint: amber, locked: game.isLocked == true)
                                            .frame(width: 52, height: 40).clipShape(.rect(cornerRadius: 3))
                                    }
                                }.foregroundStyle(amber)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 5) {
                                    if game.isPinned == true { Image(systemName: "pin.fill").accessibilityLabel("Favorite") }
                                    if game.isLocked == true { Image(systemName: "lock.fill").accessibilityLabel("Locked") }
                                    Text(game.title).font(.headline).lineLimit(2)
                                }
                                Text(game.developer ?? game.gameVersion ?? (game.lastPlayed == nil ? "Unplayed" : "Played"))
                                    .font(.caption.monospaced()).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(cream).padding(12).contentShape(.rect)
                    }
                    .contextMenu { menu(game) }
                    Button { play(game) } label: {
                        Image(systemName: "play.fill").font(.title3)
                            .frame(width: 60).frame(maxHeight: .infinity)
                            .contentShape(.rect)
                    }
                    .foregroundStyle(amber)
                    .disabled(Session.engine(for: game) == nil)
                    .accessibilityLabel("Play \(game.title)")
                }
                .buttonStyle(.plain)
                .frame(minHeight: 76)
                .background(panel)
                .overlay { Perforation().allowsHitTesting(false) }
                .clipShape(.rect(cornerRadius: 9))
            }
        }
        .padding(.horizontal, 16).padding(.bottom, 18)
    }
}

private struct Perforation: View {
    var body: some View {
        let paper = ink
        let line = cream.opacity(0.36)
        Canvas { context, size in
            let x = size.width - 60
            var fold = Path()
            fold.move(to: CGPoint(x: x, y: 0))
            fold.addLine(to: CGPoint(x: x, y: size.height))
            context.stroke(fold, with: .color(line), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            for y in [CGFloat.zero, size.height] {
                context.fill(Path(ellipseIn: CGRect(x: x - 7, y: y - 7, width: 14, height: 14)), with: .color(paper))
            }
        }
    }
}

struct CinemaPoster: View {
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.73, y: size.height * 0.34)
            let radius = hypot(size.width, size.height)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.34, green: 0.06, blue: 0.10)))
            for i in 0..<24 {
                var ray = Path()
                ray.move(to: center)
                ray.addArc(center: center, radius: radius, startAngle: .degrees(Double(i) * 15),
                           endAngle: .degrees(Double(i) * 15 + 7), clockwise: false)
                ray.closeSubpath()
                context.fill(ray, with: .color(Color(red: 0.82, green: 0.24, blue: 0.12)))
            }
            let r = min(size.width, size.height) * 0.21
            let sun = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
            context.fill(sun, with: .color(Color(red: 1, green: 0.82, blue: 0.48)))
        }
    }
}
