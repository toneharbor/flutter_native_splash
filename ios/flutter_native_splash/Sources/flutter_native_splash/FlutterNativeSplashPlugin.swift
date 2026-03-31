import Flutter
import UIKit

@available(iOS 12.0, *)
@objc public class FlutterNativeSplashPlugin: NSObject, FlutterPlugin {
    private var splashView: UIView?
    private var animationContainer: UIView?
    private var animationViews: [UIView] = []
    private var textLabel: UILabel?
    private var animationType: String = "ballGridPulse"
    private var animationColor: UIColor?
    private var backgroundColor: UIColor?
    private var isRemoved = false
    private var retryCount = 0
    private static let maxRetryCount = 50
    
    @objc public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_native_splash", binaryMessenger: registrar.messenger())
        let instance = FlutterNativeSplashPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)

        instance.showSplashScreen()
    }

    @objc public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "remove":
            removeSplash()
            result(true)
        case "getPlatformVersion":
            let version = ProcessInfo.processInfo.operatingSystemVersionString
            result(["iOS \(version)"])
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func showSplashScreen() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.showSplashScreen()
            }
            return
        }
        
        guard let window = getKeyWindow() else {
            retryCount += 1
            if retryCount < FlutterNativeSplashPlugin.maxRetryCount {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                    self.showSplashScreen()
                }
            }
            return
        }
        
        loadConfig()
        
        let launchView: UIView
        if let viewController = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController() {
            launchView = viewController.view!
            launchView.frame = window.bounds
            launchView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            
            findTextLabel(in: launchView)
        } else {
            launchView = UIView(frame: window.bounds)
            launchView.backgroundColor = backgroundColor ?? UIColor(red: 0.973, green: 0.965, blue: 0.941, alpha: 1.0)
        }
        
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.widthAnchor.constraint(equalToConstant: 120).isActive = true
        container.heightAnchor.constraint(equalToConstant: 120).isActive = true
        
        createAnimationViews(in: container)
        
        launchView.addSubview(container)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: launchView.centerXAnchor),
            container.centerYAnchor.constraint(equalTo: launchView.centerYAnchor),
        ])
        
        window.addSubview(launchView)
        self.splashView = launchView
        self.animationContainer = container
        
        startAnimation()
    }
    
    private func findTextLabel(in view: UIView) {
        for subview in view.subviews {
            if let label = subview as? UILabel {
                textLabel = label
                return
            }
            findTextLabel(in: subview)
        }
    }
    
    private func loadConfig() {
        if let type = Bundle.main.infoDictionary?["NSAnimationType"] as? String {
            animationType = type
        }
        
        if let configAnimationColor = Bundle.main.infoDictionary?["NSAnimationColor"] as? String {
            animationColor = UIColor(hex: configAnimationColor)
        } else {
            animationColor = UIColor(red: 0.29, green: 0.35, blue: 0.35, alpha: 1.0)
        }
        
        let isDarkMode = UITraitCollection.current.userInterfaceStyle == .dark
        if let configBackgroundColor = Bundle.main.infoDictionary?["NSBackgroundColor"] as? String {
            backgroundColor = UIColor(hex: configBackgroundColor)
        } else if isDarkMode, let configDarkBackgroundColor = Bundle.main.infoDictionary?["NSDarkBackgroundColor"] as? String {
            backgroundColor = UIColor(hex: configDarkBackgroundColor)
        } else {
            backgroundColor = UIColor(red: 0.973, green: 0.965, blue: 0.941, alpha: 1.0)
        }
    }
    
    private func removeSplash() {
        guard let view = splashView, !isRemoved else {
            return
        }
        
        isRemoved = true
        let viewToRemove = view
        splashView = nil
        
        DispatchQueue.main.async {
            UIView.animate(
                withDuration: 0.25,
                delay: 0,
                options: .curveEaseInOut,
                animations: {
                    viewToRemove.alpha = 0
                }
            ) { _ in
                self.cleanup()
                viewToRemove.removeFromSuperview()
            }
        }
    }
    
    private func cleanup() {
        stopAllAnimations()
        animationViews.removeAll()
        animationContainer = nil
        textLabel = nil
    }
    
    private func stopAllAnimations() {
        for view in animationViews {
            view.layer.removeAllAnimations()
        }
        textLabel?.layer.removeAllAnimations()
    }
    
    private func createAnimationViews(in container: UIView) {
        animationViews.removeAll()
        
        switch animationType {
        case "ballPulse":
            createBallPulseAnimation(in: container)
        case "ballGridPulse":
            createBallGridPulseAnimation(in: container)
        case "squareSpin":
            createSquareSpinAnimation(in: container)
        case "ballGridBeat":
            createBallGridBeatAnimation(in: container)
        case "audioEqualizer":
            createAudioEqualizerAnimation(in: container)
        default:
            createBallGridPulseAnimation(in: container)
        }
    }
    
    private func createShapeView(size: CGFloat, cornerRadius: CGFloat) -> UIView {
        let view = UIView()
        view.backgroundColor = animationColor ?? .white
        view.layer.cornerRadius = cornerRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor.constraint(equalToConstant: size).isActive = true
        view.heightAnchor.constraint(equalToConstant: size).isActive = true
        view.alpha = 0.3
        return view
    }
    
    private func createBallPulseAnimation(in container: UIView) {
        for _ in 0..<3 {
            let ball = createShapeView(size: 20, cornerRadius: 10)
            container.addSubview(ball)
            animationViews.append(ball)
        }
        
        NSLayoutConstraint.activate([
            animationViews[0].centerXAnchor.constraint(equalTo: container.centerXAnchor),
            animationViews[0].centerYAnchor.constraint(equalTo: container.centerYAnchor),
            animationViews[1].centerXAnchor.constraint(equalTo: container.centerXAnchor, constant: -24),
            animationViews[1].centerYAnchor.constraint(equalTo: container.centerYAnchor),
            animationViews[2].centerXAnchor.constraint(equalTo: container.centerXAnchor, constant: 24),
            animationViews[2].centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
    }
    
    private func createBallGridPulseAnimation(in container: UIView) {
        let positions: [(CGFloat, CGFloat)] = [
            (0, 0), (40, 0), (80, 0),
            (0, 40), (40, 40), (80, 40),
            (0, 80), (40, 80), (80, 80)
        ]
        
        for (x, y) in positions {
            let ball = createShapeView(size: 16, cornerRadius: 8)
            container.addSubview(ball)
            animationViews.append(ball)
            
            NSLayoutConstraint.activate([
                ball.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: x + 12),
                ball.topAnchor.constraint(equalTo: container.topAnchor, constant: y + 12),
            ])
        }
    }
    
    private func createSquareSpinAnimation(in container: UIView) {
        let square = createShapeView(size: 30, cornerRadius: 4)
        container.addSubview(square)
        animationViews.append(square)
        
        NSLayoutConstraint.activate([
            square.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            square.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
    }
    
    private func createBallGridBeatAnimation(in container: UIView) {
        let positions: [(CGFloat, CGFloat)] = [
            (0, 0), (40, 0), (80, 0),
            (0, 40), (40, 40), (80, 40),
            (0, 80), (40, 80), (80, 80)
        ]
        
        for (x, y) in positions {
            let ball = createShapeView(size: 16, cornerRadius: 8)
            ball.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            container.addSubview(ball)
            animationViews.append(ball)
            
            NSLayoutConstraint.activate([
                ball.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: x + 12),
                ball.topAnchor.constraint(equalTo: container.topAnchor, constant: y + 12),
            ])
        }
    }
    
    private func createAudioEqualizerAnimation(in container: UIView) {
        let barCount = 5
        let barWidth: CGFloat = 8
        let barSpacing: CGFloat = 12
        
        for i in 0..<barCount {
            let bar = UIView()
            bar.backgroundColor = animationColor ?? .white
            bar.layer.cornerRadius = 4
            bar.translatesAutoresizingMaskIntoConstraints = false
            bar.widthAnchor.constraint(equalToConstant: barWidth).isActive = true
            bar.heightAnchor.constraint(equalToConstant: 80).isActive = true
            bar.alpha = 0.3
            bar.layer.anchorPoint = CGPoint(x: 0.5, y: 1.0)
            container.addSubview(bar)
            animationViews.append(bar)
            
            NSLayoutConstraint.activate([
                bar.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: CGFloat(i) * (barWidth + barSpacing) + 12),
                bar.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: 40),
            ])
        }
    }
    
    private func startAnimation() {
        startTextLabelAnimation()
        
        switch animationType {
        case "ballPulse":
            startBallPulseAnimation()
        case "ballGridPulse":
            startBallGridPulseAnimation()
        case "squareSpin":
            startSquareSpinAnimation()
        case "ballGridBeat":
            startBallGridBeatAnimation()
        case "audioEqualizer":
            startAudioEqualizerAnimation()
        default:
            startBallGridPulseAnimation()
        }
    }
    
    private func createOpacityAnimation(from: Float, to: Float, duration: CFTimeInterval, delay: CFTimeInterval) -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = from
        animation.toValue = to
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.beginTime = CACurrentMediaTime() + delay
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        return animation
    }
    
    private func createScaleAnimation(from: Float, to: Float, duration: CFTimeInterval, delay: CFTimeInterval) -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "transform.scale")
        animation.fromValue = from
        animation.toValue = to
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.beginTime = CACurrentMediaTime() + delay
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        return animation
    }
    
    private func startTextLabelAnimation() {
        guard let label = textLabel else { return }
        
        let animation = createOpacityAnimation(from: 0.3, to: 1.0, duration: 0.8, delay: 0)
        label.layer.add(animation, forKey: "opacity")
    }
    
    private func startBallPulseAnimation() {
        for i in 0..<animationViews.count {
            let delay = Double(i) * 0.15
            let animation = createOpacityAnimation(from: 0.3, to: 1.0, duration: 0.8, delay: delay)
            animationViews[i].layer.add(animation, forKey: "opacity")
        }
    }
    
    private func startBallGridPulseAnimation() {
        for i in 0..<animationViews.count {
            let row = i / 3
            let col = i % 3
            let delay = Double(row + col) * 0.1
            
            let animation = createOpacityAnimation(from: 0.3, to: 1.0, duration: 0.6, delay: delay)
            animationViews[i].layer.add(animation, forKey: "opacity")
        }
    }
    
    private func startSquareSpinAnimation() {
        guard let view = animationViews.first else { return }
        
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.fromValue = 0
        animation.toValue = CGFloat.pi * 2
        animation.duration = 1.2
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        view.layer.add(animation, forKey: "rotation")
    }
    
    private func startBallGridBeatAnimation() {
        for i in 0..<animationViews.count {
            let row = i / 3
            let col = i % 3
            let delay = Double(row + col) * 0.1
            
            let opacityAnimation = createOpacityAnimation(from: 0.3, to: 1.0, duration: 0.6, delay: delay)
            let scaleAnimation = createScaleAnimation(from: 0.5, to: 1.0, duration: 0.6, delay: delay)
            
            animationViews[i].layer.add(opacityAnimation, forKey: "opacity")
            animationViews[i].layer.add(scaleAnimation, forKey: "scale")
        }
    }
    
    private func startAudioEqualizerAnimation() {
        let durations: [CFTimeInterval] = [0.4, 0.5, 0.6, 0.5, 0.4]
        
        for i in 0..<animationViews.count {
            let duration = durations[i % durations.count]
            
            let animation = CABasicAnimation(keyPath: "transform.scale.y")
            animation.fromValue = 0.3
            animation.toValue = 1.0
            animation.duration = duration
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            animationViews[i].layer.add(animation, forKey: "scaleY")
        }
    }
    
    private func getKeyWindow() -> UIWindow? {
        if #available(iOS 15.0, *) {
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    for window in windowScene.windows where window.isKeyWindow {
                        return window
                    }
                }
            }
        } else if #available(iOS 13.0, *) {
            for scene in UIApplication.shared.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    for window in windowScene.windows where window.isKeyWindow {
                        return window
                    }
                }
            }
        } else {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        }
        return nil
    }
}

extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}
