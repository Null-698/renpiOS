import SwiftUI

/// Game choices and the selected title share the library's selection and privacy checks.
struct Afterglow<MenuContent: View>: View {
    let games: [Novel]
    let selected: Novel
    let wide: Bool
    let showCovers: Bool
    let select: (UUID) -> Void
    let open: (Novel) -> Void
    let play: (Novel) -> Void
    let menu: (Novel) -> MenuContent
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let twilight = Color(red: 0.085, green: 0.07, blue: 0.20)
    private let petal = Color(red: 1, green: 0.78, blue: 0.89)

    var body: some View {
        Group {
            if wide {
                HStack(alignment: .bottom, spacing: 22) {
                    ScrollView { choices }.frame(maxWidth: 360)
                    dialogue.frame(maxWidth: 440)
                }
            } else if typeSize.isAccessibilitySize {
                ScrollView {
                    dialogue
                    choices
                }
            } else {
                VStack(spacing: 12) {
                    ScrollView { choices }
                    dialogue
                }
                .frame(maxWidth: 610)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18)
        .padding(.bottom, 6)
        .foregroundStyle(.white)
        .buttonStyle(.plain)
    }

    private var choices: some View {
        LazyVStack(spacing: 9) {
            ForEach(games) { game in
                let active = game.id == selected.id
                Button {
                    if active { open(game) }
                    else { select(game.id) }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: active ? "diamond.fill" : "diamond")
                            .font(.caption).accessibilityHidden(true)
                        Text(game.title)
                            .font(.system(.headline, design: .serif))
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        if game.isLocked == true {
                            Image(systemName: "lock.fill").accessibilityLabel("Locked")
                        }
                        GameMarks(game: game)
                    }
                    .foregroundStyle(active ? twilight : .white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(active ? petal.opacity(0.97) : twilight.opacity(0.82), in: ChoiceShape())
                    .overlay { ChoiceShape().stroke(petal.opacity(0.76), lineWidth: 1) }
                    .contentShape(ChoiceShape())
                }
                .contextMenu { menu(game) }
                .accessibilityAddTraits(active ? .isSelected : [])
                .accessibilityHint(active ? "Open game options" : "Select this game")
            }
        }
        .padding(2)
    }

    private var dialogue: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 12) {
                if showCovers, let url = selected.cover, !typeSize.isAccessibilitySize {
                    CoverArt(url: url, tint: petal, locked: selected.isLocked == true)
                        .frame(width: 72, height: 58)
                        .clipShape(.rect(cornerRadius: 5))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(selected.title)
                        .font(.system(.title3, design: .serif).weight(.semibold))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    if let version = selected.gameVersion {
                        Text("Version \(version)").font(.caption).foregroundStyle(petal).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .id(selected.id)
            .transition(.opacity)
            Divider().overlay(petal.opacity(0.6))
            HStack(spacing: 10) {
                Button { open(selected) } label: {
                    Label("Options", systemImage: "slider.horizontal.3")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                Button { play(selected) } label: {
                    Label("Play", systemImage: "play.fill")
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(twilight)
                        .background(petal, in: .rect(cornerRadius: 7))
                }
                .disabled(Session.engine(for: selected) == nil)
                .opacity(Session.engine(for: selected) == nil ? 0.48 : 1)
            }
            .font(.headline)
        }
        .padding(.horizontal, 16)
        .padding(.top, 23)
        .padding(.bottom, 12)
        .background(twilight.opacity(0.89), in: .rect(cornerRadius: 12))
        .overlay { RoundedRectangle(cornerRadius: 12).stroke(petal.opacity(0.8)) }
        .overlay(alignment: .topLeading) {
            Text(selected.developer ?? (selected.lastPlayed == nil ? "New story" : "Previously played"))
                .font(.system(.subheadline, design: .serif).italic().weight(.semibold))
                .lineLimit(1).foregroundStyle(twilight)
                .padding(.horizontal, 20).padding(.vertical, 5)
                .background(petal, in: ChoiceShape())
                .padding(.horizontal, 14).offset(y: -14)
        }
        .padding(.top, 15)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: selected.id)
        .contextMenu { menu(selected) }
    }
}

private struct ChoiceShape: Shape {
    func path(in rect: CGRect) -> Path {
        let inset = min(13, rect.width / 2)
        var path = Path()
        path.addLines([
            CGPoint(x: 0, y: rect.midY), CGPoint(x: inset, y: 0),
            CGPoint(x: rect.maxX - inset, y: 0), CGPoint(x: rect.maxX, y: rect.midY),
            CGPoint(x: rect.maxX - inset, y: rect.maxY), CGPoint(x: inset, y: rect.maxY)
        ])
        path.closeSubpath()
        return path
    }
}
