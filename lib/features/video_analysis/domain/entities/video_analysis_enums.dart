enum UploadStatus {
  selecting,
  uploading,
  uploaded,
  uploadFailed,
  cancelled,
}

enum SessionStatus {
  draft,
  uploaded,
  queued,
  processing,
  completed,
  failed,
  cancelled,
}

enum JobStatus {
  queued,
  processing,
  completed,
  failed,
  cancelled,
}

enum ConfidenceLevel {
  high,
  medium,
  low,
  insufficientData,
}

enum PrivacyLevel {
  private,
  sharedWithCoach,
  shareableLink,
}

enum CoachReviewStatus {
  none,
  requested,
  inReview,
  completed,
  declined,
}

enum MovementType {
  swing,
  serve,
  run,
  jump,
  kick,
  throwAction,
  dribble,
  fielding,
  stride,
}
