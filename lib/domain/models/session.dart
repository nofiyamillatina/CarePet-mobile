class SessionRestoreResult {
  const SessionRestoreResult({
    required this.isAuthenticated,
    this.sessionExpired = false,
  });

  final bool isAuthenticated;
  final bool sessionExpired;
}
