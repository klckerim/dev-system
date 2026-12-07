---
name: dotnet-conventions
description: C# / .NET / ASP.NET Core / EF Core coding conventions. Use when writing, changing, or reviewing C# code, .csproj files, or .NET tests.
paths: "**/*.cs, **/*.csproj, **/*.sln, **/*.slnx, **/Directory.*.props"
---

# .NET conventions

Project-specific choices in AGENTS.md override these defaults. Follow existing patterns in the codebase first.

## Project setup
- Target the current .NET LTS unless the project says otherwise. `<Nullable>enable</Nullable>`, `<ImplicitUsings>enable</ImplicitUsings>`.
- Central package management (`Directory.Packages.props`) once there is more than one project.
- Warnings are not ignored; fix them or suppress with a justification comment.
- Secrets: `dotnet user-secrets` locally, environment variables in deployment. Never in `appsettings*.json`.

## C# style
- File-scoped namespaces, one public type per file, `sealed` by default for classes not designed for inheritance.
- `async` all the way down; pass `CancellationToken` through; never `.Result`, `.Wait()`, or `async void` (except event handlers).
- Prefer records for DTOs and value objects. Don't expose EF entities from APIs.
- Guard clauses over nested ifs. Throw specific exceptions; don't use exceptions for expected control flow.

## ASP.NET Core
- Use the API style already in the project (minimal APIs grouped by feature, or controllers). New projects: minimal APIs with `MapGroup` per feature.
- Errors as RFC 7807 `ProblemDetails` (`AddProblemDetails`, `TypedResults.Problem`/`ValidationProblem`).
- Validate requests at the edge (FluentValidation or endpoint filters). Return 400 for validation, 404 for missing, 409 for conflicts.
- Options pattern (`IOptions<T>` with `ValidateOnStart`) for configuration; no raw `IConfiguration` lookups in business code.
- DI lifetimes: DbContext scoped; no captive dependencies (singleton holding scoped).
- Structured logging with message templates: `logger.LogInformation("Order {OrderId} created", id)`. No string interpolation in log calls, no PII.

## EF Core
- Reads: `AsNoTracking()` and project to DTOs with `Select`. Watch for N+1; use `Include` or projection deliberately.
- No lazy loading. Configure entities with `IEntityTypeConfiguration<T>` classes.
- Schema changes only through migrations; follow the `ef-migration` skill.
- Use transactions explicitly when one operation spans multiple `SaveChanges` calls.

## Observability and operations
- Health checks: `/health/live` and `/health/ready` (ready checks the database and other dependencies).
- OpenTelemetry for traces, metrics, and logs (`AddOpenTelemetry()` with ASP.NET Core, HttpClient, and EF Core instrumentation); export via OTLP. Correlate logs with trace ids.
- Multi-service apps: prefer .NET Aspire (AppHost + ServiceDefaults) for local orchestration and its dashboard. Single API + database: `compose.yaml` is enough.
- Local infrastructure runs in containers (`compose.yaml`): PostgreSQL by default; SQL Server 2022 works on Apple Silicon through Rosetta emulation in OrbStack/Docker.

## Testing
- xUnit. Integration tests via `WebApplicationFactory<Program>`; real database via Testcontainers rather than the EF in-memory provider (needs OrbStack/Docker running).
- Assertions: built-in `Assert` or Shouldly. Don't add FluentAssertions v8+ (commercial license).
- Test names describe behavior: `CreateOrder_WhenStockIsInsufficient_ReturnsConflict`.

## Docs
- For API details or version-specific behavior, check the Microsoft Learn MCP server (`microsoft-learn`) instead of relying on memory.
