# CAS-BarcodeScanner

Reusable SwiftUI barcode scanner support for UPC/EAN scanning. This package depends on the `CodeScanner` Swift package for camera scanning.

## Integration

1. Add `CAS-BarcodeScanner` as a package dependency and link the `CASBarcodeScanner` product to the app target. `CodeScanner` is declared as a package dependency and will be resolved automatically by Swift Package Manager.

2. Present `BarcodeScanner.scanView` from a sheet and bind the scanner state values owned by the app.

   ```swift
   BarcodeScanner.scanView(
       show: $barcode_showScanner,
       scannerAlert: $scannerAlert,
       showScannerAlert: $showScannerAlert,
       scannedCode: $barcode_scannedCode,
       scannedResult: $barcode_result
   )
   ```

3. The host app must include a camera permission usage string in its `Info.plist`, such as `NSCameraUsageDescription`, explaining why camera access is needed for barcode scanning. Without that privacy entry, iOS will block camera access.

The package owns the reusable scanner UI and barcode normalization behavior. The app remains responsible for deciding what to do with the scanned barcode after the sheet closes.
