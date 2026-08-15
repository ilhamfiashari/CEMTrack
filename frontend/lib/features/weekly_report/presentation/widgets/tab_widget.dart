import 'package:smart_emission_tracker/imports.dart';

class TabWidget extends StatelessWidget {
  final String selectedTab;
  final Function(String tab) onSelectedTab;

  const TabWidget({
    super.key,
    required this.selectedTab,
    required this.onSelectedTab,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colorWhite,
      shadowColor: Colors.black12,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => onSelectedTab('weekly'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selectedTab == 'weekly'
                      ? kSecondaryColor
                      : Colors.transparent,
                ),
                child: Text(
                  'Minggu',
                  style: styleTextBlack().copyWith(
                    color: selectedTab == 'weekly' ? colorWhite : colorBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => onSelectedTab('monthly'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selectedTab == 'monthly'
                      ? kSecondaryColor
                      : Colors.transparent,
                ),
                child: Text(
                  'Bulan',
                  style: styleTextBlack().copyWith(
                    color: selectedTab == 'monthly' ? colorWhite : colorBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => onSelectedTab('annualy'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selectedTab == 'annualy'
                      ? kSecondaryColor
                      : Colors.transparent,
                ),
                child: Text(
                  'Tahun',
                  style: styleTextBlack().copyWith(
                    color: selectedTab == 'annualy' ? colorWhite : colorBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
