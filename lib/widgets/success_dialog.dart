import 'package:flutter/material.dart';

class SuccessDialog {
  static void show(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    Color color = Colors.green,
    VoidCallback? onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: _SuccessDialogContent(
            title: title,
            message: message,
            icon: icon,
            color: color,
            onConfirm: onConfirm,
          ),
        );
      },
    );
  }

  // Specific methods untuk setiap aksi
  static void showSaveSuccess(BuildContext context, {VoidCallback? onConfirm}) {
    show(
      context,
      title: 'Berhasil Disimpan!',
      message: 'Data identitas berhasil disimpan ke database',
      icon: Icons.check_circle,
      color: Colors.green,
      onConfirm: onConfirm,
    );
  }

  static void showUpdateSuccess(BuildContext context, {VoidCallback? onConfirm}) {
    show(
      context,
      title: 'Berhasil Diperbarui!',
      message: 'Data identitas berhasil diperbarui',
      icon: Icons.edit_note,
      color: Colors.blue,
      onConfirm: onConfirm,
    );
  }

  static void showDeleteSuccess(BuildContext context, {VoidCallback? onConfirm}) {
    show(
      context,
      title: 'Berhasil Dihapus!',
      message: 'Data identitas berhasil dihapus dari database',
      icon: Icons.delete_outline,
      color: Colors.red,
      onConfirm: onConfirm,
    );
  }

  static void showError(BuildContext context, String errorMessage, {VoidCallback? onConfirm}) {
    show(
      context,
      title: 'Terjadi Kesalahan!',
      message: errorMessage,
      icon: Icons.error_outline,
      color: Colors.red,
      onConfirm: onConfirm,
    );
  }
}

class _SuccessDialogContent extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final VoidCallback? onConfirm;

  const _SuccessDialogContent({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    this.onConfirm,
  });

  @override
  State<_SuccessDialogContent> createState() => _SuccessDialogContentState();
}

class _SuccessDialogContentState extends State<_SuccessDialogContent>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon dengan animasi
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 800),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.color.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 40,
                        color: widget.color,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              
              // Title
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Message
              Text(
                widget.message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              
              // Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onConfirm?.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Loading Dialog untuk operasi async
class LoadingDialog {
  static void show(BuildContext context, {String message = 'Memproses...'}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void hide(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }
}