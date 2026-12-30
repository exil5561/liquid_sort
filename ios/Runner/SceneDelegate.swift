import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }

    let window = UIWindow(windowScene: windowScene)
    self.window = window
    startGame()
    window.makeKeyAndVisible()
    // Flutter also registers a controller attached later by a retry.
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  @objc private func startGame() {
    guard let window = window else { return }
    // Start before loading any Flutter views, including on ProMotion displays.
    // https://github.com/flutter/flutter/issues/190030
    let engine = FlutterEngine(name: "io.flutter")
    guard engine.run() else {
      NSLog("Flutter engine failed to start")
      window.rootViewController = recoveryScreen()
      return
    }
    GeneratedPluginRegistrant.register(with: engine)

    let controller = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    // Only storyboard-created controllers show the launch screen by themselves.
    controller.loadDefaultSplashScreenView()

    window.rootViewController = controller
  }

  // This screen must work even when Dart and Flutter plugins are unavailable.
  private func recoveryScreen() -> UIViewController {
    let controller = UIViewController()
    let view = UIView()
    controller.view = view
    view.backgroundColor = UIColor(red: 0.01, green: 0.02, blue: 0.19, alpha: 1)
    let turkish = Locale.preferredLanguages.first?.hasPrefix("tr") == true
    let message = UILabel()
    message.text = turkish ? "Oyun başlatılamadı." : "The game couldn’t start."
    message.textColor = .white
    message.textAlignment = .center
    message.font = .preferredFont(forTextStyle: .headline)
    message.adjustsFontForContentSizeCategory = true
    message.numberOfLines = 0
    let retry = UIButton(type: .system)
    retry.setTitle(turkish ? "Tekrar dene" : "Try again", for: .normal)
    retry.tintColor = .systemTeal
    retry.titleLabel?.font = .preferredFont(forTextStyle: .body)
    retry.titleLabel?.adjustsFontForContentSizeCategory = true
    retry.addTarget(self, action: #selector(startGame), for: .touchUpInside)
    let stack = UIStackView(arrangedSubviews: [message, retry])
    stack.axis = .vertical
    stack.spacing = 16
    stack.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(stack)
    let safe = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
      stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
      stack.centerYAnchor.constraint(equalTo: safe.centerYAnchor),
      retry.heightAnchor.constraint(greaterThanOrEqualToConstant: 48),
    ])
    return controller
  }
}
