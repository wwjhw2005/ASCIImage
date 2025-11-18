//  Shape.swift
//  ASCIImage Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-003"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-S + Swift Value Types - 使用struct提升性能和不可变性"
//    Quality_Check: "线程安全，值类型语义，清晰的API"
//  }}
//
//  Migrated from PARShape class in PARImage+ASCIIInput.m
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Foundation
import CoreGraphics

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Shape Type

/// Represents the type of shape that can be drawn
public enum ShapeType {
    case polygon
    case ellipse
}

// MARK: - Shape

/// A shape defined by a series of points, can be either a polygon or ellipse
public struct Shape {
    // MARK: Properties
    
    /// The points that define this shape
    public let points: [CGPoint]
    
    /// The type of shape (polygon or ellipse)
    public let type: ShapeType
    
    // MARK: Initialization
    
    private init(points: [CGPoint], type: ShapeType) {
        self.points = points
        self.type = type
    }
    
    /// Create a polygon shape with the given points
    public static func polygon(points: [CGPoint]) -> Shape {
        return Shape(points: points, type: .polygon)
    }
    
    /// Create an ellipse shape with the given points
    public static func ellipse(points: [CGPoint]) -> Shape {
        return Shape(points: points, type: .ellipse)
    }
    
    // MARK: Bezier Path Generation
    
    /// Generate a bezier path for this shape
    /// - Parameter shouldClose: Whether to close the path (for polygons)
    /// - Returns: The bezier path representing this shape
    public func bezierPath(shouldClose: Bool = false) -> PARBezierPath {
        switch type {
        case .ellipse:
            return ellipseBezierPath()
        case .polygon:
            return polygonBezierPath(shouldClose: shouldClose)
        }
    }
    
    /// Generate a closed bezier path for this shape
    public var closedBezierPath: PARBezierPath {
        return bezierPath(shouldClose: true)
    }
    
    // MARK: Private Helpers
    
    private func ellipseBezierPath() -> PARBezierPath {
        guard let firstPoint = points.first else {
            return PARBezierPath()
        }
        
        var enclosingRect = CGRect(x: firstPoint.x, y: firstPoint.y, width: 0, height: 0)
        
        for point in points {
            let minX = min(point.x, enclosingRect.minX)
            let maxX = max(point.x, enclosingRect.maxX)
            let minY = min(point.y, enclosingRect.minY)
            let maxY = max(point.y, enclosingRect.maxY)
            enclosingRect = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        }
        
        // Add 1.0 to width and height to account for pixel boundaries
        enclosingRect.size.width += 1.0
        enclosingRect.size.height += 1.0
        
        #if canImport(UIKit)
        return UIBezierPath(ovalIn: enclosingRect)
        #elseif canImport(AppKit)
        return NSBezierPath(ovalIn: enclosingRect)
        #endif
    }
    
    private func polygonBezierPath(shouldClose: Bool) -> PARBezierPath {
        // Single pixel - create a tiny square
        if points.count == 1 {
            let point = points[0]
            let rect = CGRect(x: point.x + 0.49, y: point.y + 0.49, width: 0.02, height: 0.02)
            #if canImport(UIKit)
            return UIBezierPath(rect: rect)
            #elseif canImport(AppKit)
            return NSBezierPath(rect: rect)
            #endif
        }
        
        let path = PARBezierPath()
        
        for (index, point) in points.enumerated() {
            // Offset by 0.5 to center on pixel
            let adjustedPoint = CGPoint(x: point.x + 0.5, y: point.y + 0.5)
            
            if index == 0 {
                path.move(to: adjustedPoint)
            } else {
                #if canImport(UIKit)
                path.addLine(to: adjustedPoint)
                #elseif canImport(AppKit)
                path.line(to: adjustedPoint)
                #endif
            }
        }
        
        // Set line join and cap styles
        #if canImport(UIKit)
        path.lineJoinStyle = .miter
        path.lineCapStyle = .square
        #elseif canImport(AppKit)
        path.lineJoinStyle = .miter
        path.lineCapStyle = .square
        #endif
        
        // Close the path if needed and if there are enough points
        if points.count > 2 && shouldClose {
            path.close()
        }
        
        return path
    }
}

// MARK: - CustomStringConvertible

extension Shape: CustomStringConvertible {
    public var description: String {
        let typeString = type == .ellipse ? "ellipse" : "polygon"
        let pointsString = points.map { "(\($0.x), \($0.y))" }.joined(separator: "\n")
        return "Shape(\(typeString)):\n\(pointsString)"
    }
}

// MARK: - Equatable

extension Shape: Equatable {
    public static func == (lhs: Shape, rhs: Shape) -> Bool {
        return lhs.type == rhs.type && lhs.points == rhs.points
    }
}

// MARK: - Platform-specific Extensions

#if canImport(AppKit)
extension NSBezierPath {
    // Helper to check if path is empty
    var isEmpty: Bool {
        return elementCount == 0
    }
}
#endif
