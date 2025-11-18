// swift-tools-version:5.5
//  Package.swift
//  ASCIImage Swift Package
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-010"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "现代化包管理 - Swift Package Manager"
//    Quality_Check: "标准SPM配置，跨平台支持"
//  }}

import PackageDescription

let package = Package(
    name: "ASCIImage",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "ASCIImage",
            targets: ["ASCIImage"]
        )
    ],
    targets: [
        .target(
            name: "ASCIImage",
            path: "Swift-Core",
            exclude: []
        ),
        .testTarget(
            name: "ASCIImageTests",
            dependencies: ["ASCIImage"],
            path: "Swift-Tests",
            exclude: [],
            resources: [
                .copy("../Tests/Fixtures")
            ]
        )
    ],
    swiftLanguageVersions: [.v5]
)
