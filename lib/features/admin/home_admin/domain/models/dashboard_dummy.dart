import 'admin_dashboard_response_model.dart'; // Ganti dengan path model Anda

class DashboardDummyData {
  static AdminDashboardResponse getDummyData() {
    return const AdminDashboardResponse(
      summaryCards: {
        "Total User": 5.0,
        "CO2": 0.00,
        "CH4": 0.00,
        "N2O": 0.00,
        "Rata-rata Jarak (Km)": 1.60,
        "Jumlah Total Perjalanan": 12.0,
        "Rata-rata Eco Score (%)": 12.70,
      },
      totalEmissionsKg: {
        "CO2": TotalEmissionsKg(total: 45, diesel: 28, bensin: 17),
        "CH4": TotalEmissionsKg(total: 7, diesel: 4, bensin: 3),
        "N2O": TotalEmissionsKg(total: 3, diesel: 2, bensin: 1),
      },
      distributionPerGasKg: {
        "CO2": 78,
        "CH4": 13,
        "N2O": 9,
      },
      emissionsChart: EmissionsChart(
        labels: [
          "Minggu 1",
          "Minggu 2",
          "Minggu 3",
          "Minggu 4",
          "Minggu 5",
          "Minggu 6",
          "Minggu 7"
        ],
        datasets: {
          "CO2": Dataset(
            diesel: [4, 5, 2, 6, 4, 7, 9],
            bensin: [2, 3, 1, 4, 3, 5, 6],
          ),
          "CH4": Dataset(
            diesel: [1, 2, 1, 2, 1, 3, 3],
            bensin: [1, 1, 0, 1, 1, 2, 2],
          )
        },
      ),
      topVehicles: [
        TopVehicle(
            name: "Toyota Avanza",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 28,
            co2EAvgKg: 2),
        TopVehicle(
            name: "Honda Beat",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 21,
            co2EAvgKg: 1),
        TopVehicle(
            name: "Mitsubishi Pajero",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 16,
            co2EAvgKg: 1),
      ],
      topUsers: [
        TopUser(
            name: "Budi Santoso",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 25,
            co2Kg: 20,
            ch4Kg: 3,
            n2oKg: 2),
        TopUser(
            name: "Siti Aminah",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 18,
            co2Kg: 14,
            ch4Kg: 2,
            n2oKg: 2),
        TopUser(
            name: "Andi Wijaya",
            photo: "https://via.placeholder.com/50",
            totalEmissionKg: 12,
            co2Kg: 9,
            ch4Kg: 2,
            n2oKg: 1),
      ],
    );
  }
}
