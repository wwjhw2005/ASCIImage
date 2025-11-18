//  ASCIIParser.swift
//  ASCIImage Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-004"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-S + DRY - 解析逻辑封装，复用算法"
//    Quality_Check: "错误处理完善，算法优化，类型安全"
//  }}
//
//  Migrated from parsing methods in PARImage+ASCIIInput.m
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Foundation
import CoreGraphics

// MARK: - ASCII Parser

/// Parser for converting ASCII art representations into shapes
public struct ASCIIParser {
    
    // MARK: - Error Types
    
    public enum ParseError: Error, CustomStringConvertible {
        case emptyInput
        case inconsistentLineSizes([Int])
        case emptyLines
        
        public var description: String {
            switch self {
            case .emptyInput:
                return "ERROR: empty ASCII shape"
            case .inconsistentLineSizes(let sizes):
                return "ERROR: inconsistent line sizes '\(sizes.map(String.init).joined(separator: ","))' in ASCII shape"
            case .emptyLines:
                return "ERROR: empty lines in ASCII shape"
            }
        }
    }
    
    // MARK: - Strict Representation
    
    /// Convert a lenient ASCII representation (with irregular spacing) to strict representation
    /// - Parameter lenientRep: Array of strings with potentially irregular spacing
    /// - Returns: Array of strings with consistent spacing, or nil if invalid
    public static func strictRepresentation(from lenientRep: [String]) throws -> [String] {
        // Empty input
        guard !lenientRep.isEmpty else {
            throw ParseError.emptyInput
        }
        
        // Check consistent line lengths
        let lengths = lenientRep.map { $0.count }
        let uniqueLengths = Set(lengths)
        guard uniqueLengths.count == 1 else {
            throw ParseError.inconsistentLineSizes(Array(uniqueLengths))
        }
        
        // Check for empty lines
        guard let columnCount = uniqueLengths.first, columnCount > 0 else {
            throw ParseError.emptyLines
        }
        
        // Merge all strings for easier processing
        let concatenatedStrings = lenientRep.joined()
        let total = concatenatedStrings.count
        
        // Detect "pixels" = non-space characters
        var pixelColumns = IndexSet()
        var searchIndex = concatenatedStrings.startIndex
        
        while searchIndex < concatenatedStrings.endIndex {
            let char = concatenatedStrings[searchIndex]
            if !char.isWhitespace {
                let offset = concatenatedStrings.distance(from: concatenatedStrings.startIndex, to: searchIndex)
                pixelColumns.insert(offset % columnCount)
            }
            searchIndex = concatenatedStrings.index(after: searchIndex)
        }
        
        // Calculate gaps between pixels
        var gaps = IndexSet()
        var currentColumn = pixelColumns.first
        
        while let current = currentColumn {
            if let next = pixelColumns.integerGreaterThan(current) {
                gaps.insert(next - current)
                currentColumn = next
            } else {
                break
            }
        }
        
        // Find the greatest common divisor of all gaps
        let smallestGap = gaps.first ?? 1
        var pixelGap = 1
        
        for i in stride(from: smallestGap, through: 1, by: -1) {
            var allDivisible = true
            var gap = gaps.first
            
            while let currentGap = gap {
                if currentGap % i != 0 {
                    allDivisible = false
                    break
                }
                gap = gaps.integerGreaterThan(currentGap)
            }
            
            if allDivisible {
                pixelGap = i
                break
            }
        }
        
        // Extract strict representation
        guard let firstColumn = pixelColumns.first,
              let lastColumn = pixelColumns.last else {
            return lenientRep
        }
        
        let countCols = 1 + (lastColumn - firstColumn) / pixelGap
        let countRows = lenientRep.count
        
        // If already strict, return as-is
        if concatenatedStrings.count == countCols * countRows {
            return lenientRep
        }
        
        // Build strict string
        var strictString = ""
        for row in 0..<countRows {
            for col in 0..<countCols {
                let index = row * columnCount + firstColumn + col * pixelGap
                let stringIndex = concatenatedStrings.index(concatenatedStrings.startIndex, offsetBy: index)
                strictString.append(concatenatedStrings[stringIndex])
            }
        }
        
        // Convert to array of strings
        var strictRep: [String] = []
        for row in 0..<countRows {
            let start = strictString.index(strictString.startIndex, offsetBy: row * countCols)
            let end = strictString.index(start, offsetBy: countCols)
            strictRep.append(String(strictString[start..<end]))
        }
        
        return strictRep
    }
    
