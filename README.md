# Headway

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/BLoC-Cubit-13B9FD)
![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?logo=sqlite&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android_7.0%2B-3DDC84?logo=android&logoColor=white)

A personal, ad-free news reader for Android, built with Flutter. Headway pulls public RSS and Atom feeds into five tabs (Tech, Entertainment, Gaming, Conspiracy and Geopolitics), hides promo filler, merges the same story from different outlets, and opens each one as a clean, full article.

There is no backend, no account, no API key and no running cost. Feeds are fetched and parsed on the phone itself, stories live in a local SQLite database, and nothing phones home.

## Features

- **Five tabs**, each opening with a hero story and followed by a list of rows: thumbnail, an uppercase eyebrow line (`NEW · SOURCE · 2H AGO`) and a bold headline.
- **Catch up on open**: unread stories carry a red NEW pill, tabs show their unread count, and **All** / **Unread (N)** pills switch the view. **Mark all read** clears a tab in one tap.
- **Fresh on open**: when the last refresh is more than 15 minutes old, the tabs show skeletons until the new stories arrive, so the list never changes under your finger. Pull down to refresh at any time.
- **Mute words** hide promos, deals and tips filler. They match whole words or phrases in the headline only, so "deal" in "Iran nuclear deal" is never hidden.
- **Duplicates merged**: the same link from two feeds is stored once, and similar headlines from different outlets become one story with an **Also covered by** list.
- **Full articles**: a tap opens the story screen with the article cleaned of menus, ads and related links. When a source gives no article, the feed summary is shown instead.
- **Swipe through a tab** left and right on the story screen, in feed order.
- **Share the link** to any app from the story screen.
- **Bookmarks** kept on their own screen and never pruned.
- **Your sources**: around thirty default feeds, each of which can be turned off, plus your own feeds added by name and URL under any tab.
- **Keep stories for** 3, 7, 14 or 30 days. Nothing published before the day the app was first opened ever appears.
- **No notifications.** Headway is something you open, not something that interrupts you.

## Architecture

- **Clean Architecture.** `domain` holds the entities, `FeedCatalog`, repository contracts and pure services (`FeedParser`, `FeedDate`, `StoryFilter`, `StoryMerger`, `ArticleExtractor`); `data` holds the HTTP and SQLite data sources, queries and repository implementations; `presentation` holds cubits, pages and widgets. Presentation never imports data, and the domain never imports Material.
- **Cubits for state.** `NewsCubit` owns the tabs, refreshes and read state; `ArticleCubit` loads one story's article; `BookmarksCubit` and `SettingsCubit` own their screens. The story screen keeps one `ArticleCubit` per nearby story and closes the rest as you swipe.
- **Dependency injection with GetIt**, registered after the database opens.
- **Functional error handling.** Repositories return `Either` from `dartz`, so cubits fold a failure or a success instead of catching exceptions.
- **Heavy work off the UI thread.** Feed parsing, story merging, article extraction and page-detail parsing run in `Isolate.run`.
- **No code generation.** Entities and their database rows are written by hand.

## How the feed works

1. **Fetching.** Every enabled source is requested at once with a desktop browser identity, capped in size and aborted on timeout. One failing feed never stops the others.
2. **Parsing.** RSS 2.0 and Atom are parsed by hand with `package:xml`, honouring a declared Windows-1252 or Latin-1 charset. Links are normalised, dates in RFC 822 or ISO 8601 are converted to UTC, and the best image is picked from media tags, enclosures or the first `<img>`.
3. **Saving.** New stories are inserted and known ones updated, keeping the longer summary and the earliest date. Stories past the retention window are pruned, except bookmarks.
4. **Filling the gaps.** Stories with no image or a very short summary are picked from the database, newest first, and their page's `og:image` and `og:description` are fetched once and cached. There is no AI summarisation.
5. **Grouping.** Muted headlines are dropped, then stories within a day of each other whose headlines share enough words are merged into one.
6. **Reading.** The full article is downloaded only when a story is opened, cleaned by `ArticleExtractor` and saved. A page with too little text counts as unavailable and is tried again later.

