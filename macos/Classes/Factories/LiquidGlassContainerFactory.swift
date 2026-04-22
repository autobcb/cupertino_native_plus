import FlutterMacOS
import AppKit

public class LiquidGlassContainerFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  public init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  public func createArgsCodec() -> (FlutterMessageCodec & NSObjectProtocol)? {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  public func create(withViewIdentifier viewId: Int64, arguments args: Any?) -> NSView {
    if #available(macOS 26.0, *) {
      return LiquidGlassContainerNSView(viewId: viewId, args: args, messenger: messenger)
    } else {
      // Fallback for macOS < 26: return a simple container view
      return FallbackLiquidGlassContainerNSView(viewId: viewId, args: args, messenger: messenger)
    }
  }
}

