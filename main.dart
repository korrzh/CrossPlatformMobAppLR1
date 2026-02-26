import 'dart:io';

class Device {
  String name;
  double power; // in Watts
  double hoursPerDay;

  Device(this.name, this.power, this.hoursPerDay);

  double dailyConsumption() {
    return (power * hoursPerDay) / 1000; // kWh
  }

  double monthlyConsumption() {
    return dailyConsumption() * 30;
  }
}

class EnergyMonitoringSystem {
  List<Device> devices = [];
  double tariff;
  double limit; // kWh

  EnergyMonitoringSystem(this.tariff, this.limit);

  void addDevice(Device device) {
    devices.add(device);
  }

  double totalMonthlyConsumption() {
    double total = 0;
    for (var device in devices) {
      total += device.monthlyConsumption();
    }
    return total;
  }

  double calculateLosses() {
    return totalMonthlyConsumption() * 0.05;
  }

  double totalWithLosses() {
    return totalMonthlyConsumption() + calculateLosses();
  }

  double totalCost() {
    return totalWithLosses() * tariff;
  }

  Device? mostPowerfulDevice() {
    if (devices.isEmpty) return null;

    Device maxDevice = devices[0];
    for (var device in devices) {
      if (device.monthlyConsumption() > maxDevice.monthlyConsumption()) {
        maxDevice = device;
      }
    }
    return maxDevice;
  }

  void showReport() {
    print("\n===== REPORT =====");

    for (var device in devices) {
      print(
        "${device.name}: ${device.monthlyConsumption().toStringAsFixed(2)} kWh/month",
      );
    }

    print(
      "\nTotal consumption: ${totalMonthlyConsumption().toStringAsFixed(2)} kWh",
    );
    print("Losses (5%): ${calculateLosses().toStringAsFixed(2)} kWh");
    print("Total with losses: ${totalWithLosses().toStringAsFixed(2)} kWh");
    print("Total cost: ${totalCost().toStringAsFixed(2)} UAH");

    var maxDevice = mostPowerfulDevice();
    if (maxDevice != null) {
      print("Most energy-consuming device: ${maxDevice.name}");
    }

    if (totalMonthlyConsumption() > limit) {
      print("Monthly limit exceeded!");
    } else {
      print("Monthly limit not exceeded.");
    }
  }
}

double readDouble(String message) {
  while (true) {
    stdout.write(message);
    try {
      return double.parse(stdin.readLineSync()!);
    } catch (_) {
      print("Please enter a valid number.");
    }
  }
}

void main() {
  print("===Energy Monitoring System ===");

  int deviceCount = readDouble("Enter number of devices: ").toInt();
  double tariff = readDouble("Enter tariff (UAH per kWh): ");
  double limit = readDouble("Enter monthly consumption limit (kWh): ");

  EnergyMonitoringSystem system = EnergyMonitoringSystem(tariff, limit);

  for (int i = 1; i <= deviceCount; i++) {
    print("\nDevice #$i");

    stdout.write("Name: ");
    String name = stdin.readLineSync()!;

    double power = readDouble("Power (W): ");
    double hours = readDouble("Hours of operation per day: ");

    Device device = Device(name, power, hours);
    system.addDevice(device);
  }

  system.showReport();
}
