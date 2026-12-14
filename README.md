# AIContext

**Keep AI coding instructions in one reviewed source — and let CI prove they're in sync.**

AIContext is an open-source format and CLI. You write your project's AI coding
instructions once in `.aicontext/` (plain Markdown and JSON), and it generates
the files that GitHub Copilot, Claude Code, Cursor, Windsurf, Devin, Aider and
the tools that read `AGENTS.md` load.

- **Safe by default** – never overwrites a hand-written instruction file without
  `--force`, and never writes or deletes outside the project (symlinks and
  junctions included).
- **Faithful scopes** – in the `split` layout one rule becomes Copilot `applyTo`,
  Claude `paths`, Cursor `globs` or a Windsurf `trigger: glob` rule; if a tool
  cannot express the scope exactly, the export is refused instead of widening the rule.
- **Deterministic, CI-friendly** – the same sources give byte-identical files;
  `aicontext export --check` exits with `1` when generated files are missing or stale.
- **No Node, no account** – a standalone binary or a `dotnet tool`; validation
  and export run locally, without model calls.

![Terminal: aicontext export creates AGENTS.md and the Copilot instructions; after one rule changes, export --check reports both files out of date with exit code 1; export updates them and git diff --stat shows the change in the source and in both files](docs/assets/demo-drift.gif)

<sub>A real terminal session with aicontext 0.8.0 on Ubuntu: the commands are typed by [a script](./docs/assets/demo-drift.sh) and their output is not edited.</sub>

**Install** – pick one:

