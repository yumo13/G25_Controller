import SwiftUI
import CoreBluetooth

struct DeviceDetailView: View {
    let device: CBPeripheral
    @ObservedObject var bluetoothManager: BluetoothManager
    
    @State private var joystickPosition: CGPoint = .zero
    @State private var timer: Timer?
    @State private var xMultiplier: Double = 1.0
    @State private var yMultiplier: Double = 1.0
    
    // 送信周期（Hz）
    private let sendFrequency = 10.0

    var body: some View {
        VStack(spacing: 20) {
//            Text("Device Name: \(device.name ?? "Unknown")")
//                .font(.headline)
//
//            Text("UUID: \(device.identifier.uuidString)")
//                .font(.subheadline)
//                .foregroundColor(.gray)

            if bluetoothManager.connectedPeripheral == device {
                Text("Status: Connected")
                    .foregroundColor(.green)
                
                Spacer()
                
                JoystickView(position: $joystickPosition)
                
                Grid {
                    GridRow {
                        Text("速度制限")
                        Slider(value: $yMultiplier, in: 0...1)
                    }
                    GridRow {
                        Text(String(format: "%.2f", yMultiplier))
                            .gridCellColumns(2)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    
                    GridRow {
                        Text("角速度制限")
                        Slider(value: $xMultiplier, in: 0...1)
                    }
                    GridRow {
                        Text(String(format: "%.2f", xMultiplier))
                            .gridCellColumns(2)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .padding(.horizontal)

                Spacer()

            } else {
                Text("Status: Disconnected")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .navigationTitle(device.name ?? "Device")
        .onAppear {
            if bluetoothManager.connectedPeripheral != device {
                bluetoothManager.connect(to: device)
            }
            startSendingData()
        }
        .onDisappear {
            stopSendingData()
            if bluetoothManager.connectedPeripheral == device {
                bluetoothManager.disconnect()
            }
        }
    }

    private func startSendingData() {
        let sendInterval = 1.0 / sendFrequency
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: sendInterval, repeats: true) { _ in
            sendJoystickData()
        }
    }

    private func stopSendingData() {
        timer?.invalidate()
        timer = nil
    }

    private func sendJoystickData() {
        // Y-axis for the first float, X-axis for the second float
        let val1 = Float(joystickPosition.y * -1) * Float(yMultiplier) // Invert Y-axis and apply multiplier
        let val2 = Float(joystickPosition.x) * Float(xMultiplier)

        var data = Data()
        var le_val1 = val1.bitPattern.littleEndian
        withUnsafeBytes(of: &le_val1) { data.append(contentsOf: $0) }
        
        var le_val2 = val2.bitPattern.littleEndian
        withUnsafeBytes(of: &le_val2) { data.append(contentsOf: $0) }

        // Find a writable characteristic
        if let writableCharacteristic = bluetoothManager.discoveredCharacteristics.first(where: { $0.properties.contains(.writeWithoutResponse) || $0.properties.contains(.write) }) {
            let writeType: CBCharacteristicWriteType = writableCharacteristic.properties.contains(.writeWithoutResponse) ? .withoutResponse : .withResponse
            bluetoothManager.writeValue(value: data, for: writableCharacteristic, type: writeType)
            // Note: Printing to console at 100Hz can impact performance. Use for debugging only.
            // print("Sent \(data.count) bytes: \(data.map { String(format: "%02x", $0) }.joined())")
        } else {
            // This will also print at 100Hz if no characteristic is found.
            // print("No writable characteristic found")
        }
    }
}
