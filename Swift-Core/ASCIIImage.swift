//  ASCIIImage.swift
//  ASCIImage Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-006"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-I (接口隔离) + Swift Protocol Extensions"
//    Quality_Check: "API向后兼容，Swift风格API，完整文档注释"
//  }}
//
//  Main API entry point - Extension-based approach for UIImage/NSImage
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Foundation
import CoreGraphics

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - PARImage Extension (Main API)

extension PARImage {
    
    // MARK: - Simple API
    
    /// Create an image from ASCII art representation with a single color
    /// - Parameters:
    ///   - representation: Array of strings representing the ASCII art
    ///   - color: The color to use for drawing
    ///   - shouldAntialias: Whether to enable antialiasing
    /// - Returns: The generated image, or nil if parsing fails
    public class func imageWithASCIIRepresentation(
        _ representation: [String],
        color: PARColor,
        shouldAntialias: Bool
    ) -> PARImage? {
        return imageWithASCIIRepresentation(representation) { shapeIndex, context in
            context.fillColor = color
            context.shouldClose = true
            context.shouldAntialias = shouldAntialias
        }
    }
    
    // MARK: - Advanced API with Context Handler
    
    /// Create an image from ASCII art with custom rendering context
    /// - Parameters:
    ///   - representation: Array of strings representing the ASCII art
    ///   - contextHandler: Block called for each shape to configure rendering
    /// - Returns: The generated image, or nil if parsing fails
    public class func imageWithASCIIRepresentation(
        _ representation: [String],
        contextHandler: @escaping (Int, inout ASCIIRenderContext) -> Void
    ) -> PARImage? {
        #if canImport(UIKit)
        let scaleFactor = UIScreen.main.scale
        return imageWithASCIIRepresentation(
            representation,
            scaleFactor: scaleFactor,
            contextHandler: contextHandler
        )
        #elseif canImport(AppKit)
        return macImageWithASCIIRepresentation(representation, contextHandler: contextHandler)
        #else
        return nil
        #endif
    }
    
    // MARK: - iOS-specific API
    
    #if canImport(UIKit)
    /// Create an image from ASCII art with explicit scale factor (iOS)
    /// - Parameters:
    ///   - representation: Array of strings representing the ASCII art
    ///   - scaleFactor: The scale factor (1x, 2x, 3x)
    ///   - color: The color to use for drawing
    ///   - shouldAntialias: Whether to enable antialiasing
    /// - Returns: The generated image, or nil if parsing fails
    public class func imageWithASCIIRepresentation(
        _ representation: [String],
        scaleFactor: CGFloat,
        color: PARColor,
        shouldAntialias: Bool
    ) -> UIImage? {
        return imageWithASCIIRepresentation(representation, scaleFactor: scaleFactor) { _, context in
            context.fillColor = color
            context.shouldClose = true
            context.shouldAntialias = shouldAntialias
        }
    }
    
    /// Create an image from ASCII art with custom context and scale factor (iOS)
    /// - Parameters:
    ///   - representation: Array of strings representing the ASCII art
    ///   - scaleFactor: The scale factor (1x, 2x, 3x)
    ///   - contextHandler: Block called for each shape to configure rendering
    /// - Returns: The generated image, or nil if parsing fails
    public class func imageWithASCIIRepresentation(
        _ representation: [String],
        scaleFactor: CGFloat,
        contextHandler: @escaping (Int, inout ASCIIRenderContext) -> Void
    ) -> UIImage? {
        // Parse ASCII to shapes
        guard let strictRep = try? ASCIIParser.strictRepresentation(from: representation) else {
            return nil
        }
        let shapes = ASCIIParser.shapes(from: strictRep)
        
        // Calculate image size
        let countRows = strictRep.count
        guard let firstLine = strictRep.first else { return nil }
        let countCols = firstLine.count
        let imageSize = CGSize(width: countCols, height: countRows)
        
        // Render image
        return ASCIIImageRenderer.renderImage(
            shapes: shapes,
            size: imageSize,
            scaleFactor: scaleFactor,
            contextHandler: contextHandler
        )
    }
    #endif
    