- No .NET: [download the standalone binary](https://github.com/aicontext-dev/aicontext/releases/latest) for Windows, Linux or macOS.
- .NET 10 SDK or later: `dotnet tool install --global AIContext.CLI`, or run it without installing: `dnx AIContext.CLI validate`.
- Pinned in a .NET repository: `dotnet new tool-manifest`, then `dotnet tool install AIContext.CLI`; CI runs `dotnet tool restore` and `dotnet aicontext export --target all --check`.

**[Try the small demo](./demos/01-basics/README.md)** ·
[Alternatives](#alternatives) ·
[Share feedback](https://github.com/aicontext-dev/aicontext/issues/31)

[MIT licensed](./LICENSE). Pre-1.0 tooling and a draft specification: read the [limits](#limits) before you adopt it.

## The problem

AI coding tools use different instruction files and loading rules. If you or
your team maintain the same guidance in files such as `AGENTS.md`, `CLAUDE.md`
and Copilot instructions, a change to one copy can leave the others out of date.

## The result

You write the knowledge once in `.aicontext/` (plain markdown) and `aicontext export` generates files for your selected targets:

```text
Before: the same text kept by hand        After: one source, generated files
  AGENTS.md                                 .aicontext/              <- you edit this
  CLAUDE.md                                   README.md, constraints.md, rules/ui.md, ...
  .github/copilot-instructions.md           AGENTS.md, CLAUDE.md, ... <- generated, never edited
  .cursor/rules/project.mdc
```

The output is deterministic (no timestamps, always LF), so unchanged sources produce no diff, and CI can verify that the generated files are up to date.

## Try it

Start with the [Windows/Linux demo](./demos/01-basics/README.md). It includes
a ready-to-copy sample and a pinned standalone CLI, so you do not need Git,
the .NET SDK or an AI account. Work in a separate practice folder.
Prefer watching first? There is an [animated overview on Vimeo](https://vimeo.com/1249768593)
(1:30; an illustration, not a recording, see [Limits](#limits)).

After copying the sample and downloading the CLI, the workflow is:

```text
validate -> export -> change one source rule -> check detects drift -> export
```

For example, in the demo's PowerShell terminal:

```powershell
..\tools\aicontext\aicontext.exe validate
..\tools\aicontext\aicontext.exe export --target all
..\tools\aicontext\aicontext.exe export --target all --check
```

The sample configures only `agents` and `copilot`, so `all` means those two
targets, not every supported tool. The first export prints:

```text
# the tool prints the full path of each file; shortened here
Created (agents): AGENTS.md
Created (copilot): .github\copilot-instructions.md
Export completed (2 changed, 0 unchanged).
```

The guide then shows a stale check (exit `1`), an update, and a repeated export
that changes nothing. These targets demonstrate file synchronization; some
tools can load both files, so this is not a universal configuration recommendation.

Continue with [scoped rules or CI checks](./demos/README.md).
For your own project, see [installation](#cli) and the [user manual](./docs/user-manual.md).

## Is it for you?

A good fit:

- you or your team use two or more AI coding tools, or expect to;
- you want project guidance reviewed in pull requests like code;
- a large repository or monorepo, where scoped rules can reduce always-on content where the target supports them (`split` does not bound context size);
- CI should catch stale exports and flag obvious placeholders or possible secrets.

Probably not (yet):

- you use a single tool and a short hand-written file already works for you: keep it;
- you expect AIContext to write or extract the context for you: validation checks structure and flags obvious placeholders or possible secrets; it does not generate content or judge its usefulness;
- you need to enforce what an AI tool does: the context is guidance, and policy enforcement is a non-goal of the specification.

## Your existing files

AIContext protects hand-written instruction files by default.

- `export` replaces only files that carry the `Auto-generated by aicontext export` header. Any other existing file is a conflict: nothing is written (not even the other files) until you pass `--force`.
- `aicontext init` lists the hand-written instruction files it finds, and `aicontext export --dry-run` shows what would change. The user manual has a step-by-step migration recipe (chapter 11, B); git keeps your originals.
- Export never writes or deletes outside the project, even through symlinks or junctions, never reads a source of `.aicontext/` from outside it, and refuses a `context.json` that `validate` rejects.

## Supported tools

| Tool | Generated file | Scoped rules (`split` layout) |
|---|---|---|
| GitHub Copilot | `.github/copilot-instructions.md` | `.github/instructions/*.instructions.md` (`applyTo`) |
| Claude Code | `CLAUDE.md` | `.claude/rules/*.md` (`paths`) |
| Cursor | `.cursor/rules/*.mdc` | `.mdc` rules with `globs` or a description |
| Windsurf | `.windsurf/rules/*.md` | rules with `trigger: glob` or `model_decision` |
| Devin (opt-in) | `.devin/rules/*.md` | same format as Windsurf |
| Aider | `CONVENTIONS.md` | none (one file) |
| Tools that read `AGENTS.md` | `AGENTS.md` | none; optional nested `AGENTS.md` per directory |

Before you choose targets, read the [limits](#limits): some tools read several of these files together, and some read their file only when told to.

## Alternatives

AIContext is deliberately narrow. Depending on what you need, something else may fit better:

- **One `AGENTS.md`** – many tools read it directly. If that is enough for you, keep it.
- **[rulesync](https://github.com/dyoshikawa/rulesync)** – many tools, and besides rules also commands,
  MCP, subagents, skills and hooks; it can import your existing files.
- **[Ruler](https://github.com/intellectronica/ruler)** – many agents, MCP server propagation and
  nested `.ruler/` directories.

Choose AIContext when you want:

- instruction files only, committed to the repository and checked in CI;
- hand-written files that are never overwritten without `--force`;
- scoped rules that are refused rather than silently widened when a tool cannot express them;
- an open specification with a JSON Schema and a language-neutral [conformance suite](./conformance/README.md);
- a `dotnet tool` and a NuGet library, or a standalone binary.

The descriptions of the other projects summarize their own READMEs as of December 2026; check them for the current state.

## Related projects

- [Unplugged Manual](https://github.com/mortylen/unplugged-manual) – prompts and templates that make your AI agent write a short developer manual for people: one that still works without AI, internet or the original author. AIContext keeps the instructions for the agent; Unplugged Manual covers the person who has to work without one.

## Limits

- AIContext manages instruction files, not agent behavior: it cannot make a tool follow the rules, and validation checks structure, obvious placeholders and likely secrets, not whether the content is useful. If one short hand-written file already works for you, you may not need it.
- The specification is a draft (`0.1.0-draft`) and the tools are `0.x`, so formats and behavior can still change; see the [CHANGELOG](./CHANGELOG.md).
- The per-tool rule formats follow the vendors' documentation; they have not yet been verified against every tool in real projects.
- Some tools read several of these files together (for example the Local agent of Copilot in VS Code reads `AGENTS.md` and `CLAUDE.md` too). `aicontext status` shows the context size per tool and these overlaps as an estimate.
- A tool does not always read its file without help: Aider only reads `CONVENTIONS.md` when you start it with `aider --read CONVENTIONS.md` (or set `read: CONVENTIONS.md` in `.aider.conf.yml`), and some editors have settings for file-based instructions (for example in VS Code with Copilot). See "Does my tool read the generated file?" in the [user manual](./docs/user-manual.md).
- The secret lint is a heuristic and does not replace a dedicated secret scanner. More on what the tool does and does not protect against: [Security model and limits](./docs/user-manual.md#security-model-and-limits) and [SECURITY.md](./SECURITY.md).
- The standalone binaries are not code-signed; verify them against `SHA256SUMS.txt` (see [CLI](#cli)).
- The videos are silent, AI-generated animations based on the 0.7.0 documentation; their terminal sequences are illustrative, not recordings of the CLI.

## Specification

First public draft is available in [SPEC.md](./SPEC.md).

Versions: the specification (currently `0.1.0-draft`, the value of `specVersion` in `context.json`) and the tools (CLI and NuGet packages, currently `0.8.0`) are versioned independently. See [SPEC.md section 9.1](./SPEC.md#91-specification-version-vs-tool-version).

Schema: [schema/v1/context.schema.json](./schema/v1/context.schema.json)  
Governance: [GOVERNANCE.md](./GOVERNANCE.md)  
Security policy: [SECURITY.md](./SECURITY.md)  
Changelog: [CHANGELOG.md](./CHANGELOG.md)

Project decisions and rationale: [docs/decisions.md](./docs/decisions.md)

## How to use schema

Use the canonical schema URL in your `.aicontext/context.json`:

```json
{
  "$schema": "https://aicontext.dev/schema/v1/context.schema.json",
  "specVersion": "0.1.0",
  "project": {
    "name": "my-project"
  }
}
```

Then validate locally:

```powershell
aicontext validate
```

## Validation

Local validation command (from the repository root, without installing the tool; needs the .NET 10 SDK). The command names the framework, as CI does:

```powershell
dotnet run --project src/AIContext.CLI -f net10.0 -- validate --strict
```

CI workflows:

- [validate-aicontext.yml](./.github/workflows/validate-aicontext.yml)
- [pr-checks.yml](./.github/workflows/pr-checks.yml)

Test command (runs the tests on .NET 10):

```powershell
dotnet test tests/AIContext.Tests/AIContext.Tests.csproj -c Release
```

## CLI

### Standalone binary (no .NET required)

Download the archive for your platform from the [latest release](https://github.com/aicontext-dev/aicontext/releases/latest), extract it and put `aicontext` on your `PATH`:

| Platform | Asset |
|----------|-------|
| Windows x64 | `aicontext-win-x64.zip` |
| Linux x64 | `aicontext-linux-x64.tar.gz` |
| Linux arm64 | `aicontext-linux-arm64.tar.gz` |
| macOS Intel | `aicontext-osx-x64.tar.gz` |
| macOS Apple Silicon | `aicontext-osx-arm64.tar.gz` |

Verify the download against `SHA256SUMS.txt` from the same release. The binaries are not code-signed yet: on macOS run `xattr -d com.apple.quarantine aicontext` if Gatekeeper blocks a browser-downloaded file, and Windows SmartScreen may show a warning.

### .NET tool

If you already have the .NET SDK (10 or later):

```powershell
dotnet tool install --global AIContext.CLI
```

Update:

```powershell
dotnet tool update --global AIContext.CLI
```

Run:

```powershell
aicontext --help
```

Run it without installing (.NET 10 SDK or later; the first run asks before it downloads the package, `-y` answers yes). `--version` belongs to `dnx` itself, so the tool's version is `dnx AIContext.CLI -- --version`:

```powershell
dnx AIContext.CLI validate
```

Pin the version in a .NET repository with a local tool manifest, and commit the manifest that `dotnet new tool-manifest` creates; in CI, `dotnet tool restore` installs exactly that version:

```powershell
dotnet new tool-manifest
dotnet tool install AIContext.CLI
dotnet aicontext validate
```

Quickstart (full guide: [User manual](./docs/user-manual.md)):

```powershell
aicontext init --name my-project
aicontext validate
aicontext export --target all
```

Note:
- `validate` checks `context.json` against the JSON Schema embedded in the tool (the same schema as [schema/v1/context.schema.json](./schema/v1/context.schema.json)), warns about missing or empty recommended files (`architecture.md`, `decisions.md`, `constraints.md`) and about obvious placeholder text such as `TODO: …` (add `aicontext:allow-placeholder` to a line where it is intentional), reports whether the repository meets the Core or Extended profile (which describe structure only, not whether the content is useful), and scans the text files in `.aicontext/` (`.md`, `.mdc`, `.json`, `.yml`, `.yaml`, `.txt`, of any size) for common secret patterns (private keys, cloud/API tokens, hard-coded passwords, credentials in URLs; the secret value is never printed). This is a heuristic, not a guarantee, and it does not replace a dedicated secret-scanning tool; files with other extensions are not scanned, and a file that cannot be read is reported as a warning. Add `aicontext:allow-secret` to a line to mark an intentional example. Use `--strict` to treat warnings as errors (useful in CI).
- `export --target all` uses `exports.targets` from `.aicontext/context.json` when configured.
- `export` only overwrites files that carry the `Auto-generated by aicontext export` header. Any other existing file is reported as a conflict and nothing is written unless you pass `--force`.
- `export` output is deterministic (LF line endings, no timestamp; a `Source-hash` in the header identifies the sources), so unchanged sources never produce a diff. Unchanged files are not rewritten.
- `--dry-run` shows what would change; `--check` does the same and exits with code 1 when exports are missing or out of date (useful in CI).
- Invalid arguments never run a command: unknown options (for example a mistyped `--strcit`), missing option values and repeated options are rejected with exit code 1. `aicontext <command> --help` prints the usage of one command.
- `export` and `status` refuse a project that `validate` reports errors for (for example an unsupported `specVersion`, or a file of `.aicontext/` that is a link leading outside the project); warnings never block them. Export never writes or deletes outside the project (symlinks and junctions are resolved), and never touches a nested directory that has its own `.aicontext/`.

Current commands:

- `aicontext init [--path <directory>] [--name <project-name>] [--profile <core|extended>] [--force]`
- `aicontext --version`
- `aicontext validate [--path <directory>] [--strict]`
- `aicontext export [--target <agents|copilot|claude|cursor|windsurf|devin|aider>] [--path <directory>] [--layout <single|split>] [--force] [--dry-run] [--check]` (`--target` is optional when `exports.defaultTarget` is set; `--target` takes precedence)
- `aicontext export --target all [--path <directory>] [--layout <single|split>] [--force] [--dry-run] [--check]` (generates targets from `exports.targets`; if not set, generates all supported targets except `devin`)
- `aicontext status [--path <directory>] [--layout <single|split>]`: shows, per target, how much context is always on versus scoped/on-demand (with estimated tokens), whether the exports are in sync, and suggests the `split` layout when it would reduce always-on context.

### Rules and the split layout

By default every export is one file that contains all context. For larger projects, put guidance that only matters for part of the code into `.aicontext/rules/*.md` and set `"exports": { "layout": "split" }` (or pass `--layout split`):

```markdown
---
description: UI conventions for React components
paths: ["src/ui/**", "**/*.tsx"]
---

Use the shared design-system components.
```

- `paths` set: the rule applies only when working with matching files. Only `description` set: the agent loads it when relevant. Neither: always on. A key that is present but empty (`paths: []`, `description:`) is an error, never a quiet always-on rule. The header is a small, strict subset of YAML ([SPEC 4.4.1](./SPEC.md), with [conformance fixtures](./conformance/README.md)).
- A pattern in `paths` has one meaning in every tool ([SPEC 4.4.2](./SPEC.md)): it is relative to the project root and matches the whole path, so `*.ts` is the root-level files and `**/*.ts` the files at any depth, `src/**` is everything below `src`, and `src/**/*.{ts,tsx}` is a shorthand for two patterns. Syntax that tools read in different ways (`? [ ] ( ) !`, a leading or trailing `/`) is rejected with an error. Each tool gets the form its documentation says means the same; when it cannot be told a pattern faithfully (for example a comma in a pattern for Copilot or Cursor, or several patterns for Windsurf and Devin), the export fails with `AIC4107` and writes nothing, instead of changing the scope of the rule. The [user manual](./docs/user-manual.md) lists what each tool is documented to read.
- In the split layout `README.md` and `constraints.md` stay always on; scoped and on-demand content is exported as native rule files (Cursor `.mdc`, Copilot `.instructions.md`, Claude `.claude/rules`, Windsurf/Devin rules). Where a tool has no scoping (AGENTS.md, Aider, and on-demand content in Copilot and Claude) it stays in the main file.
- Generated rule files are named `aicontext-<name>` and are removed when their source disappears; your own rule files are never touched.
- `devin` is opt-in (not part of the default `all` set) because Devin also loads `.windsurf/rules`.
- `exports.nestedAgents: true` (split layout only) writes rules scoped to an exact directory (`services/billing/**`) to `services/billing/AGENTS.md` instead of the root `AGENTS.md`, so tools that only read `AGENTS.md` (Codex, Jules, Junie, ...) load them only when working there. Rules with other patterns (`**/*.ts`, `src/ui/**/*.tsx`, a bare `src/ui` or `src/ui/`) or non-existent directories stay in the root file; `aicontext status` shows which and why. Note that Copilot, Cursor and Devin also read `AGENTS.md`, so combining this with their native rule targets can load a rule twice.

## Website

Watch or star the repository if you want to follow updates.

GitHub Pages deployment workflow:

- [pages.yml](./.github/workflows/pages.yml)

Expected site URL:

- https://aicontext.dev/

## Support

AIContext is free and MIT licensed. If it is useful to you and you feel like saying thanks,
you can [buy me a coffee](https://buymeacoffee.com/mortylen); it supports my open-source work
in general, AIContext included. It is entirely optional and does not buy priority, support or
features. Feedback in [issue #31](https://github.com/aicontext-dev/aicontext/issues/31),
bug reports and documentation fixes help just as much.
