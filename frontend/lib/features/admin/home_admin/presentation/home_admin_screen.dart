// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/report/admin_report_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/vehicles_widget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/home_admin_bloc.dart';
import 'bloc/home_admin_event.dart';
import 'bloc/home_admin_state.dart';
import 'widgets/dashboard_widget.dart';
import 'widgets/user_widget.dart';

class HomeAdminScreen extends StatefulWidget {
  final int initialIndex;

  const HomeAdminScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeAdminScreen> createState() => _HomeAdminScreenState();
}

class _HomeAdminScreenState extends State<HomeAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.getDashboardData());
  }

  final _widgets = <Widget>[
    const DashboardWidget(),
    const UsersWidget(),
    const VehiclesWidget(),
    const AdminReportWidget(),
    const AdminProfileWidget(),
  ];

  late int _currentIndex = widget.initialIndex;

  @override
  void didUpdateWidget(covariant HomeAdminScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // context.go(Routes.adminHome, extra: index) dari layar lain (mis.
    // bottom nav di Edit Bantuan & FAQ) menuju path yang sama membuat
    // GoRouter/Navigator memakai ulang State ini (bukan bikin baru), jadi
    // `late _currentIndex` di atas tidak ke-reset. Sinkronkan TANPA syarat
    // (bukan hanya saat initialIndex berubah nilai) - karena tab bottom
    // nav internal widget ini juga bisa mengubah _currentIndex secara
    // langsung tanpa lewat GoRouter, sehingga initialIndex yang baru bisa
    // saja kebetulan sama nilainya dengan initialIndex lama padahal
    // _currentIndex sudah menyimpang gara-gara tap tab internal tadi.
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardColors.background,
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state.logoutSuccess) {
                context.go(Routes.login);
                CommonUtils.clearSecureStorage();
              } else if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage!)),
                );
              }
            },
          ),
        ],
        child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              CommonUtils.showSnackbar(
                context: context,
                content: state.errorMessage!,
                bgColor: colorDanger,
              );
            }
          },
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () async => context
                  .read<HomeAdminBloc>()
                  .add(const HomeAdminEvent.getDashboardData()),
              child: Skeletonizer(
                enabled: state.isLoading,
                child: _widgets[_currentIndex],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (value) {
            _currentIndex = value;

            setState(() {});
          },
          selectedItemColor: kPrimaryColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          iconSize: 22,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.grid_view), label: 'Dashboard'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline), label: 'User'),
            BottomNavigationBarItem(
                icon: Icon(Icons.directions_car_outlined), label: 'Kendaraan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined), label: 'Laporan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
          ]),
    );
  }
}
