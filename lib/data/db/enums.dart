enum OutboxOpType { create, update, delete }

enum OutboxStatus { pending, inflight, dead }

enum EntityType { fieldForm, fieldRecord, mediaAsset }

enum ConflictOutcome {
  lostByServerTimestamp,
  discardedByReviewer,
  lostToDelete,
}

enum ReviewStatus { open, resolved }

enum ReviewResolution { keptLocal, keptRemote, custom }

enum MediaStatus { pending, uploading, uploaded, failed }
