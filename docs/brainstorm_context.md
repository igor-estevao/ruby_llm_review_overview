# Rails LLM Review Reader Brainstorm

This app is a small concept implementation for a Rails product review summarizer.

The goal is to take recent product reviews and generate concise marketplace-style summaries using RubyLLM and a local Ollama model.

Initial domain:

- `Product` is the reviewed item.
- `Review` is polymorphic and stores review text in `body`.
- `ProductReviewSummary` stores generated summaries, one per product/language.
- English is generated directly from reviews.
- Brazilian Portuguese (`pt-BR`) and Spanish are translated from the English generated summary in the default all-language flow.
- Any language can also be generated directly from reviews when quality matters more than token cost.
- `GenerateProductReviewSummariesJob.perform_later(product)` runs the same flow asynchronously.

The important design idea is a prompt contract:

- app instructions are trusted;
- reviews are untrusted source data;
- the model must summarize only from the reviews;
- translations must preserve the generated summary instead of adding new facts;
- output should be short, useful, and non-authoritative;
- the feature helps shoppers understand recurring review themes, not make a perfect objective judgment.

Supported languages are intentionally limited to:

- English
- Brazilian Portuguese
- Spanish

MCP is not necessary for the first version. It becomes useful later if another AI client needs structured access to tools such as `get_recent_reviews` or `write_review_summary`.

Local development target:

- Rails 8
- SQLite
- Solid Queue, Solid Cache, Solid Cable
- Mission Control Jobs at `/jobs`
- RubyLLM using Ollama at `http://localhost:11434/v1`
