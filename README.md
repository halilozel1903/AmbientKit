<p align="center">
  <img src="docs/banner.jpg" alt="A TV on a wooden table shows a sunset over the sea with a large clock in front of it" width="100%">
</p>

<p align="center">
  <a href="https://github.com/halilozel1903/AmbientKit/actions/workflows/ci.yml"><img src="https://github.com/halilozel1903/AmbientKit/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white" alt="Swift 6.2">
  <img src="https://img.shields.io/badge/tvOS-17%2B-000000?logo=apple&logoColor=white" alt="tvOS 17 or newer">
  <img src="https://img.shields.io/badge/iOS%20%7C%20iPadOS-17%2B-000000?logo=apple&logoColor=white" alt="iOS and iPadOS 17 or newer">
  <img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen" alt="Swift Package Manager">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

**AmbientKit** turns an Apple TV app into something nice to look at when nobody is using it. One modifier notices that the remote has been lying on the table for a while and fades in a scene, a clock or your photos. The first touch brings the app back, with the focus where it was.

```swift
ContentView()
    .ambientMode(after: .seconds(120)) {
        AuroraScene()
            .overlay { DigitalClock() }
    }
```

## Screenshots

CI captures these from the example app on an Apple TV simulator, with the time it has at that moment. The photos come from [Lorem Picsum](https://picsum.photos).

| Northern lights with a digital clock | Rainy city with flip cards |
| :---: | :---: |
| <img src="docs/screenshots/tv-aurora.png" alt="Green and violet northern lights over dark hills, with the time in large thin digits" width="420"> | <img src="docs/screenshots/tv-rain.png" alt="Colorful city lights out of focus behind a wet window, with a flip clock" width="420"> |

| First snow with an analog clock | Milky Way with the time in words |
| :---: | :---: |
| <img src="docs/screenshots/tv-snow.png" alt="Snow over mountains and firs at dusk, with an analog clock" width="420"> | <img src="docs/screenshots/tv-stars.png" alt="Stars over a forest, with a field of letters that spells the time" width="420"> |

| Photo wall | Slideshow |
| :---: | :---: |
| <img src="docs/screenshots/tv-wall.png" alt="Nine landscape photos side by side, one of them larger" width="420"> | <img src="docs/screenshots/tv-slideshow.png" alt="A landscape photo on the whole screen, with a small clock in the corner" width="420"> |

| The example app |
| :---: |
| <img src="docs/screenshots/tv-home.png" alt="Shelves with scenes and clocks to choose from" width="640"> |

## What's in it

| | |
| --- | --- |
| **Idle detection** | `.ambientMode(after:)` for the whole app, `.onRemoteActivity` and `IdleMonitor` for your own ideas |
| **Scenes** | `AuroraScene`, `OceanScene`, `RainScene`, `SnowScene`, `FirefliesScene`, `StarsScene` |
| **Clocks** | `DigitalClock`, `FlipClock`, `AnalogClock`, `WordClock` |
| **Photos** | `PhotoSlideshow` with a slowly moving camera, `PhotoWall` where one photo changes at a time |
| **Burn-in protection** | `.burnInProtection()` moves what stays in place for hours by a few points, too slowly to notice |

- **Drawn, not filmed.** The scenes are SwiftUI canvases. There are no videos to download, and they are sharp on any screen.
- **Leaves the buttons alone.** The press that ends the ambient mode doesn't open anything.
- **Keeps the screen on** while it is up, so the system's screen saver doesn't take over.
- **Reduce Motion.** The scenes stand still, the camera stops, and the second hand ticks instead of gliding.
- **Works on an iPad too,** for a kitchen display for example. There, a touch of the screen ends it.

## Installation

In Xcode, choose **File > Add Package Dependencies** and enter:

```
https://github.com/halilozel1903/AmbientKit
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/halilozel1903/AmbientKit", from: "1.0.0")
]
```

## Usage

**Start it yourself, and keep it away from films**

```swift
import AmbientKit

struct RootView: View {
    @State private var isAmbient = false
    @State private var isPlaying = false

    var body: some View {
        Library(isPlaying: $isPlaying, showAmbient: { isAmbient = true })
            .ambientMode(isPresented: $isAmbient, after: .seconds(180), isEnabled: !isPlaying) {
                OceanScene()
                    .overlay {
                        FlipClock()
                            .burnInProtection()
                    }
            }
    }
}
```

**Scenes**

```swift
OceanScene()              // day, sunset or night, whatever time it is
OceanScene(sky: .sunset)  // always sunset
```

They also work behind anything else, such as a login screen. For small previews, `.environment(\.isScenePaused, true)` makes them stand still.

**Clocks**

```swift
DigitalClock(size: 220, showsDate: true)
FlipClock(size: 320, showsSeconds: true, card: .black, digits: .orange)
AnalogClock(accent: .red)
WordClock(size: 64)
```

They follow the time zone and the locale of the environment. The word clock is in English. With `.environment(\.clockDate, date)`, a clock shows a fixed time in a preview or a test.

**Photos**

```swift
PhotoSlideshow(photos: photos, interval: 12)
PhotoWall(photos: photos, columns: 4, rows: 3)

// Or with views of your own
PhotoSlideshow(count: urls.count) { index in
    AsyncImage(url: urls[index]) { $0.resizable().scaledToFill() } placeholder: { Color.black }
}
```

**Something else after a pause**

```swift
@State private var monitor = IdleMonitor(timeout: .seconds(5))

PlayerControls()
    .opacity(monitor.isIdle ? 0 : 1)
    .onRemoteActivity { monitor.reportActivity() }
```

## Good to know

- The system counts too. If its screen saver is set to start earlier than your ambient mode, you see that one, so choose a short time. Two minutes is the default here.
- Put `.ambientMode` on the root view of the app. A view that is only there now and then can't notice what happens elsewhere.
- The screen stays on for as long as the ambient mode is up. If that isn't what you want at night, turn it off with `isEnabled`.

## Example app

Open `Example` and run `xcodegen generate`, then run the **Hearth** scheme on an Apple TV simulator. Pick a scene and a clock, or put the remote down and wait for half a minute.

## License

MIT, see [LICENSE](LICENSE).
