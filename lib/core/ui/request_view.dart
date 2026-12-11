import 'package:flutter/material.dart';

import '../api/api_exception.dart';

String requestMessage(ApiException error) => switch (error) {
  UnauthorizedException() => 'Your session expired. Sign in again.',
  NotFoundException() => 'This item is gone. Go back or reload the list.',
  ServerException(:final status) => 'Server error ($status). Try again.',
  NoConnectionException() => 'You’re offline. Check your connection and retry.',
  MissingShelfOriginException() => 'The shelf server is not configured. Use the offline demo or configure SHELF_ORIGIN.',
  BadResponseException() => 'We couldn’t read the server response.',
  ClientStatusException(:final status) =>
    'The request was rejected (HTTP $status).',
};

class RequestView extends StatelessWidget {
  const RequestView({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.onRetry,
    required this.emptyMessage,
    required this.emptyAction,
    required this.onEmptyAction,
    required this.child,
  });

  final bool loading;
  final ApiException? error;
  final bool empty;
  final Future<void> Function() onRetry;
  final String emptyMessage;
  final String emptyAction;
  final VoidCallback onEmptyAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final failure = error;
    if (failure != null) {
      return _message(requestMessage(failure), 'Retry', onRetry);
    }
    if (empty) return _message(emptyMessage, emptyAction, onEmptyAction);
    return child;
  }

  Widget _message(String title, String label, VoidCallback action) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(title, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: action, child: Text(label)),
        ],
      ),
    ),
  );
}
