# AGENTS.md

Guidance for AI coding agents working in this repository.

## Purpose

This repository maintains the `rust-standards` Claude Code skill, the Rust
coding standards, and installs it into other repositories.

- `skills/rust-standards/SKILL.md` is the single source of truth. Change the
  standards here, never in a repository's installed copy.
- `install.sh` and `install.ps1` install the skill into a git repository's
  `.claude/skills/`.

## Installation

The scripts fetch the skill directly from this repository's files on GitHub,
not from GitHub releases.

Raw GitHub URLs cannot list a directory, so each script lists every skill file
it installs. Adding, renaming or removing a file under `skills/` means updating
`SKILL_FILES` in `install.sh` and `$SkillFiles` in `install.ps1`, in the same
change.

Every text file is committed with LF line endings (see `.gitattributes`).

## Memory

NEVER use Claude Code's memory system. Don't read it, write to it or rely on it.

If something is worth remembering, document it in this AGENTS.md file instead.

## Collaboration

This is a collaborative workflow. Don't go off and do whatever you want.

- Get the user's buy-in before acting on anything beyond exactly what they asked for.
- When you add or change a rule, fixing everything in the repository that breaks it is part of the same request. Do it without asking.
- Hide NOTHING. Be open about what you're doing, what you found, what you changed and what went wrong.

## Quality Over Speed

Quality matters infinitely more than speed.

- Don't claim something is done just to look fast.
- Check every result for quality before presenting it. Ask whether it would pass a rigorous review by another Opus instance, and if it wouldn't, it isn't done.
- Never state a guess as fact. Check it first, and if you can't, say it's unverified.
- When a request could mean two things, ask which one rather than picking.

## Replies

The user does not read walls of text.

- Keep replies short.
- NEVER pad replies. Answer only what was asked: no explanations, justifications, history, excuses or offers the user didn't ask for.
- Put anything that needs the user's decision or action first, not buried in a report.

## Asking Questions

NEVER use Claude Code's question interface (multiple-choice prompts or answer buttons). When you need input, ask in plain chat and have a real conversation.

NEVER end a reply with a question on its own last line. The Claude desktop app turns that into answer buttons. Put the question first, with other text after it.

## Answering Questions

When the user asks a question, answer it. A question is NEVER a request for edits or any other action. Don't change anything until the user explicitly asks for a change.
