# KalaSetu

**A System for Managing Traditional Crafts, Artisans and GI Products**

Database Management Systems (DBMS) course project · Domain: Heritage & Culture / GI Craft Provenance Network

KalaSetu is a database design for keeping records of traditional Indian handicrafts and GI-tagged products. It tracks artisans, guilds, GI registrations, raw materials, inspections, handicraft items, provenance certificates, exhibitions and buyer verification checks.

---

## Repository Structure

```
KalaSetu/
├── README.md
├── .gitignore
├── docs/
│   ├── KalaSetu_DBMS_Phases_1-4_Merged.pdf   # all four phases, bookmarked
│   └── phases/
│       ├── Phase1_Case_Study.pdf
│       ├── Phase2_ER_Modelling.pdf
│       ├── Phase3_Normalization_SQL.pdf
│       └── Phase4_MySQL_Programs.pdf
└── sql/
    ├── phase3_postgres/
    │   ├── 01_schema.sql
    │   ├── 02_seed.sql
    │   └── 03_queries.sql
    └── phase4_mysql/
        ├── 01_schema.sql
        ├── 02_seed.sql
        ├── 03_functions.sql
        ├── 04_cursors.sql
        ├── 05_procedures.sql
        ├── 06_triggers.sql
        ├── 07_demo.sql
        └── run_all.sh
```

## Project Phases

| Phase | Topic | Pages in merged PDF | Platform |
|-------|-------|---------------------|----------|
| 1 | Case Study: entities, relationships, business rules | 1–9 | n/a |
| 2 | ER modelling and conversion to a relational schema | 10–22 | PostgreSQL |
| 3 | Normalization (UNF → BCNF) and SQL implementation | 23–49 | PostgreSQL DDL (evidence run on SQLite 3) |
| 4 | Cursors, stored procedures, functions and triggers | 50–81 | MySQL 8.0 |

---

## What's In Scope

**Included:** artisan registration and skills, guild records, GI tags and authorizations, raw material batches, inspection audits, handicraft items, provenance certificates, exhibitions, and buyer authenticity checks.

**Not included:** online payments, shipping/courier, artisan pensions, workshop rental management.

---

## Data Model

### Entities (10)

`Master_Artisan` · `Artisan_Guild` · `GI_Tag_Registry` · `Raw_Material_Batch` · `Handicraft_Item` · `Provenance_Certificate` (weak entity) · `Inspection_Officer` · `Exhibition_Gallery` · `Buyer_Collector` · `Verification_Audit_Log`

### Relationships (8)

| Relationship | Entities | Type |
|--------------|----------|------|
| `member_of` | Artisan_Guild – Master_Artisan | 1:N |
| `authorizes_craft` | GI_Tag_Registry – Master_Artisan | M:N |
| `crafts_artifact` | Master_Artisan – Handicraft_Item | 1:N |
| `utilizes_material` | Handicraft_Item – Raw_Material_Batch | M:N |
| `authenticates_item` | Handicraft_Item – Provenance_Certificate | 1:1 |
| `conducts_audit` | Inspection_Officer – Raw_Material_Batch | 1:N |
| `showcases_item` | Handicraft_Item – Exhibition_Gallery | M:N |
| `verifies_provenance` | Buyer_Collector – Handicraft_Item | M:N |

### Final Relational Schema (16 tables, BCNF)

| Table | Primary key |
|-------|-------------|
| `Artisan_Guild` | Guild_ID |
| `Master_Artisan` | Artisan_ID |
| `Artisan_Skill` | (Artisan_ID, Skill_Name) |
| `GI_Tag_Registry` | GI_Tag_Code |
| `Artisan_GI_Authorization` | (Artisan_ID, GI_Tag_Code) |
| `Raw_Material_Batch` | Batch_ID |
| `Inspection_Officer` | Inspector_ID |
| `Verification_Audit_Log` | Audit_ID |
| `Handicraft_Item` | Artifact_ID |
| `Item_Material_Usage` | (Artifact_ID, Batch_ID, Usage_Timestamp) |
| `Provenance_Certificate` | (Artifact_ID, Certificate_Seq_Number); Artifact_ID also UNIQUE |
| `Exhibition_Gallery` | Gallery_ID |
| `Exhibition_Display` | (Artifact_ID, Gallery_ID, Display_Start_Date) |
| `Buyer_Collector` | Buyer_ID |
| `Buyer_GI_Preference` | (Buyer_ID, GI_Category) |
| `Provenance_Verification` | (Buyer_ID, Artifact_ID, Query_Timestamp) |

