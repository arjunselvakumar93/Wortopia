# v0.6.1 release readiness

Phase 10 is tracked on `feature/v061-chapter-10`. The local native, backend and Chromium festival checks passed, and the chapter report records the export size and save totals. [Chapter report](V061_CHAPTER_10.md)

Release integration still needs a publication package review and approval, independent German-language review, and a broader device performance check. Browser coverage consists of separate chapter journeys using fixture saves after Chapter 1 onboarding. Chapter 11 is reserved as The Apartment Upgrade.

The quality branch adds the [Study Library and study exports](LEARNING_RESOURCES.md). On 19 December 2026 the public Pages root, `index.wasm` and `index.pck` returned HTTP 404. The authenticated Pages configuration endpoint also returned 404. The error page's gzip response does not establish compression for the actual game payload. Public hosting availability, compression and cache headers require rechecking during approved release integration.
