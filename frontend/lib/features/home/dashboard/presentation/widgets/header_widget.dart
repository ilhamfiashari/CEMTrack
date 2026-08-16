import 'package:smart_emission_tracker/imports.dart';

class HeaderWidget extends StatelessWidget {
  final int unreadNotificationCount;
  final VoidCallback? onNotificationTap;

  const HeaderWidget({
    super.key,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: isDark ? colorBlackSolid : colorWhite,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengukuran Emisi',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  'Siap untuk memulai perjalanan',
                  style: TextStyle(color: textColor),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onNotificationTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF14162A) : colorWhite,
                    shape: BoxShape.circle,
                    boxShadow: isDark
                        ? null
                        : const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: textColor,
                  ),
                ),
                if (unreadNotificationCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: BoxDecoration(
                        color: colorDanger,
                        shape: unreadNotificationCount > 9
                            ? BoxShape.rectangle
                            : BoxShape.circle,
                        borderRadius: unreadNotificationCount > 9
                            ? BorderRadius.circular(9)
                            : null,
                        border: Border.all(color: colorWhite, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadNotificationCount > 99
                            ? '99+'
                            : '$unreadNotificationCount',
                        style: const TextStyle(
                          color: colorWhite,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
