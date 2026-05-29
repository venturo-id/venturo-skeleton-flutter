/// The page-level UI status driven by [BaseController]. The `AppStateView`
/// widget switches on this to render the right placeholder (loading / empty /
/// error) or your content.
enum ViewStatus {
  idle,
  loading,
  success,
  empty,
  error;

  bool get isIdle => this == ViewStatus.idle;
  bool get isLoading => this == ViewStatus.loading;
  bool get isSuccess => this == ViewStatus.success;
  bool get isEmpty => this == ViewStatus.empty;
  bool get isError => this == ViewStatus.error;
}
