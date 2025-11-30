// lib/common/ui/glass/glass_dialog.dart
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

/// GlassDialog - global dialog helper (Style A: Soft Glass Neon)
/// Usage:
///   await GlassDialog.confirm(context, title: 'Hapus?', message: 'Yakin hapus item ini?');
///   GlassDialog.success(context, message: 'Berhasil disimpan');
///
/// All methods are static and return Futures where appropriate.
class GlassDialog {
  // generic glass container used inside dialogs
  static Widget _glassContainer({
    required Widget child,
    double borderRadius = 24,
    EdgeInsets padding = const EdgeInsets.all(18),
    Color borderColor = const Color(0x66FFFFFF),
    Color background = const Color(0x14FFFFFF),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 24,
                spreadRadius: -6,
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  /// Confirm dialog returns true if confirmed, false if cancelled.
  static Future<bool?> confirm(
    BuildContext context, {
    String title = 'Konfirmasi',
    required String message,
    String confirmText = 'Hapus',
    String cancelText = 'Batal',
    Color confirmColor = Colors.redAccent,
    Color cancelColor = Colors.white70,
    double borderRadius = 20,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _glassContainer(
              borderRadius: borderRadius,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_outline, size: 48, color: confirmColor),
                  const SizedBox(height: 12),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.white12),
                            foregroundColor: cancelColor,
                          ),
                          child: Text(cancelText),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(confirmText),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Success dialog auto-closes after [durationMs]
  static Future<void> success(
    BuildContext context, {
    String title = 'Berhasil',
    required String message,
    int durationMs = 1700,
    Color accent = Colors.greenAccent,
    double borderRadius = 18,
  }) async {
    final completer = Completer<void>();

    showGeneralDialog(
      context: context,
      barrierLabel: 'Success',
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, a1, a2) {
        // start a timer to close
        Future.delayed(Duration(milliseconds: durationMs), () {
          if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
          if (!completer.isCompleted) completer.complete();
        });

        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: _glassContainer(
              borderRadius: borderRadius,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline, size: 56, color: accent),
                  const SizedBox(height: 12),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, a1, a2, child) {
        final curved = Curves.easeOut.transform(a1.value);
        return Opacity(opacity: curved, child: Transform.scale(scale: 0.96 + curved * 0.04, child: child));
      },
    );

    return completer.future;
  }

  /// Error dialog with retry action
  static Future<void> error(
    BuildContext context, {
    String title = 'Terjadi Kesalahan',
    required String message,
    required VoidCallback onRetry,
    String retryText = 'Coba Lagi',
    String closeText = 'Tutup',
    double borderRadius = 18,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _glassContainer(
              borderRadius: borderRadius,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 52, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.white12), foregroundColor: Colors.white70),
                          child: Text(closeText),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            onRetry();
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          child: Text(retryText),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Glass bottom sheet: use for option lists, forms (returns any value returned by the sheet)
  static Future<T?> showSheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double borderRadius = 20,
    bool isDismissible = true,
    bool dragEnabled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: dragEnabled,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _glassContainer(
              borderRadius: borderRadius,
              padding: const EdgeInsets.all(14),
              child: builder(ctx),
            ),
          ),
        );
      },
    );
  }
}