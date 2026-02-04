import SwiftUI
import CoreBluetooth

struct ContentView: View {
    @StateObject private var bluetoothManager = BluetoothManager()
    
    var body: some View {
        NavigationView {
            VStack {
                Button(action: {
                    if self.bluetoothManager.connectedPeripheral == nil {
                        self.bluetoothManager.startScanning()
                    } else {
                        self.bluetoothManager.disconnect()
                    }
                }) {
                    Text(self.bluetoothManager.connectedPeripheral == nil ? "スキャン" : "切断")
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                List(bluetoothManager.discoveredPeripherals, id: \.identifier) { device in
                    NavigationLink(destination: DeviceDetailView(device: device, bluetoothManager: bluetoothManager)) {
                        VStack(alignment: .leading) {
                            Text(device.name ?? "Unknown Device")
                                .font(.headline)
                            Text(device.identifier.uuidString)
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding()
            .navigationTitle("デバイス一覧")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
