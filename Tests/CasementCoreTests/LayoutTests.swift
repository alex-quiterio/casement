import CoreGraphics
import Testing
@testable import CasementCore

private let screen = CGRect(x: 0, y: 25, width: 1200, height: 800)
private let window = CGRect(x: 100, y: 100, width: 500, height: 400)

@Test func leftHalfCyclesThroughTwoThirdsAndOneThird() {
    let half = Layout.frame(for: .leftHalf, current: window, in: screen)!
    #expect(half == CGRect(x: 0, y: 25, width: 600, height: 800))
    let twoThirds = Layout.frame(for: .leftHalf, current: half, in: screen)!
    #expect(twoThirds == CGRect(x: 0, y: 25, width: 800, height: 800))
    let oneThird = Layout.frame(for: .leftHalf, current: twoThirds, in: screen)!
    #expect(oneThird == CGRect(x: 0, y: 25, width: 400, height: 800))
    #expect(Layout.frame(for: .leftHalf, current: oneThird, in: screen)! == half)
}

@Test func rightHalfHugsTheRightEdge() {
    let r = Layout.frame(for: .rightHalf, current: window, in: screen)!
    #expect(r.maxX == screen.maxX && r.width == 600)
}

@Test func bottomHalfUsesTopLeftCoordinates() {
    let r = Layout.frame(for: .bottomHalf, current: window, in: screen)!
    #expect(r == CGRect(x: 0, y: 425, width: 1200, height: 400))
}

@Test func quarters() {
    #expect(Layout.frame(for: .lowerRight, current: window, in: screen)! == CGRect(x: 600, y: 425, width: 600, height: 400))
    #expect(Layout.frame(for: .upperLeft, current: window, in: screen)! == CGRect(x: 0, y: 25, width: 600, height: 400))
}

@Test func centerKeepsSizeAndClampsToScreen() {
    #expect(Layout.frame(for: .center, current: window, in: screen)! == CGRect(x: 350, y: 225, width: 500, height: 400))
    let huge = CGRect(x: 0, y: 0, width: 5000, height: 5000)
    #expect(Layout.frame(for: .center, current: huge, in: screen)! == screen)
}

@Test func thirdsWrapAround() {
    let thirds = Layout.thirds(of: screen)
    #expect(Layout.frame(for: .nextThird, current: window, in: screen)! == thirds[0])
    #expect(Layout.frame(for: .nextThird, current: thirds[2], in: screen)! == thirds[0])
    #expect(Layout.frame(for: .previousThird, current: thirds[0], in: screen)! == thirds[2])
}

@Test func portraitThirdsStackVertically() {
    let portrait = CGRect(x: 0, y: 0, width: 800, height: 1200)
    #expect(Layout.thirds(of: portrait)[1] == CGRect(x: 0, y: 400, width: 800, height: 400))
}

@Test func largerStaysOnScreenAndSmallerStopsAtMinimum() {
    #expect(Layout.frame(for: .larger, current: screen, in: screen)! == screen)
    let tiny = CGRect(x: 0, y: 0, width: 250, height: 170)
    #expect(Layout.frame(for: .smaller, current: tiny, in: screen)! == tiny)
}

@Test func moveToOtherScreenKeepsProportions() {
    let other = CGRect(x: 1200, y: 0, width: 2400, height: 1600)
    let half = CGRect(x: 0, y: 25, width: 600, height: 800)
    #expect(Layout.move(half, from: screen, to: other) == CGRect(x: 1200, y: 0, width: 1200, height: 1600))
}
