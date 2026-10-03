import 'package:flutter/widgets.dart';

/// Fills the available height like a normal screen layout (so `Spacer`s work),
/// but scrolls instead of overflowing on a short screen, a large text size, or
/// a language with taller lines such as Urdu.
class VoteChainFillScroll extends StatelessWidget {
  const VoteChainFillScroll({super.key, required this.child});

  /// Usually a [Column] that uses [Spacer]s.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}