Composite attributes are flattened into columns; multivalued attributes (skills, preferred GI categories) are separate tables; `Age_Of_Batch_Days` is derived (`Audit_Date − Procurement_Date`) rather than stored.

### Key Business Rules

- An audit with a compliance score below 70 cannot be marked `Certified_GI`.
- Each handicraft item has at most one provenance certificate.
- Audit date must not be before the batch procurement date.
- Display end date must not be before display start date.
- Purity is 0–100; compliance score is 1–100.

---

## Phase 4: Stored Programs (MySQL 8.0)

Phase 4 adds three supporting tables (`Batch_Quality_Report`, `GI_License_Alert`, `Valuation_Audit_Trail`) and eight programs:

| # | Program | Type | Purpose |
|---|---------|------|---------|
| 1 | `sp_generate_batch_quality_report` | Cursor | Classifies each batch as PREMIUM / ACCEPTABLE / SUBSTANDARD / NOT_AUDITED |
| 2 | `sp_flag_expiring_licenses` | Cursor | Flags expired or soon-to-expire GI licences |
| 3 | `sp_register_handicraft_item` | Procedure | Registers an item and its material usage atomically, after licence and stock checks |
| 4 | `sp_issue_provenance_certificate` | Procedure | Validates eligibility, picks a tier, generates a SHA-256 hash and sequence number |
| 5 | `fn_batch_remaining_kg` | Function | Remaining weight of a batch (returns −1 if not found) |
| 6 | `fn_license_status` | Function | ACTIVE / EXPIRING_SOON / EXPIRED / NOT_YET_VALID / NOT_AUTHORIZED |
| 7 | `trg_audit_before_insert` | Trigger | Rejects audits dated before procurement or Certified_GI with score < 70 |
| 8 | `trg_item_valuation_after_update` | Trigger | Logs valuation changes and blocks setting a valuation to NULL |

### Running Phase 4

Scripts live in `sql/phase4_mysql/` and must run in dependency order (functions before the programs that call them):

```bash
cd sql/phase4_mysql
./run_all.sh root        # runs 01–06 in order, asks for the MySQL password once
mysql -u root -p < 07_demo.sql   # optional: demo calls from the report
```

`07_demo.sql` intentionally includes statements that fail (invalid audits, NULL valuation) to show the triggers and handlers working. It changes data (e.g. creates item 1003), so run it once per fresh database; to run it again, re-run `run_all.sh` first to rebuild.

**MySQL notes:** use 8.0.16 or newer so `CHECK` constraints are enforced. Foreign keys are written as table-level `FOREIGN KEY` clauses because MySQL ignores inline `REFERENCES`.

---

## Running Phase 3 (PostgreSQL)

```bash
createdb kalasetu_phase3
psql -d kalasetu_phase3 -f sql/phase3_postgres/01_schema.sql
psql -d kalasetu_phase3 -f sql/phase3_postgres/02_seed.sql
psql -d kalasetu_phase3 -f sql/phase3_postgres/03_queries.sql
```

The Phase 3 screenshots in the report were generated on SQLite 3 because no PostgreSQL server was available. The DDL itself is PostgreSQL-compatible.

---

## Known Limitations

- Minimum-participation rules (e.g. every item must use a material batch, every guild must have an artisan) are not enforced by plain constraints. Phase 4 enforces some only for items created through `sp_register_handicraft_item`; a direct `INSERT` into `Handicraft_Item` bypasses them.
- Report and alert tables are refreshed on demand. Scheduling them with a MySQL `EVENT` is a possible next step.
- All sample data is fictional.