    // MARK: - Shape Extraction
    
    /// Extract shapes from a strict ASCII representation
    /// - Parameter representation: Strict ASCII representation with consistent spacing
    /// - Returns: Array of shapes defined by the ASCII art
    public static func shapes(from representation: [String]) -> [Shape] {
        let countRows = representation.count
        guard countRows > 0 else { return [] }
        
        let countCols = representation[0].count
        guard countCols > 0 else { return [] }
        
        let asciiString = representation.joined()
        let countPixels = countRows * countCols
        
        // Collect positions of marks
        var markPositions: [String: [CGPoint]] = [:]
        let markCharacters = ASCIICharacterSets.markCharacters
        
        for (index, char) in asciiString.enumerated() {
            let charString = String(char)
            if charString.rangeOfCharacter(from: markCharacters) != nil {
                let x = CGFloat(index % countCols)
                let y = CGFloat(countRows - 1 - index / countCols) // Invert Y
                let point = CGPoint(x: x, y: y)
                
                markPositions[charString, default: []].append(point)
            }
        }
        
        // Build shapes from marks
        var shapes: [Shape] = []
        var currentPoints: [CGPoint] = []
        
        for mark in ASCIICharacterSets.orderedMarks {
            guard let points = markPositions[mark] else { continue }
            let numberOfPoints = points.count
            
            if numberOfPoints == 1 {
                // Single point - continue current polygon
                let vertex = points[0]
                currentPoints.append(vertex)
            } else {
                // Close current shape if exists
                if !currentPoints.isEmpty {
                    shapes.append(.polygon(points: currentPoints))
                    currentPoints = []
                }
                
                // Create new shape based on point count
                if numberOfPoints == 2 {
                    // Line
                    shapes.append(.polygon(points: points))
                } else if numberOfPoints > 2 {
                    // Ellipse
                    shapes.append(.ellipse(points: points))
                }
            }
        }
        
        // Add final polygon if exists
        if !currentPoints.isEmpty {
            shapes.append(.polygon(points: currentPoints))
        }
        
        return shapes
    }
    
    // MARK: - Numbered Representation (for testing)
    
    /// Convert ASCII representation to numbered representation (for debugging/testing)
    /// - Parameter rep: ASCII representation
    /// - Returns: Numbered ASCII representation showing shape indices
    public static func numberedRepresentation(from rep: [String]) throws -> [String] {
        let strictRep = try strictRepresentation(from: rep)
        let shapes = self.shapes(from: strictRep)
        
        let countRows = strictRep.count
        guard let firstLine = strictRep.first else { return [] }
        let countCols = firstLine.count
        
        // Prepare output with dots
        var output: [String] = []
        for _ in 0..<countRows {
            var line = ""
            for _ in 0..<countCols {
                line += "· "
            }
            output.append(line)
        }
        
        // Fill in with marks
        let marks = ASCIICharacterSets.orderedMarks
        var currentMark = 0
        
        for shape in shapes {
            for point in shape.points {
                let x = Int(point.x)
                let y = countRows - 1 - Int(point.y)
                
                if y >= 0 && y < output.count {
                    var line = output[y]
                    let index = line.index(line.startIndex, offsetBy: x * 2)
                    let endIndex = line.index(index, offsetBy: 1)
                    
                    if currentMark < marks.count {
                        line.replaceSubrange(index..<endIndex, with: marks[currentMark])
                        output[y] = line
                    }
                }
                currentMark += 1
            }
            currentMark += 1
        }
        
        return output
    }
}
