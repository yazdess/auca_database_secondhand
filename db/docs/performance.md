# Query Performance Statistics (`listings`)

## 1. Dataset & Operation Timings
* **Initial Rows:** 20
* **Inserted Rows:** 100,000 (`1047.635 ms`)
* **Total Rows Tested:** 100,020 (`5.231 ms`)
* **Initial `ANALYZE`:** `178.343 ms`
* **Cleanup (`DELETE` 100,000 rows):** `843.189 ms`
* **Post-Cleanup `ANALYZE`:** `10.040 ms`
* **Final Row Count:** 20 (`16.680 ms`)

---

## 2. Query Execution Statistics (Run 1 vs. Run 2)

| Query | Run 1 Execution | Run 2 Execution | Change | Run 1 Total (`\timing`) | Run 2 Total (`\timing`) | Planning Time (R1 -> R2) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Query A** (`category_id = 7, status = 'active'`) | `18.849 ms` | `21.010 ms` | `+2.161 ms` (`+11.5%`) | `23.455 ms` | `21.604 ms` | `0.776 ms` -> `0.133 ms` |
| **Query B** (`seller_id = 3`) | `13.315 ms` | `14.052 ms` | `+0.737 ms` (`+5.5%`) | `13.607 ms` | `15.814 ms` | `0.063 ms` -> `0.302 ms` |
| **Query C** (`status = 'active' ORDER BY price`) | `18.989 ms` | `21.362 ms` | `+2.373 ms` (`+12.5%`) | `19.261 ms` | `21.889 ms` | `0.059 ms` -> `0.140 ms` |

---

## 3. Row & Buffer Statistics (`EXPLAIN ANALYZE`)

| Query | Plan Type (Both Runs) | Rows Returned | Rows Discarded | Discard Rate | Buffers (`shared hit`) | Sort Memory |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Query A** | `Seq Scan` + `Sort` | `20` (from `8,924` matched) | `91,096` | `91.1%` | `1,640` | `27 kB` |
| **Query B** | `Seq Scan` | `11,260` | `88,760` | `88.7%` | `1,640` | — |
| **Query C** | `Parallel Seq Scan` + `Gather Merge` | `10` (from `62,458` matched) | `37,562` | `37.6%` | `1,677` | `25 kB` × 2 |

---

## 4. What Changed Between Runs
* **Indexes Applied:** None (`CREATE INDEX` failed due to shell/pager interruption; only `listings_pkey` was active).
* **Execution Plans:** Unchanged (`Seq Scan` / `Parallel Seq Scan` in both runs).
* **Execution Time Delta:** `+0.74 ms` to `+2.37 ms` (+5.5% to +12.5% normal runtime variance).
* **Planning Time Delta:** Dropped by `-82.9%` on Query A (`0.776 ms` -> `0.133 ms`) once system catalog pages were cached in RAM.
