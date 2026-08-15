import 'dart:async';

import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/change_status_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/change_status_vehicles_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/change_user_role_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/delete_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/delete_vehicle_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_dashboard_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_vehicless_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_ai_report_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/search_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/imports.dart';

class HomeAdminBloc extends Bloc<HomeAdminEvent, HomeAdminState> {
  final GetAdminDashboardUseCase getAdminDashboardUseCase;
  final GetAdminUsersUseCase getAdminUsersUseCase;
  final SearchAdminUsersUseCase searchAdminUsersUseCase;
  final ChangeStatusUsersUseCase changeStatusUsersUseCase;
  final ChangeUserRoleUseCase changeUserRoleUseCase;
  final DeleteUsersUseCase deleteUsersUseCase;
  final GetAdminVehiclesUseCase getAdminVehiclesUseCase;
  final ChangeStatusVehicleUseCase changeStatusVehicleUseCase;
  final DeleteAdminVehicleUseCase deleteVehicleUseCase;
  final GetAiReportUseCase getAiReportUseCase;

  Timer? _debounceTimer;
  CancelToken? _searchCancelToken;

  HomeAdminBloc({
    required this.getAdminDashboardUseCase,
    required this.getAdminUsersUseCase,
    required this.changeStatusUsersUseCase,
    required this.changeUserRoleUseCase,
    required this.changeStatusVehicleUseCase,
    required this.deleteUsersUseCase,
    required this.getAdminVehiclesUseCase,
    required this.searchAdminUsersUseCase,
    required this.deleteVehicleUseCase,
    required this.getAiReportUseCase,
  }) : super(HomeAdminState.initial()) {
    on<HomeAdminEvent>((event, emit) async {
      await event.map(
        getDashboardData: (e) async => _onGetDashboardData(e, emit),
        getUsers: (e) async => _onGetUsers(e, emit),
        searchUsers: (e) async => _onSearchUsers(e, emit),
        changePeriod: (value) {
          emit(
            state.copyWith(selectedPeriod: value.period),
          );
        },
        changeStatus: (ChangeStatus value) async {
          emit(state.copyWith(isLoadingUser: true, errorMessage: null));

          final response = await changeStatusUsersUseCase.call(
            id: value.id,
            isActive: value.isActive,
          );

          response.fold(
            (l) {
              emit(state.copyWith(
                  isLoadingUser: false, errorMessage: l.message));
            },
            (r) {
              add(const HomeAdminEvent.getUsers());
            },
          );
        },
        changeUserRole: (ChangeUserRole value) async {
          emit(state.copyWith(isLoadingUser: true, errorMessage: null));

          final response = await changeUserRoleUseCase.call(
            id: value.id,
            role: value.role,
          );

          response.fold(
            (l) {
              emit(state.copyWith(
                  isLoadingUser: false, errorMessage: l.message));
            },
            (r) {
              add(const HomeAdminEvent.getUsers());
            },
          );
        },
        deleteUser: (DeleteUser value) async {
          emit(state.copyWith(isLoadingUser: true, errorMessage: null));

          final response = await deleteUsersUseCase.call(id: value.id);
          response.fold(
            (l) {
              emit(state.copyWith(
                  isLoadingUser: false, errorMessage: l.message));
            },
            (r) {
              add(const HomeAdminEvent.getUsers());
            },
          );
        },
        getVehicles: (GetVehicle value) async {
          emit(
            state.copyWith(isLoadingVehicle: true, errorMessage: null),
          );

          final response = await getAdminVehiclesUseCase.call(
            name: value.name,
            status: value.status,
          );

          response.fold(
            (l) {
              emit(
                state.copyWith(
                    isLoadingVehicle: false, errorMessage: l.message),
              );
            },
            (r) {
              emit(
                state.copyWith(isLoadingVehicle: false, vehicleData: r),
              );
            },
          );
        },
        changeStatusVehicle: (ChangeStatusVehicle value) async {
          emit(state.copyWith(isLoadingVehicle: true, errorMessage: null));

          final response = await changeStatusVehicleUseCase.call(
            id: value.id,
            isActive: value.isActive,
          );

          response.fold(
            (l) {
              emit(state.copyWith(
                  isLoadingUser: false, errorMessage: l.message));
            },
            (r) {
              emit(
                state.copyWith(isLoadingVehicle: false, vehicleData: r),
              );
            },
          );
        },
        deleteVehicle: (DeleteVehicle value) async {
          emit(state.copyWith(isLoadingVehicle: true, errorMessage: null));

          final response = await deleteVehicleUseCase.call(id: value.id);
          response.fold(
            (l) {
              emit(
                state.copyWith(
                    isLoadingVehicle: false, errorMessage: l.message),
              );
            },
            (r) {
              emit(
                state.copyWith(isLoadingVehicle: false, vehicleData: r),
              );
            },
          );
        },
        fetchAiReport: (e) async => _onFetchAiReport(e, emit),
      );
    });
  }

