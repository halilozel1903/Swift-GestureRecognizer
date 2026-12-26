import UIKit

/// Custom recognizer that fires when the user draws a roughly closed circle on the view.
///
/// It is discrete, like a tap: its state stays `.possible` until the circle is there. A recognizer that begins with the
/// first touch would stop every other recognizer of the view.
final class CircleStrokeGestureRecognizer: UIGestureRecognizer {
    private var samples: [CGPoint] = []

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard samples.isEmpty, touches.count == 1 else {
            state = .failed
            return
        }
        addSample(of: touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard state == .possible else { return }
        addSample(of: touches)
        if CircleStrokeDetector.isClosedCircle(samples) {
            state = .recognized
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        if state == .possible {
            state = .failed
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .cancelled
    }

    override func reset() {
        super.reset()
        samples.removeAll()
    }

    /// The pan moves the view with the finger, so the points are taken in the window.
    private func addSample(of touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        samples.append(touch.location(in: nil))
    }
}
