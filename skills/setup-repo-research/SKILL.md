---
name: setup-repo-research
description: Scaffold a research project alongside code — sources/, knowledge_base/, scripts/, notes/.
disable-model-invocation: true
---

Create the structure in the current directory:

- `sources/` — canonical source documents (PDFs, etc.)
- `knowledge_base/` — plain-text versions of source documents, for semantic search indexing
- `scripts/` — analysis scripts and outputs
- `notes/` — research notes

Catalog the documents in `sources/README.md`. Register `knowledge_base/` as a knowledge base in `codebase-index.json`.
