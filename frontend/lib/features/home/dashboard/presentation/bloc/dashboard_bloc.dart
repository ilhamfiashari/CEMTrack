import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import '../../domain/home_tracking_entity.dart';
import '../../domain/usecases/store_tracking_usecase.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final StoreTrackingUseCase storeTrackingUseCase;

  DashboardBloc({required this.storeTrackingUseCase})
      : super(DashboardState.initial()) {
    on<DashboardEvent>(
      (event, emit) async {
        await event.map(
          setSelectedVehicle: (value) {
            final baseEntity = state.trackingEntity.copyWith(
              vehicleId: value.vehicle.id,
            );

            emit(
              state.copyWith(
                selectedVehicle: value.vehicle,
                trackingEntity: baseEntity,
                // Tanpa ini, memilih kendaraan untuk perjalanan berikutnya
                // terbaca sebagai "baru saja tersimpan" sekali lagi.
                successUpdateTrackingData: false,
                errorMessage: null,
              ),
            );
          },
          startTracking: (value) {
            // Reset seluruh data perjalanan sebelumnya (durasi, waktu, lokasi,
            // emisi) supaya tidak ada data trip lama yang "bocor" ke sesi
            // tracking baru - hanya vehicleId yang dipertahankan karena sudah
            // dipilih lewat event setSelectedVehicle sebelum ini terpicu.
            emit(
              state.copyWith(
                trackingEntity: HomeTrackingEntity(
                  vehicleId: state.trackingEntity.vehicleId,
                ),
                successUpdateTrackingData: false,
                errorMessage: null,
              ),
            );
          },
          updateTrackingData: (value) {
            // 1. Ambil data perjalanan terbaru (distance, speed, duration)
            final incomingEntity = value.trackingEntity;

            // 2. Tentukan kondisi lalu lintas berdasarkan kecepatan, jarak, dan waktu
            final trafficCondition = _determineTrafficCondition(incomingEntity);

            // 3. Pertahankan data statis (fuel, capacity, year) dari state.
            // endTime/endLat/endLng/endLocationName SENGAJA di-assign
            // langsung (tanpa fallback ke state lama) karena dashboard_widget
            // selalu mengirim null untuk field-field ini selama trip masih
            // berjalan - fallback ke state lama akan membuat nilai dari trip
            // SEBELUMNYA tetap nyangkut dan ditampilkan seolah trip saat ini
            // sudah selesai padahal belum.
            final baseEntity = state.trackingEntity.copyWith(
              distance:
                  incomingEntity.distance ?? state.trackingEntity.distance,
              duration:
                  incomingEntity.duration ?? state.trackingEntity.duration,
              startTime:
                  incomingEntity.startTime ?? state.trackingEntity.startTime,
              endTime: incomingEntity.endTime,
              speed: incomingEntity.speed ?? state.trackingEntity.speed,
              vehicleId:
                  incomingEntity.vehicleId ?? state.trackingEntity.vehicleId,
              trafficCondition: trafficCondition,
              startLat:
                  incomingEntity.startLat ?? state.trackingEntity.startLat,
              startLng:
                  incomingEntity.startLng ?? state.trackingEntity.startLng,
              endLat: incomingEntity.endLat,
              endLng: incomingEntity.endLng,
              startLocationName: incomingEntity.startLocationName ??
                  state.trackingEntity.startLocationName,
              endLocationName: incomingEntity.endLocationName,
              maxSpeed: incomingEntity.maxSpeed,
              routePoints: incomingEntity.routePoints,
            );

            // 4. Hitung emisi secara REAL-TIME setiap ada update jarak
            final updatedEntity = _calculateEmission(baseEntity);

            emit(
              state.copyWith(
                trackingEntity: updatedEntity,
                successUpdateTrackingData: false,
                errorMessage: null,
              ),
            );

            if (value.isStop) {
              add(const DashboardEvent.stopTracking());
            }
          },
          stopTracking: (value) async {
            // Tentukan kondisi lalu lintas final berdasarkan kecepatan terakhir
            final trafficCondition =
                _determineTrafficCondition(state.trackingEntity);

            // Kalkulasi final untuk memastikan data terakhir tercatat dengan benar
            final finalEntity = _calculateEmission(state.trackingEntity
                .copyWith(trafficCondition: trafficCondition));

            emit(
              state.copyWith(
                isLoading: true,
                successUpdateTrackingData: false,
                errorMessage: null,
              ),
            );

            final result = await storeTrackingUseCase(finalEntity);

            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (tripId) => emit(state.copyWith(
                isLoading: false,
                trackingEntity: finalEntity,
                savedTripId: tripId,
                successUpdateTrackingData: true,
              )),
            );
          },
        );
      },
    );
  }

  // Fungsi untuk menentukan kondisi lalu lintas berdasarkan kecepatan SAAT
  // INI (rata-rata bergulir 15 detik terakhir dari dashboard_widget.dart).
  // 4 tingkatan: Tidak Macet, Macet Rendah, Macet Sedang, Macet Parah
  //
  // CATATAN: sebelumnya fungsi ini juga menghitung "kecepatan efektif" dari
  // jarak/waktu SEJAK AWAL PERJALANAN, yang membuat hasilnya keliru -
  // misalnya sempat berhenti lama di awal akan membuat status tetap
  // "macet" terus meski mobil sudah melaju lancar, karena rata-rata
  // sepanjang perjalanan tertahan rendah. Sekarang murni berdasarkan
  // kecepatan terkini saja.
  String _determineTrafficCondition(HomeTrackingEntity entity) {
    final double speed = entity.speed ?? 0.0;

    // Belum ada sampel kecepatan valid (mis. baru mulai tracking / GPS
    // belum sempat membaca pergerakan) - jangan simpulkan macet dulu.
    if (speed <= 0) return 'Tidak Macet';

    if (speed < 15) {
      return 'Macet Parah';
    } else if (speed < 25) {
      return 'Macet Sedang';
    } else if (speed < 35) {
      return 'Macet Rendah';
    } else {
      return 'Tidak Macet';
    }
  }

  // FUNGSI HELPER: IMPLEMENTASI PENUH TABEL 1, 2, 3, & 4 DARI PDF
  HomeTrackingEntity _calculateEmission(HomeTrackingEntity entity) {
    final vehicle = state.selectedVehicle;

    final double distance = entity.distance ?? 0.0;
    final String fuelType = (vehicle?.fuelType ?? "Bensin").toLowerCase();
    final int cc = vehicle?.engineCapacity ?? 0;
    final int year = vehicle?.year ?? 0;

    String category = "";
    String euro = "";

    // Variabel Faktor Emisi (EF) - gram/km
    double efCO = 0.0;
    double efNMVOC = 0.0;
    double efN2O = 0.0;

    // --- 1. PENENTUAN KATEGORI (Halaman 3: Tabel 1 & 2) ---
    if (fuelType.contains("bensin")) {
      if (cc < 1200) {
        category = "Petrol Mini";
      } else if (cc < 1500) {
        category = "Petrol Small";
      } else if (cc <= 2000) {
        category = "Petrol Medium";
      } else {
        category = "Petrol Large-SUV";
      }
    } else {
      if (cc < 2000) {
        category = "Diesel Small";
      } else if (cc <= 2500) {
        category = "Diesel Medium";
      } else {
        category = "Diesel Large-SUV";
      }
    }

    // --- 2. PENENTUAN STANDAR EURO (Halaman 3) ---
    if (year < 2010) {
      euro = "Euro 2";
    } else if (year <= 2014) {
      euro = "Euro 3";
    } else {
      euro = "Euro 4";
    }

    // --- 3. LOOKUP FAKTOR EMISI (Halaman 4: Tabel 3 & 4) ---
    if (category.contains("Petrol")) {
      // TABEL 3: MOBIL BENSIN
      if (category == "Petrol Mini") {
        if (euro == "Euro 2") {
          efCO = 0.47;
          efNMVOC = 0.046;
          efN2O = 0.002;
        } else {
          efCO = 0.39;
          efNMVOC = 0.041;
          efN2O = 0.002;
        }
      } else if (category == "Petrol Small") {
        if (euro == "Euro 2") {
          efCO = 0.52;
          efNMVOC = 0.052;
          efN2O = 0.002;
        } else {
          efCO = 0.44;
          efNMVOC = 0.046;
          efN2O = 0.002;
        }
      } else if (category == "Petrol Medium") {
        if (euro == "Euro 2") {
          efCO = 0.74;
          efNMVOC = 0.074;
          efN2O = 0.002;
        } else {
          efCO = 0.62;
          efNMVOC = 0.065;
          efN2O = 0.002;
        }
      } else if (category == "Petrol Large-SUV") {
        if (euro == "Euro 2") {
          efCO = 1.05;
          efNMVOC = 0.105;
          efN2O = 0.002;
        } else {
          efCO = 0.88;
          efNMVOC = 0.092;
          efN2O = 0.002;
        }
      }
    } else {
      // TABEL 4: MOBIL DIESEL
      if (euro == "Euro 2") {
        efCO = 0.296;
        efNMVOC = 0.035;
        efN2O = 0.005;
      } else if (euro == "Euro 3") {
        efCO = 0.089;
        efNMVOC = 0.020;
        efN2O = 0.007;
      } else {
        // Euro 4
        efCO = 0.092;
        efNMVOC = 0.014;
        efN2O = 0.01;
      }
    }

    // --- 4. KALKULASI HASIL (Halaman 5-6) ---
    // Rumus: Emisi = Faktor Emisi * Jarak
    final double calculatedCO2 = efCO * distance;
    final double calculatedCH4 = efNMVOC * distance;
    final double calculatedN2O = efN2O * distance;

    final double coEmission =
        (fuelType.contains("bensin") ? 2.0 : 1.0) * distance;
    final double calculatedETotal =
        (calculatedCH4 * 27.2) + (calculatedN2O * 273) + (coEmission * 0.1);

    return entity.copyWith(
      co2: calculatedCO2,
      nmvoc: calculatedCH4,
      n2o: calculatedN2O,
      eTotal: calculatedETotal,
    );
  }
}
