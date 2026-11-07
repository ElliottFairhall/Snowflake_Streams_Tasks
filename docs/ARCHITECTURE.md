# Snowflake Streams and Tasks - Architecture and design rationale

*Last updated: 2026-11-07 · commit 2edefc322*

## 1. Purpose and scope

A learning tutorial on change data capture with Snowflake streams and scheduled tasks, ending in an SCD Type 2 history
table maintained by a task-driven stored procedure. The runnable material is the notebook; the SQL scripts are thin. It
is for the author's own development and for readers. It is not a production pipeline. The repository does not say
whether it was run against a trial, sandbox or other account; that is not documented.

## 2. How this project was built

This project was built with Claude Code (Anthropic's AI coding assistant) in a complementary role. Elliott Fairhall is
the author and owner: the project is debugged, tested and used by him for learning and development, and the design
decisions below are explained so that they can be understood, questioned and learned from. The repository holds no
record of the notebook's run results (no outputs are stored), so this document does not claim one.

## 3. Architecture at a glance

```mermaid
graph LR
    dml["INSERT, UPDATE, DELETE - (Snowflake SQL)"] -->|change| cust["customers - (table)"]
    cust -->|is tracked by| stream["customers_stream - (stream, standard)"]
    task["cdc_task, 1 MINUTE - (task + SYSTEM STREAM_HAS_DATA)"] -->|calls when data exists| proc["process_customer_changes - (SQL scripting procedure)"]
    proc -->|reads| stream
    proc -->|closes and inserts rows in| hist["customers_history - (SCD Type 2 table)"]
    wh["streams_tasks_wh XSMALL - (virtual warehouse)"] -->|provides compute to| task
```

The stream records changes since its offset. The task wakes every minute, checks the stream cheaply, and only then runs
the procedure, which applies the changes to the history table.

## 4. Learning path

The notebook is the primary path (the pattern it states is "Setup, Demo, Cleanup"):

| Step | Notebook section    | What it teaches                                                                        | Why here                                                   |
| ---- | ------------------- | -------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| 1-2  | Setup, initial data | Own database, warehouse (XSMALL, `AUTO_SUSPEND = 60`), two tables, five rows           | Self-contained, disposable environment                     |
| 3    | Create stream       | `CREATE STREAM ... ON TABLE`; empty at creation                                        | Shows a stream starts empty, so changes must come after it |
| 4    | Change and observe  | An insert, an update and a delete seen as `METADATA$ACTION` / `METADATA$ISUPDATE` rows | Makes CDC concrete before automating it                    |
| 5    | Procedure           | SCD Type 2: close old rows, insert new ones; then see the stream emptied               | Consumption is demonstrated manually first                 |
| 6    | Task                | `SCHEDULE = '1 MINUTE'`, `WHEN SYSTEM$STREAM_HAS_DATA`, `RESUME`                       | Automates the step the reader has just done by hand        |
| 7    | Test the pipeline   | More changes, `TASK_HISTORY`, final history                                            | Proof the loop works unattended                            |
| 8    | Cleanup             | Suspend the task, drop database and warehouse                                          | Stops compute and removes everything                       |

`scripts/00_setup_environment.sql` is a separate, parallel setup (`STREAMS_RAW.STAGING.CUSTOMERS`, `COMPUTE_WH`) that
the notebook does not use. `scripts/01_placeholder_script.sql` is a comment-only stub stating that the tutorial "did not
contain code blocks for a complete script extraction".

## 5. Design rationale

### Manual consumption before the task

- **Why:** a task hides the moment a stream is consumed. Calling the procedure by hand and then selecting from the
  stream (now empty) shows the offset advancing, which makes the later automation understandable.
- **Gave up:** a longer notebook with a step that the task later repeats.
- **Alternative not taken:** create the task immediately and let the reader watch history fill.
- **Evidence:** inferred from the notebook order.

### Notebook with its own database and warehouse

- **Why:** the notebook creates `streams_tasks_tutorial_db` and `streams_tasks_wh`, and cleanup drops both, so it cannot
  touch the script path's `STREAMS_RAW` and `STREAMS_ANALYTICS` databases.
- **Gave up:** `CREATE OR REPLACE DATABASE` and `CREATE OR REPLACE WAREHOUSE` would destroy any existing objects with
  those names. The names are specific to the tutorial, which makes that unlikely, not impossible.
- **Alternative not taken:** `CREATE ... IF NOT EXISTS` plus an explicit guard.
- **Evidence:** documented in the notebook (cleanup section) and visible in the code.

### Task safety: 1-minute schedule, stream condition, small warehouse, explicit suspend

- **Why:** `WHEN SYSTEM$STREAM_HAS_DATA(...)` skips runs with nothing to do, and `AUTO_SUSPEND = 60` on an XSMALL
  warehouse bounds idle cost. Cleanup suspends the task before dropping the database.
- **Gave up:** the cost of a task left running if the reader stops before cleanup. A resumed task keeps firing on its
  schedule until suspended or dropped; this is the main hazard of the tutorial and the notebook mentions it only through
  the cleanup cell. Whether a skipped run still wakes the warehouse is not stated. `TODO: verify`
- **Alternative not taken:** a serverless task (the tutorial text mentions serverless compute but the notebook uses a
  named warehouse), or a longer schedule.
- **Evidence:** inferred from the code; the cleanup order is visible.

### SCD Type 2 with a stream and a two-statement procedure

- **Why:** it is the classic CDC example and shows why `METADATA$ISUPDATE` matters: an update appears as a delete plus
  an insert.
- **Gave up:** correctness at the edges. The procedure runs an `UPDATE` then an `INSERT`, each reading the stream. The
  notebook does not wrap them in an explicit transaction, so whether the second statement still sees the stream's rows
  depends on when the offset advances. `TODO: verify` by running it and reading `customers_history`. Also, the stream is
  created after the five initial rows, so those rows (and any customer deleted before first change) never reach history;
  there is no backfill.
- **Alternative not taken:** a single `MERGE` inside an explicit transaction, or a dynamic table for the simple case.
- **Evidence:** inferred from the code.

### Scripts thin, notebook full

- **Why (inferred):** the script extractor found no code blocks in the markdown tutorial, because the working code lives
  in the notebook; hence the placeholder script.
- **Gave up:** consistency with the sibling tutorials, which have a numbered script per topic.
- **Evidence:** documented in `01_placeholder_script.sql`.

## 6. Quality and testing

No tests or CI. The notebook has no stored outputs, so correctness depends on the reader running it. Failure shows as an
empty or duplicated `customers_history`, or `TASK_HISTORY` rows in a failed or skipped state.

## 7. Constraints, limitations and known gaps

- The setup script now begins with a warning that it drops and recreates these tables (a reset step), and should only be
  run in a scratch account or clean database. Each tutorial now has its own database names (prefix `STREAMS_` here), so
  it no longer touches another tutorial's tables (changed 2026-11-07).
- `00_setup_environment.sql` uses `CREATE OR REPLACE TABLE` on `STREAMS_RAW.STAGING.CUSTOMERS`, which the Snowpipe and
  Stored Procedures tutorials also create with different columns, in their own prefixed databases, so they do not
  collide.
- The 00 script and the notebook use different objects; the 00 script's table is never given a stream.
- The tutorial markdown says tasks are enabled, disabled, resumed and suspended "using the `TASK_HISTORY` table
  function"; that function reports history, and `ALTER TASK ... RESUME` / `SUSPEND` do the state changes.
- The tutorial links to an external repository under an older name (`Snowflake_Tasks_Streams`) rather than the local
  notebook.
- `CREATE OR REPLACE STREAM` / `TASK` are used in the notebook; replacing a stream resets its offset and drops
  unconsumed changes. Acceptable in a disposable database, not elsewhere.
- Task privileges and the role used by the notebook are not stated. `TODO: verify`
- The notebook's `OFFSET`-free design avoids timing dependence, but the 1-minute task needs the reader to wait for a
  run.

## 8. Running and extending

Setup and usage are in the [README](../README.md) and the [tutorial](../Tutorial/STREAMS_TASKS_TUTORIAL.md). To extend
safely: keep cleanup as the last notebook step, put a transaction around any multi-statement stream consumer, and keep
the tutorial's own database name.

## 9. Rationale (confirmed by the owner)

Confirmed by Elliott Fairhall on 2026-11-07. This reasoning was first reconstructed from the code and commit history;
the owner has since agreed it is correct, so it is now the stated rationale rather than an inference.

- The manual procedure call comes before the task so the reader sees the stream consumed.
- A named XSMALL warehouse was used instead of serverless tasks for visible, bounded cost.
- SCD Type 2 was chosen as the capstone because it uses both halves of an update record.
- The notebook was built as the real exercise and the SQL scripts left as stubs.
- No backfill of pre-stream rows was intended; it is a simplification.
