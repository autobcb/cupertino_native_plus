import FlutterMacOS
import AppKit
import SwiftUI

@available(macOS 26.0, *)
class LiquidGlassContainerNSView: NSView {
  private var hostingController: NSHostingController<LiquidGlassContainerSwiftUI>
  private let channel: FlutterMethodChannel
  
  init(viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(name: "\(ChannelConstants.viewIdCupertinoNativeLiquidGlassContainer)_\(viewId)", binaryMessenger: messenger)

    let config = LiquidGlassContainerConfig.parse(from: args)
    let tint = config.tintARGB.map { ImageUtils.colorFromARGB($0) }

    let glassView = LiquidGlassContainerSwiftUI(
      effect: config.effect,
      shape: config.shape,
      cornerRadius: config.cornerRadius,
      tint: tint,
      interactive: config.interactive
    )
    
    self.hostingController = NSHostingController(rootView: glassView)
    self.hostingController.view.wantsLayer = true
    self.hostingController.view.layer?.backgroundColor = NSColor.clear.cgColor
    self.hostingController.view.appearance = NSAppearance(named: config.isDark ? .darkAqua : .aqua)

    super.init(frame: .zero)
    
    self.wantsLayer = true
    self.layer?.backgroundColor = NSColor.clear.cgColor
    self.layer?.masksToBounds = false
    
    // Add hosting controller as child
    addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.topAnchor.constraint(equalTo: topAnchor),
      hostingController.view.leadingAnchor.constraint(equalTo: leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: trailingAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
    
    // Set up method channel handler
    channel.setMethodCallHandler { [weak self] (call, result) in
      if call.method == ChannelConstants.methodUpdateConfig {
        self?.updateConfig(args: call.arguments)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  private func updateConfig(args: Any?) {
    let config = LiquidGlassContainerConfig.parse(from: args)
    let tint = config.tintARGB.map { ImageUtils.colorFromARGB($0) }
    let newGlassView = LiquidGlassContainerSwiftUI(
      effect: config.effect,
      shape: config.shape,
      cornerRadius: config.cornerRadius,
      tint: tint,
      interactive: config.interactive
    )
    hostingController.rootView = newGlassView
    hostingController.view.appearance = NSAppearance(named: config.isDark ? .darkAqua : .aqua)
  }
}

@available(macOS 26.0, *)
struct LiquidGlassContainerSwiftUI: View {
  let effect: String
  let shape: String
  let cornerRadius: CGFloat?
  let tint: NSColor?
  let interactive: Bool
  
  var body: some View {
    GeometryReader { geometry in
      shapeForConfig()
        .fill(Color.clear)
        .contentShape(shapeForConfig())
        .allowsHitTesting(interactive)  // Only intercept touches when interactive glass is enabled
        .glassEffect(glassEffectForConfig(), in: shapeForConfig())
        .frame(width: geometry.size.width, height: geometry.size.height)
    }
  }
  
  private func glassEffectForConfig() -> Glass {
    // Always use .regular for now - prominent glass API may be available in future
    var glass = Glass.regular
    
    if let tintColor = tint {
      glass = glass.tint(Color(tintColor))
    }
    
    if interactive {
      glass = glass.interactive()
    }
    
    return glass
  }
  
  private func shapeForConfig() -> some Shape {
    switch shape {
    case "rect":
      if let radius = cornerRadius {
        return AnyShape(RoundedRectangle(cornerRadius: radius))
      }
      return AnyShape(RoundedRectangle(cornerRadius: 0))
    case "circle":
      return AnyShape(Circle())
    default: // capsule
      return AnyShape(Capsule())
    }
  }
}

// Fallback for macOS < 26
class FallbackLiquidGlassContainerNSView: NSView {
  
  init(viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    super.init(frame: .zero)
    self.wantsLayer = true
    self.layer?.backgroundColor = NSColor.clear.cgColor
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
}

