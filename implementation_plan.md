# Implementation Plan - POS Cashier & Receipt History

Port all cashier/POS system functionality to the `Responsi_123230145_C copy` project, and implement a **Transaction History** feature inside the **Profile Screen** to save and review past receipt printouts.

---

## Proposed Changes (Targeting `Responsi_123230145_C copy`)

### 1. Database & Helper Setups

#### [MODIFY] [main.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/main.dart)
- Open a new Hive box: `await Hive.openBox('historyBox');` inside `main()` alongside the existing `cartBox`.

#### [MODIFY] [product.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/models/product.dart)
- Inject a deterministic pricing getter:
  ```dart
  int get price {
    final parsed = int.tryParse(id) ?? id.hashCode;
    return 100000 + (parsed.abs() % 10) * 50000; // Rp 100.000 to Rp 550.000
  }
  ```
- Add the `String get formattedPrice` getter to format as Rupiah (e.g. `Rp 150.000`).

#### [MODIFY] [hive_service.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/services/hive_service.dart)
- Update `addToCart` parameter list to accept `thumbnail` and `price`, saving them as part of the map.
- Open a reference to the `historyBox` and add the following two methods:
  - `addTransaction(...)`: Persists a completed checkout receipt details (cashier username, date timestamp, total, cash paid, change, list of item maps).
  - `getTransactions(username)`: Retrieves all transaction maps belonging to a specific user, sorted from newest to oldest.

---

### 2. Login Lockout Security

#### [MODIFY] [login_screen.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/screens/login_screen.dart)
- Port the SharedPreferences-based lockout logic:
  - Max **3 failed attempts** will lock input for **30 seconds**.
  - Show a real-time countdown timer `_remainingSeconds` in a red status banner.
  - Disable TextFields and Login Button when locked.
  - Reset counter upon successful login or after the lockout period expires.

---

### 3. Home Screen, Details & Cart Upgrades

#### [MODIFY] [home_screen.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/screens/home_screen.dart)
- Display each game's `product.formattedPrice` inside the listing subtitle.

#### [MODIFY] [detail_screen.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/screens/detail_screen.dart)
- Display the price.
- Update the `_addToCart` method call to supply the new `price` parameter to `HiveService.addToCart`.

#### [MODIFY] [cart_screen.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/screens/cart_screen.dart)
- Restore and uncomment calculation subtotals and totals.
- Create quantity counters inside the card list (`+` and `-` buttons) to alter item quantities in `cartBox` on the fly.
- Embed the **Payment Checkout Wizard**:
  - Prompts for cash amount.
  - Quick cash options (exact amount, standard bills).
  - Shows change calculation.
- Embed the **Thermal Receipt Dialog** which:
  - Renders a visual checkout paper receipt.
  - Calls `HiveService.addTransaction(...)` to save the receipt to history before clearing the cart.

---

### 4. Profile Transaction History

#### [MODIFY] [profile_screen.dart](file:///c:/Kulyeah/Semester%206/Prak%20TPM/Responsi_123230145_C%20copy/lib/screens/profile_screen.dart)
- Transform `ProfileScreen` into a `StatefulWidget` (or use `ValueListenableBuilder` on `historyBox` to automatically listen and rebuild).
- Wrap the main content inside a `SingleChildScrollView` to prevent screen overflows.
- Add a new section **"Riwayat Transaksi (POS History)"** below Kesan/Pesan.
- Render all past transactions as cards displaying the date, total amount, and items bought count.
- Tapping a history card will launch the **exact, high-fidelity visual paper thermal receipt** modal for that transaction! Cashiers can review past cash, kembalian, and lines details.

---

## Verification Plan

### Manual Verification
1. **Authentication**: Test lockout behavior by intentionally logging in with incorrect credentials 3 times. Verify locked states and countdown timer.
2. **Transactions & Cart**: Fill the cart, verify total calculations, go through checkout, enter cash paid, and trigger the receipt modal.
3. **Transaction History (Profile)**: Navigate to the Profile tab after checkout. Confirm the newly added transaction appears in the list. Tap the card, verify the full visual thermal receipt displays accurate historic cashier, timestamp, cash, items, and total change values.
