import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';

/// Asks "Exit VoteChain?" when Back is pressed on a screen with nothing to go
/// back to, instead of closing the app at once. On every other screen Back
/// keeps its normal behaviour (go to the previous screen, close a dialog, ...).
class VoteChainExitGuard extends StatefulWidget {
  const VoteChainExitGuard({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  State<VoteChainExitGuard> createState() => _VoteChainExitGuardState();
}

class _VoteChainExitGuardState extends State<VoteChainExitGuard>
    with WidgetsBindingObserver {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    // Something to go back to (or a dialog to close): leave it to the router.
    if (widget.router.canPop()) return false;

    final dialogContext =
        widget.router.routerDelegate.navigatorKey.currentContext;
    if (dialogContext == null) return false;

    // Back pressed again while the question is open: keep the question.
    if (_asking) return true;
    _asking = true;

    final exit = await showDialog<bool>(
      context: dialogContext,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.exitTitle),
        content: Text(context.l10n.exitMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.exitStay),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.exitConfirm),
          ),
        ],
      ),
    );
    _asking = false;

    if (exit == true) await SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
