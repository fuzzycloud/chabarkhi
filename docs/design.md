# Chabarkhi design

Personal notes and checklists, completely usable without a network. Android and iOS; phones and tablets.

## Visual direction

A quiet desk of colored paper. The notes carry the color; navigation stays neutral. Manrope is bundled with the app, with 34–40px expressive headings, 16px editor text, and 14px previews. A neutral porcelain surface (#F7F8FA), ink (#262C30), fern accent (#365C49), sage paper (#DFEBDD), butter paper (#FFF0BB), and lavender paper (#E9E1F5) form the core palette. Peach and blue are additional user-selected paper colors. Dark mode uses separate muted paper colors.

The original cream/serif direction was rejected as too generic. This design uses one rounded sans family, asymmetrical note lengths, a folded-paper brand mark, and color as useful spatial memory. No decorative gradients or repeated entrance animations.

## Layout

Phone: brand and privacy status, generous page title, search, type filters, a lazy masonry grid with two columns, reachable capture bar, and three clear navigation destinations. Large text and narrow screens use one column. Tablet: a persistent sidebar and wider note grid. Pinned notes have a separate section. An empty collection invites the first note, with optional sample notes for exploring.

```text
[paper mark] Chabarkhi                [theme]
Your thoughts,
a little more together.
[ search your notes                    ]
[All notes] [Notes] [Lists]
Pinned                             [view]
[paper card      ][paper card           ]
Your notes
[paper card      ][paper card           ]
[ Take a note…                   [list]]
[ Notes          Archive          Trash]
```

## Mobile checkpoint

Framework: Flutter. References read: mobile-design-thinking, touch-psychology, mobile-performance, mobile-backend, mobile-testing, mobile-debugging, platform-ios, platform-android.

Principles: 48px touch targets; lazy lists with stable note IDs; local writes with visible save/retry states. Avoid gesture-only actions and unsaved back navigation. Standard adaptive page transitions keep iOS edge-back behavior. Android keeps Material ripple and system back. Reduced motion disables custom transitions. Safe areas, keyboard insets, dark mode, and 200% text scaling are explicit validation targets.

Feasibility: platform clarity 5 + accessibility readiness 5 minus interaction complexity 2, performance risk 2, offline dependence 1 = 5 (moderate). Validate layouts and user flows. No network dependency, accounts, analytics, or runtime font fetching.

## Interaction

An explicit Save action also runs on Back; edits are debounced to the local database and flushed when the app backgrounds. Save failure keeps the editor open with retry. Pin, archive, trash, restore and permanent deletion have visible controls. Moving to trash and archive offer Undo. Permanent deletion asks for confirmation. Trash has no automatic expiration. Theme and layout preferences persist locally.

## Privacy boundary

Notes live in a fresh documents-directory SQLite database. The undeployed eight-year-old prototype is deliberately replaced; no legacy migration is needed. The app makes no network requests. Platform backup exclusion is configured on both mobile platforms. Storage uses the operating system sandbox and device protection, with no claim of application-level encryption. A device owner with filesystem access can inspect the database. Uninstalling the app removes its notes; there is no cloud recovery.
