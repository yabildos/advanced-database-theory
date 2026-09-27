# advanced-database-theory

Development environment: PostgreSQL provided by a Nix flake with direnv.

After reviewing `.envrc`, run:

```bash
direnv allow
```

Start the project-local PostgreSQL server and connect to it:

```bash
just db
just psql
```

The first command initializes `.postgres-data` when needed. The server listens
only on a Unix socket inside the project directory. Other useful commands are
`just db-status` and `just db-stop`.

## Project structure

```text
course-materials/
  assignments/        Assignment specifications
  lectures/           Lecture materials
data/
  input/              Source datasets
  output/             Generated exports
database/
  diagrams/           Database diagrams
  sql/                Schema, data, and access-control scripts
deliverables/
  lab-1/              Lab 1 reports and supporting assets
  project/part-0/     Project Part 0 deliverables
logs/                  Local PostgreSQL logs
```

Nix, direnv, task-runner, and PostgreSQL runtime files remain at the repository
root because the development commands depend on their locations.
