import CarPlay
import Flutter

class CarPlayManager: NSObject {
    private let interfaceController: CPInterfaceController
    private weak var methodChannel: FlutterMethodChannel?
    
    private var isOn: Bool = false
    private var targetTemperature: Double = 20.0
    private var currentTemperature: Double = 18.0
    
    private var informationTemplate: CPInformationTemplate?
    
    init(interfaceController: CPInterfaceController, methodChannel: FlutterMethodChannel?) {
        self.interfaceController = interfaceController
        self.methodChannel = methodChannel
        super.init()
        setupCarPlayInterface()
    }
    
    private func setupCarPlayInterface() {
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
    
    func updateStatus(isOn: Bool, targetTemp: Double, currentTemp: Double) {
        self.isOn = isOn
        self.targetTemperature = targetTemp
        self.currentTemperature = currentTemp
        
        let item1 = CPInformationItem(title: "Status", detail: isOn ? "ON" : "OFF")
        let item2 = CPInformationItem(title: "Current Temperature", detail: String(format: "%.1f°C", currentTemp))
        let item3 = CPInformationItem(title: "Target Temperature", detail: String(format: "%.1f°C", targetTemp))
        
        informationTemplate = CPInformationTemplate(title: "Heater Control", layout: .leading, items: [item1, item2, item3], actions: createActions())
        
        if let template = informationTemplate {
            interfaceController.setRootTemplate(template, animated: true, completion: nil)
        }
    }
}
