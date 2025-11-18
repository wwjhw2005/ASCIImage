//  AppDelegate.swift
//  ASCIImage macOS Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-008"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "SOLID-S + Swift Property Wrappers"
//    Quality_Check: "现代Swift macOS应用架构，IBOutlet连接"
//  }}
//
//  Migrated from PARAppDelegate.m
//  Copyright (c) 2013 Charles Parnot. All rights reserved.

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - Outlets
    
    @IBOutlet var window: NSWindow!
    @IBOutlet weak var input: NSTextView!
    @IBOutlet weak var simplifiedInput: NSTextView!
    @IBOutlet weak var imageView: NSImageView!
    
    // MARK: - Properties
    
    var textViewFont: NSFont {
        return NSFont(name: "Menlo", size: 12.0) ?? NSFont.monospacedSystemFont(ofSize: 12.0, weight: .regular)
    }
    
    // MARK: - Application Lifecycle
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Insert code here to initialize your application
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Load default ASCII representation
        let asciiRep = getDefaultASCIIRepresentation()
        input.string = asciiRep.joined(separator: "\n")
    }
    
    // MARK: - Actions
    
    @IBAction func run(_ sender: Any?) {
        guard let inputString = input.string as String? else { return }
        
        let trimmedInput = inputString.trimmingCharacters(in: .newlines)
        let rep = trimmedInput.components(separatedBy: "\n")
        
        // Update simplified input
        if let strictRep = NSImage.strictASCIIRepresentation(fromLenientASCIIRepresentation: rep) {
            simplifiedInput.string = strictRep.joined(separator: "\n")
        } else {
            simplifiedInput.string = "ERROR"
        }
        
        // Generate and display image
        if let image = NSImage.imageWithASCIIRepresentation(
            rep,
            color: .systemBlue,
            shouldAntialias: false
        ) {
            imageView.image = image
        }
    }
    
    @IBAction func setImage(_ sender: Any?) {
        // This can be connected to menu items to load different preset images
        run(sender)
    }
    
    // MARK: - Default ASCII Art
    
    private func getDefaultASCIIRepresentation() -> [String] {
        return [
            "· · · · · 2 3 · · · · ·",
            "· · · · · 5 4 · · · C ·",
            "· · · · · 1 1 · · C · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· 1 · · · · 8 · · · 1 ·",
            "· 1 · · · · · · · · 1 ·",
            "· · · · · · · · 8 · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · · · · · · · ·",
            "· · · · · 1 1 · · · · ·"
        ]
        
        /*
        // Alternative examples:
        
        // Simple arrow
        return [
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
        
        // Chevron
        return [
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
        */
    }
}
