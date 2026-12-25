# Transaction & Concurrency Statistics (`marketplace`)

## 1. Execution Summary

| Test Case | Mechanism / Feature | Outcome | Affected Rows / State Change |
| :--- | :--- | :--- | :--- |
| **1. Atomic Purchase** | `BEGIN` + `SELECT ... FOR UPDATE` + `COMMIT` | `COMMIT` | `order_id = 5` created; `listing_id = 1` set to `'sold'`; payment `350.00` completed |
| **2. Constraint Failure** | `BEGIN` -> `CHECK` violation -> `ROLLBACK` | `ROLLBACK` | `0` rows persisted; `listing_id = 2` reverted to `'active'`; `orders_count` stayed `5` |
| **3. Partial Recovery** | `SAVEPOINT after_item_4` -> `ROLLBACK TO SAVEPOINT` | `COMMIT` | `order_id = 7` created with items `4` (`45.00`) & `6` (`150.00`); failed item `5` (`0.00`) discarded |
| **4. Referential Integrity** | Single-statement `INSERT` (`buyer_id = 999`) | `ERROR` (Auto-rollback) | `0` rows inserted (`orders_buyer_id_fkey` violation) |
| **5. Isolation Levels** | `READ COMMITTED` (default), `REPEATABLE READ`, `SERIALIZABLE` | `COMMIT` | Consistent snapshot reads: `11` active listings, `7` sold listings |
| **6. Procedural Atomicity** | `DO $$ ... $$` with `RAISE EXCEPTION` guard | Run 1: `DO` / Run 2: `ERROR` | Run 1 created `order_id = 8` (`listing_id = 11` -> `'sold'`); Run 2 aborted (`orders_count` stayed `7`*) |

*\*Note: `orders_count` remained `7` (orders `1–5`, `7`, and `8`; `order_id = 6` was rolled back in Test 2).*

---

## 2. Database State & Constraint Metrics
* **Total Committed Orders Added:** `3` (`order_id` `5`, `7`, `8`)
* **Rolled-Back Order Sequences Consumed:** `1` (`order_id = 6` from Test 2)
* **Listings Transitioned (`active` -> `sold`):** `4` (`listing_id` `1`, `4`, `6`, `11`)
* **Final Listing Counts:** `11` `'active'`, `7` `'sold'`
* **Constraints Verified:**
  * `payments_amount_check` (`amount > 0`)
  * `order_items_price_at_purchase_check` (`price_at_purchase > 0`)
  * `orders_buyer_id_fkey` (`buyer_id` references `users(user_id)`)
