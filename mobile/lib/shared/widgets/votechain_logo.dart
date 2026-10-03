import 'package:flutter/material.dart';

/// The VoteChain logo (shield, ballot box and chain). It is an image inside the
/// app, so it is there offline.
class VoteChainLogo extends StatelessWidget {
  const VoteChainLogo({super.key, this.size = 72});

  final double size;

  static const asset = 'assets/branding/logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      // The logo is decoration: the screen's own title names the app.
      excludeFromSemantics: true,
    );
  }
}
