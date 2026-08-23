// swift-tools-version: 6.2
/*-------------------------------------------------------------------------------------------------------------------------
     File: Package.swift
   Author: Kevin Messina
  Created: 8/22/26
 Modified: 08/23/2026 03:50 PM EDT
  Version: 2
   Source: CODEX: (GPT-5) 🤖AI Code a portion or all of this code.
 
©2026 Creative App Solutions, LLC. - All Rights Reserved.
--------------------------------------------------------------------------------------------------------------------------
NOTES:
-------------------------------------------------------------------------------------------------------------------------*/

import PackageDescription

let package = Package(
    name: "CAS-BarcodeScanner",
    platforms: [
        .iOS(.v26),
        .macCatalyst(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(
            name: "CASBarcodeScanner",
            targets: ["CASBarcodeScanner"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/KMessina1/CAS-External-Foundations.git",
            from: "1.1.5"
        ),
        .package(
            url: "https://github.com/twostraws/CodeScanner.git",
            from: "2.5.0"
        )
    ],
    targets: [
        .target(
            name: "CASBarcodeScanner",
            dependencies: [
                .product(
                    name: "CASExternalFoundations",
                    package: "CAS-External-Foundations"
                ),
                .product(
                    name: "CodeScanner",
                    package: "CodeScanner"
                )
            ]
        ),
        .testTarget(
            name: "CASBarcodeScannerTests",
            dependencies: ["CASBarcodeScanner"]
        )
    ],
    swiftLanguageModes: [.v5]
)
