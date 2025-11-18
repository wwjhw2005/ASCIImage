//  ASCIIConstants.swift
//  ASCIImage Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-002"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-S (单一职责原则) - 将常量分离到独立文件"
//    Quality_Check: "类型安全，使用Swift枚举和结构体"
//  }}
//
//  Migrated from PARImage+ASCIIInput.h/m
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Foundation

#if canImport(UIKit)
import UIKit
public typealias PARImage = UIImage
public typealias PARColor = UIColor
public typealias PARBezierPath = UIBezierPath
#elseif canImport(AppKit)
import AppKit
public typealias PARImage = NSImage
public typealias PARColor = NSColor
public typealias PARBezierPath = NSBezierPath
#endif

// MARK: - Context Keys

/// Keys for the context dictionary used in advanced ASCII image rendering
public enum ASCIIContextKey: String {
    case shapeIndex = "ASCIIContextShapeIndex"
    case fillColor = "ASCIIContextFillColor"
    case strokeColor = "ASCIIContextStrokeColor"
    case lineWidth = "ASCIIContextLineWidth"
    case shouldClose = "ASCIIContextShouldClose"
    case shouldAntialias = "ASCIIContextShouldAntialias"
    
    // For backwards compatibility with Objective-C
    public var rawValue: String {
        switch self {
        case .shapeIndex: return "ASCIIContextShapeIndex"
        case .fillColor: return "ASCIIContextFillColor"
        case .strokeColor: return "ASCIIContextStrokeColor"
        case .lineWidth: return "ASCIIContextLineWidth"
        case .shouldClose: return "ASCIIContextShouldClose"
        case .shouldAntialias: return "ASCIIContextShouldAntialias"
        }
    }
}

// MARK: - ASCII Character Sets

/// Ordered marks used for defining shapes in ASCII representation
public struct ASCIICharacterSets {
    /// The ordered sequence of marks for ASCII shapes
    /// Numbers 1-9, uppercase A-Z (excluding O), lowercase a-z (excluding o)
    public static let orderedMarks: [String] = {
        let numbers = "1 2 3 4 5 6 7 8 9"
        let uppercase = "A B C D E F G H I J K L M N O P Q R S T U V W X Y Z"
        let lowercase = "a b c d e f g h i j k l m n p q r s t u v w x y z"
        let combined = "\(numbers) \(uppercase) \(lowercase)"
        return combined.components(separatedBy: " ")
    }()
    
    /// Character set of all valid mark characters
    public static let markCharacters: CharacterSet = {
        let allMarks = orderedMarks.joined()
        return CharacterSet(charactersIn: allMarks)
    }()
    
    /// Character set of non-whitespace characters
    public static let nonWhitespace: CharacterSet = {
        return CharacterSet.whitespaces.inverted
    }()
}

// MARK: - Rendering Context

/// Context for rendering ASCII images
public struct ASCIIRenderContext {
    public var fillColor: PARColor?
    public var strokeColor: PARColor?
    public var lineWidth: CGFloat
    public var shouldClose: Bool
    public var shouldAntialias: Bool
    
    public init(fillColor: PARColor? = nil,
                strokeColor: PARColor? = nil,
                lineWidth: CGFloat = 1.0,
                shouldClose: Bool = true,
                shouldAntialias: Bool = false) {
        self.fillColor = fillColor
        self.strokeColor = strokeColor
        self.lineWidth = lineWidth
        self.shouldClose = shouldClose
        self.shouldAntialias = shouldAntialias
    }
    
    /// Create context from legacy dictionary format (for ObjC compatibility)
    public init(dictionary: [String: Any]) {
        self.fillColor = dictionary[ASCIIContextKey.fillColor.rawValue] as? PARColor
        self.strokeColor = dictionary[ASCIIContextKey.strokeColor.rawValue] as? PARColor
        self.lineWidth = (dictionary[ASCIIContextKey.lineWidth.rawValue] as? NSNumber)?.doubleValue ?? 1.0
        self.shouldClose = (dictionary[ASCIIContextKey.shouldClose.rawValue] as? NSNumber)?.boolValue ?? true
        self.shouldAntialias = (dictionary[ASCIIContextKey.shouldAntialias.rawValue] as? NSNumber)?.boolValue ?? false
    }
    
    /// Convert to legacy dictionary format (for ObjC compatibility)
    public func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let fillColor = fillColor {
            dict[ASCIIContextKey.fillColor.rawValue] = fillColor
        }
        if let strokeColor = strokeColor {
            dict[ASCIIContextKey.strokeColor.rawValue] = strokeColor
        }
        dict[ASCIIContextKey.lineWidth.rawValue] = lineWidth
        dict[ASCIIContextKey.shouldClose.rawValue] = shouldClose
        dict[ASCIIContextKey.shouldAntialias.rawValue] = shouldAntialias
        return dict
    }
}

// MARK: - Platform Extensions

#if canImport(UIKit)
extension CGLineJoin {
    static var miter: CGLineJoin { return .miter }
}

extension CGLineCap {
    static var square: CGLineCap { return .square }
}
#endif
