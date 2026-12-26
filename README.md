# Swift Gesture Recognizer

[![CI](https://github.com/halilozel1903/Swift-GestureRecognizer/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/Swift-GestureRecognizer/actions/workflows/ci.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![UIKit](https://img.shields.io/badge/UI-UIKit-2396F3)
![iOS 26+](https://img.shields.io/badge/iOS-26%2B-000000?logo=apple&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

A playground for the gesture recognizers of UIKit. One card reacts to eleven gestures, a log shows every state change, and each recognizer can be turned off while the app runs.

| The card | Dragged and rotated, with the log | Settings |
| :---: | :---: | :---: |
| <img src="docs/screenshots/card.png" width="220" alt="The card"> | <img src="docs/screenshots/moved.png" width="220" alt="Dragged and rotated, with the log"> | <img src="docs/screenshots/settings.png" width="220" alt="Settings"> |

## The gestures

| Gesture | API | What it does |
|---|---|---|
| Single tap | `UITapGestureRecognizer` | Shows the next profile |
| Double tap | `UITapGestureRecognizer` with two taps | Puts the card back |
| Long press | `UILongPressGestureRecognizer` | Dims the card, and puts it back on release |
| Swipe left and right | `UISwipeGestureRecognizer` | Goes through the profiles |
| Pan | `UIPanGestureRecognizer` | Drags the card, which keeps moving when you let go |
| Pinch | `UIPinchGestureRecognizer` | Scales the card between 0.6 and 2.5 |
| Rotation | `UIRotationGestureRecognizer` | Turns the card |
| Screen edge pan | `UIScreenEdgePanGestureRecognizer` | Opens the settings from the left edge |
| Hover | `UIHoverGestureRecognizer` | Highlights the card under a pointer on the iPad |
| Circle | [`CircleStrokeGestureRecognizer`](GestureRecognizer/Gestures/CircleStrokeGestureRecognizer.swift) | A recognizer of our own: draw a circle on the card |
| Context menu | `UIContextMenuInteraction` | A long press on the log opens a menu |

## Gestures that would get in each other's way

| Problem | Solution |
|---|---|
| The first tap of a double tap is also a single tap | The single tap waits with `require(toFail:)` |
| A quick swipe is also the start of a drag | The pan waits for the swipes |
| Dragging the card would scroll the page | The scroll view waits for the pan |
| Pinch, rotation and pan belong together | The delegate lets them run at the same time |
| A custom recognizer that begins with the first touch stops all the others | The circle recognizer stays `.possible` until the circle is there |

## Run it

Open `GestureRecognizer.xcodeproj` in Xcode 26 or later, choose a simulator and press Run. Hold Option in the simulator for gestures with two fingers.

## How it is built

- [`GestureViewController+Recognizers.swift`](GestureRecognizer/Controllers/GestureViewController+Recognizers.swift) creates the recognizers and handles them.
- [`CircleStrokeDetector`](GestureRecognizer/Gestures/CircleStrokeDetector.swift) and [`PanDecelerationPhysics`](GestureRecognizer/Gestures/PanDecelerationPhysics.swift) hold the math without any UI.
- [`GestureLogStore`](GestureRecognizer/Services/GestureLogStore.swift) and [`GestureSettings`](GestureRecognizer/Services/GestureSettings.swift) keep the log and the switches.

## Tests

[`GestureRecognizerTests`](GestureRecognizerTests) tests the math and the log. [`.github/ui-tests`](.github/ui-tests/Tests) taps, swipes, drags, rotates and pinches the card in the simulator, and takes the screenshots on this page.

## Contributing

Issues and pull requests are welcome.

If this project helps you, you can [buy me a coffee](https://www.buymeacoffee.com/halilozel1903).

## License

The code is available under the [MIT License](LICENSE).
