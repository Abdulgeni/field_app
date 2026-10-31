/// Kind of change an outbox row carries.
enum OutboxOpType { create, update, delete }

/// Lifecycle of an outbox row.
enum OutboxStatus { pending, inflight, dead }

/// The kind of domain entity an outbox row, conflict or review item
/// refers to.
enum EntityType { fieldForm, fieldRecord, mediaAsset }

/// Why a value ended up in the conflict history.
enum ConflictOutcome {
  lostByServerTimestamp,
  discardedByReviewer,
  lostToDelete,
}

/// State of a manual review item.
enum ReviewStatus { open, resolved }

/// How a manual review item was resolved.
enum ReviewResolution { keptLocal, keptRemote, custom }

/// Lifecycle of a media asset's upload.
enum MediaStatus { pending, uploading, uploaded, failed }