    // MARK: - macOS-specific API
    
    #if canImport(AppKit)
    private class func macImageWithASCIIRepresentation(
        _ representation: [String],
        contextHandler: @escaping (Int, inout ASCIIRenderContext) -> Void
    ) -> NSImage? {
        // Parse ASCII to shapes
        guard let strictRep = try? ASCIIParser.strictRepresentation(from: representation) else {
            return nil
        }
        let shapes = ASCIIParser.shapes(from: strictRep)
        
        // Calculate image size
        let countRows = strictRep.count
        guard let firstLine = strictRep.first else { return nil }
        let countCols = firstLine.count
        let imageSize = CGSize(width: countCols, height: countRows)
        
        // Render image
        return ASCIIImageRenderer.renderImage(
            shapes: shapes,
            size: imageSize,
            scaleFactor: 1.0,
            contextHandler: contextHandler
        )
    }
    #endif
    
    // MARK: - Predefined Images
    
    /// Create an arrow image with the given color
    /// - Parameter color: The color to use for the arrow
    /// - Returns: An arrow image
    public class func arrowImage(with color: PARColor) -> PARImage? {
        let asciiRep = [
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · 1 · · · · ·",
            "· · · · · · o o · · · ·",
            "· · · 7 o o 8 o 2 · · ·",
            "· · · 6 o o 5 o 3 · · ·",
            "· · · · · · o o · · · ·",
            "· · · · · · 4 · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·"
        ]
        return imageWithASCIIRepresentation(asciiRep, color: color, shouldAntialias: false)
    }
    
    /// Create a chevron image with the given color
    /// - Parameter color: The color to use for the chevron
    /// - Returns: A chevron image
    public class func chevronImage(with color: PARColor) -> PARImage? {
        let asciiRep = [
            "· · · · · · · · · · · ·",
            "· · · 1 2 · · · · · · ·",
            "· · · A o o · · · · · ·",
            "· · · · o o o · · · · ·",
            "· · · · · o o o · · · ·",
            "· · · · · · 9 o 3 · · ·",
            "· · · · · · 8 o 4 · · ·",
            "· · · · · o o o · · · ·",
            "· · · · o o o · · · · ·",
            "· · · 7 o o · · · · · ·",
            "· · · 6 5 · · · · · · ·",
            "· · · · · · · · · · · ·"
        ]
        return imageWithASCIIRepresentation(asciiRep, color: color, shouldAntialias: false)
    }
    
    // MARK: - Testing/Debugging Methods
    
    /// Convert lenient ASCII to strict ASCII representation
    /// - Parameter lenientRep: ASCII representation with irregular spacing
    /// - Returns: Strict ASCII representation with consistent spacing
    public class func strictASCIIRepresentation(
        fromLenientASCIIRepresentation lenientRep: [String]
    ) -> [String]? {
        return try? ASCIIParser.strictRepresentation(from: lenientRep)
    }
    
    /// Convert ASCII representation to numbered representation (for debugging)
    /// - Parameter rep: ASCII representation
    /// - Returns: Numbered representation showing shape indices
    public class func numberedASCIIRepresentation(
        fromASCIIRepresentation rep: [String]
    ) -> [String]? {
        return try? ASCIIParser.numberedRepresentation(from: rep)
    }
}

// MARK: - Objective-C Compatibility Wrapper

#if canImport(UIKit)
extension UIImage {
    /// Objective-C compatible wrapper for simple API
    @objc public class func asciiImage(
        withRepresentation representation: [String],
        color: UIColor,
        shouldAntialias: Bool
    ) -> UIImage? {
        return imageWithASCIIRepresentation(representation, color: color, shouldAntialias: shouldAntialias)
    }
}
#elseif canImport(AppKit)
extension NSImage {
    /// Objective-C compatible wrapper for simple API
    @objc public class func asciiImage(
        withRepresentation representation: [String],
        color: NSColor,
        shouldAntialias: Bool
    ) -> NSImage? {
        return imageWithASCIIRepresentation(representation, color: color, shouldAntialias: shouldAntialias)
    }
}
#endif
