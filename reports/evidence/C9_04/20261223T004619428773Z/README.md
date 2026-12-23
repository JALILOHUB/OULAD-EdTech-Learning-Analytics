# C9.04 v1.0.0 — rollback-only dry-run evidence

- Run ID: `20261223T004619428773Z`
- Target database: `oulad_an8_work`
- Execution mode: `dry-run`
- Transaction outcome: `DRY_RUN_ROLLED_BACK`
- SQL SHA-256: `C91677E33CCA4FF9B54E78C9553B19977B9C75D62F7F27D7A035C3D765A7503D`
- Runtime (seconds): `0.863`
- Result sets: `1`

## Validation result

| Check | Observed |
|---|---:|
| Anchor rows | 4 |
| Source course rows | 22 |
| Source rows without anchor | 0 |
| Mapped module-presentations | 22 |
| Validation status | PASS |
| Source reference modified | false |

The runner rolled back the transaction. This evidence does not authorize a write run. The public manifest omits database login metadata.
