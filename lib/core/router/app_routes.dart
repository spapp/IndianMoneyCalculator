abstract final class AppRoutes {
  static const dashboard = '/';
  static const history = '/history';
  static const settings = '/settings';

  /// [stored] opens a past calculation with its own inputs.
  static String calculator(String slug, {int? stored}) =>
      '/calculator/$slug${stored == null ? '' : '?stored=$stored'}';
}
