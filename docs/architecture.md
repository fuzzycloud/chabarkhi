# Local event sourcing

## Why it fits

Notes benefit from recoverable edits, undo, and explicit lifecycle changes. A local event log supports these without accounts or a network. The cost is extra storage and replay complexity, so the implementation is limited to note streams. Preferences remain plain key/value settings.

Inspired by Katha, inspected at `/home/kunjee/Workspace/manchhq/katha`, commit `b0c9ad8`: `katha/arch.md`, `katha/src/traits/aggregate.rs`, `katha/src/traits/event_store.rs`, and `katha/src/types/expected_version.rs`. This is an independent Dart implementation of those concepts, not a Rust FFI wrapper or a wire-compatible Katha backend.

## Boundaries

- `lib/event_sourcing/event_store.dart`: event envelopes, aggregate contract, stream reads, optimistic concurrency, transactional projection callbacks, and privacy purge. No note-specific rules.
- `lib/models/note.dart`: immutable note/checklist values and a pure aggregate. `decide` emits facts; `apply` folds them into state.
- `lib/data/note_repository.dart`: schema, commands, materialized notes, history replay, projection rebuild, and preferences.
- `lib/data/note_store.dart`: publishes committed state to the UI.
- Screens and widgets: editing and presentation, without event-store SQL.

```mermaid
flowchart LR
  UI[Editor / collection] --> Repository[Note repository]
  Repository --> Aggregate[Pure note aggregate]
  Aggregate --> Events[Proposed events]
  Events --> Transaction[SQLite transaction]
  Transaction --> Stream[Versioned event stream]
  Transaction --> View[Notes read model]
  View --> UI
  Stream --> History[Earlier versions / rebuild]
```

## Consistency

Each note has a random stream ID and a last-committed version. This implementation's `expectedVersion` is that last committed version, with zero meaning no stream; this deliberately differs from Katha's `Exact(next version)` convention. Append checks the stream head inside a transaction and enforces uniqueness on `(stream_id, version)`. It appends events, advances the head, and updates the read model in the same transaction. A failed projector rolls back all three. Two writers using the same version cannot both succeed.

Streams begin with `note.created`. Content edits emit `note.content_changed`; color, pin, archive, and trash changes emit separate facts. Payloads have an explicit schema version. Replay fails on unknown schemas, unknown event types, or gaps. Saves without domain changes do not grow the log.

The read model is disposable and can be rebuilt from remaining events. Browsing reads it directly, without replaying every edit. History folds one note's stream in order. Restoring an old version appends a new content change.

## Saving

The editor debounces writes for 750ms, serializes saves, and drains edits made during an in-flight write. It accepts each committed ID/version before writing another revision. Back and Done await the drain; failure keeps the text and editor open with Retry. Background/inactive transitions trigger a flush. An abrupt OS kill before a pending write finishes can still lose the latest uncommitted keystrokes; the UI distinguishes editing, saving, and committed status.

## Privacy erasure

Trash is reversible and has no expiration. Delete forever asks for confirmation, removes the projection and stream in one transaction, and cascades to all events. Privacy erasure is the explicit exception to append-only storage. Rebuilding cannot resurrect a purged note. SQLite `secure_delete` is enabled, without claiming forensic erasure. Android excludes cloud backup and device transfer. iOS backup exclusion must succeed before opening the private database directory.

## Deferred until needed

No public package, network synchronization, event bus, command log, CQRS framework, snapshots, time-slicing, or upcasting layer. Large histories may eventually need pagination or compaction; measure first. Add schema evolution before deploying incompatible payload changes. Extract the core after another project demonstrates a concrete shared interface.

## Verification

Real SQLite tests cover replay/rebuild, disk reopen, stale writes, rollback, append races, restore, no-op saves, and erasure. Widget tests cover autosave, edits during a write, failed saves and Back, search, checklist completion, archive Undo, trash/restore/delete, version preview/restore, colors, tablet/dark layouts, large text, and reduced motion. Screenshots come from the actual widget tree with bundled fonts.

Native Android compilation verifies the platform build and manifest. iOS compilation, VoiceOver/TalkBack, predictive/edge back on hardware, and frame-time profiling require device/Xcode validation. Widget screenshots are not performance evidence.
