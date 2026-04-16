import CarPlay
import Flutter

@available(iOS 13.0, *)
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var interfaceController: CPInterfaceController?
    private var informationTemplate: CPInformationTemplate?
    
    private var isOn: Bool = false
    private var targetTemperature: Double = 20.0
    private var currentTemperature: Double = 18.0
    
    private var methodChannel: FlutterMethodChannel?
    
    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                   didConnect interfaceController: CPInterfaceController) {
        self.interfaceController = interfaceController
        
        setupMethodChannel()
        setupCarPlayInterface()
    }
    
    func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene,
                                   didDisconnect interfaceController: CPInterfaceController) {
        self.interfaceController = nil
        self.informationTemplate = nil
    }
    
    private func setupMethodChannel() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        
        methodChannel = appDelegate.getMethodChannel()
        
        methodChannel?.setMethodCallHandler { [weak self] (call, result) in
            switch call.method {
            case "syncStatus":
                if let args = call.arguments as? [String: Any],
                   let isOn = args["isOn"] as? Bool,
                   let targetTemp = args["targetTemperature"] as? Double,
                   let currentTemp = args["currentTemperature"] as? Double {
                    
                    print("CarPlay: Status synced - On: \(isOn), Target: \(targetTemp)°C, Current: \(currentTemp)°C")
                    self?.updateCarPlayStatus(isOn: isOn, targetTemp: targetTemp, currentTemp: currentTemp)
                    result(nil)
                } else {
                    result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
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
