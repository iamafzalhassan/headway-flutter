# Headway

Personal, ad-free Android news reader. It pulls public RSS and Atom feeds on the
phone itself into five tabs: Tech, Entertainment (movies and TV, no music),
Gaming, Conspiracy and Geopolitics. A mute-words filter hides promos, deals and
tips filler; duplicates are dropped by normalised link and merged by similar
headline. Unread stories carry a NEW tag and tabs show unread counts, so the
owner can catch up on open. There are no notifications. A tap opens the story
screen, which shows the full article (or the feed summary when a source gives
no article), shares the story's link, and swipes left and right through
the tab's stories in feed order. There is no backend, no account, no API key
and no running cost.
Clean-architecture layering with `flutter_bloc` cubits, `get_it` for injection,
`dartz` for error handling and `sqflite` for local storage.

Design and plan documents live outside the repo, in
`C:\Users\AfzalHassan\Desktop\Headway\`. Never create docs, specs, plans or
notes inside the project. `CLAUDE.md` is the only markdown file in the repo.

Headway is a personal project. It is never published, so the
`com.example.headway` package and application id stay as they are.

## Commands

Claude runs these:

```bash
flutter analyze
dart format lib
```

The developer runs these. Claude never does:

```bash
flutter run
flutter build apk
```

Tool side effects to undo after running them:

- `flutter analyze` may rewrite `analysis_options.yaml` ("Upgrading
  analysis_options.yaml to exclude build and platform directories"). Revert it.
- `flutter analyze` runs an implicit `pub get`, which rewrites `pubspec.lock`
  when the installed Flutter SDK is older than the one the lock was resolved
  with. Revert any downgrade. A dependency downgrade is never part of a
  formatting or ordering change.
- The Flutter SDK lives under a path with an apostrophe (`Flutter SDK's`), which
  breaks native-asset build hooks on Windows. `dependency_overrides` pins
  `path_provider_foundation` to 2.5.1, the newest version without
  `objective_c`. Keep that pin, and never add a package that ships a
  `hook/build.dart`.
- `dart format` reformats files that were not touched. Revert those so only
  edited files carry formatting changes.

## Data rules

- Feeds are fetched with `http` and parsed by hand with `package:xml` (RSS 2.0
  and Atom). No feed-parsing package. Feeds are requested with a desktop
  browser identity (GSMArena loops between its mobile and desktop sites
  otherwise); article pages use the mobile one.
- Summaries come from the feed. When a feed item has no summary or a very short
  one, the article page's `og:description` / `meta description` is used and
  cached. A feed item with no image takes the page's `og:image` the same way.
  Stories that still need these are picked from the database after each
  refresh (newest first, `FeedCatalog.maxPageFetches` at a time), and each is
  tried once (`details_checked`). No AI summarisation.
- Feeds and pages are decoded by `Charset` (`lib/core/utils/charset.dart`),
  which honours a declared Windows-1252 / Latin-1 charset and otherwise reads
  UTF-8. Feed bodies are capped like pages, and a timed-out request is
  aborted.
- Full articles load when a story is opened, never during refresh. The page is
  downloaded once, cleaned by `ArticleExtractor`
  (`lib/domain/services/article_extractor.dart`, hand-written on
  `package:html`) and saved in the story's `article` column; an empty value
  means "not available from this source" and is retried once
  `FeedCatalog.articleRetryInterval` has passed since `article_failed_at`.
  Under 500 characters of paragraph text counts as a failure, and the summary
  stays. Google News links are skipped.
- Mute words match whole words or phrases in the headline only, so a word
  like "deal" in "Iran nuclear deal" is never hidden by a promo filter. Default
  mute words are promo phrases, not single common words.
- Default sources and the default mute words live in `FeedCatalog`
  (`lib/domain/entities/feed_catalog.dart`). Pages and cubits never hard-code a
  source, a category or a mute word.
- SQL lives in `lib/data/queries/`, one `abstract final class XQueries` per
  repository, one query per line on its declaration line, never split into
  adjacent pieces. That folder has its own `analysis_options.yaml` with a wide
  `page_width`, so the formatter never breaks a query. Table and column names
  come from `DatabaseSchema` (`lib/data/datasources/database_schema.dart`).
