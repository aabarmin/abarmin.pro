# Oxford website — agent notes

## Project

This is a GitHub Pages-compatible Jekyll site for Aleksandr, using Bootstrap 5.3, Sass, and the Oxford Blue editorial visual system.

## Code quality

- All generated or edited code must be human-readable, consistently formatted, and suitable for long-term maintenance.
- Prefer clear multi-line HTML, Liquid, CSS, JavaScript, and YAML over compressed one-line markup or minified source.
- Never commit minified or compressed source files; generated production bundles belong in build output, not in the editable source tree.
- Use descriptive names, small focused sections, and comments only where they clarify non-obvious decisions.
- Avoid clever shortcuts and unnecessary abstractions; future contributors should be able to understand and safely edit the code without additional context.

## Structure

- `_layouts/default.html` contains the shared document shell, navigation, theme switcher, and footer.
- `assets/css/style.scss` contains the custom design system and responsive styles.
- `assets/js/theme.js` handles the Light/Dark/System theme preference.
- jQuery 3.7.1 is loaded before `assets/js/theme.js`; use it for site interactions.
- `_data/cv_en.yml` and `_data/cv_ru.yml` are the language-specific CV sources of truth.
- `_data/expertise.yml` is the source of professional competencies reused by JSON-LD, the public API, and LLM descriptions.
- `_data/content_languages.yml` records talk presentation languages when they differ from the English interface default; article content languages are declared with `content_lang` front matter/defaults.
- `_data/i18n.yml` contains shared English/Russian interface labels.
- `_data/navigation.yml` contains the top-level navigation item keys and localized URLs; labels come from `_data/i18n.yml`.
- `_includes/structured-data.html` contains the shared Schema.org JSON-LD graph used by the HTML layouts.
- `index.markdown`, `cv.md`, and `talks/index.html` are the English pages.
- `ru/` contains the Russian equivalents at `/ru/`, `/ru/cv/`, and `/ru/talks/`.
- Articles are stored as `_articles/YYYY-MM-DD-article-title.md` collection documents and use `_layouts/article.html`.
- The English talks pages are published at `/talks/` and use `_layouts/talks.html`.
- Talks are stored as `_talks/YYYY-MM-DD-talk-title.md` collection documents. YouTube links are stored in each document's `youtube_url` field.
- `api/v1/*.json` contains the Liquid templates for the public read-only JSON API. The API must be derived from the CV data, expertise/language data, and collections, not maintained as duplicated content.
- `llms.txt` and `llms-full.txt` are generated machine-readable indexes and must reference the public API discovery endpoint when API endpoints change.
- `robots.txt` and `sitemap.xml` are native Jekyll templates. The sitemap contains canonical public HTML URLs only; it excludes pagination, API endpoints, and auxiliary text/XML files.

## Content and language conventions

- Keep English at the existing root URLs and Russian under `/ru/`.
- Add or reorder top-level navigation items in `_data/navigation.yml`, not directly in the layout.
- Add `lang` and `translation_url` front matter to translated pages so the language switcher stays correct.
- Keep the language control labelled `RU | EN`.
- Use placeholders when personal details are not yet supplied; do not invent biographical facts.
- Keep CV data in YAML rather than duplicating it in layouts where practical.
- Pagination is provided by `jekyll-paginate-v2` during the GitHub Actions build; do not add manually numbered pagination pages.
- Keep `_data/cv_en.yml` and `_data/cv_ru.yml` structurally aligned when adding or changing CV content.
- Talks use one shared collection. Add optional `title_ru` and `description_ru` front matter fields for Russian translations; Russian layouts fall back to English until translations are provided.

## Design conventions

- Use Ubuntu as the only typeface and the CSS custom properties defined in `style.scss` for colours.
- Preserve the restrained editorial style: generous whitespace, subtle borders, minimal shadows, and muted brass accents.
- Keep the SVG creature lightweight and respect `prefers-reduced-motion`.
- Ensure new components work in both `[data-bs-theme="light"]` and `[data-bs-theme="dark"]`.
- Prefer Bootstrap utilities and existing styles over adding dependencies or a new framework.

## Verification

Run this before handing off changes:

```sh
bundle exec jekyll build
```

Also check `git diff --check` and verify both English and Russian routes in `_site/` when changing templates or content.

When changing CV data, collections, or machine-readable templates, run `ruby script/check_public_outputs.rb` after the build. It verifies that `_site/api/v1/index.json`, `profile.json`, `experience.json`, `articles.json`, and `talks.json` parse as JSON; the discovery document links to all four data endpoints; and the article and talk arrays include every published collection document regardless of pagination. It also confirms that both LLM files contain the API discovery link, `robots.txt` points to the absolute sitemap URL, and `sitemap.xml` parses as XML with unique absolute, canonical URLs and no `/page/`, `/api/`, `/assets/`, `index.html`, `/llms`, `/robots.txt`, or `/sitemap.xml` entries.

GitHub Actions runs the same Jekyll build and uses HTML Proofer to check generated internal links. Pull requests run the checks without deploying; pushes to `main` deploy through the GitHub Pages environment.
