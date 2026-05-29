# Global components catalog

Reusable, adaptive widgets in `lib/app/global_widgets/`. **Reuse these before building new
UI.** Every one is demonstrated live in the in-app **Components** tab
(`modules/components_gallery`). Import with `package:venturo_skeleton/app/global_widgets/...`.

---

## Page shell

### `AdaptiveScaffold`
Material `Scaffold`+`AppBar` on Android, `CupertinoPageScaffold`+`CupertinoNavigationBar` on iOS.
```dart
AdaptiveScaffold(
  title: 'Products',
  actions: [IconButton(icon: Icon(AdaptiveIcons.search), onPressed: ...)],
  body: ...,
)
```
> iOS HIG has no FAB — `floatingActionButton` is ignored on iOS; put actions in `actions`.

### `AdaptiveBottomNav`
CupertinoTabBar vs Material `NavigationBar`. Drive from a reactive index + `IndexedStack`.
```dart
AdaptiveBottomNav(
  currentIndex: c.tabIndex.value,
  onTap: c.changeTab,
  items: [AdaptiveNavItem(icon: AdaptiveIcons.bag, label: 'Products'), ...],
)
```

## Buttons

### `AppButton`
Variants: `primary` (default), `secondary`, `outline`, `text`, `danger`. Sizes: `normal`, `small`.
Native press feedback (CupertinoButton fade / Material ripple). Built-in loading + double-tap guard.
```dart
AppButton(label: 'Save', onPressed: c.save);
AppButton(label: 'Delete', variant: AppButtonVariant.danger, onPressed: c.delete);
Obx(() => AppButton(label: 'Sign in', loading: c.isBusy, onPressed: c.submit));
AppButton(label: 'Filter', expand: false, size: AppButtonSize.small, onPressed: ...);
```

## Inputs

### `AppTextField`
Labelled, validated field (wraps `AdaptiveTextField` in a `FormField`). Auto password toggle.
```dart
AppTextField(
  controller: c.emailController,
  label: 'Email',
  prefixIcon: Icons.mail_outline,
  keyboardType: TextInputType.emailAddress,
  validator: Validators.email,
);
```
Use inside a `Form(key: c.formKey, child: ...)` and call `c.formKey.currentState!.validate()`.

### `SearchField`
Native search input (CupertinoSearchTextField / Material). `onChanged` is debounced.
```dart
SearchField(hint: 'Search products', onChanged: c.onSearchChanged);
```

### `AdaptiveTextField`
The raw input box (no label/validation). Prefer `AppTextField` unless you need the primitive.

## Selection & sheets

### `SelectionBottomSheet` — single / multi with search ⭐
```dart
// Single (returns the value or null):
final city = await SelectionBottomSheet.single<String>(
  title: 'City',
  options: cities.map((c) => SelectOption(value: c, label: c)).toList(),
  selected: current,
);

// Multi (returns the list, or null if dismissed):
final tags = await SelectionBottomSheet.multiple<int>(
  title: 'Tags',
  options: tagOptions,           // List<SelectOption<int>>
  selected: selectedIds,
);
```
`SelectOption` supports `subtitle`, `icon`, `imageUrl`, `enabled`.

### `AppBottomSheet`
Base modal (drag handle, optional title bar, keyboard-aware). Build custom sheets on this.
```dart
final result = await AppBottomSheet.show<T>(title: 'Title', child: MyContent());
```

### `ConfirmSheet`
```dart
final ok = await ConfirmSheet.show(title: 'Discard changes?', destructive: true);
```

## Dialogs & action sheets (adaptive)

### `AppDialog`
```dart
final ok = await AppDialog.confirm(title: 'Delete?', message: '...', destructive: true);
await AppDialog.alert(title: 'Done', message: 'Saved.');
```

### `AppActionSheet`
```dart
AppActionSheet.show(
  title: 'Choose',
  items: [
    AppActionSheetItem(label: 'Share', icon: Icons.share, onTap: ...),
    AppActionSheetItem(label: 'Delete', destructive: true, onTap: ...),
  ],
);
```

## Pickers (adaptive)

### `AppDatePicker` (single)
```dart
final date = await AppDatePicker.show(initial: DateTime.now());
```

### `AppDateRangePicker` ⭐
Material range calendar on Android; a Cupertino Start/End picker on iOS.
```dart
final range = await AppDateRangePicker.show(initial: current);
```

## State placeholders

### `AppStateView`
Switches on `ViewStatus` → loading / empty / error / content. Wrap in `Obx`.
```dart
Obx(() => AppStateView(
  status: c.status.value,
  errorMessage: c.errorMessage.value,
  onRetry: c.load,
  loadingWidget: const MySkeleton(),
  builder: () => MyContent(),
));
```
Individual pieces are also usable: `LoadingView`, `EmptyView`, `ErrorView`.

## Feedback

### `AppSnackbar`
Context-free (callable from controllers).
```dart
AppSnackbar.success('Saved');
AppSnackbar.error(e.message);
AppSnackbar.info('Heads up');
AppSnackbar.warning('Careful');
```

## Layout & misc

| Widget            | Purpose                                             |
|-------------------|-----------------------------------------------------|
| `AppCard`         | Bordered surface, optional tap ripple               |
| `SectionHeader`   | Title row with optional trailing action             |
| `AppChip`         | Filter/tag pill (selected state, optional delete)   |
| `Gap(size)`       | Square spacer for Row/Column                         |
| `AdaptiveListTile`| CupertinoListTile / ListTile                        |
| `AdaptiveSwitch`  | Platform switch (brand-colored)                     |
| `AdaptiveLoader`  | Platform spinner                                    |
| `AdaptiveRefresh` | Pull-to-refresh (`onRefresh`, scrollable `child`)   |
| `ShimmerLoading` + `ShimmerBox` | Skeleton placeholders                 |
| `AppNetworkImage` | Cached image with shimmer placeholder + error       |
| `AdaptiveIcons`   | Platform-correct icon glyphs                        |

## Adding a new global component

1. Put it in the right `global_widgets/<group>/` folder.
2. If it differs per platform, branch on `AppPlatform.isCupertino` (see `docs/ADAPTIVE_UI.md`).
3. Use `AppColors`/`AppSizes`/`context.textTheme` — no magic values.
4. Add a demo to the Components gallery so it stays discoverable.
