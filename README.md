# Portfolio - Manesh Mohanan

Personal portfolio built with **Flutter Web**.

**Live:** https://portfolio.weyem.in

<!-- Screenshots: add `docs/web.png` and `docs/mobile.png`, then uncomment.
| Web | "View As Mobile App" |
|-----|----------------------|
| ![Web layout](docs/web.png) | ![Simulated phone](docs/mobile.png) |
-->

## Features

- **Responsive single-page layout** for desktop, tablet and phone, with a sticky nav bar and a drawer on smaller screens.
- **"View As Mobile App"**: a simulated Android phone with its own back stack, status bar, 3-button navigation, recent-apps screen and working mini apps (Portfolio, Gallery, Camera).
- **Deep-linkable project pages** at `/p/<project>` (e.g. [`/p/bayaan`](https://portfolio.weyem.in/p/bayaan)). Old slugs still resolve, and unknown slugs redirect home.
- **App Store-style screenshot gallery** with a full-screen lightbox. It supports zoom, swipe, arrow keys, Esc and a thumbnail strip.
- **SEO**: role + location title and description, Open Graph tags, JSON-LD (`Person`, `ProfilePage`, `WebSite`, per-project `SoftwareApplication`), `robots.txt`, and a generated `sitemap.xml`. Because Flutter web paints to a canvas, `tool/generate_seo.dart` runs after `flutter build web` and writes crawler-readable HTML for the home page, a static `p/<slug>/index.html` per project (served with HTTP 200 and its own title/OG tags) and the sitemap, all from the same content as the UI.
- **Analytics** through Firebase Analytics, collected only on the production host.

## Tech stack

| Concern          | Choice                                                    |
|------------------|-----------------------------------------------------------|
| UI               | Flutter Web (Material 3), `google_fonts`                  |
| State management | Riverpod 3 (`flutter_riverpod`)                           |
| Routing          | `go_router` with path URL strategy                        |
| Analytics        | Firebase Analytics (initialised lazily, off the critical path) |
| Hosting / CI     | GitHub Actions → GitHub Pages (tag-triggered)             |

## Architecture

```
lib/
├── main.dart                  # ProviderScope + MaterialApp.router
├── data/
│   ├── models/                # Immutable const models (Profile, ProjectItem, …)
│   ├── content/               # Portfolio content as const data
│   └── portfolio_repository.dart  # Single source of truth + legacy-slug mapping
├── providers/                 # Riverpod providers (content, router, UI state)
├── theme/app_colors.dart      # Brand palette
├── utils/                     # Breakpoints, analytics wrapper
├── widgets/                   # Shared widgets (screenshot gallery, theme, footer…)
└── pages/
    ├── web_ux/                # Home page: one widget per section + app bar / drawer
    ├── projects/              # /p/:project detail page
    └── mobile_ux/             # Simulated phone
        ├── state/             # mobileNavProvider (back stack)
        ├── widgets/           # Frame, status bar, nav bar, animated stack
        └── apps/              # Portfolio, Gallery, Camera mini apps
```

**Data flow:** `content` (const data) → `PortfolioRepository` → Riverpod providers → `ConsumerWidget`s.

- **Content is behind a repository.** Moving it to JSON, a CMS or an API later only changes the repository. Tests can override `portfolioRepositoryProvider` with fixture data.
- **Shared state uses Riverpod**:
  - the simulated phone's back stack (`mobileNavProvider`, auto-disposed, so the phone restarts at the home screen each time it opens)
  - photos shared between the Camera and Gallery apps (`capturedPhotosProvider`)
  - the expanded/collapsed state of the projects grid
  - the router, which is built once instead of on every rebuild
- **Ephemeral UI state stays local** (`setState`): hover effects, the current lightbox page, the camera controller.

### Performance notes

- Firebase starts *after* `runApp`, so analytics never delays first paint. Events logged earlier wait for it.
- Screenshot thumbnails decode at display size (`cacheHeight`/`cacheWidth`) rather than full resolution. The lightbox keeps full resolution for zoom.
- Images are lossless WebP: smaller files, pixel-identical output.
- An HTML loading overlay shows until the first Flutter frame. Font hosts are preconnected.

## Getting started

```bash
flutter pub get
flutter run -d chrome
```

### Checks

```bash
flutter analyze
flutter test
```

### SEO pages

Run after a release build (CI does this on deploy):

```bash
dart run tool/generate_seo.dart --base-url https://portfolio.weyem.in
```

### Release build

```bash
flutter build web --release \
  --dart-define=BUILD_TIME="'05-Dec-2026 10:00 AM IST'" --base-href /
```

`BUILD_TIME` is shown in the footer as "Last updated on …".

### Deploy

Pushing to `main` runs `.github/workflows/deploy.yml`: analyze, test, build web and publish to GitHub Pages (repo Settings → Pages → Source: GitHub Actions). Pull requests run analyze and test only. The workflow can also be started manually.
