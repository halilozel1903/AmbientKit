import AmbientKit
import SwiftUI

/// Pick a scene and a clock. Picking a scene starts it, and so does doing nothing for half a minute.
struct HomeScreen: View {
    let scene: ScreenshotScene?

    @State private var backdrop: Backdrop
    @State private var clock: ClockStyle
    @State private var isAmbient = false
    @State private var store = PhotoStore()

    init(scene: ScreenshotScene?) {
        self.scene = scene
        _backdrop = State(initialValue: scene?.backdrop ?? .aurora)
        _clock = State(initialValue: scene?.clock ?? .digital)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 56) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Hearth").font(.system(size: 76, weight: .bold, design: .rounded))
                    Spacer()
                    Text("Starts by itself after 30 seconds").foregroundStyle(.secondary)
                }
                .padding(.horizontal, 80)

                Shelf(title: "Scenes") {
                    ForEach(Backdrop.scenes) { item in
                        BackdropCard(backdrop: item, photos: []) { start(item) }
                    }
                }
                Shelf(title: "Clock") {
                    ForEach(ClockStyle.allCases) { item in
                        ClockCard(style: item, isPicked: item == clock) { clock = item }
                    }
                }
                Shelf(title: "Photos") {
                    ForEach(Backdrop.photos) { item in
                        BackdropCard(backdrop: item, photos: store.photos) { start(item) }
                    }
                    .disabled(store.photos.isEmpty)
                }
            }
            .padding(.vertical, 60)
        }
        .scrollClipDisabled()
        .ignoresSafeArea(edges: .horizontal)
        .background { Color(red: 0.05, green: 0.06, blue: 0.10).ignoresSafeArea() }
        .ambientMode(isPresented: $isAmbient, after: .seconds(30), isEnabled: scene == nil) {
            AmbientScreen(backdrop: backdrop, clock: clock, photos: store.photos)
        }
        .task {
            await store.load()
            guard let scene else { return }
            // CI shows real photos or nothing.
            if scene.needsPhotos, store.photos.count < 9 { return }
            isAmbient = scene != .home
            await scene.report()
        }
    }

    private func start(_ item: Backdrop) {
        backdrop = item
        isAmbient = true
    }
}

/// The scene with the clock in front of it.
struct AmbientScreen: View {
    let backdrop: Backdrop
    let clock: ClockStyle
    let photos: [Image]

    var body: some View {
        ZStack {
            BackdropView(backdrop: backdrop, photos: photos)
            if clock != .none {
                if Backdrop.photos.contains(backdrop) {
                    DigitalClock(size: 130)
                        .shadow(color: .black.opacity(0.6), radius: 24)
                        .burnInProtection()
                        .padding(90)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                } else {
                    ClockView(style: clock)
                        .shadow(color: .black.opacity(0.35), radius: 24)
                        .burnInProtection()
                }
            }
        }
        .foregroundStyle(.white)
    }
}

private struct Shelf<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(title)
                .font(.title3.bold())
                .padding(.horizontal, 80)
            ScrollView(.horizontal) {
                HStack(spacing: 44) { content }
                    .padding(.horizontal, 80)
            }
            .scrollClipDisabled()
            .scrollIndicators(.hidden)
        }
        .focusSection()
    }
}

/// A small version of the real thing. It moves while it is in focus.
private struct BackdropCard: View {
    let backdrop: Backdrop
    let photos: [Image]
    let action: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 22) {
            Button(action: action) {
                BackdropView(backdrop: backdrop, photos: photos)
                    .environment(\.isScenePaused, !isFocused)
                    .frame(width: 480, height: 270)
            }
            .buttonStyle(.card)
            .focused($isFocused)
            .accessibilityLabel(backdrop.title)
            Text(backdrop.title)
                .font(.callout)
                .foregroundStyle(isFocused ? .primary : .secondary)
                .offset(y: isFocused ? 12 : 0)
                .animation(.easeOut(duration: 0.2), value: isFocused)
        }
    }
}

private struct ClockCard: View {
    let style: ClockStyle
    let isPicked: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            Button(action: action) {
                ClockView(style: style, scale: 0.36)
                    .frame(width: 420, height: 236)
                    .background(Color(red: 0.12, green: 0.14, blue: 0.22))
            }
            .buttonStyle(.card)
            .accessibilityLabel(style.title)
            .accessibilityAddTraits(isPicked ? .isSelected : [])
            Label(style.title, systemImage: isPicked ? "checkmark.circle.fill" : "circle")
                .font(.callout)
                .foregroundStyle(isPicked ? .primary : .secondary)
        }
    }
}
