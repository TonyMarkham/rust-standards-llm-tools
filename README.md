# rust-standards-llm-tools

Claude Code tooling for bringing consistent Rust coding standards to other
repositories.

## Skills

| Skill | What it gives a repository |
| --- | --- |
| `rust-standards` | Rust coding standards: files and modules, imports, visibility, ownership, errors, parse don't validate, types and API design, traits, pattern matching, collections, macros, serde, naming, memory and performance, unsafe, async and concurrency, logging, docs, Cargo, tests, and a checklist to run before Rust work is called done. |

Claude Code loads the skill when a request matches it, so it is used whenever
Claude writes, reviews or refactors Rust code. You can also invoke it directly
with `/rust-standards`.

The standards live in [`skills/rust-standards/SKILL.md`](skills/rust-standards/SKILL.md).
Change them there, then rerun the install in each repository to pick up the
new version.

## Requirements

- `git`
- On Linux or macOS: `curl` or `wget`
- On Windows: Windows PowerShell 5.1 or PowerShell 7

## Install

Run the install from the root of the repository you want to install into.

On Linux or macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.ps1 | iex
```

This installs the skill into your repository:

```text
.claude/skills/rust-standards/    the skill
```

The skill files come from this repository's `skills/` directory. Rerunning the
install replaces them with the latest versions.

Nothing is installed outside your repository, and nothing is added to your
`.claude/settings.json`.

## Options

| `install.sh` | `install.ps1` | Default | Meaning |
| --- | --- | --- | --- |
| `--ref <git ref>` | `-Ref <git ref>` | `main` | The branch, tag or commit of this repository to install from. |
| `--repo <path>` | `-Repo <path>` | The current repository | The git repository to install into. |

With `install.sh`, pass options after `sh -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.sh | sh -s -- --ref <git ref>
```

With `install.ps1`, `irm | iex` cannot pass options, so set the environment
variable instead, or run a downloaded copy of the script:

```powershell
$env:RUST_STANDARDS_LLM_TOOLS_REF = "<git ref>"
irm https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.ps1 | iex
```

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -Ref <git ref>
```

Both scripts also read `RUST_STANDARDS_LLM_TOOLS_REPO`, and
`RUST_STANDARDS_LLM_TOOLS_BASE_URL`, which replaces the GitHub raw URL for a
mirror or for testing against a local copy.
