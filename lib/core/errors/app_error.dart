/// Typed error hierarchy for Tijori.
sealed class AppError implements Exception {
  const AppError(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Errors emitted by speech-to-text, TTS, or photo reading services.
enum VoiceErrorCode {
  permissionDenied,
  offline,
  tooNoisy,
  timeout,
  unavailable,
  unknown,
}

final class VoiceError extends AppError {
  const VoiceError(this.code, super.message, {super.cause});

  final VoiceErrorCode code;
}

/// Errors from command or draft validation.
final class ValidationError extends AppError {
  const ValidationError(super.message, {this.field});

  final String? field;
}

/// Errors from local SQLite storage operations.
final class StorageError extends AppError {
  const StorageError(super.message, {super.cause});
}
