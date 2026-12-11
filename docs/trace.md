# Catalogue request completion after disposal

**Symptom.** Leaving the catalogue while a request was pending caused Flutter to report that a CatalogueModel was used after being disposed.

**Red test.** On 11 December 2026, a temporary copy removed the disposal check from the `finally` block of `CatalogueModel._load`. The test named “leaving a screen during a load ignores the completion” failed with this stack.

```text
A CatalogueModel was used after being disposed.
Once you have called dispose() on a CatalogueModel, it can no longer be used.
package:flutter/src/foundation/change_notifier.dart 184:9       ChangeNotifier.debugAssertNotDisposed.<fn>
package:flutter/src/foundation/change_notifier.dart 191:6       ChangeNotifier.debugAssertNotDisposed
package:flutter/src/foundation/change_notifier.dart 414:27      ChangeNotifier.notifyListeners
package:shelfmark/features/catalogue/catalogue_model.dart 89:9  CatalogueModel._load
```

The first Shelfmark frame is [catalogue_model.dart:89:9](../lib/features/catalogue/catalogue_model.dart#L89). The test starts a request using a delayed repository, disposes the model, and completes the repository future. Dart still enters `finally` after the early return, so that block must check disposal before calling `notifyListeners()`.

**Green test.** The working source keeps the guard after `await` and in `finally`. The regression passed with the full suite.

```sh
flutter test test/features/catalogue/catalogue_model_test.dart \
  --plain-name 'leaving a screen during a load ignores the completion'
```
