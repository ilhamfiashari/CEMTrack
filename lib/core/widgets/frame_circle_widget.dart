
import '../../imports.dart';

class FrameCircleWidget extends StatelessWidget {
  final Widget child;

  const FrameCircleWidget({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 3),
        borderRadius: BorderRadius.circular(99),
      ),
      child: child,
    );
  }
}
