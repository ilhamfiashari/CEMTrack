import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/bg_widgets.dart';

class HeaderWidget extends StatefulWidget {
  const HeaderWidget({super.key});

  @override
  State<HeaderWidget> createState() => _HeaderWidgetState();
}

class _HeaderWidgetState extends State<HeaderWidget> {
  late String _currentDate;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    _currentDate = UtilsDate.formatFromDate(
        date: _selectedDate, pattern: 'EEEE, dd MMMM yyyy');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 176,
      child: Stack(
        children: [
          const BgWidgets(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Rekapitulasi Harian',
                  style: styleTextWhite(fontSize: 20, weight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 4,
                  width: double.infinity,
                ),
                Text(
                  'Jarak tempuh dan emisi gas per hari',
                  style: styleTextWhite(),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => _showDatePicker(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () => _changeDate(nextDate: false),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: Colors.white30),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _currentDate,
                            style: styleTextWhite(weight: FontWeight.w600),
                          ),
                        ),
                        InkWell(
                          onTap: () => _changeDate(nextDate: true),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: Colors.white30),
                            child: const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  _changeDate({required bool nextDate}) {
    _selectedDate = _selectedDate.add(Duration(days: nextDate ? 1 : -1));
    _currentDate = UtilsDate.formatFromDate(
        date: _selectedDate, pattern: 'EEEE, dd MMMM yyyy');

    setState(() {});
    _fetchHistory();
  }

  _fetchHistory() {
    context.read<HistoryBloc>().add(
          HistoryEvent.getHistory(
            period: 'daily',
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
          ),
        );
  }

  _showDatePicker() async {
    final selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: _selectedDate,
    );

    if (selectedDate != null) {
      _selectedDate = selectedDate;

      _currentDate = UtilsDate.formatFromDate(
          date: selectedDate, pattern: 'EEEE, dd MMMM yyyy');

      setState(() {});
      _fetchHistory();
    }
  }
}
