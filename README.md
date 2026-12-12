# 🌊 Snowflake Streams and Tasks

> Architecture and design rationale: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

[![Snowflake](https://img.shields.io/badge/Snowflake-Cloud%20Data%20Platform-29B5E8?style=flat&logo=snowflake)](https://www.snowflake.com/)
[![SQL](https://img.shields.io/badge/SQL-Snowflake%20Dialect-lightgrey)](https://docs.snowflake.com/)
[![Status](https://img.shields.io/badge/Status-Educational-success)](https://github.com/ElliottFairhall/Snowflake_Streams_Tasks)

A foundational guide to building continuous data pipelines and implementing **Change Data Capture (CDC)** using
**Snowflake Streams** and **Tasks**.

______________________________________________________________________

## Key Features

- **Streams**: Capturing inserts, updates, and deletes (CDC) natively on tables and views.
- **Tasks**: Scheduling SQL statements and stored procedures on a cron timetable.
- **Event-driven Pipelines**: Combining streams and tasks to process only new data.

______________________________________________________________________

## Project Structure

```text
Snowflake_Streams_Tasks/
├── README.md               # You are here
├── Tutorial/
│   └── STREAMS_TASKS_TUTORIAL.md # Step-by-step walkthrough
├── scripts/
│   └── 01_placeholder_script.sql # Reference script
├── notebook/
│   └── Streams_Tasks_Tutorial.ipynb
└── data/                   # Initialised as empty
```

______________________________________________________________________

## Getting Started

> **Environment Setup:** Before beginning, execute `scripts/00_setup_environment.sql` to provision the necessary
> databases, schemas, and sample data for this project.

1. Review the **[Streams and Tasks Tutorial](Tutorial/STREAMS_TASKS_TUTORIAL.md)**.
2. Use the provided Jupyter notebook for hands-on exercises.

______________________________________________________________________

## Author

**Elliott Fairhall** *Data Engineering Educational Series*

______________________________________________________________________

More projects on [Data Flakes](https://www.data-flakes.dev/projects/).
