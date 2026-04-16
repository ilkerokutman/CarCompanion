import Flutter
import UIKit
import CarPlay

@available(iOS 13.0, *)
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    var interfaceController: CPInterfaceController?
    var informationTemplate: CPInformationTemplate?
    
    var isOn: Bool = false
    var targetTemperature: Double = 20.0
    var currentTemperature: Double = 18.0
    
    var methodChannel: FlutterMethodChannel?
    
    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                   didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            self.methodChannel = appDelegate.getMethodChannel()
        }
        
        setupCarPlayInterface()
    }
    
    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                   didDisconnect interfaceController: CPInterfaceController) {
        self.interfaceController = nil
        self.informationTemplate = nil
    }
    
    func setupCarPlayInterface() {
        guard let interfaceController = interfaceController else { return }
        
        let item1 = CPInformationItem(title: "Status", detail: isOn ? "ON" : "OFF")
        let item2 = CPInformationItem(title: "Current Temperature", detail: String(format: "%.1f°C", currentTemperature))
        let item3 = CPInformationItem(title: "Target Temperature", detail: String(format: "%.1f°C", targetTemperature))
        
        informationTemplate = CPInformationTemplate(title: "Heater Control", layout: .leading, items: [item1, item2, item3], actions: createActions())
        
        if let template = informationTemplate {
            interfaceController.setRootTemplate(template, animated: true, completion: nil)
        }
    }
    
    func createActions() -> [CPTextButton] {
        var actions: [CPTextButton] = []
        
        let powerButton = CPTextButton(title: isOn ? "Turn Off" : "Turn On", textStyle: .normal) { [weak self] _ in
            self?.methodChannel?.invokeMethod("togglePower", arguments: nil)
        }
        actions.append(powerButton)
        
        if isOn {
            let decreaseButton = CPTextButton(title: "Temp -", textStyle: .normal) { [weak self] _ in
                self?.methodChannel?.invokeMethod("adjustTemp", arguments: ["delta": -0.5])
            }
            actions.append(decreaseButton)
            
            let increaseButton = CPTextButton(title: "Temp +", textStyle: .normal) { [weak self] _ in
                self?.methodChannel?.invokeMethod("adjustTemp", arguments: ["delta": 0.5])
            }
            actions.append(increaseButton)
        }
        
        return actions
    }
    
    func updateStatus(isOn: Bool, targetTemp: Double, currentTemp: Double) {
        self.isOn = isOn
        self.targetTemperature = targetTemp
        self.currentTemperature = currentTemp
        
        guard let interfaceController = interfaceController else { return }
        
        let item1 = CPInformationItem(title: "Status", detail: isOn ? "ON" : "OFF")
        let item2 = CPInformationItem(title: "Current Temperature", detail: String(format: "%.1f°C", currentTemp))
        let item3 = CPInformationItem(title: "Target Temperature", detail: String(format: "%.1f°C", targetTemp))
        
        informationTemplate = CPInformationTemplate(title: "Heater Control", layout: .leading, items: [item1, item2, item3], actions: createActions())
        
        if let template = informationTemplate {
            interfaceController.setRootTemplate(template, animated: true, completion: nil)
        }
    }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    static var carPlaySceneDelegate: CarPlaySceneDelegate?
  private var methodChannel: FlutterMethodChannel?
  private var interfaceController: CPInterfaceController?
  private var informationTemplate: CPInformationTemplate?
  
  private var isOn: Bool = false
  private var targetTemperature: Double = 20.0
  private var currentTemperature: Double = 18.0
  
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    setupMethodChannel(with: engineBridge.pluginRegistry)
  }
  
  private func setupMethodChannel(with registry: FlutterPluginRegistry) {
    guard let messenger = registry as? FlutterBinaryMessenger else { return }
    
    methodChannel = FlutterMethodChannel(
      name: "heethings.companion/car",
      binaryMessenger: messenger
    )
    
    methodChannel?.setMethodCallHandler { [weak self] (call, result) in
      switch call.method {
      case "syncStatus":
        if let args = call.arguments as? [String: Any],
           let isOn = args["isOn"] as? Bool,
           let targetTemp = args["targetTemperature"] as? Double,
           let currentTemp = args["currentTemperature"] as? Double {
          
          print("CarBridge: Status synced - On: \(isOn), Target: \(targetTemp)°C, Current: \(currentTemp)°C")
          self?.updateCarPlayStatus(isOn: isOn, targetTemp: targetTemp, currentTemp: currentTemp)
          
          if #available(iOS 13.0, *) {
            AppDelegate.carPlaySceneDelegate?.updateStatus(isOn: isOn, targetTemp: targetTemp, currentTemp: currentTemp)
          }
          
          result(nil)
        } else {
          result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
  
  func getMethodChannel() -> FlutterMethodChannel? {
    return methodChannel
  }
  
  @objc override
  func application(_ application: UIApplication,
                   configurationForConnecting connectingSceneSession: UISceneSession,
                   options: UIScene.ConnectionOptions) -> UISceneConfiguration {
    if connectingSceneSession.role == .carTemplateApplication {
      let scene = UISceneConfiguration(name: "CarPlay", sessionRole: connectingSceneSession.role)
      scene.delegateClass = CarPlaySceneDelegate.self
      
      if #available(iOS 13.0, *) {
        AppDelegate.carPlaySceneDelegate = CarPlaySceneDelegate()
      }
      
      return scene
    }
    
    let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    return config
  }
  
  func application(_ application: UIApplication, 
                   didConnectCarInterfaceController interfaceController: CPInterfaceController, 
                   to window: CPWindow) {
    self.interfaceController = interfaceController
    setupCarPlayInterface()
  }
  
  func application(_ application: UIApplication, 
                   didDisconnectCarInterfaceController interfaceController: CPInterfaceController, 
                   from window: CPWindow) {
    self.interfaceController = nil
    self.informationTemplate = nil
  }
  
  private func setupCarPlayInterface() {
    guard let interfaceController = interfaceController else { return }
    
    let item1 = CPInformationItem(title: "Status", detail: isOn ? "ON" : "OFF")
    let item2 = CPInformationItem(title: "Current Temperature", detail: String(format: "%.1f°C", currentTemperature))
    let item3 = CPInformationItem(title: "Target Temperature", detail: String(format: "%.1f°C", targetTemperature))
    
    informationTemplate = CPInformationTemplate(title: "Heater Control", layout: .leading, items: [item1, item2, item3], actions: createActions())
    
    if let template = informationTemplate {
      interfaceController.setRootTemplate(template, animated: true, completion: nil)
    }
  }
  
  private func createActions() -> [CPTextButton] {
    var actions: [CPTextButton] = []
    
    let powerButton = CPTextButton(title: isOn ? "Turn Off" : "Turn On", textStyle: .normal) { [weak self] _ in
      self?.methodChannel?.invokeMethod("togglePower", arguments: nil)
    }
    actions.append(powerButton)
    
    if isOn {
      let decreaseButton = CPTextButton(title: "Temp -", textStyle: .normal) { [weak self] _ in
        self?.methodChannel?.invokeMethod("adjustTemp", arguments: ["delta": -0.5])
      }
      actions.append(decreaseButton)
      
      let increaseButton = CPTextButton(title: "Temp +", textStyle: .normal) { [weak self] _ in
        self?.methodChannel?.invokeMethod("adjustTemp", arguments: ["delta": 0.5])
      }
      actions.append(increaseButton)
    }
    
    return actions
  }
  
  private func updateCarPlayStatus(isOn: Bool, targetTemp: Double, currentTemp: Double) {
    self.isOn = isOn
    self.targetTemperature = targetTemp
    self.currentTemperature = currentTemp
    
    guard let interfaceController = interfaceController else { return }
    
    let item1 = CPInformationItem(title: "Status", detail: isOn ? "ON" : "OFF")
    let item2 = CPInformationItem(title: "Current Temperature", detail: String(format: "%.1f°C", currentTemp))
    let item3 = CPInformationItem(title: "Target Temperature", detail: String(format: "%.1f°C", targetTemp))
    
    informationTemplate = CPInformationTemplate(title: "Heater Control", layout: .leading, items: [item1, item2, item3], actions: createActions())
    
    if let template = informationTemplate {
      interfaceController.setRootTemplate(template, animated: true, completion: nil)
    }
  }
}
