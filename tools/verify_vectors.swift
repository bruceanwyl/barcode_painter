// Independent decoding smoke test for the PNG vectors from the Flutter test.
// Run with: swift tools/verify_vectors.swift <vector-directory>
import Foundation
import Vision

guard CommandLine.arguments.count == 2 else {
    fatalError("Provide the vector directory")
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1])
let expected: [String: (VNBarcodeSymbology, String)] = [
    "code128-alpha": (.code128, "AB"),
    "code128-mixed": (.code128, "A123456B"),
    "code128-numeric": (.code128, "123456"),
    "ean13": (.ean13, "4006381333931"),
    "ean8": (.ean8, "55123457"),
    // Vision decodes UPC-A as the equivalent EAN-13 with leading zero.
    "upca": (.ean13, "0036000291452"),
    "upce-system1": (.upce, "11234593"),
    "upce": (.upce, "04252614"),
]
for (name, value) in expected.sorted(by: { $0.key < $1.key }) {
    let file = directory.appendingPathComponent(name + ".png")
    let request = VNDetectBarcodesRequest()
    try VNImageRequestHandler(url: file).perform([request])
    let matching = (request.results ?? []).contains {
        $0.symbology == value.0 && $0.payloadStringValue == value.1
    }
    guard matching else {
        fatalError("No matching barcode for \(file.lastPathComponent)")
    }
    print("\(name): \(value.0.rawValue) \(value.1)")
}
print("All \(expected.count) rendered vectors decoded correctly.")
