# Lumière

R package `lumiere`: personal cinema analytics and discovery. Reads a
person's diary (Letterboxd), enriches films, analyses taste, and will
produce a shareable "Cinema Wrapped". Tagline: "Shed light on your
cinematic universe."

## Build and test

Run R with English messages:

```sh
LANGUAGE=en Rscript -e 'devtools::document(); devtools::test(); devtools::check()'
```

## Architecture

- Tidy data throughout (tibbles). One normalised schema per layer.
- Separate acquisition, enrichment, analysis and rendering. Computation
  never depends on presentation.
- Independent of any one source: Letterboxd specifics stay in the
  acquisition layer (`read_letterboxd()` and its parser).
- LLM integration (ellmer) is optional and provider-agnostic: keep it in
  `Suggests`, never required for the core features.
- Recommendations must be explainable.
- No Shiny in the initial MVP.

## Data and legal invariants

- Never commit or ship third-party content as data: no Letterboxd
  reviews of other people, no TMDB data. Tests use fabricated fixtures.
  Local, real data goes under `data-raw/private/`, which is ignored.
- Acquisition makes one polite request per call, identifies itself, and
  never crawls many accounts.
- TMDB: the user supplies their own API key, any cache lasts at most six
  months, attribution is required where TMDB content is displayed, and
  TMDB content is never sent to an LLM or used to train a model.
- Review text, ratings and dates may be analysed by an LLM. Distinguish
  observations about taste from psychological profiling.
- The README and docs state that Lumière is not affiliated with
  Letterboxd or TMDB.

## Conventions

- Roxygen with markdown, testthat 3e, native pipe.
- Function names are exploratory until agreed by the maintainer.
