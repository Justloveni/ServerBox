//
//  LiquidGlassTabBar.swift
//  Runner
//
//  Native iOS 26+ UITabBar platform view delivering authentic Apple Liquid Glass
//  refraction, dynamic light/dark adaptation, and interactive lens scrubbing.
//

import Flutter
import UIKit

final class LiquidGlassTabBarFactory: NSObject, FlutterPlatformViewFactory {
    static let viewType = "tech.lolli.toolbox/liquid_glass_tab_bar_view"
    static let capabilityChannelName = "tech.lolli.toolbox/liquid_glass_tab_bar"

    private let messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    static func register(with registrar: FlutterPluginRegistrar) {
        let messenger = registrar.messenger()
        let factory = LiquidGlassTabBarFactory(messenger: messenger)
        registrar.register(factory, withId: viewType)

        let channel = FlutterMethodChannel(
            name: capabilityChannelName,
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { call, result in
            switch call.method {
            case "isSupported":
                if #available(iOS 26.0, *) {
                    result(true)
                } else {
                    result(false)
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        FlutterStandardMessageCodec.sharedInstance()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        LiquidGlassTabBarPlatformView(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger
        )
    }
}

private final class LiquidGlassTabBarPlatformView: NSObject, FlutterPlatformView, UITabBarDelegate {
    private let hostView: LiquidGlassTabBarHostView
    private let tabBar: UITabBar
    private let channel: FlutterMethodChannel
    private var isUpdatingProgrammatically = false
    private var lastItemsSignature = ""
    private var isVisible = true

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger
    ) {
        let bar = UITabBar(frame: .zero)
        // Leave `standardAppearance` / `backgroundImage` untouched so iOS 26+
        // renders the system's genuine floating Liquid Glass platter automatically.
        bar.isTranslucent = true
        bar.clipsToBounds = false
        bar.insetsLayoutMarginsFromSafeArea = false

        self.tabBar = bar
        self.hostView = LiquidGlassTabBarHostView(frame: frame, tabBar: bar)
        self.channel = FlutterMethodChannel(
            name: "tech.lolli.toolbox/liquid_glass_tab_bar_\(viewId)",
            binaryMessenger: messenger
        )
        super.init()

        bar.delegate = self

        let longPress = UILongPressGestureRecognizer(
            target: self,
            action: #selector(handleLongPress(_:))
        )
        longPress.minimumPressDuration = 0.55
        longPress.cancelsTouchesInView = false
        bar.addGestureRecognizer(longPress)

        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else {
                result(nil)
                return
            }
            switch call.method {
            case "update":
                self.applyConfig(call.arguments as? [String: Any], animated: true)
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        applyConfig(args as? [String: Any], animated: false)
    }

    func view() -> UIView {
        hostView
    }

    private func applyConfig(_ dict: [String: Any]?, animated: Bool) {
        guard let dict = dict else { return }

        if let isDark = dict["isDark"] as? Bool {
            let style: UIUserInterfaceStyle = isDark ? .dark : .light
            hostView.overrideUserInterfaceStyle = style
            tabBar.overrideUserInterfaceStyle = style
        }

        if let accentArgb = dict["accentArgb"] as? Int {
            tabBar.tintColor = colorFromArgb(accentArgb)
        }

        if let rawItems = dict["items"] as? [[String: Any]] {
            let signature = rawItems.map { item in
                let title = item["title"] as? String ?? ""
                let symbol = item["symbol"] as? String ?? ""
                let selectedSymbol = item["selectedSymbol"] as? String ?? ""
                return "\(title)|\(symbol)|\(selectedSymbol)"
            }.joined(separator: "\n")

            if signature != lastItemsSignature {
                lastItemsSignature = signature
                let symConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
                let built: [UITabBarItem] = rawItems.enumerated().map { idx, entry in
                    let title = entry["title"] as? String ?? ""
                    let symbol = entry["symbol"] as? String ?? "circle"
                    let selectedSymbol = entry["selectedSymbol"] as? String ?? symbol
                    let image = UIImage(systemName: symbol, withConfiguration: symConfig)
                    let selectedImage = UIImage(systemName: selectedSymbol, withConfiguration: symConfig) ?? image
                    let item = UITabBarItem(title: title, image: image, selectedImage: selectedImage)
                    item.tag = idx
                    return item
                }
                isUpdatingProgrammatically = true
                tabBar.setItems(built, animated: false)
                isUpdatingProgrammatically = false
                hostView.setNeedsLayout()
            }
        }

        if let selectedIndex = dict["selectedIndex"] as? Int {
            let items = tabBar.items ?? []
            let target = (selectedIndex >= 0 && selectedIndex < items.count) ? items[selectedIndex] : nil
            if tabBar.selectedItem !== target {
                isUpdatingProgrammatically = true
                tabBar.selectedItem = target
                isUpdatingProgrammatically = false
            }
        }

        if let visible = dict["visible"] as? Bool {
            setVisible(visible, animated: animated)
        }
    }

    private func setVisible(_ visible: Bool, animated: Bool) {
        if visible == isVisible && animated { return }
        isVisible = visible
        hostView.isUserInteractionEnabled = visible
        let targetTransform = visible ? CGAffineTransform.identity : CGAffineTransform(translationX: 0, y: 76)
        let targetAlpha: CGFloat = visible ? 1.0 : 0.0

        if visible {
            tabBar.isHidden = false
        }

        guard animated else {
            tabBar.alpha = targetAlpha
            tabBar.transform = targetTransform
            tabBar.isHidden = !visible
            return
        }

        if visible {
            UIView.animate(
                withDuration: 0.30,
                delay: 0,
                usingSpringWithDamping: 0.88,
                initialSpringVelocity: 0.2,
                options: [.beginFromCurrentState, .allowUserInteraction]
            ) {
                self.tabBar.alpha = targetAlpha
                self.tabBar.transform = targetTransform
            }
        } else {
            UIView.animate(
                withDuration: 0.22,
                delay: 0,
                options: [.beginFromCurrentState, .curveEaseIn]
            ) {
                self.tabBar.alpha = targetAlpha
                self.tabBar.transform = targetTransform
            } completion: { _ in
                if !self.isVisible {
                    self.tabBar.isHidden = true
                }
            }
        }
    }

    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        guard !isUpdatingProgrammatically else { return }
        channel.invokeMethod("onSelect", arguments: item.tag)
    }

    @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
        guard recognizer.state == .began else { return }
        let count = tabBar.items?.count ?? 0
        guard count > 0, tabBar.bounds.width > 0 else { return }
        let point = recognizer.location(in: tabBar)
        let ratio = max(0, min(0.999, point.x / tabBar.bounds.width))
        let index = Int(ratio * CGFloat(count))
        channel.invokeMethod("onLongPress", arguments: index)
    }
}

private final class LiquidGlassTabBarHostView: UIView {
    private let tabBar: UITabBar

