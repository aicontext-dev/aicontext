# AIContext – User Manual

> Applies to version `0.8.0`.

---

## Contents

1. [What AIContext is and why use it](#1-what-aicontext-is-and-why-use-it)
2. [Quick start (5 minutes)](#2-quick-start-5-minutes)
3. [What is in the `.aicontext/` directory](#3-what-is-in-the-aicontext-directory)
4. [`context.json` and the schema](#4-contextjson-and-the-schema)
5. [CLI – all commands](#5-cli--all-commands)
6. [Exports – what is generated and how to work with it](#6-exports--what-is-generated-and-how-to-work-with-it)
7. [Rules and the `split` layout (for larger projects)](#7-rules-and-the-split-layout-for-larger-projects)
8. [Nested `AGENTS.md` (monorepos)](#8-nested-agentsmd-monorepos)
9. [Validation in detail](#9-validation-in-detail)
10. [Using it in CI](#10-using-it-in-ci)
11. [Recipes: typical situations](#11-recipes-typical-situations)
12. [Troubleshooting](#12-troubleshooting)
13. [How to write good context](#13-how-to-write-good-context)
14. [Glossary](#14-glossary)

Prefer a guided exercise? The [demo catalog](https://github.com/aicontext-dev/aicontext/blob/main/demos/README.md) includes
ready-to-copy projects for basic exports, scoped rules, and strict CI checks,
with shared instructions for Windows and Linux.

---

## 1. What AIContext is and why use it

AI coding assistants (GitHub Copilot, Cursor, Claude Code, Windsurf, Aider, …) need to know **how your project works**: what its architecture is, what must not be done, which conventions apply. Tools support different instruction files and loading rules, including:

| Tool | File |
|---|---|
| GitHub Copilot | `.github/copilot-instructions.md` |
| Claude Code | `CLAUDE.md` |
| Cursor | `.cursor/rules/*.mdc` |
| Windsurf | `.windsurf/rules/*.md` |
| Aider | `CONVENTIONS.md` |
| Many others (Codex, Copilot, …) | `AGENTS.md` |

If you or your team maintain the same guidance for several tools, the copies can drift apart over time.

**AIContext helps manage these copies:** you write the information **once** into the `.aicontext/` directory (plain markdown), and the `aicontext export` command generates files for your selected supported targets. Validation and export run locally, without an AI account or model calls.

```
.aicontext/   (written by you, single source of truth)
     │
     │  aicontext export
     ▼
AGENTS.md   CLAUDE.md   .github/copilot-instructions.md   .cursor/rules/…   …   (generated)
```

What else you get:

- **Checks** (`validate`): missing files, configuration errors, obvious placeholders and possible secrets; secret detection is heuristic, not comprehensive.
- **Context organization**: scoped rules can reduce always-on content where the target supports them; `split` does not guarantee a size limit (chapter 7).
- **Overview** (`status`): estimated context sizes and whether the exports are up to date, not a measurement of a live agent session.

What AIContext is **not**: it does not replace documentation or source code, and it does not guarantee agent behavior. If one short hand-written instruction file already works for you, you may not need it.

---

## 2. Quick start (5 minutes)

### Step 0: Prerequisites

You have two installation options:

- **Standalone binary (recommended, no .NET needed)** – download from a GitHub Release, see Step 1.
- **.NET tool** – requires the **.NET SDK 10 or later** (the tool targets .NET 10 and also runs on newer runtimes). Check with `dotnet --version`.

The language or project type of your repository does not matter – AIContext works with any project (Python, JavaScript, Go, …).

### Step 1: Installation

**A) Standalone binary (no .NET)**

On the [Releases](https://github.com/aicontext-dev/aicontext/releases/latest) page, download the archive for your system:

| System | File |
|---|---|
| Windows x64 | `aicontext-win-x64.zip` |
| Linux x64 | `aicontext-linux-x64.tar.gz` |
| Linux arm64 | `aicontext-linux-arm64.tar.gz` |
| macOS Intel | `aicontext-osx-x64.tar.gz` |
| macOS Apple Silicon | `aicontext-osx-arm64.tar.gz` |

Extract it and put `aicontext` (`aicontext.exe` on Windows) into a directory on your `PATH`. You can verify the file against `SHA256SUMS.txt` from the same page.

The binaries are not code-signed yet:
- **macOS:** if Gatekeeper blocks a file downloaded through a browser, run `xattr -d com.apple.quarantine aicontext`.
- **Windows:** SmartScreen may show a warning – More info → Run anyway.

```powershell
aicontext --help
```

**B) .NET tool**

```powershell
dotnet tool install --global AIContext.CLI
aicontext --help
```

To update later: `dotnet tool update --global AIContext.CLI`. To update the binary, download the new version from Releases.

### Step 2: Create the skeleton

In the root directory of your project:

```powershell
aicontext init --name my-project
```

Output:

```
Created: C:\projects\my-project\.aicontext\README.md
Created: C:\projects\my-project\.aicontext\context.json
Next: replace the TODO placeholders in .aicontext/ with real content; 'aicontext validate' reports them until you do.
```

Two files are created. If you omit `--name`, the directory name is used.

### Step 3: Write a short project description

Open `.aicontext/README.md` and replace `TODO`:

```markdown
# Project: my-project

Online shop selling coffee. Backend in C#, frontend in React.

**Tech stack:** .NET 10, EF Core, React 18, PostgreSQL  
**Architecture:** Vertical Slice Architecture  
**Testing:** xUnit + Playwright
```

The first `# …` line is omitted on export (the heading of generated files comes from `project.name`); the rest ends up in all generated files.

### Step 4: Check

```powershell
aicontext validate
```

Output for a fresh project:

```
WARNING AIC1105: Recommended file missing: .aicontext/architecture.md.
WARNING AIC1105: Recommended file missing: .aicontext/decisions.md.
WARNING AIC1105: Recommended file missing: .aicontext/constraints.md.
AIContext validation passed (Core profile).
Validation checks structure and obvious placeholders, not whether the content is useful or up to date.
Diagnostic codes: https://github.com/aicontext-dev/aicontext/blob/main/docs/user-manual.md#diagnostic-codes
```

It passed (Core profile), but the tool recommends adding three files (chapter 3). You do not have to yet. Each warning and error starts with its code (`AIC1105`); the last line links to the list of codes in chapter 12. If you skipped Step 3, `validate` also warns about every remaining placeholder (`Placeholder text in .aicontext/README.md:3 …`).

### Step 5: Export

```powershell
aicontext export --target all
```

Output:

```
Created (agents): C:\projects\my-project\AGENTS.md
Created (copilot): C:\projects\my-project\.github\copilot-instructions.md
Created (claude): C:\projects\my-project\CLAUDE.md
Created (cursor): C:\projects\my-project\.cursor\rules\project.mdc
Created (windsurf): C:\projects\my-project\.windsurf\rules\project.md
Created (aider): C:\projects\my-project\CONVENTIONS.md
Export completed (6 changed, 0 unchanged).
```

Done. The files are generated, and most assistants pick them up from the repository by themselves. A few tools need one extra step, most notably **Aider**, which only reads `CONVENTIONS.md` when you tell it to (`aider --read CONVENTIONS.md`); see "Does my tool read the generated file?" in chapter 6.

### Step 6: What to commit

**Everything** belongs in git: the `.aicontext/` directory and the generated files (assistants read them directly from the repository). **Do not edit** generated files by hand – the next export would overwrite them. Edit `.aicontext/` and run `aicontext export` again.

> Tip: if you only change `.aicontext/`, just run `aicontext export --target all` again. Unchanged files are not rewritten, so `git diff` shows only real changes.

---

## 3. What is in the `.aicontext/` directory

```text
.aicontext/
  README.md          required – short project description
  context.json       required – settings (name, targets, …)
  architecture.md    recommended – why the project is built the way it is
  decisions.md       recommended – important decisions and their reasons
  constraints.md     recommended – hard rules ("never do X")
  patterns.md        optional – code patterns you want repeated
  glossary.md        optional – domain terms
  rules/             optional – rules for only part of the project (chapter 7)
    ui.md
    connectors.md
```

### What to write where

**`README.md`** (required) – 5 to 10 lines: what the project does, the main stack, the architecture style, how it is tested.

**`architecture.md`** – not just "what the modules are", but **why**:

```markdown
The application is split into vertical slices (Features/Orders, Features/Catalog).
Each slice has its own endpoints, validation and database access.
Reason: the team works on features in parallel and we want to minimize conflicts.
Modules must not call each other directly – they communicate via events (Azure Service Bus).
```

**`decisions.md`** – decisions in the form "context → decision → consequence":

```markdown
### D1. PostgreSQL instead of SQL Server
Context: we host on a cheap Linux VPS.
Decision: PostgreSQL + EF Core.
Consequence: we do not use T-SQL specifics; migrations are done through EF.
```

**`constraints.md`** – short hard rules. This is the most valuable file, because it prevents recurring AI mistakes:

```markdown
- Never write SQL directly in controllers; use repositories.
- Never add a dependency without approval in a PR.
- Store all dates in UTC.
- Do not edit files in the `Migrations/` folder by hand.
```

**`patterns.md`** – "this is how we do it" (for example what a handler looks like, how tests are written).

**`glossary.md`** – terms that AI often gets wrong:

```markdown
- **Order** – a customer's order (not a shopping cart).
- **Slice** – one application feature including its endpoints and data.
```

### Core and Extended profile

- **Core profile:** a non-empty `README.md` and a valid `context.json` exist.
- **Extended profile:** Core + non-empty `architecture.md`, `decisions.md`, `constraints.md`.

At the end, `aicontext validate` prints which profile you meet. Extended is not required, but it helps AI assistants considerably.

The profiles describe **structure only**. A project made of the starter files from `aicontext init --profile extended` meets the Extended profile, but its files still say `TODO`. `validate` therefore also warns about obvious placeholder text (`TODO: …`, `**Tech stack:** TODO`, the starter summary line); the warning fails `--strict` until you replace it. The tool cannot judge whether the rest of the content is useful or up to date.

---

## 4. `context.json` and the schema

`context.json` contains machine-readable settings. The smallest valid file:

```json
{
  "$schema": "https://aicontext.dev/schema/v1/context.schema.json",
  "specVersion": "0.1.0",
  "project": {
    "name": "my-project"
  }
}
```

Extended example:

```json
{
  "$schema": "https://aicontext.dev/schema/v1/context.schema.json",
  "specVersion": "0.1.0",
  "project": {
    "name": "my-project",
    "description": "Online shop selling coffee",
    "primaryLanguage": "C#",
    "stack": [".NET 10", "EF Core", "React", "PostgreSQL"]
  },
  "exports": {
    "targets": ["agents", "copilot", "claude", "cursor"],
    "defaultTarget": "all",
    "layout": "single",
    "nestedAgents": false
  },
  "metadata": {
    "lastReviewed": "2026-11-02"
  }
}
```

### All fields

| Field | Required | Meaning |
|---|---|---|
| `$schema` | no (recommended) | schema URL; your editor can use it for completion and checking |
| `specVersion` | **yes** | format version; currently always `"0.1.0"` (this is the version of the format, not of the tool) |
| `project.name` | **yes** | project name (at least one character that is not whitespace) |
| `project.description` | no | one-line description |
| `project.primaryLanguage` | no | main language |
| `project.stack` | no | list of technologies (no duplicates) |
| `exports.targets` | no | which tools are generated for with `--target all` |
| `exports.defaultTarget` | no | `all` or one of `targets` (when `targets` is set); used by `export` when `--target` is not given (`--target` always wins). `all` = the targets from `exports.targets`; a single target = only that target |
| `exports.layout` | no | `single` (default) or `split` (chapter 7) |
| `exports.nestedAgents` | no | `true` = nested `AGENTS.md` (chapter 8; only with `split`) |
| `metadata.lastReviewed` | no | date the content was last reviewed, `YYYY-MM-DD` (a real calendar date) |

Allowed target values: `agents`, `copilot`, `claude`, `cursor`, `windsurf`, `devin`, `aider`.

Unknown fields are not allowed (the tool reports them as errors) – this protects against typos. The normative description of every field is [SPEC 5.1 and 5.2](https://github.com/aicontext-dev/aicontext/blob/main/SPEC.md#5-contextjson-format-v01-draft).

### Schema in the editor

Thanks to the `"$schema"` line, **VS Code**, for example, automatically offers the allowed keys and values while you edit `context.json` and underlines errors. The schema is public at  
`https://aicontext.dev/schema/v1/context.schema.json`.

The `aicontext` tool has the same schema built in, so `validate` works offline too.

### Example error

```json
{ "specVersion": "0.2.0", "project": { "name": "x", "bogus": 1 } }
```

```
ERROR AIC1004: context.json /project/bogus: unknown property is not allowed.
ERROR AIC1004: context.json /specVersion: The string value is not a match for the indicated regular expression
Validation failed with 2 error(s).
Diagnostic codes: https://github.com/aicontext-dev/aicontext/blob/main/docs/user-manual.md#diagnostic-codes
```

(Warnings, such as missing recommended files, may also be printed before the errors.)

After the code (`AIC1004`, a schema violation), the message starts with the path to the problem (`/project/bogus`), so you know exactly what to fix.

---

## 5. CLI – all commands

All commands have an optional `--path <directory>` (the current directory by default). `aicontext --help` prints an overview and `aicontext <command> --help` the usage of one command.

Arguments are checked before a command runs. An unknown option (for example the typo `--strcit`), an option that belongs to another command, an option without its value (`--path` with no directory), a repeated option or a stray word is an error with exit code `1`, and nothing is validated, exported or written. Flags such as `--strict`, `--force` or `--check` take no value (an explicit `true` or `false` is accepted).

### `aicontext init`

```powershell
aicontext init [--path <directory>] [--name <name>] [--profile core|extended] [--force]
aicontext --version
```

Creates `.aicontext/README.md` and `.aicontext/context.json` (Core profile, the default). With `--profile extended` it also creates starter `architecture.md`, `decisions.md` and `constraints.md` (replace the `TODO` markers with real content; until you do, `validate` reports them as warnings and `validate --strict` fails), so `validate` reports the Extended profile. If any of the files already exist, it fails and writes nothing; `--force` overwrites them. `init` **never writes outside the project**: if `.aicontext/` or one of its files is a symbolic link or junction that leads out of the project (an existing link and a link to a file that does not exist yet both count), or into a separate project (a directory with its own `.aicontext/`), it reports `AIC4102` or `AIC4104` and writes nothing, and `--force` does not change that (it only allows overwriting files inside the project). Every destination is checked before the first file is written, and a new file is created exclusively, so a file that appears in the meantime is never overwritten. The same check refuses a directory where one of the files has to go (`AIC4105`) and, with `--force`, a file that is locked or read-only (`AIC4106`); nothing is written then. An existing file that `--force` overwrites is replaced through a temporary file, so a failure does not leave it half-written; the exception is a file that is a symbolic link, which is overwritten in place (see `export` in chapter 5). `init` is not a transaction: if a write still fails midway, the files written before it stay and are printed as `Created`, and `aicontext init --force` writes them all again (it overwrites only the files `init` creates). Links that stay inside the project work. If your project already contains hand-written instruction files of the supported tools (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, …), `init` lists them and points to the migration recipe (chapter 11, B); it never touches them. `aicontext --version` prints the tool version and the specification version.

### `aicontext validate`

```powershell
aicontext validate [--path <directory>] [--strict]
```

Checks `.aicontext/`:

1. required files and the validity of `context.json` against the schema,
2. that every source is inside the project: a file or directory of `.aicontext/` that is a link leading outside the project is an error (`AIC1008`) and is not read (chapter 9),
3. recommended files (a warning if missing or empty),
4. rules in `rules/`,
5. accidentally pasted secrets (a warning),
6. obvious placeholder text such as `TODO: …` in the context files (a warning; add `aicontext:allow-placeholder` to a line where it is intentional),
7. prints the profile (Core/Extended) and reminds you that validation checks structure, not whether the content is useful.

Exit codes: `0` = OK, `1` = error. With `--strict`, warnings count as errors (useful in CI).

### `aicontext export`

```powershell
aicontext export [--target <target>] [--path <directory>] [--layout single|split] [--force] [--dry-run] [--check]
```

`<target>` is `agents`, `copilot`, `claude`, `cursor`, `windsurf`, `devin`, `aider` or `all`. `--target` is optional when `exports.defaultTarget` is set in `context.json`: the tool then uses that value and prints `Using exports.defaultTarget '…' from .aicontext/context.json.`. An explicit `--target` always wins. If neither is given, the command fails.

| Option | Meaning |
|---|---|
| `--target all` | all targets from `exports.targets`; if not set, all except `devin` |
| `--layout split` | split layout (chapter 7); overrides the value from `context.json` |
| `--dry-run` | only shows what would happen; writes nothing |
| `--check` | like `--dry-run`, but returns exit code `1` if anything is out of date or missing (for CI) |
| `--force` | also overwrites files that were not generated by aicontext |

Important safety rules:

- Only a file that has the header `Auto-generated by aicontext export` is overwritten. A hand-written `AGENTS.md` will **never** disappear by accident.
- If an export would overwrite a foreign file, **nothing is written** (not even the other files) and the command fails.
- Export **never writes or deletes outside the project**. If a path goes through a symbolic link or junction that leads out of the project (for example `.github` or a nested rule directory), the file is reported as `Blocked`, nothing is written and the command fails. Links that stay inside the project are fine.
  - Links are followed one component at a time, in the order the file system follows them, and the file must be inside the project at the end of the whole chain. A link target such as `alias/../x`, where `alias` is itself a link, can mean two different directories (the parent of where `alias` leads, or the parent of the link `alias`), and platforms disagree. Such a path is allowed only when both readings stay inside the project; otherwise it is `Blocked` and the message says that the platforms resolve it differently. The fix is a target without `..` after a link.
  - Two spellings that differ only by letter case are treated as the same directory only when the directory listing shows that they are one entry (the usual case on Windows and macOS). Inside a case-sensitive directory, `proj` and `Proj` are different directories. If that cannot be shown, for example because the directory cannot be listed, the path is refused.
- The plan is **checked again right before writing** (`AIC4102`, `AIC4103`). If a file or a link changed between planning and writing, for example a hand-written `AGENTS.md` appeared, nothing is written and the command fails; run it again. This matters mostly for programs that show a plan to a person before applying it.
- A destination that cannot be written is **known before the first file is written**, and then nothing is written: a directory where a file has to go, a directory above it that is really a file (`AIC4105`), an existing file that cannot be read, or one that has to change and is locked by another program or read-only (`AIC4106`). `--dry-run` and `--check` report these as errors too (exit code `1`), and `status` shows such a target as `blocked`. A read-only file that is already up to date is not a problem, because nothing is written to it. Not covered by this check: the removal of a generated file that is no longer produced (an orphan) and is read-only; on Windows that removal fails when it is made (`AIC4106`, after the files before it were written), and `--dry-run` does not report it.
- **A single file is written safely; the whole export is not a transaction.** A new file is created exclusively and removed again if it could not be written completely. An existing regular file is not truncated: the new content is written to a temporary file in the same directory (`.<name>.<random>.tmp`) and swapped in, so a failure leaves the old content intact and the temporary file is removed. This is not done when it would change what the destination means. **A file that is a symbolic link is overwritten in place** (the link stays), so it has no such protection: a write to it that is interrupted (no space, a crash) can leave the file it points to incomplete. A read-only or locked file is not replaced (it would not be overwritten in place either), and the permission bits of the old file are kept on Unix. The owner and extended attributes of the old file are not carried over, and a hard link to it is no longer the same file afterwards.
- If a write still fails midway (a lock appears, no free space, a directory without write permission), export **stops**, prints what was written (`Created`, `Updated`, `Removed`) and what was not (`Not written`), fails with exit code `1` and an `AIC4106` error. The files written before the failure stay as they are and **nothing is rolled back**; the files after it are untouched. Nothing is reported as written before it really was: a plan is announced as `Would create …`, and `Created …` is printed only after the file exists. To recover, fix the cause and run `aicontext export` again: it plans from the files as they are now, so the files already written show up as `Unchanged` and only the rest is written.
- `export` and `status` stop on the same **errors** that `validate` reports (schema violation, unsupported `specVersion`, invalid rule, a source outside the project, ...), so no files are generated from a broken `context.json`. Warnings never block them. A file in `.aicontext/` that cannot be read (locked, no permission) is such an error too (`AIC1007`, `AIC2006` for rules), not a crash.
- Unchanged files are not written; the output is always the same (no date, same line endings), so in git you only see real changes.
- **Line endings of your sources do not matter.** A line break in `.aicontext/` can be LF, CRLF (Windows, `git` with `autocrlf`), a lone CR (old Mac editors) or a mix of them: the files are read as if they had LF, so the rules, the `Source-hash`, the line numbers in `validate` messages and the generated files are the same, and the generated files always contain LF only. A generated file that an editor or `git` rewrote with other line endings counts as up to date (`export --check` passes, `export` does not rewrite it). Only CR and LF are line breaks; other Unicode separators are ordinary characters. (Before this was fixed, a rule file with CR endings lost its header and became an always-on rule, and a mix could drop its `paths`.)

Examples:

```powershell
aicontext export --target all                # everything
aicontext export --target cursor             # Cursor only
aicontext export --target all --dry-run      # preview
aicontext export --target all --check        # check whether the export is up to date
```

### `aicontext status`

```powershell
aicontext status [--path <directory>] [--layout single|split]
```

Shows how much context each tool loads and whether the files are up to date:

```
Project: aicontext
Layout:  split
Rules:   1
  tests            scoped    tests/**

Target    Always on             Scoped / on-demand    Files  State
agents    10.1 KB (~2,588 tok)  -                     1      in sync
copilot    9.7 KB (~2,488 tok)   0.6 KB (~159 tok)    2      in sync
cursor     2.3 KB (~601 tok)     9.0 KB (~2,298 tok)  6      in sync
windsurf   2.3 KB (~593 tok)     9.0 KB (~2,305 tok)  6      in sync
```

- **Always on** – loaded with every request.
- **Scoped / on-demand** – loaded only when working with the matching files, or when the assistant considers it necessary.
- **Tokens** are only an estimate (~4 characters per token).
- **State**: `in sync` (up to date), `out of date (run export)`, `not exported`, `conflict`, `blocked` (a path leaves the project or enters a separate project through a link).

Some tools read more than their own file. When your targets include such a tool together with the other files it reads, `status` adds an **overlap** section with the sum of the always-on content they load together, because the per-target table alone understates it:

```
Overlap: these tools read several of the exported files and load them together
  Copilot (VS Code)  copilot + agents + claude   42.8 KB (~10,944 tok) always on
  Cursor             cursor + agents             17.1 KB (~4,382 tok) always on
Tip: export only the targets of the tools you use, or leave out 'agents' when every tool you use has its own format.
```

The list follows the vendors' documentation (the Local agent of Copilot in VS Code combines `.github/copilot-instructions.md`, `AGENTS.md` and `CLAUDE.md`, while the Copilot agent reads the first two and the Claude agent only `CLAUDE.md`; Cursor supports `AGENTS.md` next to `.cursor/rules`; Devin reads `AGENTS.md` and both `.devin/rules` and `.windsurf/rules`). What a tool really loads depends on its version and settings, so treat the numbers as an estimate. It is information only: it is not a warning of `validate`.

With the `single` layout it also prints a tip about how much `split` would reduce the always-on context.

If you removed a target from `exports.targets`, its generated files stay on disk and AI tools can still load them (Copilot in VS Code, for example, reads `AGENTS.md` and `CLAUDE.md` even when you only export `copilot`). `status` and `export --target all` (also `--check`) therefore warn about them:

```
WARNING AIC4201: Target 'claude' is not exported (exports.targets), but its generated files are still on disk: CLAUDE.md. They are no longer updated, and AI tools can still load them (also read by Copilot (VS Code)). Delete them, or add 'claude' to exports.targets.
```

Only files with the `Auto-generated by aicontext export` header are reported, never hand-written ones. The warning does not change the exit code, and aicontext never deletes these files for you: remove them yourself (`git rm`) or put the target back.

---

## 6. Exports – what is generated and how to work with it

### Targets table

| Target | Main file | Note |
|---|---|---|
| `agents` | `AGENTS.md` | universal format, read by many tools |
| `copilot` | `.github/copilot-instructions.md` | GitHub Copilot |
| `claude` | `CLAUDE.md` | Claude Code |
| `cursor` | `.cursor/rules/project.mdc` | Cursor ("always on" rule) |
| `windsurf` | `.windsurf/rules/project.md` | Windsurf |
| `devin` | `.devin/rules/project.md` | Devin; **not in the default `all`**, because it also reads `.windsurf/rules` |
| `aider` | `CONVENTIONS.md` | Aider |

### Which targets to enable?

Enable only the tools your team actually uses, in `context.json`:

```json
"exports": { "targets": ["agents", "copilot", "cursor"] }
```

Beware of overlap: several tools read `AGENTS.md` **in addition** to their own files (for example Copilot, Cursor, Devin). If you export `agents` together with their own targets, they may see the same content twice. `aicontext status` lists the tools affected and how much always-on content they load together. If that bothers you, keep `agents` only for tools that have no other format.

### Does my tool read the generated file?

Generating a file is not the same as the tool loading it. Most tools pick up their file from the repository by themselves, a few need one step from you, and some behave differently depending on which agent, mode or version of the tool you use. The table below summarizes what the vendors' documentation says (checked in November 2026; the tools change quickly, so treat it as a starting point and check the linked documentation when something does not work).

| Tool | Generated file | Loaded automatically? | What you may need to do |
|---|---|---|---|
| GitHub Copilot (VS Code, GitHub.com, Copilot CLI and others) | `.github/copilot-instructions.md`, `.github/instructions/*.instructions.md` (`split`) | Yes, in Copilot agent sessions | In VS Code the file-based instructions are controlled by settings (see below); the nested `AGENTS.md` files are off by default |
| Claude Code | `CLAUDE.md`, `.claude/rules/*.md` (`split`) | Yes, at the start of every session | Nothing. It reads `AGENTS.md` only when there is **no** `CLAUDE.md` in or above the working directory, so with both exported it uses `CLAUDE.md` alone |
| Cursor | `.cursor/rules/*.mdc` | Yes; the rule's frontmatter decides when (`alwaysApply`, `globs`, description) | Nothing in a normal setup. Cursor also reads `AGENTS.md`. Only `.mdc` files in `.cursor/rules` count as rules |
| Windsurf, Devin | `.windsurf/rules/*.md`, `.devin/rules/*.md` | Yes; `trigger` in the frontmatter decides when | Nothing. Devin also reads `AGENTS.md` (at the root and in the directories on the way to the file it works on) and imports `.windsurf/rules`, which is why exporting both `windsurf` and `devin` duplicates the rules |
| Aider | `CONVENTIONS.md` | **No** | Load it yourself, see below |
| Codex and other tools that read `AGENTS.md` | `AGENTS.md` | Yes, where the tool supports the format | Check the tool's documentation for nested files and settings. If a tool does not read `AGENTS.md`, point it at the file the way Aider is pointed at `CONVENTIONS.md` |

**Aider** never reads `CONVENTIONS.md` on its own. Load it for one session with `aider --read CONVENTIONS.md` (or `/read CONVENTIONS.md` inside the chat), or always, by committing a `.aider.conf.yml` with:

```yaml
read: CONVENTIONS.md
```

`read` marks the file read-only, and Aider can cache it when prompt caching is enabled. The same works for any tool-neutral file you want Aider to see, for example `read: [CONVENTIONS.md, AGENTS.md]`.

**GitHub Copilot in VS Code.** Which files are read depends on the **agent** you choose in the chat (VS Code calls it the harness), not on the language model: the Copilot agent reads `.github/copilot-instructions.md` and `AGENTS.md`, the Claude agent reads `CLAUDE.md`, and the Local agent reads all three. If an instruction file seems to be ignored:

- check that the agent you use supports the file (the table above, and the [custom instructions reference](https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference));
- check the settings of the Local agent: `github.copilot.chat.codeGeneration.useInstructionFiles` (`.github/copilot-instructions.md`), `chat.includeApplyingInstructions` (`*.instructions.md` with `applyTo`), `chat.useAgentsMdFile`, `chat.useNestedAgentsMdFiles` (nested `AGENTS.md`, off by default) and `chat.useClaudeMdFile` (`CLAUDE.md`);
- open the Agent Customizations editor, or look at the **References** of a response where VS Code shows them, to see which instruction files were used.

The same idea applies to other editors: if a tool has a setting such as "use instruction files" or "use AGENTS.md", it must be on, and most tools show somewhere which instruction files a session loaded (for example the **Customize** page of Devin). Use that instead of asking the assistant, which cannot reliably tell you which files it was given.

Because a tool can read several of the generated files, `aicontext status` reports overlaps (for example Copilot's Local agent in VS Code reads `.github/copilot-instructions.md`, `AGENTS.md` and `CLAUDE.md`); with the Copilot or Claude agent the picture is smaller, see above.

### What a generated file looks like

```markdown
<!-- Auto-generated by aicontext export --target agents -->
<!-- Source: .aicontext/ | Source-hash: sha256:232ffd488dabfb2c | Do not edit directly -->

# my-project

Online shop selling coffee. …

## Architecture
…
## Constraints
…
```

- The header says the file is generated (and this is how export knows it may overwrite it).
- `Source-hash` changes only when the content in `.aicontext/` changes – no date, no "noise" in git.

### Conflict with a hand-written file

If you already have your own `AGENTS.md`:

```
Conflict (agents): C:\projects\my-project\AGENTS.md
Would update (copilot): …
ERROR AIC4101: C:\projects\my-project\AGENTS.md exists and was not generated by aicontext. Use --force to overwrite.
No files were written.
Move the content of those files into .aicontext/ first, then use --force to replace them (recipe B in the user manual).
Diagnostic codes: https://github.com/aicontext-dev/aicontext/blob/main/docs/user-manual.md#diagnostic-codes
```

Solution: follow recipe B in chapter 11: move its content into `.aicontext/` (README, constraints, rules) and only then `export --force`, or leave the `agents` target out of `targets`. `aicontext init` lists such files up front.

### Keeping exports up to date

Golden rule: **change in `.aicontext/` → `aicontext export --target all` → commit both**.  
To check that you did not forget: `aicontext export --target all --check` (or in CI, chapter 10).

---

## 7. Rules and the `split` layout (for larger projects)

### The problem

In the default layout (`single`), **everything is in one file per tool** and the assistant loads it on every question. In a large project this needlessly takes up the model's context window – for example, UI rules are not needed while editing the database layer.

### The solution: scoped rules

You put separate markdown files into `.aicontext/rules/`, each with a header (frontmatter) that says **when** the rule applies.

`.aicontext/rules/ui.md`:

```markdown
---
description: Conventions for React components
paths: ["src/ui/**", "**/*.tsx"]
---

- Use components from `src/ui/shared`; do not create your own buttons.
- Styles only through design tokens, no hard-coded colors.
```

`.aicontext/rules/connectors.md`:

```markdown
---
description: Rules for integration connectors to external APIs
paths: ["src/connectors/**"]
---

- Every external API call has a timeout and retry through `ConnectorPolicy`.
- Never pass external API errors to client responses in raw form.
```

### Three kinds of rules

| What you put in the header | Kind | When it is loaded |
|---|---|---|
| `paths` | **scoped** | when the assistant works with matching files |
| only `description` | **on-demand** | when the assistant decides it is relevant |
| nothing (no header) | **always on** | always |

`paths` can be a list or comma-separated text (`paths: src/ui/**, **/*.tsx`). Use `/` as the separator, also on Windows. What a pattern means, and what is not allowed in one, is in "Path patterns" below.

File name rules: lowercase letters, digits, `-`, `_`, at least one character (for example `ui.md`, `api-v2.md`, `_team.md`). Reserved names: `architecture`, `decisions`, `patterns`, `constraints`, `glossary`, `project`.

### What the header may contain

The header is a small subset of YAML, not YAML. It is strict about the few things that would otherwise change what a rule applies to: a rule whose header cannot be read as written is an **error**, it is never quietly exported as an always-on rule. The full grammar is in [SPEC 4.4.1](../SPEC.md).

| You write | Result |
|---|---|
| `paths: ["src/ui/**", "**/*.tsx"]`, a `- item` list below `paths:`, or `paths: src/ui/**, **/*.tsx` | a scoped rule with these patterns |
| `paths: "src/ui/**, lib/**"` (one quoted string) | two patterns; for a pattern that contains a comma, use a list: `paths: ["docs/a, b/**"]` |
| `paths: [src/**, , lib/**,]` | empty items are ignored: `src/**` and `lib/**` |
| `paths: []`, `paths:`, `paths: ""`, `paths: ,` | **error** (`AIC2007`): no pattern means no scope, and the rule is not exported at all. Remove the key if you want an always-on rule |
| `description:` with nothing after it | **error** (`AIC2007`); remove the key or write the sentence |
| the same key twice | **error** (`AIC2003`); only one value can count |
| `paths: src/** # source files` | the comment is ignored: a `#` after a space, outside quotes, starts one. A value that has to contain ` #` goes into quotes: `description: "Issue #12"` |
| `paths: "src/**` or `paths: "a" b` | **error** (`AIC2003`): a quote must be closed and only a comment may follow it. Quotes need the brackets of a list for several items: `["a", "b"]` |
| `owner:` followed by an indented block, or `owner: {a: 1}` | an unknown key: ignored with a warning (`AIC2103`), whatever its value looks like |
| `Paths: src/**` | an unknown key as well (keys are case-sensitive): a warning, and the rule is **always on** |

An indented or multi-line value under `paths` or `description` (`description: >`) is an error: a description is one line.

### Path patterns: what `paths` means

Tools read the same pattern text differently (`*.ts` is "root files only" for Copilot and Cursor and "any depth" for Claude, and a comma separates patterns in some formats). So that a rule applies to the same files in every tool, AIContext gives the items of `paths` **one meaning** ([SPEC 4.4.2](../SPEC.md)) and translates it for each tool, or refuses to export when it cannot do that faithfully.

| Pattern | Matches |
|---|---|
| `*.ts` | `.ts` files in the **project root only** (not `src/app.ts`) |
| `**/*.ts` | `.ts` files at any depth, the root included |
| `Makefile` | the root-level file `Makefile` |
| `src/*.ts` | `.ts` files directly in `src/` |
| `src/**` | everything below `src/` at any depth |
| `src/**/*.tsx` | `.tsx` files anywhere below `src/` (also directly in it) |
| `tailwind.config.*` | `tailwind.config.js`, `tailwind.config.ts`, … |
| `src/**/*.{ts,tsx}` | `.ts` and `.tsx` files below `src/`; a brace group is a shorthand that AIContext writes out as separate patterns (`src/**/*.ts`, `src/**/*.tsx`), at most 64 of them, one level, no empty alternative |
| `["src/a,b/**"]` | one pattern: the directory whose name is `a,b` (a comma in an item of a list is an ordinary character) |

Letter case is significant, and `*` and `**` also match names that start with a dot (`*` matches `.env`). None of the tools documents either, so to reach a hidden directory name it (`.github/**`).

**Not allowed** (`AIC2008`, the rule is not exported): `**` alone (write `**/*`, or remove `paths` for an always-on rule), a leading or trailing `/` (`/src/**`, `src/`; write `src/**` for a directory), `./` or `..`, an empty segment (`a//b`), `**` inside a name (`a**b`), and the characters `? [ ] ( ) !`, which tools read as glob syntax in different ways (for `src/[id]/page.tsx` write `src/*/page.tsx`). Brace groups cannot be nested or empty.

**What is written for each tool** (from the vendors' documentation, checked on 2026-11-11; the tools themselves were not run):

| Tool | Format | A pattern without `/` (`*.ts`) | Several patterns | A comma in a pattern |
|---|---|---|---|---|
| Copilot (VS Code `applyTo`) | one comma-separated text | as it is (root only) | joined with commas | refused |
| Cursor (`globs`) | one comma-separated text | as it is (root only) | joined with commas | refused |
| Claude (`paths`) | YAML list | written as `/*.ts` (Claude reads `*.ts` at any depth) | list items | list item |
| Windsurf, Devin (`globs`) | the documentation shows one pattern with a `/` only | refused | refused | refused |

**Refused** means: `export` fails with `AIC4107`, names the rule, the pattern and the tool, and **writes nothing at all**. The rule is never moved into the always-on main file, because that would load a scoped rule for the whole project. This is different from the fallbacks above, which stay as they are: on-demand content has no scope to lose, and a tool without scopes (`agents`, `aider`, and every tool in the `single` layout) keeps the rule as a section with the text "Applies to: …". To get unblocked, rewrite the pattern, split a rule for Windsurf/Devin into one rule per pattern, or export only to the tools that can carry it (`--target`, or `exports.targets`). `aicontext status` shows such a target as `blocked` and prints the reason.

**Migrating a rule you wrote before this was defined:**

| Before | Now |
|---|---|
| `*.md` meant "any depth" in Claude only | write `**/*.md` for any depth (all tools), or keep `*.md` for the root only (Claude now gets `/*.md`) |
| `src/**/*.{ts,tsx}` worked in Claude and broke in Copilot and Cursor (the comma split it) | works everywhere (written out as two patterns), except Windsurf and Devin (several patterns) |
| `["src/a,b/**"]` was read as `src/a` and `b/**` by Copilot and Cursor | refused for them (`AIC4107`) and fine for Claude |
| `**` as the pattern of "every file" | `**/*` |
| `src/ui/` or `./src/ui/**` | `src/ui/**` |
| `app/[id]/**` | `app/*/**` |

### Enabling it

In `context.json`:

```json
"exports": { "layout": "split" }
```

or one-off `aicontext export --target all --layout split`.

### What happens with `split`

- `README.md` and `constraints.md` (and rules without a scope) stay **always on** in a small main file.
- `architecture.md`, `decisions.md`, `patterns.md`, `glossary.md` become **on-demand**.
- Scoped and on-demand content goes to separate files with the `aicontext-` prefix:

| Tool | Scoped rules | On-demand content |
|---|---|---|
| Cursor | `.cursor/rules/aicontext-<name>.mdc` (`globs`) | separate `.mdc` with `description` |
| Copilot | `.github/instructions/aicontext-<name>.instructions.md` (`applyTo` only; the description is text in the body) | stays in the main file |
| Claude Code | `.claude/rules/aicontext-<name>.md` (`paths`) | stays in the main file |
| Windsurf / Devin | `aicontext-<name>.md` (`trigger: glob`) | `trigger: model_decision` |
| `agents`, `aider` | cannot split content – rules are sections in a single file with the text "Applies to: …" | – |

**No content is lost, and no scope is widened:** where a tool has no scopes, the text stays in the main file with the scope stated as text. Where a tool has scopes but cannot carry a particular pattern, the export is refused instead (see "Path patterns").

**The description of a scoped rule does not load it.** In the VS Code **Local** harness a `description` in an instructions file can make the agent load the file by relevance, separately from `applyTo` (it is not a condition on it), so a scoped rule with a description would be loaded for files outside its scope (the audit's F03). A scoped Copilot file therefore has `applyTo` alone, and the description is kept as a `Description:` line in the body, where it only informs the model:

```markdown
---
applyTo: "src/ui/**,**/*.tsx"
---

<!-- Auto-generated by aicontext export --target copilot -->
…
# Rule: ui

Description: Conventions for React components

- Use components from `src/ui/shared`; …
```

This is what the documentation says (VS Code custom instructions reference and "Use custom instructions", checked on 2026-11-11); the tools were not run. The Local harness is documented as deprecated and to be removed in February 2027, and the Copilot harness and GitHub's Copilot features document `applyTo` only, so the change loses nothing there. Cursor, Windsurf and Devin keep the `description` field of a scoped rule, because their documentation does not show an independent trigger for a rule that has a path scope (that is not a claim that they have none). On-demand rules are unchanged: Copilot and Claude keep them in the main file with a "Use when: …" line, and always-on rules stay in the main file without any scope. After upgrading, `aicontext export` rewrites the `.github/instructions/aicontext-*.instructions.md` files (the `description` line moves into the body); commit the result.

### Savings

`aicontext status` shows the difference. In this project the "always on" content in Cursor dropped from about 10 KB to 2.3 KB.

### What export does with `aicontext-*` files

- It creates and updates them.
- If you delete a rule or go back to `single`, the generated files are **removed**.
- Your own files (without the `aicontext-` prefix or without the generator header) are **never deleted or changed**.

---

## 8. Nested `AGENTS.md` (monorepos)

`AGENTS.md` has no scopes, but many tools also read an `AGENTS.md` in a subdirectory when the assistant works there. With the setting

```json
"exports": { "layout": "split", "nestedAgents": true }
```

rules bound to **exactly one directory** are written to `<directory>/AGENTS.md` instead of the root file.

Example: a rule with `paths: services/billing/**` → file `services/billing/AGENTS.md`.

Mapping rules (intentionally strict, so a rule never affects more or fewer files than you intended):

- Works: `dir/**` and `dir/**/*` (everything below `dir`), and the directory must exist. Directories are never created.
- Does not work (the rule stays in the root `AGENTS.md`): `dir` and `dir/` (a bare name is a file, and a trailing `/` is not a pattern), `**/*.ts`, `src/ui/**/*.tsx`, a non-existent directory, a file path, a path outside the repository.
- If a rule has several patterns and even one cannot be mapped, the whole rule stays in the root.

`aicontext status` lists what went where and why some rule stayed in the root:

```
Nested AGENTS.md:
  services/billing/AGENTS.md  <- billing
  kept in root AGENTS.md: ts (pattern '**/*.ts' is not a directory scope (use '<directory>/**'))
```

> Note: if you also export Cursor/Copilot, they read `AGENTS.md` as well as their own files – they may see the same rule twice. Use `nestedAgents` mainly when you target tools that read only `AGENTS.md`.

### Independent projects in a monorepo

A directory that has its **own `.aicontext/`** is a separate project. Exporting the parent project never touches it:

- it does not remove or overwrite that project's generated `AGENTS.md` (it would otherwise look like an orphaned nested file),
- a rule whose `paths` point into it (`services/billing/**`, or a directory below it) stays in the root `AGENTS.md`, and `status` says why (`… belongs to a separate AIContext project …`),
- this also holds when the path reaches it through a symlink or junction: such a file is reported as `Blocked` (`AIC4104`), nothing is written and the command fails.

Run `aicontext export` in each project separately (or add one `export --check` per project to CI). Each project's `AGENTS.md` stays in sync with its own `.aicontext/`.

---

## 9. Validation in detail

### Errors and warnings

| Kind | Examples | Consequence |
|---|---|---|
| **Error** | missing `README.md`/`context.json`, invalid JSON, schema violation, invalid rule (bad name, unclosed header), a source that is a link leading outside the project | `validate` exits with code `1`; `export` and `status` also stop and write nothing |
| **Warning** | missing/empty recommended file, placeholder text (`TODO: …`), possible secret, unknown key in a rule header, `windsurf` + `devin` together, `nestedAgents` without `split` | with `--strict` also code `1`; never blocks `export` |

### Protection against secrets

`validate` scans every `.md`, `.mdc`, `.json`, `.yml`, `.yaml` and `.txt` file in `.aicontext/` (including `rules/`), whatever its size, and looks for:

- private keys (`-----BEGIN … PRIVATE KEY-----`),
- AWS access keys, GitHub tokens, Slack tokens, Google API keys, Stripe live keys, JWTs,
- hard-coded passwords and keys (`password = …`, `api_key: …`),
- credentials embedded in URLs (for example `scheme://user:password@host/db`).

Example:

```
WARNING AIC3001: Possible secret (hard-coded credential) in .aicontext/README.md:3. Remove it, or add 'aicontext:allow-secret' to the line if it is an intentional example.
```

- The secret value is **never printed** – only the file and line. The other messages that quote text of a file to point at a problem (an unsupported line in a rule header, an unknown header key, a path or scope pattern of a rule, an unknown property name in `context.json`) print `[redacted: looks like a secret]` instead when that text matches the same patterns; any other text is quoted as before.
- Placeholders (`<your-key>`, `${TOKEN}`, `changeme`) and ordinary text ("password: required") are ignored.
- If it is an intentional example, add `aicontext:allow-secret` on the same line.
- It is a **heuristic**: it does not find everything and is sometimes wrong. It does not replace a dedicated secret-scanning tool.
- Only the text extensions above are scanned. Files with other extensions (images, `.env`, `.pem`, ...) are **not** scanned and not mentioned, so do not keep secrets or secret files in `.aicontext/` at all.
- A file that cannot be read, or a line that is too long or complex to check in time, is never skipped silently: `validate` warns `Secret scan incomplete for .aicontext/…` (an error with `--strict`) and you should check it manually.
- The scan stays inside the project: a directory or file of `.aicontext/` that is a link leading outside the project is not entered or read and is reported as not scanned. A link cycle ends after one visit.

What `.aicontext/` should never contain: tokens, passwords, private keys, customer personal data, confidential information that repository readers should not see. The files end up in git and in AI tools.

### Sources must be inside the project

The files of `.aicontext/` end up in the generated files, which AI tools and people then read, and the tool reads them with the permissions of whoever runs it. A repository you cloned can contain symbolic links or junctions, so a `.aicontext/README.md` that is really a link to `~/.ssh/config`, or an `.aicontext` directory that is a junction to a folder elsewhere on the disk, would copy that content into `AGENTS.md`. For that reason the real location of every source (links resolved, the same way export resolves a path it is about to write) must be inside the project, otherwise `validate`, `export` and `status` fail with `AIC1008` and the source is not read:

```
ERROR AIC1008: …/.aicontext/README.md resolves to '/home/me/secret.txt', outside the project, through a link. A source of the project context must be inside the project; it was not read.
```

This covers `.aicontext/` itself, `README.md`, `context.json`, the other section files, the `rules/` directory and every rule. Links that stay inside the project work (a `README.md` that points to `docs/overview.md`, a `.aicontext` that points to another directory of the same project), and so does a project that you reach through a link. There is no option to allow an outside source. If you share context between repositories on purpose, copy it in (or use a git submodule, which is a real directory inside the project).

### Security model and limits

This section states what AIContext protects against and what it does not. To report a vulnerability, see [SECURITY.md](../SECURITY.md).

The situation it is built for: you run `validate`, `export` or `init` in a repository you did not write (a clone, a pull request), or in your own by mistake. The tool should not read, write or delete outside the project, should not overwrite what it did not generate, and should not print what looks like a secret.

**What it does:**

- Writes and deletes stay inside the project: the real location of a file (links followed one component at a time) must be inside the project, and not inside a separate project; links that leave it are refused and nothing is written (`AIC4102`, `AIC4104`, see `export` in chapter 5). `init` does the same.
- Sources stay inside the project (`AIC1008`, above).
- A file that was not generated by aicontext is not overwritten without `--force`, and `--force` does not cross the project boundary.
- A plan is checked again before it is applied, and an existing regular file is replaced through a temporary file, so a failed write leaves the old content. A file that is a symbolic link is the exception: it is overwritten in place and an interrupted write can leave the file it points to incomplete.
- The secret scan never prints a value, and messages that quote file text hide what looks like a secret.

**What it does not do:**

| Limit | What it means | What to do |
|---|---|---|
| **Not a sandbox** | The checks assume the file system does not change while the tool runs. Between the last check and the read or write there is a short gap; a program that changes links in your project at that moment can win the race. | Do not run it on a directory that another untrusted program writes to at the same time. |
| **Symbolic links and junctions only** | A hard link cannot be told from a regular file. Reading follows it, so a hard-linked source is used like any file. Writing is safe: an update replaces the name with a new file and a deletion removes only the name, so the other file is never changed. | Do not hard-link files from outside the project into `.aicontext/`. |
| **An export is not a transaction** | If a write fails midway, the files written before it stay (chapter 5, `export`). A symbolic link is written in place, so an interrupted write can leave the file it points to incomplete; only regular files are replaced through a temporary file. | Fix the cause and run it again. |
| **The generated header is a convention, not authentication** | Anyone can write the line `Auto-generated by aicontext export` into a file; export then treats it as its own, may overwrite it, and removes it when it becomes an orphan. It protects hand-written files from accidents. | Review changes to generated files in pull requests like any other change. |
| **The secret lint is a heuristic** | It recognizes common patterns in text files only. A secret it does not recognize is neither reported nor hidden when a message quotes the line. | Keep secrets out of `.aicontext/`, and use a dedicated secret scanner as well (for example in CI, next to `validate --strict`). |
| **The content is not judged** | `validate` checks structure. Context from a contributor you do not trust can tell your assistant to do harmful things, so a change to `.aicontext/` deserves the same review as code. | Review `.aicontext/` and the generated files in pull requests. |
| **Paths in messages** | A message about a refused link names the path it leads to. That is a path, not file content, but it can reveal the layout of your machine. | Take it into account before pasting output into a public issue. |
| **Platforms** | The link checks are tested on Linux and Windows (CI: `ubuntu-latest`, `windows-latest`). macOS and network file systems are not tested. | Report what you find (SECURITY.md describes how). |

---

## 10. Using it in CI

### GitHub Actions

```yaml
name: AIContext
on: [pull_request]

jobs:
  aicontext:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-dotnet@v6
        with:
          dotnet-version: "10.0.x"
      - run: dotnet tool install --global AIContext.CLI
      - run: aicontext validate --strict
      - run: aicontext export --target all --check
```

- `validate --strict` fails on an error or warning (missing file, placeholder text, possible secret).
- `export --check` fails if someone changed `.aicontext/` and forgot to run `export`, or edited a generated file by hand.
- If the `aicontext` command is not found after installation, use `dotnet tool install AIContext.CLI --tool-path ./tools` and call `./tools/aicontext`.
- Without .NET in CI (for example a JS/Python project) you can download the binary instead of `setup-dotnet` and `dotnet tool install`:

```yaml
      - run: |
          curl -fsSL https://github.com/aicontext-dev/aicontext/releases/latest/download/aicontext-linux-x64.tar.gz | tar -xz -C /usr/local/bin aicontext
      - run: aicontext validate --strict
      - run: aicontext export --target all --check
```

### Local check before commit (optional)

A simple git hook `.git/hooks/pre-commit`:

```sh
#!/bin/sh
aicontext validate --strict && aicontext export --target all --check
```

---

## 11. Recipes: typical situations

### A. A new project

```powershell
aicontext init --name my-project
# edit .aicontext/README.md, add constraints.md
aicontext validate
aicontext export --target all
git add .
git commit -m "Add AIContext"
```

### B. I already have a hand-written `AGENTS.md` / `CLAUDE.md` / copilot-instructions

Nothing is overwritten until you say so, and git keeps the originals (as long as they are committed), so you can move over step by step:

1. `aicontext init` – besides creating `.aicontext/`, it lists the instruction files it finds that were not generated by aicontext: the main file of each tool (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, …), hand-written files in the tools' rule directories (`.github/instructions/`, `.claude/rules/`, `.cursor/rules/`, `.windsurf/rules/`, `.devin/rules/`) and nested `AGENTS.md` files. Other places are not searched, so look for older formats yourself.
2. Move the content into `.aicontext/` (general description → `README.md`, "never do" → `constraints.md`, architecture explanation → `architecture.md`, advice for part of the code → a rule in `rules/`, chapter 7). Decide what to keep; you do not have to move everything.
3. `aicontext export --target all --dry-run` – the files reported as `Conflict` are your hand-written ones. Nothing is written, with or without `--dry-run`, as long as a conflict exists.
4. When you have moved what you want, run `aicontext export --target all --force`. The hand-written files are replaced with generated ones. Review `git diff`: a line that is missing in the new file is content you did not move; `git restore <file>` brings the original back at any time.
5. Commit `.aicontext/` together with the generated files. From now on edit only `.aicontext/` (the generated files carry a header that says so).

Alternatively leave a tool out of `exports.targets` (for example `agents`) and keep its hand-written file as it is.

Hand-written **rule** files (for example `.github/instructions/api.instructions.md` or `.cursor/rules/style.mdc`) and nested `AGENTS.md` files are not touched by `export` (it only replaces the files it generates, which carry the aicontext header and, for rules, the `aicontext-` name prefix). That means they stay **active next to** the generated rules, and a rule that exists in both places is loaded twice. After the first export move what you want into `.aicontext/rules/`, then delete the old file yourself.

### C. The team started using another tool

Add it to `exports.targets` and run `aicontext export --target all`. You do not have to rewrite anything.

### D. The project is large and the context takes up a lot of space

1. `aicontext status` – look at "Always on".
2. Move specifics into `.aicontext/rules/` with `paths` (chapter 7).
3. Set `"layout": "split"`, `aicontext export --target all`, `aicontext status` – compare.

### E. A monorepo with several services

For each service, a rule file with `paths: ["services/<name>/**"]`, then `"layout": "split"` and optionally `"nestedAgents": true` (chapter 8).

### F. I want to know whether the exports are up to date

```powershell
aicontext status
aicontext export --target all --check
```

### G. Adding a new rule for part of the code

1. Create `.aicontext/rules/api.md` with a header (`paths` or `description`).
2. `aicontext validate`
3. `aicontext export --target all`
4. `aicontext status` – check where the rule ended up.

### H. Turning off / removing AIContext

Delete `.aicontext/`. The generated files (`AGENTS.md`, …) remain as ordinary files – you can keep using them, or delete them.

---

## 12. Troubleshooting

Errors and warnings are printed with their code first, for example `ERROR AIC1004: context.json /…`; the table below lists the messages, and [Diagnostic codes](#diagnostic-codes) explains every code.

| Message / situation | Cause | Solution |
|---|---|---|
| `Missing required file: …\.aicontext\README.md` | you are not in the project root or did not run `init` | go to the root or use `--path` |
| `context.json /…: …` | configuration error | the path in the message shows the exact place; compare with chapter 4 |
| `unknown property is not allowed` | a typo or non-existent field in `context.json` | fix the field name |
| `Recommended file missing …` | warning | add the file (chapter 3) or ignore; must be added in CI with `--strict` |
| `Placeholder text in .aicontext/…` | a `TODO` stub (for example from `init`) is still in a context file | replace it with real content; for text that is intentionally `TODO`, add `aicontext:allow-placeholder` to the line |
| `Possible secret …` | there is a password/key in `.aicontext/` | remove it; for an intentional example add `aicontext:allow-secret` |
| `Secret scan incomplete for .aicontext/…` | the file could not be read (permissions, locked file) or a line was too long to check | fix the access problem, or check the file manually |
| `exists and was not generated by aicontext` | the target has a hand-written file | move its content into `.aicontext/`, then `--force` |
| `Unknown option '--…' for 'aicontext …'` | a typo, or the option belongs to another command | the message lists the valid options; see `aicontext <command> --help` |
| `Option '--…' requires a value` | an option such as `--path` or `--target` has no value | add the value, for example `--path .` |
| `ERROR AIC1004: context.json /…` when running `export` or `status` | the same schema error that `validate` reports; export does not generate from an invalid `context.json` | fix it (see `aicontext validate`) |
| `… resolves to '…', outside the project, through a link. A source of the project context must be inside the project; it was not read.` (`AIC1008`) | a file or directory of `.aicontext/` (or `.aicontext/` itself) is a symlink or junction that leads out of the project | make it a real file or directory inside the project, or point the link inside it (chapter 9) |
| `… resolves to '…', outside the project, through a link` / `Blocked` (`export`), or `… Init never writes outside the project.` (`init`) | a symlink or junction inside the project leads out of it (for example `.github`, a directory used by a nested rule, or `.aicontext/` itself for `init`); the message ends with "a link target contains '..' after another link, which platforms resolve differently" when a target like `alias/../x` leaves the project under one of its two readings | replace the link with a real directory or point it inside the project; for the second case use a target without `..` after a link |
| `… resolves to '…', inside the separate project '…'` / `Blocked` | a symlink or junction leads into a directory that has its own `.aicontext/` | point the link at a directory of this project, or export that project from its own directory |
| `… is a directory, but a file has to be written there` / `… cannot be written because '…' is a file, not a directory` (`AIC4105`) | a directory (or a file where a directory is needed) is in the way of a generated file; nothing was written | move or remove it, then run the command again |
| `… could not be read (…)`, `… cannot be written (…)`, `… could not be written (…)` (`AIC4106`), or `… could not be read (…)` for a file in `.aicontext/` (`AIC1007`, `AIC2006` for rules) | another program has the file locked, the account has no permission, the file is read-only, or the disk is full | close the program or fix the permission, then run the command again. After a failure midway the files already written stay (see `export` above); running it again finishes the job |
| `… The export plan is out of date; plan the export again.` | a file appeared, changed or was removed between planning and writing (usually something else edited the project at the same time) | run `aicontext export` again |
| `WARNING AIC4201: Target '…' is not exported (exports.targets), but its generated files are still on disk` | a target was removed from `exports.targets`, but its earlier output is still in the repository and tools may keep loading it | delete the listed files, or add the target back |
| `… belongs to a separate AIContext project` (in `status`) | the rule is scoped to a directory that has its own `.aicontext/` | export that project from its own directory; the rule stays in the root file |
| `Export is out of date` (with `--check`) | the source or a generated file changed | run `aicontext export --target all` and commit |
| `rules/Bad Name.md: file name must use lowercase…` | disallowed rule name (a name may start with `-` or `_`, but has no spaces, dots or capital letters) | rename it (for example `bad-name.md`) |
| `… is reserved for a built-in section` | the rule name is reserved | choose another name |
| `… frontmatter is not closed with '---'` | the rule header has no closing `---` | add it |
| `path '…' must use '/' as separator` | you used `\` in `paths` | replace it with `/` |
| `path '…' is not a pattern the specification defines (SPEC 4.4.2): …` (`AIC2008`) | the pattern uses syntax this version does not define (`**` alone, a leading or trailing `/`, `./`, `..`, `? [ ] ( ) !`, a broken brace group) | rewrite it as the message says; "Path patterns" in chapter 7 has the allowed forms and a migration table |
| `… cannot be generated: rule '…': pattern '…' … Nothing is written, because a scoped rule is never widened to the whole project.` (`AIC4107`), or `blocked` in `status` | the tool cannot be told this pattern with the meaning you wrote: a comma in a pattern for Copilot/Cursor/Windsurf/Devin, several patterns or a pattern without `/` for Windsurf/Devin | rewrite the pattern, split the rule (one pattern per rule) for Windsurf/Devin, or export without that tool (`--target`, `exports.targets`); see "Path patterns" in chapter 7 |
| `'paths' is present but has no pattern` / `'description' is present but empty` (`AIC2007`) | `paths: []`, `paths:` or `description:` with no value | write the value, or remove the key (a rule without `paths` is on-demand or always on, which is a different rule) |
| `duplicate key '…'`, `unsupported frontmatter line`, `the quote … is not closed`, `there is text after the closing quote` (`AIC2003`) | the header repeats a key, has a line that is not `key: value`, or has a quote that is not closed | fix the line the message names; see "What the header may contain" in chapter 7 |
| A rule was not exported separately | `layout` is not `split`; or it is Copilot/Claude on-demand content (it stays in the main file) | check `aicontext status` |
| Copilot (Local agent) loads a scoped rule for a file outside its `paths` | an `.instructions.md` generated by an older version also had a `description` field, which can load the file by relevance independently of `applyTo` | run `aicontext export`: the description moves into the body (`Description: …`) and only `applyTo` is left |
| A rule stayed in the root `AGENTS.md` | the pattern is not an exact existing directory | see `status` (it gives the reason) |
| `exports.nestedAgents has no effect unless exports.layout is 'split'` | `nestedAgents` without `split` | set `"layout": "split"` |
| `… contains both 'windsurf' and 'devin'` | Devin also reads `.windsurf/rules` | keep only one |
| `dotnet tool install` fails | the .NET SDK is missing or older than 10 | install .NET 10 or later, or use the standalone binary from Releases (Step 1A) |
| `aicontext` is not found after installation | the dotnet tools path is not on `PATH` | open a new terminal; the path is `~/.dotnet/tools` |

### Diagnostic codes

Every error and warning of the library (and so of the CLI) carries a stable code, `AIC` plus four digits, together with a message and a location (a path relative to the project, optionally followed by `:<line>` or `#<json-pointer>`). Tools that use the `AIContext` library match on `Diagnostic.Code`; codes are never reused or renumbered, while the wording of messages may change. The CLI prints each one as `ERROR <code>: <message>` or `WARNING <code>: <message>` (errors on standard error, warnings on standard output) and, once after the last line of a command that printed any, a link to this table (`Diagnostic codes: …`). Exit codes do not depend on the codes: an error, or a warning under `validate --strict`, fails the command.

| Code | Severity | Meaning |
|---|---|---|
| `AIC1001` | error | a required file (`README.md`, `context.json`) is missing |
| `AIC1002` | error | `README.md` is empty |
| `AIC1003` | error | `context.json` is not valid JSON |
| `AIC1004` | error | `context.json` violates the schema (the location holds the JSON pointer) |
| `AIC1005` | error | `project.name` is whitespace only |
| `AIC1006` | error | `exports.defaultTarget` is not `all` or one of `exports.targets` |
| `AIC1007` | error | a file in `.aicontext/` could not be read (locked by another program, no permission) |
| `AIC1008` | error | a source (`.aicontext/`, a file or directory in it, a rule) is a link whose real location is outside the project; it was not read |
| `AIC1101` | warning | `context.json` has no `$schema` |
| `AIC1102` | warning | `$schema` is not the canonical URL |
| `AIC1103` | warning | `windsurf` and `devin` are both exported |
| `AIC1104` | warning | `exports.nestedAgents` has no effect without the `split` layout |
| `AIC1105` | warning | a recommended file is missing |
| `AIC1106` | warning | a recommended file is empty |
| `AIC1107` | warning | placeholder text (`TODO: …`, the `init` stubs) is still in a context file; the location holds file and line |
| `AIC2001` | error | a rule file name uses disallowed characters (anything but lowercase letters, digits, `-` and `_`, or it is empty) |
| `AIC2002` | error | a rule file name is reserved for a built-in section |
| `AIC2003` | error | a rule header (frontmatter) cannot be read: it is not closed, a line is not `key: value`, a key is repeated, a quote is not closed or is followed by text, or the value of `paths` is nested |
| `AIC2004` | error | a rule `description` is not a single line (a list, or a nested or multi-line value) |
| `AIC2005` | error | a rule path uses `\` instead of `/` |
| `AIC2006` | error | a rule file, or the `rules/` directory, could not be read (locked by another program, no permission) |
| `AIC2007` | error | `paths` or `description` is present but has no value (`paths: []`, `paths:`, `description:`); the rule is rejected, never exported as always-on |
| `AIC2008` | error | an item of `paths` is not a pattern of SPEC 4.4.2 (`**` alone, a leading or trailing `/`, `.` or `..`, an empty segment, `? [ ] ( ) !`, a brace group that is nested, empty, unclosed or expands to more than 64 patterns); the rule is rejected and the message says why |
| `AIC2101` | warning | a subdirectory of `rules/` is ignored |
| `AIC2102` | warning | a file in `rules/` that is not `.md` is ignored |
| `AIC2103` | warning | an unknown key in a rule header is ignored |
| `AIC2104` | warning | a rule has no body and is skipped |
| `AIC3001` | warning | a possible secret (the location holds file and line; the value is never reported) |
| `AIC3002` | warning | the secret scan of a file is incomplete |
| `AIC4001` | error | unsupported export target |
| `AIC4002` | error | no export target given and `exports.defaultTarget` is not set |
| `AIC4003` | error | unsupported `exports.defaultTarget` |
| `AIC4004` | error | invalid `exports.targets` configuration |
| `AIC4005` | error | unsupported layout |
| `AIC4101` | error | an export would overwrite a file that was not generated by aicontext |
| `AIC4102` | error | an export would write or delete outside the project through a link, or `init` would write there (also reported when an export path became such a link after the plan was made) |
| `AIC4103` | error | the export plan is out of date: a file was created, changed or removed after it was planned; nothing (or only what was already written) is changed, plan again |
| `AIC4104` | error | an export would write or delete inside a separate project (a directory with its own `.aicontext/`) through a link, or `init` would write there |
| `AIC4105` | error | the destination of a generated file is blocked by what is on disk: a directory where the file has to go, or a file where a directory is needed; nothing is written (`export`, `init`) |
| `AIC4106` | error | a file could not be read, listed or written (locked, read-only, no permission, no space). Before the first write it blocks the whole run; during writing it stops it, and what was already written stays (`ExportResult.Written`, `InitResult.Created`) |
| `AIC4107` | error | a scoped rule cannot be written for a tool with the scope its author wrote (a comma in a pattern for a tool whose list is comma-separated text, several patterns or a pattern without `/` for Windsurf/Devin); nothing is written and the rule is never moved into the main file (`export`, also `--dry-run` and `--check`; `status` shows the target as blocked; `validate` does not know the targets and does not report it) |
| `AIC4201` | warning | a target is not exported any more (`exports.targets`), but files generated for it are still on disk (`export --target all`, `status`) |

---

## 13. How to write good context

- **Short and specific.** AI does not need the whole documentation, but what would otherwise go wrong. Everything in "always on" is loaded all the time.
- **"Why" is more valuable than "what".** From the code, AI sees the structure; from the context it needs reasons and constraints.
- **Phrase rules as prohibitions and obligations** ("never…", "always…") – and put them in `constraints.md`.
- **One rule = one sentence.** Long paragraphs are harder to follow.
- **Remove what is outdated.** Review `.aicontext/` once in a while (and update `metadata.lastReviewed`).
- **No secrets.** Never put passwords, tokens or personal data here.
- **Watch the size with `aicontext status`.** As a rough target: the main ("always on") file in the low single-digit KB; Claude Code, for example, recommends keeping CLAUDE.md under ~200 lines.
- **Put specifics into `rules/`.** What applies only to the UI belongs in a UI rule, not in the README.

---

## 14. Glossary

| Term | Meaning |
|---|---|
| **Target** | the tool a file is generated for (`agents`, `copilot`, …) |
| **Export** | a generated file for a tool; never edited by hand |
| **Layout** | `single` = everything in one file; `split` = small main file + separate rules |
| **Rule** | markdown in `.aicontext/rules/` with optional `paths`/`description` |
| **Scoped** | a rule that applies only to matching files (`paths`) |
| **On-demand** | a rule the assistant loads when it considers it relevant (`description`) |
| **Always on** | content that is always loaded |
| **Core / Extended profile** | the completeness level of `.aicontext/` (chapter 3) |
| **Source-hash** | a fingerprint of the sources in the export header – it changes only when the content changes |
| **Conflict** | an export would overwrite a file that was not generated by aicontext |
| **Frontmatter** | a `---` … `---` block at the start of a markdown file with settings |
| **Glob** | a path pattern, for example `src/**/*.ts` (`*` = any text, `**` = including subdirectories) |

---

More information: the specification [SPEC.md](../SPEC.md), changes in [CHANGELOG.md](../CHANGELOG.md), the project <https://github.com/aicontext-dev/aicontext>.
