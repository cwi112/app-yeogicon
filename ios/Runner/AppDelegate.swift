import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 앱이 켜져 있을 때도 만료 알림을 보여 주고, 누른 것을 Flutter로 전달한다
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    ImageReader.register(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

/// 이미지에서 바코드와 글자를 읽는다. 아이폰에 들어 있는 Vision만 써서 이미지가 휴대폰 밖으로 나가지 않는다.
/// 안드로이드의 ImageReader.kt와 같은 모양으로 돌려준다 (lib/features/gifticon/data/scan/image_reader.dart).
/// 자리(box)는 왼쪽 위를 0, 오른쪽 아래를 1로 본 [왼쪽, 위, 오른쪽, 아래]
enum ImageReader {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "yeogicon/image_reader", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "read",
        let args = call.arguments as? [String: Any],
        let path = args["path"] as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      let withText = args["text"] as? Bool ?? true
      DispatchQueue.global(qos: .userInitiated).async {
        let answer = read(path: path, withText: withText)
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  private static func read(path: String, withText: Bool) -> Any {
    guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
      return FlutterError(code: "open_failed", message: "이미지를 열 수 없음", details: nil)
    }
    let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation(of: image))

    let barcodes = VNDetectBarcodesRequest()
    do {
      try handler.perform([barcodes])
    } catch {
      return FlutterError(code: "read_failed", message: error.localizedDescription, details: nil)
    }

    // 글자를 못 읽어도 바코드는 돌려준다
    let texts = VNRecognizeTextRequest()
    texts.recognitionLevel = .accurate
    texts.usesLanguageCorrection = false
    // 한국어는 iOS 16부터. 그 아래에서는 숫자·영문만 읽는다
    if #available(iOS 16.0, *) {
      texts.recognitionLanguages = ["ko-KR", "en-US"]
    }
    if withText { try? handler.perform([texts]) }

    return [
      "barcodes": (barcodes.results ?? []).compactMap { found -> [String: Any]? in
        guard let value = found.payloadStringValue, !value.isEmpty else { return nil }
        return ["value": value, "format": name(of: found.symbology), "box": box(found.boundingBox)]
      },
      "lines": (texts.results ?? []).compactMap { found -> [String: Any]? in
        guard let text = found.topCandidates(1).first?.string else { return nil }
        return ["text": text, "box": box(found.boundingBox)]
      },
    ]
  }

  /// Vision은 아래에서 위로 재므로 뒤집는다
  private static func box(_ r: CGRect) -> [Double] {
    [Double(r.minX), Double(1 - r.maxY), Double(r.maxX), Double(1 - r.minY)]
  }

  private static func name(of symbology: VNBarcodeSymbology) -> String {
    switch symbology {
    case .code128: return "code128"
    case .ean13: return "ean13"
    case .ean8: return "ean8"
    case .code39, .code39Checksum, .code39FullASCII, .code39FullASCIIChecksum: return "code39"
    case .i2of5, .i2of5Checksum, .itf14: return "itf"
    case .qr: return "qr"
    case .pdf417: return "pdf417"
    case .dataMatrix: return "dataMatrix"
    default: return "unknown"
    }
  }

  private static func orientation(of image: UIImage) -> CGImagePropertyOrientation {
    switch image.imageOrientation {
    case .up: return .up
    case .down: return .down
    case .left: return .left
    case .right: return .right
    case .upMirrored: return .upMirrored
    case .downMirrored: return .downMirrored
    case .leftMirrored: return .leftMirrored
    case .rightMirrored: return .rightMirrored
    @unknown default: return .up
    }
  }
}
