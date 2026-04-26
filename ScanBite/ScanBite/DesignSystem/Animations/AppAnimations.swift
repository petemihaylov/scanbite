// ScanBite/ScanBite/DesignSystem/Animations/AppAnimations.swift
import SwiftUI

struct AppAnimations {
    // Physics-based spring animations
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.6)
    static let smooth = Animation.spring(response: 0.6, dampingFraction: 0.8)
    static let gentle = Animation.spring(response: 0.7, dampingFraction: 0.9)

    // Durations for non-spring animations
    static let quick: Double = 0.2
    static let normal: Double = 0.3
    static let slow: Double = 0.5
}
