import CoreGraphics
import Testing

struct PanDecelerationPhysicsTests {
    @Test
    func projectedTranslationFollowsVelocitySign() {
        let projected = PanDecelerationPhysics.projectedTranslation(velocity: CGPoint(x: 500, y: -200))
        #expect(projected.x > 0)
        #expect(projected.y < 0)
    }

    @Test
    func springDurationIncreasesWithDistance() {
        let short = PanDecelerationPhysics.springDuration(forDistance: 20)
        let long = PanDecelerationPhysics.springDuration(forDistance: 400)
        #expect(long > short)
    }

    @Test
    func aThrowKeepsTheCenterOnTheScreen() {
        let size = CGSize(width: 400, height: 800)
        #expect(PanDecelerationPhysics.clamped(CGPoint(x: 900, y: -900), in: size) == CGPoint(x: 200, y: -400))
        #expect(PanDecelerationPhysics.clamped(CGPoint(x: 30, y: -40), in: size) == CGPoint(x: 30, y: -40))
    }
}