## Storage

- **SQLite through sqflite**, with `stories`, `sources`, `mute_words` and `settings` tables. All SQL lives in `lib/data/queries`, one class per repository, with table and column names from `DatabaseSchema`.
- **Upgrades add only what is new**: new columns, new default sources and the mute words named for that version. An upgrade never restores a default you removed.
- **Times** are stored as UTC milliseconds and shown relative ("2h ago") only on screen.

## Tech stack

| Area | Choice |
|---|---|
| Language | Dart 3.13 |
| UI | Flutter, Material 3, SF Pro Display |
| State | flutter_bloc (Cubit), equatable |
| Dependency injection | get_it |
| Error handling | dartz (`Either`) |
| Storage | sqflite |
| Networking | http |
| Parsing | xml for feeds, html for article pages |
| Images | cached_network_image |
| Platform | Android 7.0 (API 24) and later, phone, portrait |

## Design system

Editorial, after the "Meridiano" news concept: quiet, typographic and image-led. The light palette is warm paper with near-black ink, and the dark palette is true black with off-white ink, following the system setting. A single news red is used sparingly: the selected tab underline, unread counts, the NEW pill, the dot in the wordmark, saved bookmarks and category eyebrows. The story screen's image fills the app bar and collapses into a plain bar on scroll, and **Open original** stays pinned at the bottom. Loading content always shows a skeleton that mirrors the real layout, never a spinner, and nothing shifts once data arrives. Colours are tokens in `AppColors`, and every size comes from `AppSpacing` or `AppRadius` on a 4pt grid. The launcher icon and splash screen are the "Headway." wordmark drawn as native vector paths, with no icon or splash packages.

## Code conventions

- A strict member ordering convention for every class: fields sorted by type tier, then type, then name; methods ordered by call order.
- No comments in source. Names, types and ordering carry the meaning.
- `dart format` at a 240-column page width.
- No packages that add analytics, ads or tracking, and none that need code generation.

## Project structure

```
lib/
    main.dart, app.dart     Database start-up, theme, home page
    core/di/                GetIt container
    core/error/             Failure, CacheException, ServerException
    core/platform/          LinkShare, the native share channel
    core/theme/             Colours, spacing tokens, theme
    core/utils/             Charset, HtmlText, RelativeTime
    domain/
        entities/           Story, StoryCluster, FeedSource, NewsCategory, ArticleBlock, FeedCatalog
        repositories/       News and settings contracts
        services/           FeedParser, FeedDate, StoryFilter, StoryMerger, ArticleExtractor, ImageUrl
    data/
        datasources/        AppDatabase, DatabaseSchema, remote and local data sources, row mappers
        queries/            One SQL class per repository
        repositories/       News and settings implementations
    presentation/
        cubits/             NewsCubit, ArticleCubit, BookmarksCubit, SettingsCubit
        pages/              Home, Story, Bookmarks, Settings
        widgets/            Hero story, story row, tab bar, skeletons, article body, wordmark
android/app/src/main/       MainActivity (share channel), launcher icon and splash resources
```

## Building

**Requirements:** Flutter 3.47 (Dart 3.13) and the Android SDK. Run on a phone with USB debugging on.

- Run `flutter pub get`, then `flutter run --release` to build and install on the connected phone.
- Or build an APK with `flutter build apk` and find it in `build/app/outputs/flutter-apk/`.

Release builds are signed with the local debug key, so an update installs over the previous build as long as it comes from the same machine.

`pubspec.yaml` pins `path_provider_foundation` to 2.5.1. Newer versions depend on `objective_c`, whose native build step fails when the Flutter SDK path contains an apostrophe. The package is only used on iOS and macOS, so the Android app is unaffected.

## Testing

There are no automated tests. Headway is a personal app and is tested by hand on a phone.

## Roadmap

- A "N new stories" pill when returning to the app, instead of reloading the list
- Search across saved stories and bookmarks
- OPML import and export for sources, and an export for bookmarks
- Offline reading for bookmarked stories
- Text size and reader settings on the story screen
