import '../../imports.dart';

/// A few short texts one at a time, with a counter and arrows.
class AppTextCarousel extends StatefulWidget {
  const AppTextCarousel({super.key, required this.items, this.lines = 4});

  final List<({String? title, String text})> items;

  /// Lines kept free for the text; a wide panel needs fewer.
  final int lines;

  @override
  State<AppTextCarousel> createState() => _AppTextCarouselState();
}

class _AppTextCarouselState extends State<AppTextCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) => _controller.animateToPage(
    (_index + delta) % widget.items.length,
    duration: const Duration(milliseconds: 240),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final items = widget.items;
    final hasTitle = items.any((item) => item.title != null);
    // Follows the text size of the system, so that the lines always fit.
    final line = MediaQuery.textScalerOf(context).scale(14) * 1.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: line * (widget.lines + (hasTitle ? 1 : 0)) + 4,
          child: PageView.builder(
            controller: _controller,
            itemCount: items.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (items[i].title != null)
                  Text(
                    items[i].title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Flexible(
                  child: Text(
                    items[i].text,
                    maxLines: widget.lines,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasTitle ? p.inkSoft : p.ink,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (items.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${_index + 1} / ${items.length}',
                style: TextStyle(
                  color: p.inkFaint,
                  fontSize: 13,
                  fontFeatures: AppPalette.figures,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _go(-1),
                tooltip: MaterialLocalizations.of(context).previousPageTooltip,
                icon: Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: p.inkSoft,
                ),
              ),
              IconButton(
                onPressed: () => _go(1),
                tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                icon: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: p.inkSoft,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
