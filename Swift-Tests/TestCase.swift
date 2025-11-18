//  TestCase.swift
//  ASCIImage Swift Tests
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-009"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "DRY - 测试工具类复用"
//    Quality_Check: "跨平台测试工具，文件管理"
//  }}
//
//  Migrated from PARTestCase.m
//  Copyright (c) 2012 Findings Software. All rights reserved.

import XCTest
import Foundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

class TestCase: XCTestCase {
    
    // MARK: - Fixtures
    
    func bundleURL(fromFixture name: String, ofType extension: String) -> URL? {
        let bundle = Bundle(for: type(of: self))
        return bundle.url(forResource: name, withExtension: `extension`, subdirectory: "Fixtures")
    }
    
    func string(fromFixture name: String, ofType extension: String) -> String? {
        guard let url = bundleURL(fromFixture: name, ofType: `extension`) else {
            XCTFail("Could not find resource '\(name).\(`extension`)'")
            return nil
        }
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            return content
        } catch {
            XCTFail("Could not load string from resource '\(name).\(`extension`)' because of error: \(error)")
            return nil
        }
    }
    
    func plist(fromFixture name: String, ofType extension: String) -> Any? {
        guard let url = bundleURL(fromFixture: name, ofType: `extension`) else {
            XCTFail("Could not find resource '\(name).\(`extension`)'")
            return nil
        }
        
        do {
            let data = try Data(contentsOf: url)
            let plist = try PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
            )
            return plist
        } catch {
            XCTFail("Could not deserialize plist from resource '\(name).\(`extension`)' because of error: \(error)")
            return nil
        }
    }
    
    // MARK: - File Operations
    
    func openFile(_ path: String) {
        #if os(macOS)
        NSWorkspace.shared.openFile(path)
        #else
        print("Open file: \(path)")
        #endif
    }
    
    func createAndShowFile(
        withData data: Data,
        name: String,
        extension ext: String
    ) {
        let tmpPath = NSTemporaryDirectory()
            .appending("/\(name)")
            .appending(".\(ext)")
        
        do {
            try data.write(to: URL(fileURLWithPath: tmpPath), options: .atomic)
            openFile(tmpPath)
        } catch {
            XCTFail("Could not save data to path \(tmpPath) because of error: \(error)")
        }
    }
    
    func createAndShowFile(
        withString string: String,
        name: String,
        extension ext: String
    ) {
        guard let data = string.data(using: .utf8) else {
            XCTFail("Could not convert string to data")
            return
        }
        createAndShowFile(withData: data, name: name, extension: ext)
    }
    
    func createAndShowFile(
        withPlist plist: Any,
        name: String,
        extension ext: String
    ) {
        do {
            let data = try PropertyListSerialization.data(
                fromPropertyList: plist,
                format: .xml,
                options: 0
            )
            createAndShowFile(withData: data, name: name, extension: ext)
        } catch {
            XCTFail("Error writing plist to data: \(error)")
        }
    }
    
    // MARK: - Utilities
    
    func urlWithUniqueTmpDirectory() -> URL {
        let bundleID = Bundle.main.bundleIdentifier ?? "com.test"
        let uniqueDir = "\(Date())_\(UUID().uuidString)"
        let path = NSHomeDirectory()
            .appending("/Xcode-Tests/\(bundleID)/\(uniqueDir)")
        
        let url = URL(fileURLWithPath: path)
        
        do {
            try FileManager.default.createDirectory(
                at: url,
                withIntermediateDirectories: true,
                attributes: nil
            )
            return url
        } catch {
            XCTFail("Could not create temporary directory at path: \(path), error: \(error)")
            return url
        }
    }
}

// MARK: - Image Comparison Extensions

#if canImport(UIKit)
extension UIImage {
    func isPixelEqual(to image: UIImage) -> Bool {
        guard let data1 = cgImage?.dataProvider?.data,
              let data2 = image.cgImage?.dataProvider?.data else {
            return false
        }
        return data1 == data2
    }
    
    func pixelDifference(with image: UIImage) -> CGFloat {
        guard let data1 = cgImage?.dataProvider?.data as Data?,
              let data2 = image.cgImage?.dataProvider?.data as Data? else {
            return 1.0
        }
        
        guard data1.count == data2.count else {
            return 1.0
        }
        
        let bytes1 = [UInt8](data1)
        let bytes2 = [UInt8](data2)
        
        var diff: Int = 0
        for i in 0..<bytes1.count {
            diff += abs(Int(bytes1[i]) - Int(bytes2[i]))
        }
        
        let avgDiff = CGFloat(diff) / CGFloat(bytes1.count)
        return avgDiff / 255.0
    }
}
#elseif canImport(AppKit)
extension NSImage {
    var cgImage: CGImage? {
        return cgImage(forProposedRect: nil, context: nil, hints: nil)
    }
    
    func isPixelEqual(to image: NSImage) -> Bool {
        guard let data1 = cgImage?.dataProvider?.data,
              let data2 = image.cgImage?.dataProvider?.data else {
            return false
        }
        return data1 == data2
    }
    
    func pixelDifference(with image: NSImage) -> CGFloat {
        guard let data1 = cgImage?.dataProvider?.data as Data?,
              let data2 = image.cgImage?.dataProvider?.data as Data? else {
            return 1.0
        }
        
        guard data1.count == data2.count else {
            return 1.0
        }
        
        let bytes1 = [UInt8](data1)
        let bytes2 = [UInt8](data2)
        
        var diff: Int = 0
        for i in 0..<bytes1.count {
            diff += abs(Int(bytes1[i]) - Int(bytes2[i]))
        }
        
        let avgDiff = CGFloat(diff) / CGFloat(bytes1.count)
        return avgDiff / 255.0
    }
}
#endif
