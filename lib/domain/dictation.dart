const int maxDraftChars = 2000;

/// Why dictation could not produce a draft.
enum SpeechFailureKind {
  unavailable,
  permissionDenied,
  onDeviceUnavailable,
  noSpeech,
  busy,
  unknown,
}

/// Maps a recogniser error message to a [SpeechFailureKind].
SpeechFailureKind speechFailureFromError(String message) {
  final String m = message.toLowerCase();
  if (m.contains('permission')) return SpeechFailureKind.permissionDenied;
  if (m.contains('language') || m.contains('network')) {
    return SpeechFailureKind.onDeviceUnavailable;
  }
  if (m.contains('busy')) return SpeechFailureKind.busy;
  if (m.contains('no_match') ||
      m.contains('no match') ||
      m.contains('timeout')) {
    return SpeechFailureKind.noSpeech;
  }
  return SpeechFailureKind.unknown;
}

String dictationFailureMessage(SpeechFailureKind kind) {
  switch (kind) {
    case SpeechFailureKind.unavailable:
      return "Speech recognition isn't available. Check the microphone and "
          'speech permissions in system settings.';
    case SpeechFailureKind.permissionDenied:
      return 'Microphone or speech permission was not granted.';
    case SpeechFailureKind.onDeviceUnavailable:
      return "On-device speech recognition isn't available for this "
          'language on this device.';
    case SpeechFailureKind.noSpeech:
      return "Didn't catch anything. Try again.";
    case SpeechFailureKind.busy:
      return 'Speech recognition is busy. Try again in a moment.';
    case SpeechFailureKind.unknown:
      return 'Speech recognition failed. Try again.';
  }
}

/// Tidies recognised text into a draft: collapses whitespace runs and
/// trims, keeps at most [maxDraftChars] characters.
String cleanDraft(String raw) {
  final String collapsed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (collapsed.runes.length <= maxDraftChars) return collapsed;
  return String.fromCharCodes(collapsed.runes.take(maxDraftChars)).trimRight();
}

enum DraftInsertMode { append, replace }

/// The field text after the user accepted [draft].
///
/// An empty draft never changes [existing]. Appending puts a single space
/// between existing text and the draft.
String mergeDraft({
  required String existing,
  required String draft,
  required DraftInsertMode mode,
}) {
  final String cleaned = cleanDraft(draft);
  if (cleaned.isEmpty) return existing;
  if (mode == DraftInsertMode.replace) return cleaned;
  final String base = existing.trimRight();
  return base.isEmpty ? cleaned : '$base $cleaned';
}
