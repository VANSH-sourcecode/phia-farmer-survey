/// Dashboard statistics for a staff member's personal view.
///
/// Returned by [DatabaseService.getStaffDashboardStats] and consumed
/// by [StaffDashboard]. All values are non-nullable counts derived
/// from the local database.
class StaffDashboardStats {
  final int total;
  final int drafts;
  final int submitted;
  final int synced;
  final int pendingSync;
  final int todayCount;

  const StaffDashboardStats({
    this.total = 0,
    this.drafts = 0,
    this.submitted = 0,
    this.synced = 0,
    this.pendingSync = 0,
    this.todayCount = 0,
  });
}
