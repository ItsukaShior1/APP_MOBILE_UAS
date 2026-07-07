import 'package:flutter/material.dart';
import '../models/models.dart';

class AppUtils {
  // Format date
  static String formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Format date time
  static String formatDateTime(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year} $hour:$minute';
  }

  // Get status label
  static String getStatusLabel(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Buka';
      case TicketStatus.assigned:
        return 'Ditugaskan';
      case TicketStatus.inProgress:
        return 'Sedang Dikerjakan';
      case TicketStatus.closed:
        return 'Selesai';
    }
  }

  // Get status color
  static Color getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return Colors.blue;
      case TicketStatus.assigned:
        return Colors.deepPurple;
      case TicketStatus.inProgress:
        return Colors.orange;
      case TicketStatus.closed:
        return Colors.green;
    }
  }

  // Get priority label (priority sudah tidak dipakai — fallback medium)
  static String getPriorityLabel(TicketPriority priority) => 'Standar';

  // Get priority color (priority sudah tidak dipakai — fallback medium)
  static Color getPriorityColor(TicketPriority priority) => Colors.blue;

  // Get role label
  static String getRoleLabel(UserRole role) {
    switch (role) {
      case UserRole.user:
        return 'User';
      case UserRole.helpdesk:
        return 'Helpdesk';
      case UserRole.admin:
        return 'Admin';
    }
  }

  // Validate email
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  // Validate username
  static bool isValidUsername(String username) {
    return username.length >= 3 && username.length <= 20;
  }

  // Validate password
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  // Validate phone number
  static bool isValidPhoneNumber(String phoneNumber) {
    return phoneNumber.length >= 10 && phoneNumber.length <= 13;
  }

  // Show snackbar
  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Show loading dialog
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading...',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hide loading dialog
  static void hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}