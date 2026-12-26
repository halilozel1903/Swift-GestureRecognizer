import CoreGraphics
import Foundation

nonisolated enum PanDecelerationPhysics {
    /// Projects how far a pan would travel if deceleration matched UIScrollView defaults.
    static func projectedTranslation(
        velocity: CGPoint,
        decelerationRate: CGFloat = 0.998,
        frameDuration: CGFloat = 1.0 / 60.0
    ) -> CGPoint {
        guard decelerationRate > 0, decelerationRate < 1 else { return .zero }

        var remaining = velocity
        var offset = CGPoint.zero
        var speed = hypot(remaining.x, remaining.y)

        while speed > 1 {
            offset.x += remaining.x * frameDuration
            offset.y += remaining.y * frameDuration
            let scale = pow(decelerationRate, frameDuration * 1000)
            remaining.x *= scale
            remaining.y *= scale
            speed = hypot(remaining.x, remaining.y)
        }

        return offset
    }

    /// Keeps the center of the card on the screen, so a fast throw can't lose it.
    static func clamped(_ translation: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(translation.x, -size.width / 2), size.width / 2),
            y: min(max(translation.y, -size.height / 2), size.height / 2)
        )
    }

    static func springDuration(forDistance distance: CGFloat) -> TimeInterval {
        let clamped = min(max(distance, 0), 800)
        return TimeInterval(0.25 + clamped / 2000)
    }
}
