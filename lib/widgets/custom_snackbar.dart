import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../core/utils/constants.dart';
import '../core/theme/app_images.dart';
import '../core/theme/app_sizes.dart';
import '../core/theme/app_theme.dart';

class CustomSnackbar {
  CustomSnackbar._();

  static CustomSnackbar get instance => CustomSnackbar._();

  // New method to show the custom overlay
  void show(BuildContext context, String msg, SnackBarType type) {
    // 1. Declare the variable using 'late'. This tells Dart that it WILL be
    // initialized before the onDismiss closure runs, resolving the error.
    late OverlayEntry overlayEntry;

    // 2. Define the callback function. It now safely references the 'late' variable.
    void onDismissCallback() {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    }

    // 3. Create the widget instance, passing the callback.
    final customWidget = _CustomSnackbarWidget(
      msg: msg,
      type: type,
      onDismiss: onDismissCallback,
    );

    // 4. Initialize the 'late' variable. This must occur before the Overlay is inserted.
    overlayEntry = OverlayEntry(builder: (context) => customWidget);

    // 5. Insert the overlay.
    Overlay.of(context).insert(overlayEntry);
  }

  // Make helper methods static so they can be accessed easily
  static String _getLottie(SnackBarType type) {
    switch (type) {
      case SnackBarType.error:
        return AppImages.errorLottie;
      case SnackBarType.success:
        return AppImages.successLottie;
      default:
        return AppImages.infoLottie;
    }
  }

  static Color _getSnackBarColor(SnackBarType type) {
    switch (type) {
      case SnackBarType.error:
      case SnackBarType.success:
      default:
        return AppTheme.primaryColor;
    }
  }

  static Color _getTextColor(SnackBarType type) {
    switch (type) {
      case SnackBarType.error:
      case SnackBarType.success:
      default:
        return AppTheme.darkPrimaryColor;
    }
  }
}

// ---------------------------------------------------------------
// The New Custom Widget that ensures CONTENT WIDTH
// ---------------------------------------------------------------

class _CustomSnackbarWidget extends StatefulWidget {
  final String msg;
  final SnackBarType type;
  final VoidCallback onDismiss;

  const _CustomSnackbarWidget({
    required this.msg,
    required this.type,
    required this.onDismiss,
  });

  @override
  _CustomSnackbarWidgetState createState() => _CustomSnackbarWidgetState();
}

class _CustomSnackbarWidgetState extends State<_CustomSnackbarWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  static const Duration _displayDuration = Duration(milliseconds: 3000); // 3 seconds

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Fade in/out duration
    );

    // Start fade-in animation
    _controller.forward();

    // Set a timer to dismiss the snackbar
    Future.delayed(_displayDuration, () {
      _controller.reverse().then((_) {
        widget.onDismiss();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Align(
        // Position at the bottom of the screen
        alignment: Alignment.bottomCenter,
        child: Padding(
          // Outer margin for screen edges
          padding: EdgeInsets.only(bottom: AppSize.largePadding),
          child: Material(
            // Use Material for elevation and rounded corners
            color: CustomSnackbar._getSnackBarColor(widget.type),
            elevation: 6.0,
            borderRadius: BorderRadius.circular(AppSize.radiusXL),
            child: Container(
              // THIS COMBINATION FORCES CONTENT WIDTH
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9, // Optional: Max width limit
                minWidth: 100,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppSize.smallPadding, // Vertical content padding
                  horizontal: AppSize.largePadding, // Horizontal content padding
                ),
                child: IntrinsicWidth(
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Essential: Row takes minimum width
                    children: [
                      LottieBuilder.asset(
                        CustomSnackbar._getLottie(widget.type),
                        width: 40, // Slightly smaller Lottie for better fit
                        height: 40,
                        fit: BoxFit.contain,
                        repeat: false,
                      ),
                      AppSize.gapM,
                      Flexible(
                        child: Text(
                          widget.msg,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.defaultStyle.copyWith(
                            fontSize: AppSize.titleMedium,
                            fontWeight: FontWeight.w600,
                            color: CustomSnackbar._getTextColor(widget.type),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}