  Future<void> _onGetDashboardData(
    GetDashboardData event,
    Emitter<HomeAdminState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      selectedPeriod: state.selectedPeriod,
      selectedVehicleId: event.vehicleId ?? state.selectedVehicleId,
      errorMessage: null,
    ));

    final result = await getAdminDashboardUseCase(
      period: state.selectedPeriod,
      vehicleId: event.vehicleId ?? state.selectedVehicleId,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (data) => emit(state.copyWith(
        isLoading: false,
        dashboardData: data,
      )),
    );
  }

  Future<void> _onGetUsers(
    GetUsers event,
    Emitter<HomeAdminState> emit,
  ) async {
    emit(state.copyWith(isLoadingUser: true, errorMessage: null));

    final result = await getAdminUsersUseCase(
      period: event.period ?? state.selectedPeriod,
      vehicleId: event.vehicleId ?? state.selectedVehicleId,
      page: event.page,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          errorMessage: failure.message,
          isLoadingUser: false,
        ),
      ),
      (data) => emit(state.copyWith(
        usersData: data,
        searchResults: null,
        isLoadingUser: false,
      )),
    );
  }

  String? _latestSearchQuery;

  Future<void> _onSearchUsers(
    SearchUsers event,
    Emitter<HomeAdminState> emit,
  ) async {
    _latestSearchQuery = event.query;

    _debounceTimer?.cancel();

    final completer = Completer<void>();
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      completer.complete();
    });

    await completer.future;

    // After 2 seconds, check if this query is still the latest one
    if (_latestSearchQuery != event.query) return;

    _searchCancelToken?.cancel("New search request");
    _searchCancelToken = CancelToken();

    emit(state.copyWith(
      isLoadingUser: true,
      errorMessage: null,
    ));

    try {
      final result = await searchAdminUsersUseCase(
        query: event.query,
        period: event.period ?? state.selectedPeriod,
        vehicleId: event.vehicleId ?? state.selectedVehicleId,
        cancelToken: _searchCancelToken,
      );

      result.fold(
        (failure) => emit(state.copyWith(
          isLoadingUser: false,
          errorMessage: failure.message,
        )),
        (data) => emit(state.copyWith(
          isLoadingUser: false,
          usersData: data,
        )),
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        // Ignored
      } else {
        emit(state.copyWith(
          isLoadingUser: false,
          errorMessage: e.toString(),
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingUser: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onFetchAiReport(
    FetchAiReport event,
    Emitter<HomeAdminState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingAiReport: true,
      errorMessage: null,
      selectedModelType: event.modelType,
    ));

    final result = await getAiReportUseCase.execute(
      event.modelType,
      state.selectedPeriod,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isLoadingAiReport: false,
        errorMessage: failure.message,
      )),
      (data) => emit(state.copyWith(
        isLoadingAiReport: false,
        aiReportData: data,
      )),
    );
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _searchCancelToken?.cancel();
    return super.close();
  }
}
