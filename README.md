# Scrybr

A cross-platform Flutter desktop app for turning text, files, and URLs into
a local Markdown corpus. Paste a link, drop a file, or start writing — Scrybr
converts it to Markdown and files it away in your personal knowledge stash.

Built with `flutter_bloc`, `shadcn_ui`, `html2md`, `desktop_drop`, and
`file_picker`. Runs on macOS, Linux, and Windows.

## Screens

### Empty state

The blank editor when you first launch — no documents yet, ready to convert
your first piece of text, file, or URL into Markdown.

![Empty state](docs/01-empty-state.png)

### Ingesting a URL (Write mode)

Paste a URL into the toolbar and Scrybr fetches the page and converts it
into raw Markdown via `html2md`.

![URL ingestion — raw Markdown output](docs/02-url-ingest-write.png)

### Same document (Preview mode)

Flip to Preview to see the rendered Markdown with clickable links, tables,
and formatting — powered by `flutter_markdown`.

![URL ingestion — rendered preview](docs/03-url-ingest-preview.png)

### Saved documents in the corpus

Ingested content is saved to the corpus with a title and word count. The
sidebar shows the full document list, grouped into corpus folders.

![Saved document in the corpus](docs/04-saved-document.png)

## How it works

Scrybr is organized around two features:

- **Ingestion** — a `RouterConverter` dispatches incoming content to a
  matching sub-converter:
  - `TextConverter` — raw pasted or typed text
  - `FileConverter` — files picked from disk or dropped via `desktop_drop`
  - `UrlConverter` — URLs, fetched with `http` and converted via
    `HtmlToMarkdownService` (`html2md`)
- **Corpus** — `LocalCorpusRepository` persists documents and folders via
  `shared_preferences` so your corpus survives restarts.

State is managed with Cubits (`IngestionCubit`, `CorpusCubit`) and the UI
is themed with `shadcn_ui`'s stone color scheme.

## Getting started

```bash
git clone https://github.com/tade-dev/scrybr
cd scrybr
flutter pub get
flutter run -d macos   # or -d linux / -d windows
```

Requires Flutter with Dart SDK `^3.11.4`.

## Project layout

```
lib/
  main.dart
  app.dart                                # ScrybrApp: providers, theme, home
  core/                                   # shared low-level helpers
  shared/
    services/preferences_service.dart
  features/
    corpus/
      data/repositories/local_corpus_repository.dart
      domain/repositories/corpus_repository.dart
      presentation/cubit/corpus_cubit.dart
    ingestion/
      data/converters/
        router_converter.dart
        text_converter.dart
        file_converter.dart
        url_converter.dart
        html_to_markdown_service.dart
      domain/repositories/converter.dart
      presentation/
        cubit/ingestion_cubit.dart
        pages/ingestion_page.dart
```
