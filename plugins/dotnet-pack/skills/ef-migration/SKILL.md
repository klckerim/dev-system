---
name: ef-migration
description: Safely create, review, and apply EF Core migrations. Use whenever an entity, DbContext, or entity configuration changes in a way that affects the database schema.
argument-hint: "[MigrationName]"
---

Create and review an EF Core migration: $ARGUMENTS

## 1. Locate projects
Find the project containing the `DbContext` (`--project`) and the startup/API project (`--startup-project`). Check AGENTS.md first. Confirm `dotnet ef` is available (`dotnet ef --version`); if not, tell me to run `dotnet tool install -g dotnet-ef` (don't install it yourself).

## 2. Create
```bash
dotnet ef migrations add <PascalCaseName> --project <Data.csproj> --startup-project <Api.csproj>
```
The name describes the change: `AddOrderStatus`, `RenameCustomerEmail`. Never edit `*.Designer.cs` or `*ModelSnapshot.cs`; a hook blocks it.

## 3. Review the generated `Up`/`Down` — report each item
- **Data loss**: `DropColumn`, `DropTable`, narrowing `AlterColumn` (shorter length, type change, nullable → non-null without default).
- **Renames**: EF often generates drop + add instead of rename. If so, replace with `RenameColumn`/`RenameTable` in the migration file.
- **Non-null column on existing table** needs a default value or a data backfill step.
- **Indexes on large tables** and long locks: call them out.
- `Down` actually reverses `Up`.

## 4. Script and apply
- Show the SQL: `dotnet ef migrations script --idempotent --project … --startup-project …` (for the new migration range only when the history is long).
- Apply only to the **local** database: `dotnet ef database update …`. For any other environment, stop and ask.
- If the migration is wrong and not yet applied anywhere shared: `dotnet ef migrations remove`, fix the model, re-create.

## 5. Report
Migration name, summary of schema changes, risks found, and whether it was applied locally.
