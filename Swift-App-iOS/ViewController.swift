//  ViewController.swift
//  ASCIImage iOS Swift
//  
//  {{RIPER-5:
//    Action: "Added"
//    Task_ID: "task-007"
//    Timestamp: "2025-11-18T03:34:25Z"
//    Authoring_Role: "LD"
//    Principle_Applied: "KISS - 简洁的演示控制器"
//    Quality_Check: "现代Swift UIViewController模式"
//  }}
//
//  Migrated from ViewController.m
//  Copyright (c) 2015 Charles Parnot. All rights reserved.

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Demo: Create and display an ASCII image
        setupASCIIImageDemo()
    }
    
    private func setupASCIIImageDemo() {
        // Create a simple arrow image
        if let arrowImage = UIImage.arrowImage(with: .systemBlue) {
            let imageView = UIImageView(image: arrowImage)
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(imageView)
            
            NSLayoutConstraint.activate([
                imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 200),
                imageView.heightAnchor.constraint(equalToConstant: 200)
            ])
        }
        
        // You can also create custom ASCII images like this:
        /*
        let asciiRep = [
            "· · · 1 2 · · · · ·",
            "· · · A # # · · · ·",
            "· · · · # # # · · ·",
            "· · · · · # # # · ·",
            "· · · · · · 9 # 3 ·",
            "· · · · · · 8 # 4 ·",
            "· · · · · # # # · ·",
            "· · · · # # # · · ·",
            "· · · 7 # # · · · ·",
            "· · · 6 5 · · · · ·"
        ]
        
        if let customImage = UIImage.imageWithASCIIRepresentation(
            asciiRep,
            color: .systemRed,
            shouldAntialias: true
        ) {
            // Use the custom image
        }
        */
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
}
