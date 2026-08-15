import '../../imports.dart';

class ListItemWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsets? contentPadding;
  final Function()? onTap;

  const ListItemWidget({
    super.key,
    required this.child,
    this.onTap,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: contentPadding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(50),
          border: Border.all(color: kPrimaryColor.withAlpha(150)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
