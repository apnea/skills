---
name: setup-repo-research
description: Scaffold a research corpus — sources/, catalog, README — as its own
  repo or alongside code, with PDF indexing enabled.
disable-model-invocation: true
---

Scaffold a research corpus. Two modes; ask which if unclear.

## Own repo (default)

Run inside a new directory that will hold the corpus alone. Create:

- `sources/` — canonical documents (PDF, XML, EPUB) plus captured excerpts (.txt)
- `sources/README.md` — catalog: filename | citation | access status | one-line
  description of what the document contributes
- `scripts/` — corpus-specific fetch/analysis scripts
- `README.md` — provenance, regeneration, and the wiring snippet below
- `.opencode/codebase-index.json` (keys nest exactly like this — `indexing.autoIndex`,
  root-level `additionalInclude`):

  ```json
  {
    "indexing": { "autoIndex": true },
    "additionalInclude": ["**/*.pdf"],
    "knowledgeBases": []
  }
  ```

`git init` if the directory has no repository yet. The plugin indexes PDFs
natively once included — `sources/` holds everything the corpus contains; no
separate plain-text digest layer is built.

In the project README, document the wiring for a consuming project.
Registration is permanent once added, and the consuming project needs its own
PDF opt-in to index the corpus's PDFs:

```json
{
  "additionalInclude": ["**/*.pdf"],
  "knowledgeBases": ["/absolute/path/to/this/repo"]
}
```

## Alongside code

Run inside an existing code repo. The corpus lives in `sources/`; if that
directory already exists, ask whether to extend it or use another name, and
carry the chosen name through the catalog, scripts, and README.

Create whichever corpus pieces are missing (catalog, scripts, provenance
headers on captured excerpts), then set the host repo's
`.opencode/codebase-index.json`:

- Config exists — merge: add `"additionalInclude": ["**/*.pdf"]`, preserve
  every existing key.
- Config absent — the host repo was never indexed, and its first index can
  take hours on a large codebase. Ask before creating the file, naming that
  cost. Create the own-repo shape above only on explicit yes; if declined,
  leave the config absent, skip the indexing gate, and say the corpus is
  scaffolded but unindexed.

## Conventions

- Captured excerpt files start with a provenance header: source URL, access
  date, capture method.
- Catalog access status per file: PDF = full text, XML = publisher-deposited,
  EXCERPT = abstract-level only (publisher blocked automated access).
- The corpus holds sources only.
- `knowledgeBases` registers corpora outside the consuming project —
  in-project content is indexed by default includes.

## Done when

`index_status` shows the index engaged and progressing with the config above
in place. (A declined alongside scaffold ends unindexed: report "scaffolded
but unindexed".)
