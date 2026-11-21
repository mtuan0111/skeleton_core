import 'package:flutter/material.dart';

abstract class SettingEvent {}

class LoadData extends SettingEvent {}

class ChangedThemeMode extends SettingEvent {
  final ThemeMode themeMode;

  ChangedThemeMode({required this.themeMode});
}

class ChangedVol extends SettingEvent {
  final int vol;

  ChangedVol({required this.vol});
}

class ChangedIsVibrate extends SettingEvent {
  final bool isVibrate;

  ChangedIsVibrate({required this.isVibrate});
}

/// Toggles mute on/off without changing the persisted [vol].
/// When unmuting, [vol] is restored to the last set value.
class ToggleMute extends SettingEvent {}

class ChangedFontSize extends SettingEvent {
  final int fontSize;

  ChangedFontSize({required this.fontSize});
}

class ChangedNumberOfTopBoard extends SettingEvent {
  final int numberOfTopBoard;

  ChangedNumberOfTopBoard({required this.numberOfTopBoard});
}

class ChangedLocale extends SettingEvent {
  final String locale;

  ChangedLocale({required this.locale});
}

class ChangedOnlyShowMyRecorded extends SettingEvent {
  final bool onlyShowMyRecorded;

  ChangedOnlyShowMyRecorded({required this.onlyShowMyRecorded});
}

/// Forces a specific [ThemeType] (by its enum name, e.g. `'nextChristmas'`)
/// as the active seasonal theme, independent of date-based auto-switching.
/// Pass `''` to clear the override and return to the host app's default.
class ChangedThemeOverride extends SettingEvent {
  final String themeOverride;

  ChangedThemeOverride({required this.themeOverride});
}

/// Atomically resets every persisted field back to [BaseSettingModel]'s
/// defaults in a single emit.
///
/// Prefer this over dispatching several individual `Changed*` events
/// together for a "restore defaults" action: each `Changed*` event is its
/// own `on<E>()` subscription, so sibling event types have no ordering
/// guarantee relative to each other — a later-committing sibling can read
/// `state` before an earlier one's emit and overwrite it. A single event
/// with one `copyWith` call sidesteps that race entirely.
class RestoreSettingsDefaults extends SettingEvent {}
