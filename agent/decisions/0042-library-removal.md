# 0042. Removing a managed library

Extends [library updates](0027-library-updates.md) and [starter removal](0038-starter-removal.md).

## Ownership

**Project > Libraries** shows a neutral trash icon only for an unambiguous, unchanged InkStudio installation at its original location. Verify the declared release, stored and pending source, tree, properties, attributes and tags. Keep manual imports, [linked packages](https://create.roblox.com/docs/projects/assets/packages), package manager installations, backups and modified copies outside this operation. An explicit update of a manual copy can transfer ownership.

The release check recognizes bundled ink as part of InkRoblox. A top-level ink installation is independent. An identical clone can inherit all markers. Do not infer identity from a path. On confirmation check every instance against the reviewed tree again.

## Dependencies

- The dialogue starter and The Last Ferry load InkRoblox by path. A failed story or a disabled starter script still needs its library when repaired. Explain the dependency and keep the starter and runtime as separate actions.
- An incoming reference to the library or any child blocks removal. Show its location. Custom code can resolve a module dynamically, so remind the user to check scripts.
- The generated server treats InkDebugger as optional. A verified starter can keep its Debugger ObjectValue with an empty target. Clear only that target. When the install review offers to reconnect it, verify the empty slot again and start the new installation with debugging off. Keep story links and scripts intact.

Use one [Studio history recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService) for both the library and the optional reference. Detach the library root so Undo restores the original objects and settings. Cancel on failure. Follow [0040](0040-optional-starter.md) for permission errors. Keep dependency scans out of editor startup.

## Checks

Run CheckLibraries before CheckSetup in the [disposable test place](0027-library-updates.md#studio-checks), then CheckRemoval and CheckLinks. Verify changes to a visible row, replaced children, cancellation, late references, Undo, Redo and reinstall. Play the starter without InkDebugger and check that Talk opens both choices.
