// Platform seam for the AppKit (macOS) and UIKit (iOS / iPadOS) hosts.
//
// The renderer is built on Core Animation, Core Text and Core Image, which are
// shared by both platforms. Only the hosting view, colors, fonts and input
// differ; they are resolved here so the rest of the package stays common.

import CoreGraphics
#if os(macOS)
import AppKit

/// The native view class `LyricsView` inherits from: `NSView` on macOS.
public typealias MelismaPlatformView = NSView
#else
import UIKit

/// The native view class `LyricsView` inherits from: `UIView` on iOS.
public typealias MelismaPlatformView = UIView
#endif

enum PlatformColor {
    /// Opaque white with the given alpha, matching `NSColor.white` on macOS.
    static func white(alpha: Double = 1) -> CGColor {
        #if os(macOS)
        return alpha >= 1 ? NSColor.white.cgColor : NSColor.white.withAlphaComponent(alpha).cgColor
        #else
        return UIColor(white: 1, alpha: alpha).cgColor
        #endif
    }

    static var clear: CGColor {
        #if os(macOS)
        return NSColor.clear.cgColor
        #else
        return UIColor.clear.cgColor
        #endif
    }

    static func srgb(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> CGColor {
        #if os(macOS)
        return NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha).cgColor
        #else
        return UIColor(red: red, green: green, blue: blue, alpha: alpha).cgColor
        #endif
    }

    static func displayP3(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> CGColor {
        #if os(macOS)
        return NSColor(displayP3Red: red, green: green, blue: blue, alpha: alpha).cgColor
        #else
        return UIColor(displayP3Red: red, green: green, blue: blue, alpha: alpha).cgColor
        #endif
    }
}

/// Whether Core Animation evaluates `CALayer.filters` and `compositingFilter`.
/// macOS does; iOS ignores both, so the iOS renderer bakes blur into bitmaps
/// and draws emphasis glow as a layer shadow instead.
let platformSupportsLayerFilters: Bool = {
    #if os(macOS)
    return true
    #else
    return false
    #endif
}()