- The feed shows nothing published before the local day the app was first
  opened (`installed_at` in the settings table), on top of the retention
  window. Bookmarked stories are exempt.
- Database upgrades (`AppDatabase._upgrade`, version in `DatabaseSchema`) add
  only what is new: new columns, new default sources with `INSERT OR IGNORE`,
  and only the mute words named for that version (such as
  `FeedCatalog.muteWordsAddedInVersion3`). An upgrade never restores a default
  the owner removed.
- Times are stored as UTC milliseconds since epoch and shown relative ("2h
  ago") only at the edge, through one shared formatter.

## Hard constraints

- **No code generation.** No `freezed`, `json_serializable`, `build_runner`,
  `drift`, `isar`, `hive` adapters. Write `toMap` / `fromMap` / `copyWith` by
  hand.
- **No comments anywhere in the project.** No `//`, no `///`, no `/* */`, no
  section header comments in Dart, and no comments in Gradle, Kotlin, XML, YAML
  or properties files either. Names carry the meaning. See §4a below.
- **Claude never runs or tests the app. The developer does all testing.**
  Do not run `flutter test`, `flutter run`, `flutter build`, `flutter drive`,
  `adb`, gradle, or an emulator, not to "verify", not to "check it works", not
  once at the end. Claude runs `flutter analyze` and `dart format` only.
  Report what was changed and let the developer run it.
- **Avoid line breaks.** Keep a statement on one line wherever `dart format` at
  `page_width: 240` allows.
- **Spacing is tokenised.** Every padding, gap, size, icon size, border width,
  image size and radius comes from `AppSpacing` or `AppRadius` in
  `lib/core/theme/app_spacing.dart`, on a 4pt grid. Never a bare number in a
  widget; a new size is added as a named token first. Font sizes, line heights
  and opacities are not spacing and stay where they are.
- **Colours are tokenised.** Every colour comes from `AppColors` in
  `lib/core/theme/app_colors.dart`, for both the light and the dark palette; a
  new colour is added there first.
- **Font is SF Pro Display** (`SFProDisplay`), the same as the other projects.
  Do not introduce another font.
- **Loading content shows a skeleton, never a spinner.** A skeleton mirrors the
  real component exactly: the same widget tree, widths, heights, radii and
  spacing, with text lines sized from the real `TextStyle` (`Skeleton.text`).
  Build them from `Skeleton` (`lib/presentation/widgets/skeleton.dart`), as
  `StoryRowSkeleton` and `HeroStorySkeleton` do. A control whose size comes
  from Material (chip, switch, text field, button) is the real widget wrapped
  in `SkeletonPulse` with its label made transparent, as `SettingsSkeleton`
  does, never a guessed box. Network images pulse as a skeleton until they
  arrive. A skeleton group shares one pulse. Never use
  `CircularProgressIndicator` or `LinearProgressIndicator`.
- **Nothing shifts after load.** A control that appears only once data arrives
  keeps its space from the first frame (`Visibility` with `maintainSize`, not
  interactive while hidden), as "Mark all read" does.
- **Stale feeds load behind a skeleton.** When the last refresh is older than
  `FeedCatalog.refreshInterval`, opening or resuming the app shows skeletons
  until the fresh stories arrive; cached stories never swap silently under the
  owner. Pull-to-refresh keeps the list on screen. The page-details fill
  afterwards updates rows in place without a skeleton.
- **Single-line text never wraps.** Set `maxLines` with `TextOverflow.ellipsis`
  on every headline, source name and label, so a long value never pushes a row
  out of alignment.
- **Launcher icon and splash are native Android resources, no packages.** The
  icon is the full "Headway." wordmark on paper as an adaptive icon
  (`mipmap-anydpi-v26`, kept inside the 66dp safe zone, with a `monochrome`
  layer for themed icons and a `mipmap/ic_launcher.xml` fallback for API
  24–25). The splash shows the full "Headway." wordmark on paper, or on
  true black in dark mode, through `windowSplashScreen*` in `values-v31` and
  `values-night-v31` and `launch_background.xml` below API 31. The letter shapes
  are vector paths taken from `SFProDisplay-Bold.otf`, with the dot sized,
  spaced and lifted exactly as the in-app `Wordmark` draws it; colours live in
  `res/values/colors.xml` and `res/values-night/colors.xml`. Never add
  `flutter_launcher_icons` or `flutter_native_splash`.
- **Sharing is native, no packages.** The story screen's share button sends the
  story's link (headline as the subject) to `LinkShare`
  (`lib/core/platform/link_share.dart`), a `MethodChannel` that
  `MainActivity.kt` answers with a `text/plain` `ACTION_SEND` chooser. No
  screenshot, no file. Never add `share_plus` for this. Kotlin catches every
  exception, so a failed share returns false and the app shows a message; it
  never crashes.
- **The story screen is one pager for the whole list.** `StoryPage` owns the
  per-story state that must survive swiping: one `ArticleCubit` per link
  (created once, closed in `dispose`), the bookmark changes made on screen, and
  the set of stories already marked read. Pages never rebuild that state from
  the list they were opened with.
- **Android only, phone only, portrait only.** No iOS folder, no web, no
  platform branching for Cupertino, no tablet layouts.
- **No ads, trackers or analytics.** No package that phones home. Network
  traffic is the feeds, their images, the summary and image fallback, and the
  article page of a story the owner opens.
- **No tests.** The project has no `test/` folder and no test files. Do not
  write unit, widget or integration tests, and do not add test packages.
- Every class follows the member ordering below.

## Layering

1. `presentation/` never touches `data/`, only `domain/` through cubits.
2. Cubits never import `BuildContext`.
3. `domain/` never imports `package:flutter/material.dart`.
4. Imports are `package:headway/...`, never relative.

## Look and feel

Editorial, after the "Meridiano" news concept: quiet, typographic, image-led.

- Light palette is warm paper (off-white canvas, near-black ink); dark palette
  is true black with off-white ink. The app follows the system setting.
- One accent colour, a news red, used sparingly: the selected tab underline, the
  tab unread counts, the NEW pill, the dot in the wordmark, a saved bookmark,
  category eyebrows and numbered markers. Never for large fills.
- Category tabs are text with a small red unread count after the name and a
  short red underline on the selected one. Under the tabs sit the "All" and
  "Unread (N)" pills and "Mark all read".
  Selected and unselected tab labels share one `TextStyle` (`titleMedium`),
  differing only in colour, so a label never grows while the tab animates.
- Each tab opens with a hero story (full-bleed image, dark gradient, large bold
  headline over it), then a list of rows: square thumbnail centred on the row,
  an uppercase eyebrow line (`NEW · SOURCE · 2H AGO`), a bold headline of up to
  three lines, a bookmark icon.
- The story screen's image fills the app bar and collapses into a plain bar on
  scroll; the bar's icons are white over the image and ink once collapsed. The
  "Open original" button is pinned at the bottom with a fade above it while
  more text sits below. There is no fade at the top.
- App bar icons (home and story) are `AppSpacing.iconLg` in ink; icons inside
  rows are `AppSpacing.iconMd` in the muted colour. The story bar carries
  share (`Icons.share_outlined`) then bookmark.
- Section labels are small uppercase with letter spacing.
- Scroll bars are hidden app-wide.

---

# Dart member ordering convention

Apply this to every Dart/Flutter class. When asked to apply it to existing code,
reorder and re-space only — never change logic, names, or behaviour.

## 1. Member order within a class

1. `static const`
2. `static final`
3. `static` (mutable)
4. `final` instance fields
5. `late final` instance fields
6. mutable instance fields
7. nullable mutable fields
8. constructors — default, then named, then factories
9. getters and setters
10. public methods
11. private methods (`_foo`)
12. **overrides, last** — lifecycle first, in run order (`initState`,
    `didChangeDependencies`, `didUpdateWidget`, `dispose`); then other
    overridden getters (sorted by §2) and methods (by name); then `==` and
    `hashCode` adjacent; then `toString`; then `build` at the very bottom

**Placement rules:**

- Visibility never moves a field between groups 1–7. A `_private` field stays
  in its group; visibility only splits methods (10–11).
- Static methods sit with the methods of their visibility (10–11).
- Abstract methods lead their visibility group — they have no body, so no call
  order.
- A getter and setter for the same name stay adjacent, getter first. Setter-only
  accessors go after all getters.
- **Override getters** with no conventional position (`props`, `stringify`)
  sort by §2 on their return type — so `bool get stringify` before
  `List<Object?> get props`.

**Widget-class exception:** in a `StatefulWidget` / `StatelessWidget`, the
`const` constructor comes *first* — ahead of the statics as well as the fields —
then `static const`, then the fields, then `createState()`. This is standard
Flutter style and overrides rule 1.

**The exception is for widgets only.** A `TextInputFormatter`, `CustomPainter`,
`Notifier`, `State`, `Cubit`, repository or any other plain class keeps rule 1
order: statics and fields first, constructor after them. Having a `const`
constructor does not make a class a widget.

## 2. Field ordering inside each group

Sort by **type tier**, then **type name**, then **variable name**.

**Tier order:**

1. **Primitives** — `bool`, `double`, `int`, `num`, `String`
2. **Collections** — `Iterable`, `List`, `Map`, `Set`
3. **Everything else** — records, `BigInt`, `DateTime`, `Duration`, `dynamic`,
   `Function`, `Object`, `RegExp`, `Runes`, `Symbol`, enums, typed-data,
   Flutter types, and all project model classes

**Within a tier:**

- Type name alphabetical, case-insensitive.
- Then variable name alphabetical, case-insensitive.
- Ignore the leading `_` when sorting private fields.
- A nullable type sits immediately after its non-nullable base
  (`String?` right after `String`), with no blank line between them — see §4.
- Sort on the **full type string**, so type arguments break ties.
  `List<int>` before `List<String>`.
  **`Animation<double>` before `AnimationController`** — `<` sorts before `C`.
  This one is counterintuitive; expect to correct it in review.
- Records start with `(` — place them first in tier 3.
- `dynamic` and `Null` have no nullable counterpart (`dynamic?` is invalid).
- `Never` and `void` cannot be field types.

## 3. Method ordering

**Fields sort by type. Methods sort by call order.**

Within each visibility group, place methods in four steps:

1. **Construction** — methods called while the object is constructed
   (constructor bodies, initializer lists, field initializers), in the order
   first called.
2. **Entry points** (public group only) — methods never called inside the class,
   in name order.
3. **Called methods** — methods called from other members, ordered by their
   last call site, reading the class top to bottom.
4. **Unused** (private group only) — methods never called inside the class, in
   name order.

**Refinements:**

- A method called by another method of its own group goes directly after that
  caller — after the last one, if several call it. Several such helpers follow
  their caller in the order it first calls them.
- Passing a method by reference counts as a call (`onPressed: save`,
  `addListener(_onTextChanged)`, `every(_isValidSku)`).

Getters sort by §2, like fields — they have no call order.

This is a judgment call, not a mechanical rule, so two reviewers may order the
same class differently. Accepted: reading order beats sortability for methods.

## 4. Blank lines

- One blank line between each distinct **type** in the field block.
- Fields of the *same* type sit together with no break between them.
- A type and its nullable counterpart form **one block** — no blank line between
  `final String label;` and `final String? prefixText;`. This is the single case
  where distinct types sit together, and it overrides the rule above.
- Single-line getters follow the same rule: the same return type sits together,
  a blank line marks a change.
- Every other member — constructors, setters, methods, multi-line getters — gets
  one blank line above and below.
- One blank line always separates two groups.
- **No** blank lines inside parameter lists, map literals, or argument lists.

**No section headers.** The source carries no comments (§4a), so group
boundaries are marked by the blank lines alone.

### 4a. Comments

**No comments in Dart source.** No `//`, no `///`, no block comments, no doc
comments, no section header comments. The ordering, the type, and the name carry
the meaning. A comment explaining *what* the code does is a sign the code needs
renaming, not annotating.

The single exception is a tool directive the analyzer or formatter requires
(`// ignore:`, `// ignore_for_file:`, `// dart format off`), which must use the
`//` form because the tools reject the block form. Use one only when there is no
way to satisfy the tool in code.

## 5. Compactness

- Methods, getters, setters, and functions whose body is a single expression or
  `return` always use `=>` — including `build`.
- Function literals use `=>` when their single expression fits on one line;
  otherwise they keep a block body.
- Multi-statement bodies stay expanded — `dart format` re-expands them anyway.
- Introduce no line break that `dart format` would not require at 240 columns
  (§9). Never hand-join past 240 — `dart format` splits it straight back. Never
  hand-split either: the Dart 3.7+ tall formatter ignores trailing commas and
  rejoins anything that fits, so a trailing comma is not a way to force a break.

## 6. Widget properties at call sites

Named arguments are alphabetical, with two exceptions:

- `key` always first.
- `child` / `children` always last.

Example: `controller`, `decoration`, `enabled`, `focusNode`, `maxLines`, then
`child`.

This covers every named-argument call — widgets, framework classes
(`AnimationController(duration: …, vsync: this)`), and helpers — except the
mirrored lists in §7.

A `builder` callback (`BlocBuilder`, `BlocConsumer`, `BlocSelector`,
`LayoutBuilder`) goes last with `child`, after `buildWhen`, `listener`,
`listenWhen` and `selector`, as in the MMF project.

## 7. Mirrored lists stay consistent

Constructor parameters, `copyWith` parameters, `props`, `toJson` map keys, and
`fromJson` arguments follow the **same flat tier + type + name order** as the
fields they mirror.

- Sort on the **mirrored field's type**, not the serialised type — `placedAt`
  sorts as `DateTime` in `toJson` even though it becomes a string.
- The sort is flat across groups — final and mutable fields interleave by type.
- A parameter with no matching field (e.g. `copyWith`'s `clearMessages`) sorts
  into its type group by name like any other.

**Widget constructors are the trap.** Flutter habit is to list every `required`
parameter first and then the optionals alphabetically. Do not. The parameter
list mirrors the field block, so `required` and optional parameters interleave:

```dart
const AppTextField({super.key, this.autofocus = false, required this.label, this.prefixText, required this.controller});

final bool autofocus;

final String label;
final String? prefixText;

final TextEditingController controller;
```

`super.key` is the one exempt parameter — it stays first. Reordering named
parameters never changes a call site, so this is always safe to correct.

## 8. Known trade-offs (accepted)

- `hashCode` is a getter but lives with the overrides, next to `==`.
- `toJson` key order is driven by Dart types, not JSON readability — `id` will
  not be first. Fine for machine-only payloads.
- `initState` sits near the bottom of a long `State` class even though it runs
  first.
- An expression-bodied `build` is less common in Flutter code than a block body
  with `return`.
- Alphabetical ordering splits semantically related fields
  (`marginTop` / `paddingTop`).
- Constructor parameter lists interleave `required` and optional parameters,
  which reads oddly beside ordinary Flutter code. §7 wins anyway.
- A single-use private helper may sit at the bottom of the private group rather
  than directly under its caller. §3 is a judgment call — do not "fix" these.

## 9. Tooling

- No Dart lint enforces field ordering — this is a team convention, upheld in
  review.
- IDE "Sort Members" (VS Code Dart plugin, Android Studio) uses a different
  scheme. Disable it or do not run it.
- The formatter width and the import lint are set in `analysis_options.yaml`.
  `directives_ordering` keeps imports in `dart:`, `package:`, relative order;
  `slash_for_doc_comments` is off, because §4a bans doc comments outright:

```yaml
formatter:
  page_width: 240

linter:
  rules:
    directives_ordering: true
    slash_for_doc_comments: false
```

## 10. Starting point

Headway is written to this convention from its first line. A violation in
`lib/` is a regression to fix, not legacy to leave alone.
