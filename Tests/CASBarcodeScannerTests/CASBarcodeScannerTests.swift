import Testing
@testable import CASBarcodeScanner

@Test func scannerStatusNamesExist() async throws {
    #expect(BarcodeScanner.scannerStatusType.found.name == "Barcode Found.")
}
