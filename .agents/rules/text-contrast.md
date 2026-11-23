---
trigger: always_on
---

# 🎨 Text/Icon Color Must Always Contrast Its Background

Every text or icon color must be derived from its actual background — never a hardcoded literal (`Colors.white`, `Colors.black54`, a raw hex, etc.) — unless the background is a non-solid surface (photo, gradient) where no single color exists to compute against.

## The helper

`Color.getSmartColor(BuildContext context)` (defined in `lib/src/helpers/extension.dart`) computes `computeLuminance()` on the color it's called on and returns a contrasting shade derived from `Theme.of(context).colorScheme.onPrimary`. Call it on whatever `Color` the text/icon actually sits on:

```dart
// ✅ CORRECT
Text('Hello', style: TextStyle(color: backgroundColor.getSmartColor(context)));

// ❌ WRONG — breaks as soon as backgroundColor or the theme changes
Text('Hello', style: TextStyle(color: Colors.white));
```

## `CustomElevatedButton` already does this for you

`CustomElevatedButton.getColor()` (`lib/src/widgets/template_widgets.dart`) defaults its icon/text color to `backgroundColor.getSmartColor(context)` whenever no explicit `color:` is passed. **Do not pass a hardcoded `color:`** just to set the icon/text color — it silently overrides this correct default. This was the actual bug in `custom_sliver_app_bar.dart`'s back button (`color: Colors.white`, fixed by removing the override and letting the default apply).

## Scope

This governs **font/icon color only** — shadows, borders, and decorative overlay fills are not in scope.
