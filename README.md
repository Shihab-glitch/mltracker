# MLTracker

MLTracker is a database-focused project for tracking machine-learning experiments, datasets, model versions, GPU jobs, resource usage, and audit history.

The project uses **MariaDB**, **Python**, and SQL to demonstrate relational database design, constraints, advanced queries, transactions, concurrency control, triggers, stored procedures, indexing, and performance analysis.

> **Project status:** The repository and proposal are present, and the schema/rebuild workflow is being developed. The current SQL schema is a placeholder; the complete 23-table implementation is the next major milestone.

## Project Goals

- Record users, teams, roles, projects, and access relationships.
- Track datasets and immutable dataset versions.
- Store experiments, runs, hyperparameters, metrics, artifacts, and tags.
- Manage models, model versions, evaluations, and deployments.
- Track GPU nodes, queued/running jobs, and resource-usage samples.
- Preserve changes in an audit log.
- Demonstrate safe GPU allocation for concurrent sessions.
- Compare query plans and timings before and after indexing.

## Implemented Features

- MariaDB database rebuild script.
- Database configuration through `~/.mltracker.cnf`.
- ER diagrams in Draw.io format and PDF.
- LaTeX project proposal and compiled proposal PDF.
- Initial schema scaffold.

## Planned Database Design

The planned schema contains the following domains:

### Access

- `users`
- `roles`
- `user_roles`
- `teams`
- `team_members`

### Projects and Data

- `projects`
- `datasets`
- `dataset_versions`

### Experiments

- `experiments`
- `runs`
- `hyperparameters`
- `metrics`
- `artifacts`
- `tags`
- `run_tags`

### Models

- `models`
- `model_versions`
- `evaluations`
- `deployments`

### Infrastructure

- `gpu_nodes`
- `jobs`
- `job_resource_usage`

### Audit

- `audit_log`

## Demonstration Highlights

Planned SQL demonstrations include:

- Finding the best run for an experiment with a window function.
- Comparing metric trends by run and step.
- Calculating GPU utilization by team.
- Producing a view of models currently in production.
- Auditing changes with triggers.
- Preventing deletion of deployed model versions.
- Allocating GPUs with `SELECT ... FOR UPDATE` inside a transaction.
- Comparing `EXPLAIN` output before and after adding indexes.

## Requirements

- Linux or another Unix-like environment
- MariaDB server and client
- Bash
- Python 3
- LaTeX, only if rebuilding the proposal PDF

Optional tools:

- DBeaver or MariaDB CLI
- draw.io
- Python Faker for seed data
- Flask, if the optional interface is implemented

## MariaDB Configuration

The rebuild script reads database credentials from:

```text
~/.mltracker.cnf
```

Create the file with restrictive permissions:

```bash
cat > ~/.mltracker.cnf <<'EOF'
[client]
user=YOUR_MARIADB_USER
password=YOUR_MARIADB_PASSWORD
host=localhost
EOF

chmod 600 ~/.mltracker.cnf
```

The configuration must allow the MariaDB user to drop and create the `mltracker` database.

## Rebuild the Database

From the repository root:

```bash
chmod +x scripts/rebuild.sh
./scripts/rebuild.sh
```

The rebuild script:

1. Reads credentials from `~/.mltracker.cnf`.
2. Drops `mltracker` if it exists.
3. Creates a UTF-8 `mltracker` database.
4. Executes every SQL file under `schema/` in filename order.

To verify the schema manually:

```bash
mariadb --defaults-extra-file="$HOME/.mltracker.cnf" mltracker \
  -e "SHOW TABLES;"
```

## Manual Database Setup

To create and load the database without the rebuild script:

```bash
mariadb -u YOUR_MARIADB_USER -p \
  -e "DROP DATABASE IF EXISTS mltracker; CREATE DATABASE mltracker CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

mariadb -u YOUR_MARIADB_USER -p mltracker < schema/01_tables.sql
```

## Repository Structure

```text
mltracker/
├── README.md
├── schema/
│   ├── 01_tables.sql
│   ├── 02_triggers.sql
│   └── 03_views.sql
├── seed/
│   └── Python seed scripts
├── queries/
│   └── 15–20 showcase SQL queries
├── docs/
│   ├── ER
│   ├── LaTeX_Proposal
│   ├── Normalization notes
│   └── Report drafts
├── scripts/
│   ├── rebuild.sh
│   └── helper scripts
└── .gitignore
```

## Folder Guide

- `schema/`: MariaDB DDL files for tables, triggers, views, procedures, and constraints.
- `seed/`: Repeatable Python scripts for users, projects, runs, metrics, jobs, and resource data.
- `queries/`: Numbered showcase SQL queries and example output.
- `docs/`: ER diagrams, normalization notes, proposal files, report drafts, and viva material.
- `scripts/`: Database rebuild and helper scripts.

## ER Diagram

The entity-relationship diagrams are available in:

- [`docs/ER/mltracker_er.drawio`](docs/ER/mltracker_er.drawio)
- [`docs/ER/mltracker_er.drawio.pdf`](docs/ER/mltracker_er.drawio.pdf)

The proposal source and rendered PDF are in:

- [`docs/LaTeX_Proposal/DBMS_Proposal.tex`](docs/LaTeX_Proposal/DBMS_Proposal_V02.tex)
- [`docs/LaTeX_Proposal/DBMS_Prop_076.pdf`](docs/LaTeX_Proposal/DBMS_Proposal_V02.pdf)

## Development Roadmap

- [ ] Replace the placeholder schema with the complete DDL.
- [ ] Add primary keys, foreign keys, unique constraints, checks, and delete rules.
- [ ] Build repeatable Python seed data.
- [ ] Add realistic metric curves and at least 500,000 metric rows.
- [ ] Add audit and protected-deletion triggers.
- [ ] Implement the GPU allocation stored procedure.
- [ ] Demonstrate locked and unlocked concurrent allocation.
- [ ] Add analytical queries and reporting views.
- [ ] Compare query plans before and after indexing.
- [ ] Add a minimal CLI interfac.
- [ ] Document test cases and performance results.

## Design Notes

### Hyperparameters

Hyperparameters use key-value rows instead of fixed experiment-specific columns. This EAV-style design supports a different parameter set for every run.

### GPU Allocation

Allocated GPUs should be derived from jobs with `running` status. A separate stored count would duplicate state and could become inconsistent.

### Team Billing

`jobs.team_id` is retained because a user can belong to multiple teams. The team identifier records the billing or ownership context of a job.

### Deployed Model Protection

The completed schema will include a trigger that prevents deletion of a model version if a deployment record references it.

## Author

**Shihab Ahmad Rafi**
