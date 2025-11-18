//  ImageRenderer.swift
//  ASCIImage Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-005"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-O (开闭原则) - 平台抽象，易于扩展"
//    Quality_Check: "跨平台兼容，高性能渲染，内存安全"
//  }}
//
//  Migrated from platform-specific rendering methods in PARImage+ASCIIInput.m
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Foundation
import CoreGraphics

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Image Renderer

/// Handles rendering of ASCII shapes into platform-specific images
public struct ASCIIImageRenderer {
    
    // MARK: - Context Handler Type
    
    public typealias ContextHandler = (Int, inout ASCIIRenderContext) -> Void
    
    // MARK: - Simple Rendering
    
    /// Render shapes to an image with a single color
    /// - Parameters:
    ///   - shapes: The shapes to render
    ///   - size: The size of the output image in points
    ///   - color: The color to use for rendering
    ///   - shouldAntialias: Whether to enable antialiasing
    ///   - scaleFactor: The scale factor (for iOS retina displays)
    /// - Returns: The rendered image
    public static func renderImage(
        shapes: [Shape],
        size: CGSize,
        color: PARColor,
        shouldAntialias: Bool,
        scaleFactor: CGFloat = 1.0
    ) -> PARImage? {
        return renderImage(shapes: shapes, size: size, scaleFactor: scaleFactor) { _, context in
            context.fillColor = color
            context.shouldClose = true
            context.shouldAntialias = shouldAntialias
        }
    }
    
    // MARK: - Advanced Rendering
    
    /// Render shapes to an image with custom context handling
    /// - Parameters:
    ///   - shapes: The shapes to render
    ///   - size: The size of the output image in points
    ///   - scaleFactor: The scale factor (for iOS retina displays)
    ///   - contextHandler: Block called for each shape to configure rendering context
    /// - Returns: The rendered image
    public static func renderImage(
        shapes: [Shape],
        size: CGSize,
        scaleFactor: CGFloat = 1.0,
        contextHandler: @escaping ContextHandler
    ) -> PARImage? {
        #if canImport(UIKit)
        return renderImageIOS(shapes: shapes, size: size, scaleFactor: scaleFactor, contextHandler: contextHandler)
        #elseif canImport(AppKit)
        return renderImageMacOS(shapes: shapes, size: size, contextHandler: contextHandler)
        #else
        return nil
        #endif
    }
}

// MARK: - iOS Rendering

#if canImport(UIKit)
extension ASCIIImageRenderer {
    private static func renderImageIOS(
        shapes: [Shape],
        size: CGSize,
        scaleFactor: CGFloat,
        contextHandler: @escaping ContextHandler
    ) -> UIImage? {
        let imageSizeInPixels = CGSize(
            width: size.width * scaleFactor,
            height: size.height * scaleFactor
        )
        
        // Create context for drawing
        UIGraphicsBeginImageContext(imageSizeInPixels)
        guard let contextRef = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        
        // iOS Y axis is upside down - flip it
        let flipVertical = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: imageSizeInPixels.height)
        contextRef.concatenate(flipVertical)
        
        // Scale from points to pixels
        let scalingTransform = CGAffineTransform(scaleX: scaleFactor, y: scaleFactor)
        contextRef.concatenate(scalingTransform)
        
        // Draw each shape
        for (shapeIndex, shape) in shapes.enumerated() {
            var renderContext = ASCIIRenderContext()
            
            // Save graphics state
            contextRef.saveGState()
            
            // Get render context from handler
            contextHandler(shapeIndex, &renderContext)
            
            // Get bezier path
            let path = renderContext.shouldClose ? shape.closedBezierPath : shape.bezierPath()
            
            // Set antialiasing
            contextRef.setShouldAntialias(renderContext.shouldAntialias)
            
            // Fill
            if let fillColor = renderContext.fillColor {
                fillColor.setFill()
                path.fill()
                
                // For non-ellipse shapes without stroke, add thin outline
                if shape.type != .ellipse && renderContext.strokeColor == nil {
                    path.lineWidth = renderContext.shouldAntialias ? 1.0 : sqrt(2.0) / 2.0
                    fillColor.setStroke()
                    path.stroke()
                }
            }
            
            // Stroke
            if let strokeColor = renderContext.strokeColor {
                path.lineWidth = renderContext.lineWidth > 0 ? renderContext.lineWidth : 1.0
                strokeColor.setStroke()
                path.stroke()
            }
            
            // Restore graphics state
            contextRef.restoreGState()
        }
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image
    }
}
#endif

// MARK: - macOS Rendering

#if canImport(AppKit)
extension ASCIIImageRenderer {
    private static func renderImageMacOS(
        shapes: [Shape],
        size: CGSize,
        contextHandler: @escaping ContextHandler
    ) -> NSImage? {
        // Use the block-based API to handle @2x drawing in HiDPI
        let image = NSImage(size: size, flipped: false) { dstRect in
            for (shapeIndex, shape) in shapes.enumerated() {
                var renderContext = ASCIIRenderContext()
                
                // Save graphics state
                NSGraphicsContext.current?.saveGraphicsState()
                
                // Get render context from handler
                contextHandler(shapeIndex, &renderContext)
                
                // Get bezier path
                let path = renderContext.shouldClose ? shape.closedBezierPath : shape.bezierPath()
                
                // Set antialiasing
                NSGraphicsContext.current?.shouldAntialias = renderContext.shouldAntialias
                
                // Fill
                if let fillColor = renderContext.fillColor {
                    fillColor.setFill()
                    path.fill()
                    
                    // For non-ellipse shapes without stroke, add thin outline
                    if shape.type != .ellipse && renderContext.strokeColor == nil {
                        path.lineWidth = renderContext.shouldAntialias ? 1.0 : sqrt(2.0) / 2.0
                        fillColor.setStroke()
                        path.stroke()
                    }
                }
                
                // Stroke
                if let strokeColor = renderContext.strokeColor {
                    path.lineWidth = renderContext.lineWidth > 0 ? renderContext.lineWidth : 1.0
                    strokeColor.setStroke()
                    path.stroke()
                }
                
                // Restore graphics state
                NSGraphicsContext.current?.restoreGraphicsState()
            }
            
            return true
        }
        
        return image
    }
}
#endif
