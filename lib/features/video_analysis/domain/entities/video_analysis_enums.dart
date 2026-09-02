enum VideoVisibility {
  private,
  coachShared,
  teamShared,
}

enum PlayerVideoStatus {
  uploading,
  uploaded,
  processing,
  analyzing,
  completed,
  failed,
  deleted,
}

enum JobStatus {
  queued,
  processing,
  completed,
  failed,
  cancelled,
}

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

enum PrivacyLevel {
  private,
  sharedWithCoach,
  shareableLink,
}

enum VideoAccessRole {
  owner,
  coach,
  teamMember,
}

enum VideoAccessStatus {
  active,
  revoked,
  expired,
}

enum CoachReviewStatus {
  none,
  requested,
  inReview,
  completed,
  declined,
}

enum ConfidenceLevel {
  high,
  medium,
  low,
  insufficientData,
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
  pass,
  shot,
  goal,
  stroke,
}
