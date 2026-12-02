import SwiftUI

/// The Dynamic Island silhouette: flush square top edge, rounded bottom, and
/// inverted (concave) top corners that flare the panel out into the menu bar.
/// The concave corners are drawn inside `rect`, so the opaque body is inset by
/// `topRadius` on each side and only the very top edge spans the full width.
struct NotchShape: Shape {
    var topRadius: CGFloat = NotchGeometry.wing
    var bottomRadius: CGFloat = 22
    /// Optional narrower width for the menu-bar-level strip so expanding the
    /// body below the menu bar does not cover menu bar items on the right.
    var topWidth: CGFloat? = nil
    var shoulderHeight: CGFloat = 0

    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, CGFloat> {
        get { AnimatablePair(AnimatablePair(topRadius, bottomRadius), topWidth ?? 0) }
        set {
            topRadius = newValue.first.first
            bottomRadius = newValue.first.second
            if topWidth != nil {
                topWidth = newValue.second
            }
        }
    }

    func path(in rect: CGRect) -> Path {
        let top = max(0, min(topRadius, rect.width / 2))
        let bottom = max(0, min(bottomRadius, min(rect.width / 2 - top, rect.height - top)))

        let clampedTopWidth = topWidth.map { min(max($0, top * 2 + 20), rect.width) } ?? rect.width
        let inset = (rect.width - clampedTopWidth) / 2
        let hasShoulder = inset > 0.5 && shoulderHeight > top + 2 && rect.height > shoulderHeight + bottom + 8

        var path = Path()

        let topMinX = rect.minX + inset
        let topMaxX = rect.maxX - inset

        path.move(to: CGPoint(x: topMinX, y: rect.minY))

        // Top-left inverted corner, curving down into the menu-bar strip.
        path.addQuadCurve(
            to: CGPoint(x: topMinX + top, y: rect.minY + top),
            control: CGPoint(x: topMinX + top, y: rect.minY)
        )

        if hasShoulder {
            let flare = min(12, max(4, inset))
            let shoulderY = min(rect.minY + shoulderHeight, rect.maxY - bottom - flare)
            path.addLine(to: CGPoint(x: topMinX + top, y: shoulderY - flare))
            path.addCurve(
                to: CGPoint(x: rect.minX + top, y: shoulderY + flare),
                control1: CGPoint(x: topMinX + top, y: shoulderY),
                control2: CGPoint(x: rect.minX + top, y: shoulderY)
            )
        }

        path.addLine(to: CGPoint(x: rect.minX + top, y: rect.maxY - bottom))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + top + bottom, y: rect.maxY),
            control: CGPoint(x: rect.minX + top, y: rect.maxY)
        )

        path.addLine(to: CGPoint(x: rect.maxX - top - bottom, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - top, y: rect.maxY - bottom),
            control: CGPoint(x: rect.maxX - top, y: rect.maxY)
        )

        if hasShoulder {
            let flare = min(12, max(4, inset))
            let shoulderY = min(rect.minY + shoulderHeight, rect.maxY - bottom - flare)
            path.addLine(to: CGPoint(x: rect.maxX - top, y: shoulderY + flare))
            path.addCurve(
                to: CGPoint(x: topMaxX - top, y: shoulderY - flare),
                control1: CGPoint(x: rect.maxX - top, y: shoulderY),
                control2: CGPoint(x: topMaxX - top, y: shoulderY)
            )
        }

        path.addLine(to: CGPoint(x: topMaxX - top, y: rect.minY + top))

        // Top-right inverted corner.
        path.addQuadCurve(
            to: CGPoint(x: topMaxX, y: rect.minY),
            control: CGPoint(x: topMaxX - top, y: rect.minY)
        )

        path.closeSubpath()
        return path
    }
}
