import 'package:flutter/material.dart';

import 'tasks_offers_dialog_shell.dart';

/// Backward-compatible alias for tasks/offers slide dialogs.
Future<T?> showPublishingSlideDialog<T>(
  BuildContext context, {
  required Widget child,
}) =>
    showTasksOffersSlideDialog<T>(context, child: child);
