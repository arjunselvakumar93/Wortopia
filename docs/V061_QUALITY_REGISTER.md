# v0.6.1 quality and learning resources checkpoint

Starting revision: `4ace5124ab9a773e70b24f28ad14389d1a8bf2b4`, the verified optimisation branch. The ten chapters are the feature freeze.

| Priority | Observed evidence | Work | Validation |
|---|---|---|---|
| High | Performance audit measured multi-second main-thread stalls and no demonstrated SwiftShader gameplay FPS gain | Retain staged loading and model caching. Profile the new build before any further renderer change. | Same startup audit and physical-GPU testing |
| High | Academy lists all topics and grammar but lacks searchable reference pages | Study Library with local search, topic and word-type filters, twelve results per page and existing bookmarks | Native filter checks and browser study journey |
| High | README describes schema 4 and one chapter for the public preview | Separate public preview and development branch state | Compare with current catalog and release reports |
| Medium | Vocabulary has 1,017 IDs and some blank plurals, generic examples and review-pending entries | Generate reference material directly from canonical records, preserving review flags | Generator freshness and CSV/TSV checks |
| Medium | Festival actors are created separately from ordinary placements | Review logical NPC identity and state-dependent placement, retaining required interaction locations | Actual chapter paths, focus and collision checks |
| Medium | Asset pack and WebAssembly still dominate startup transfer | Measure delivered headers before adopting compression | Network timing and representative device checks |

The Study Library uses the existing catalog and save bookmarks. Reading or exporting a note does not grant story rewards. The backend index remains based on the canonical sources, without generated notes duplicated in retrieval.

## Status

The latest local suites passed 179 story checks, 17 railway checks, 63 curriculum checks, 16 backend tests and five grounded evaluations. Resource generation now produces 51 files and passed the deterministic freshness check and three generator tests. Browser coverage and comparable new performance measurements are in progress. The hosted optimisation baseline passed all ten Chromium chapter checks. The new branch requires its own full validation.

The first local quality export measured 49,338,860 bytes (9,192 bytes above the performance export). The documentation and pre-generated downloads live outside the PCK. A concurrent no-store Chromium audit reached the ready signal at 3.27 s cold and 7.44 s on reload, with about 25 and 24 frame callbacks per second on the menu. The concurrent workload and variance prevent claiming an improvement or regression in startup. The existing performance audit remains the stronger paired comparison. Hardware GPU, full browser memory and real hosting response headers remain unverified in this checkpoint.
