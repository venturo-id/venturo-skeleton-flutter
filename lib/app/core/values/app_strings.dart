/// User-facing copy. Centralised so it's easy to review wording and to migrate
/// to real localisation (.arb / GetX translations) later without hunting
/// through widgets. Keep ALL hard-coded UI text out of views — put it here.
class AppStrings {
  AppStrings._();

  static const String appName = 'Venturo Skeleton';

  // Generic states
  static const String loading = 'Loading…';
  static const String emptyTitle = 'Nothing here yet';
  static const String emptyMessage = 'There is no data to show right now.';
  static const String errorTitle = 'Something went wrong';
  static const String retry = 'Try again';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String done = 'Done';
  static const String save = 'Save';
  static const String search = 'Search';
  static const String selectAll = 'Select all';
  static const String clear = 'Clear';
  static const String apply = 'Apply';

  // Auth
  static const String signIn = 'Sign in';
  static const String signOut = 'Sign out';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String signInSubtitle =
      'Welcome back! Please sign in to continue.';

  // Logout confirm
  static const String logoutTitle = 'Sign out?';
  static const String logoutMessage =
      'You will need to sign in again to continue.';

  // Connectivity
  static const String noInternetConnection = 'Tidak ada koneksi internet';
}
