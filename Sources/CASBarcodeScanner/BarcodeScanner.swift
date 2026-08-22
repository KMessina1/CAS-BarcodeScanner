/*-------------------------------------------------------------------------------------------------------------------------
     File: BarcodeScanner.swift
   Author: Kevin Messina
  Created: 8/13/24
 Modified: 08/22/2026 07:25 PM EDT
  Version: 1
   Source: CODEX: (GPT-5) 🤖AI Code a portion or all of this code.

©2026 Creative App Solutions, LLC. - All Rights Reserved.
--------------------------------------------------------------------------------------------------------------------------
NOTES:
-------------------------------------------------------------------------------------------------------------------------*/

import CASExternalFoundations
import SwiftUI
import AVFoundation
import CodeScanner

public struct BarcodeScanner {
    public init() {}
    public enum scannerAlertType: Int { case none,scanNotFound,scanUnsupportedFormat,scanError }
    
    public enum scannerStatusType: Int, CaseIterable, Identifiable {
        case none
        case cancelled
        case found
        case notFound
        case error
        case unsupportedFormat
        
        public var id: Int { self.rawValue }
        
        public var name: String {
            switch self {
                case .none: return "None"
                case .cancelled: return "Cancelled"
                case .error: return "Scan error."
                case .found: return "Barcode Found."
                case .notFound: return "Barcode Not found."
                case .unsupportedFormat: return "Unsupported Barcode Format."
            }
        }
    }

    public enum statusType: Int, CaseIterable, Identifiable {
        case none
        case cancelled
        case found_Inventory
        case notFound_Inventory
        case found_Catalog
        case notFound_Catalog
        case unsupportedFormat

        public var id: Int { self.rawValue }
        
        public var name: String {
            switch self {
                case .none: return "None"
                case .cancelled: return "Cancelled"
                case .found_Inventory: return "Found in Inventory."
                case .notFound_Inventory: return "Not found in Inventory."
                case .found_Catalog: return "Found in Catalog."
                case .notFound_Catalog: return "Not found in Catalog."
                case .unsupportedFormat: return "Barcode is not UPC/EAN."
            }
        }
    }

    public func torch(on: Bool, brightness: Float = 1.0) {
        if let currentDevice = AVCaptureDevice.default(for: AVMediaType.video), currentDevice.hasTorch {
            do {
                try currentDevice.lockForConfiguration()
                //            let torchOn = !currentDevice.isTorchActive
                try currentDevice.setTorchModeOn(level: brightness)
                currentDevice.torchMode = on ? .on : .off
                currentDevice.unlockForConfiguration()
            } catch {
                print("Torch on/off error.")
            }
        }
    }
    
    /// If using the CODESCANNER Swift Package, this is a reusable view to be included in a sheet view.
    public struct scanView: View {
        enum ActiveAlert { case none, scanError, scanUnsupportedFormat }
        @Binding var show: Bool
        @Binding var scannerAlert: scannerAlertType
        @Binding var showScannerAlert: Bool
        @Binding var scannedCode: String
        @Binding var scannedResult: scannerStatusType
        //Optional Vars
        @State var testData: String = ""

        //Working Vars
        @State var isFlashlightOn: Bool = false
        @State var barcodeScanned: String = ""

        public init(
            show: Binding<Bool>,
            scannerAlert: Binding<BarcodeScanner.scannerAlertType>,
            showScannerAlert: Binding<Bool>,
            scannedCode: Binding<String>,
            scannedResult: Binding<BarcodeScanner.scannerStatusType>,
            testData: String = ""
        ) {
            self._show = show
            self._scannerAlert = scannerAlert
            self._showScannerAlert = showScannerAlert
            self._scannedCode = scannedCode
            self._scannedResult = scannedResult
            self._testData = State(initialValue: testData)
        }

        func scanError() {
            scannedCode = ""
            show = false
        }
        
        func scanSuccess() {
            scannedResult = .found
            scannerAlert = .none
            showScannerAlert = false
            show = false
        }

        public var body: some View {
            ZStack {
                CodeScannerView(
                    codeTypes:[.upce,.ean13], //UPC-e (UPCE), UPC-a (EAN-13)
                    scanMode:.once,
                    showViewfinder:true,
                    simulatedData: testData,
                    shouldVibrateOnSuccess:true,
                    isTorchOn: isFlashlightOn
                ) { response in
                    /* Was a scan of a barcode completed? */
                    switch response {
                        case .success(let result):
                            SimPrint.Info("Scanner Found barcode: \(result.string)", action: .info, log: LFFL())
                            barcodeScanned = result.string
                            let count = barcodeScanned.count
                            
                            /* Edit scanned code to proper format  */
                            switch count {
                                case 12:
                                    scannedCode = barcodeScanned
                                    scanSuccess()
                                case 13:
                                    scannedCode = String(barcodeScanned.dropFirst())
                                    SimPrint.Info("Modified barcode dropped prefix: \(scannedCode)", action: .info, log: LFFL())
                                    scanSuccess()
                                default:
                                    SimPrint.Info("Scanner barcode error", action: .error, errorMsg: "Unsupported barcode length: \(count)", log: LFFL())
                                    scannerAlert = .scanUnsupportedFormat
                                    scannedResult = .unsupportedFormat
                                    scanError()
                            }
                        case .failure(let error):
                            scannerAlert = .scanError
                            scannedResult = .error
                            SimPrint.Info("Scanner barcode error ", action: .error, errorMsg: error.localizedDescription, log: LFFL())
                            scanError()
                    }
                }//End Response

                /* Display overlay for scanner window */
                VStack(alignment: .leading) {
                    HStack{
                        Button(action: {
                            scannedResult = .cancelled
                            show = false
                        }, label: {
                            Image(systemName: "xmark")
                                .resizable()
                                .scaledToFit()
                                .frame(width:25,height:25)
                                .foregroundStyle(.white)
                        })
                        .padding(.all,10)
                        .glassEffect(
                            .regular
                            .tint(.white.opacity(0.2))
                        )
                        .padding([.top,.leading],10)
                        .cornerRadius(15)

                        Spacer()
                        
                        Button(action: {
                            isFlashlightOn.toggle()
                        }, label: {
                            Image(systemName: isFlashlightOn ?"lightbulb.max.fill" :"lightbulb.slash")
                                .resizable()
                                .scaledToFit()
                                .frame(width:20,height:20)
                                .foregroundStyle(.yellow)
                        })
                        .padding(.all,15)
                        .glassEffect(
                            .regular
                                .tint(deviceIs.Sim || deviceIs.CanvasPreview ?.gray.opacity(0.2) :.yellow.opacity(0.2))
                        )
                        .padding([.top,.trailing],10)
                        .cornerRadius(15)
                    }
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        Text("⚠️ Unsupported barcodes will not scan. ⚠️")
                            .font(.callout)
                            .bold()
                            .lineLimit(1)
                            .minimumScaleFactor(0.66)
                            .foregroundStyle(.white)
                            .padding(.horizontal,12)
                            .padding(.vertical,2)
                            .background(
                                Capsule().fill(.red.opacity(0.2))
                            )
                            .padding(.horizontal, 10)
                        
                        Spacer()
                    }
                    .padding(.horizontal,20)
                    .padding(.bottom,5)
                }
            }
            .presentationCornerRadius(20)
            .presentationDetents([.height(300)])
            .presentationDragIndicator(.hidden)
            .interactiveDismissDisabled()
        }
    }
}