    init(frame: CGRect, tabBar: UITabBar) {
        self.tabBar = tabBar
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        clipsToBounds = false
        addSubview(tabBar)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        // Force an extra layout pass once attached to the window so iOS 26
        // always renders tab labels and the Liquid Glass platter on frame 0.
        setNeedsLayout()
        layoutIfNeeded()
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.window != nil else { return }
            self.setNeedsLayout()
            self.layoutIfNeeded()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let width = bounds.width
        let height = bounds.height
        guard width > 0, height > 0 else { return }
        let fit = tabBar.sizeThatFits(CGSize(width: width, height: height))
        let targetHeight = min(max(fit.height, 49), height)
        // Use bounds + center so animated hide/show transforms remain intact.
        tabBar.bounds = CGRect(x: 0, y: 0, width: width, height: targetHeight)
        tabBar.center = CGPoint(x: width * 0.5, y: height - targetHeight * 0.5)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard isUserInteractionEnabled, !tabBar.isHidden, tabBar.alpha >= 0.05 else {
            return nil
        }
        guard tabBar.frame.insetBy(dx: 0, dy: -4).contains(point) else {
            return nil
        }
        return super.hitTest(point, with: event)
    }
}

private func colorFromArgb(_ argb: Int) -> UIColor {
    let v = UInt32(truncatingIfNeeded: argb)
    return UIColor(
        red: CGFloat((v >> 16) & 0xFF) / 255.0,
        green: CGFloat((v >> 8) & 0xFF) / 255.0,
        blue: CGFloat(v & 0xFF) / 255.0,
        alpha: CGFloat((v >> 24) & 0xFF) / 255.0
    )
}
