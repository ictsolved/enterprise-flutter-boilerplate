// Generated localization constants
// Do not modify this file directly. It is generated from JSON locale files.
//
// To regenerate: flutter pub run build_runner build

import 'package:flutter/material.dart';
import 'localization_service.dart';

class AppLocalizations {
  static const String commonOk = 'common.ok';
  static const String commonCancel = 'common.cancel';
  static const String commonSave = 'common.save';
  static const String commonDelete = 'common.delete';
  static const String commonEdit = 'common.edit';
  static const String commonAdd = 'common.add';
  static const String commonRemove = 'common.remove';
  static const String commonLoading = 'common.loading';
  static const String commonError = 'common.error';
  static const String commonSuccess = 'common.success';
  static const String commonWarning = 'common.warning';
  static const String commonInfo = 'common.info';
  static const String navHome = 'nav.home';
  static const String navSettings = 'nav.settings';
  static const String navProfile = 'nav.profile';
  static const String navBack = 'nav.back';
  static const String authLogin = 'auth.login';
  static const String authLogout = 'auth.logout';
  static const String authSignUp = 'auth.sign_up';
  static const String authForgotPassword = 'auth.forgot_password';
  static const String authEmail = 'auth.email';
  static const String authPassword = 'auth.password';
  static const String authConfirmPassword = 'auth.confirm_password';
  static const String validationRequired = 'validation.required';
  static const String validationInvalidEmail = 'validation.invalid_email';
  static const String validationPasswordTooShort = 'validation.password_too_short';
  static const String validationPasswordsDontMatch = 'validation.passwords_dont_match';
  static const String errorNetwork = 'error.network';
  static const String errorServer = 'error.server';
  static const String errorUnknown = 'error.unknown';
  static const String errorNoInternet = 'error.no_internet';
  static const String errorTimeout = 'error.timeout';
  static const String messageWelcome = 'message.welcome';
  static const String messageGoodbye = 'message.goodbye';
  static const String messageDataSaved = 'message.data_saved';
  static const String messageDataDeleted = 'message.data_deleted';
  static const String messageUserGreeting = 'message.user_greeting';
  static const String messageItemCount = 'message.item_count';
  static const String featuresPostsTitle = 'features.posts.title';
  static const String featuresPostsLoading = 'features.posts.loading';
  static const String featuresPostsEmpty = 'features.posts.empty';
  static const String featuresPostsError = 'features.posts.error';
  static const String featuresPostsCreate = 'features.posts.create';
  static const String featuresPostsEdit = 'features.posts.edit';
  static const String featuresPostsDelete = 'features.posts.delete';
  static const String featuresPostsDeleteConfirm = 'features.posts.delete_confirm';
  static const String featuresDashboardWelcome = 'features.dashboard.welcome';
  static const String featuresDashboardStatsTotalUsers = 'features.dashboard.stats.total_users';
  static const String featuresDashboardStatsActiveToday = 'features.dashboard.stats.active_today';
  static const String settingsProfileTitle = 'settings.profile.title';
  static const String settingsProfileName = 'settings.profile.name';
  static const String settingsProfileEmail = 'settings.profile.email';
  static const String settingsNotificationsTitle = 'settings.notifications.title';
  static const String settingsNotificationsPushEnabled = 'settings.notifications.push_enabled';
  static const String settingsNotificationsEmailUpdates = 'settings.notifications.email_updates';
}

/// Type-safe localization extension
extension LocalizationExtension on BuildContext {
  /// Get localized string with compile-time safety
  String tr(String key, [Map<String, String>? args]) {
    return _tr(key, args);
  }

  /// Get pluralized string with compile-time safety
  String plural(String key, int count, [Map<String, String>? args]) {
    return _plural(key, count, args);
  }

  // Common translations with autocomplete
  String get ok => tr(AppLocalizations.commonOk);
  String get cancel => tr(AppLocalizations.commonCancel);
  String get save => tr(AppLocalizations.commonSave);
  String get delete => tr(AppLocalizations.commonDelete);
  String get edit => tr(AppLocalizations.commonEdit);
  String get add => tr(AppLocalizations.commonAdd);
  String get remove => tr(AppLocalizations.commonRemove);
  String get loading => tr(AppLocalizations.commonLoading);
  String get error => tr(AppLocalizations.commonError);
  String get success => tr(AppLocalizations.commonSuccess);
  String get warning => tr(AppLocalizations.commonWarning);
  String get info => tr(AppLocalizations.commonInfo);

  // Navigation
  String get home => tr(AppLocalizations.navHome);
  String get settings => tr(AppLocalizations.navSettings);
  String get profile => tr(AppLocalizations.navProfile);
  String get back => tr(AppLocalizations.navBack);

  // Authentication
  String get login => tr(AppLocalizations.authLogin);
  String get logout => tr(AppLocalizations.authLogout);
  String get signUp => tr(AppLocalizations.authSignUp);
  String get forgotPassword => tr(AppLocalizations.authForgotPassword);
  String get email => tr(AppLocalizations.authEmail);
  String get password => tr(AppLocalizations.authPassword);
  String get confirmPassword => tr(AppLocalizations.authConfirmPassword);

  // Validation
  String get required => tr(AppLocalizations.validationRequired);
  String get invalidEmail => tr(AppLocalizations.validationInvalidEmail);
  String get passwordTooShort => tr(AppLocalizations.validationPasswordTooShort);
  String get passwordsDontMatch => tr(AppLocalizations.validationPasswordsDontMatch);

  // Errors
  String get network => tr(AppLocalizations.errorNetwork);
  String get server => tr(AppLocalizations.errorServer);
  String get unknown => tr(AppLocalizations.errorUnknown);
  String get noInternet => tr(AppLocalizations.errorNoInternet);
  String get timeout => tr(AppLocalizations.errorTimeout);

  // Messages
  String welcome({required String appName}) =>
      tr(AppLocalizations.messageWelcome, {'appName': appName});
  String get goodbye => tr(AppLocalizations.messageGoodbye);
  String get dataSaved => tr(AppLocalizations.messageDataSaved);
  String get dataDeleted => tr(AppLocalizations.messageDataDeleted);
  String userGreeting({required String name}) =>
      tr(AppLocalizations.messageUserGreeting, {'name': name});
  String itemCount({required String count}) =>
      tr(AppLocalizations.messageItemCount, {'count': count});

  // Feature-specific
  String get postsTitle => tr(AppLocalizations.featuresPostsTitle);
  String get postsLoading => tr(AppLocalizations.featuresPostsLoading);
  String get postsEmpty => tr(AppLocalizations.featuresPostsEmpty);
  String get postsError => tr(AppLocalizations.featuresPostsError);
  String get postsCreate => tr(AppLocalizations.featuresPostsCreate);
  String get postsEdit => tr(AppLocalizations.featuresPostsEdit);
  String get postsDelete => tr(AppLocalizations.featuresPostsDelete);
  String get postsDeleteConfirm => tr(AppLocalizations.featuresPostsDeleteConfirm);
  String get dashboardWelcome => tr(AppLocalizations.featuresDashboardWelcome);
  String get dashboardStatsTotalUsers => tr(AppLocalizations.featuresDashboardStatsTotalUsers);
  String get dashboardStatsActiveToday => tr(AppLocalizations.featuresDashboardStatsActiveToday);
}

/// Global helper functions for localization
String _tr(String key, [Map<String, String>? args]) {
  return LocalizationService().translate(key, args);
}

String _plural(String key, int count, [Map<String, String>? args]) {
  return LocalizationService().plural(key, count, args);
}
