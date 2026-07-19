/// Dashboard statistics for the admin's organisation-wide view.
///
/// Returned by [DatabaseService.getAdminDashboardStats] and consumed
/// by [AdminDashboard]. All values are non-nullable counts derived
/// from the local database.
class AdminDashboardStats {
  final int total;
  final int submitted;
  final int synced;
  final int pendingSync;
  final int failedSync;
  final int todayCount;
  final int weekCount;
  final int monthCount;
  final int activeStaff;
  final int totalVillages;

  const AdminDashboardStats({
    this.total = 0,
    this.submitted = 0,
    this.synced = 0,
    this.pendingSync = 0,
    this.failedSync = 0,
    this.todayCount = 0,
    this.weekCount = 0,
    this.monthCount = 0,
    this.activeStaff = 0,
    this.totalVillages = 0,
  });
}
