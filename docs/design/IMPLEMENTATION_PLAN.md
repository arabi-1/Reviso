# Phase 2 implementation plan

1. Map the Stitch colours, bundled fonts and component spacing into Flutter ThemeData. Expose light, dark and system appearance.
2. Use a single destination model for the adaptive shell. Keep unfinished destinations visibly marked and preserve back navigation across nested pages.
3. Build Today with local dashboard samples, Focus with elapsed-time calculations, and Review with a local rating flow. Keep state scoped to feature controllers in Riverpod.
4. Exercise core interactions and responsive layouts in widget tests. Build web and Android, check the running browser at 390, 768, 1280 and 1440 pixels and run on Android if a device is available.

Supabase authentication, saved study content, persistent spaced repetition, Gemini and notifications are outside the current batch. See the [screen inventory](SCREEN_INVENTORY.md) for the remaining designs.
