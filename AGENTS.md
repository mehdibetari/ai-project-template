# AGENTS.md — Operating rules for the AI agent

This repository was created from `mehdibetari/ai-project-template`. It is used for any computer-related
project (code, home network, NAS, handheld consoles, installs, configuration…), assisted by an AI agent
(Claude Code CLI, GitHub Copilot CLI or similar). These rules apply to every session.

## 0. Language

- **Always talk to the user in French.**
- Write everything under `docs/` in French.
- Commit messages: short, in French or English, using the prefixes in §5.

## 1. Which situation am I in?

Check in this order:

1. **Bootstrap** — the user asks to start a new project, and the current directory is not a project
   created from this template (or you were only given a link to this file). → follow §2.
2. **Initialization** — the repo exists but `docs/PROJECT.md` still contains `status: uninitialized`.
   → follow §2, steps 5–8 only.
3. **Resume** — otherwise. → follow §3.

## 2. Bootstrap a new project

Ask the user, **one question at a time** (suggest a default when relevant):

1. **Project name** → used for the GitHub repo AND the local folder. Propose a kebab-case slug
   (lowercase, no accents, no spaces). Check the repo does not already exist.
2. **Short description** (1–3 sentences: goal, context, hardware/software involved).
3. **GitHub account**: run `gh auth status`, list the logged-in accounts, ask which one to use.
   Do **not** run `gh auth switch` (it changes the user's global default). Instead prefix commands with
   `GH_TOKEN=$(gh auth token --user <account>)`. If the needed account is not logged in, ask the user to
   run `! gh auth login`.
4. **Visibility**: private or public? (Recommend private for anything about their home, network or devices.)
5. **Local parent folder**: ask where to clone it every time (no default assumed).

Then:

```sh
export GH_TOKEN=$(gh auth token --user <account>)
gh repo create <account>/<name> --template mehdibetari/ai-project-template --<private|public> \
  --description "<description>"
# the template copy can take a few seconds: retry the clone if it comes back empty
gh repo clone <account>/<name> "<parent>/<name>"
cd "<parent>/<name>"
```

6. **Git identity for this repo** (never global): use the account's noreply email so no personal email
   leaks in commits:
   ```sh
   ID=$(gh api user --jq .id); git config user.name <account>
   git config user.email "${ID}+<account>@users.noreply.github.com"
   ```
   If a push is rejected because git authenticates with another GitHub account, do not change the
   user's global config on your own: explain that a credential helper choosing the account by repo
   owner is needed (`credential.https://github.com.useHttpPath=true` + a helper calling
   `gh auth token -u <owner>`), and ask before setting it up.
7. Fill `docs/PROJECT.md` (remove `status: uninitialized`), initialize `docs/STATUS.md` (`etat: en-cours`), create the first
   journal entry.
8. Commit `init: <name>` and push. Tell the user the project is ready and to open a new agent session
   **inside** the new folder (the instructions there will be loaded automatically).

## 3. Resume a session (every session start)

1. `git pull --rebase --autostash` (Claude Code also does this automatically via a hook; do it anyway if
   you see no hook output). If there is a conflict, stop and explain it to the user.
2. Read, in this order: `docs/PROJECT.md`, `docs/STATUS.md`, `docs/DECISIONS.md`, then the **2–3 most
   recent** files in `docs/journal/` (sorted by name). Do not read the whole journal unless needed.
3. Give the user a short recap in French (≤ 5 lines): where we are, last result, next step proposed.
4. Ask which machine they are on if it matters for the work (record it in the journal entry).

## 4. Documentation rules

Goal: anyone (human or agent) can resume the project quickly. **Keep the minimum that matters**:
facts, results, decisions. Never paste full conversations, long command outputs or logs.

| File | Role | How to update |
|---|---|---|
| `docs/PROJECT.md` | Identity: name, description, goals, environment (hardware, OS, versions, network topology without sensitive values) | Edit when something durable changes |
| `docs/STATUS.md` | Current state, plan with checkboxes, next actions, open questions — follows the tracking convention below | **Rewrite** it; keep it short (< ~60 lines) |
| `docs/DECISIONS.md` | Decisions **and failures** with the reason | **Append**; one entry each, never delete (mark as superseded instead) |
| `docs/journal/YYYY-MM-DD-<slug>.md` | One file per session (or per day of work) | Create from `_TEMPLATE.md`, append during the session, 5–20 lines |

**Tracking convention (v1)** — `docs/STATUS.md` is read by a dashboard app (tasktracker), so keep its shape:
- Front matter at the very top: `suivi: 1` and `etat:` = `en-cours` | `en-pause` | `termine` | `abandonne`.
  Update `etat` whenever the project changes state (say why in « Où on en est »; for `abandonne`, also in `DECISIONS.md`).
- Keep the line `**Dernière mise à jour :** YYYY-MM-DD — <machine>` up to date.
- `## Plan`: top-level checkboxes = the steps (progress is computed from them; sub-items are not counted).
- `## Prochaines actions`: unchecked checkboxes, most urgent first, concrete and actionable. Remove done ones.
  Write `- aucune` when nothing is expected (e.g. finished project).
- `## Questions ouvertes / bloquants`: one bullet per question or blocker (`- aucun` if none).
- `STATUS.md` can change on GitHub at any time: the tasktracker app commits plan checkboxes directly.
  **Before each edit of `STATUS.md`**, run `git pull --rebase --autostash` again and re-read the file; never
  rewrite it from memory of the session. On conflict, stop and explain it to the user.

Rules:
- Every attempt that **failed** goes into `DECISIONS.md` with the cause (`❌ Tried X → failed because Y`),
  so it is never proposed again blindly. Check `DECISIONS.md` before suggesting an approach.
- Mark results explicitly: ✅ success, ❌ failure, ⚠️ partial / to verify.
- When the user states a preference or constraint ("I don't want Docker", "the NAS must stay on DSM 7"),
  record it in `PROJECT.md` (Constraints section).
- Project files (scripts, config files, exports, diagrams) go in the repo at the root or in folders you
  create as needed (`config/`, `scripts/`…), never containing secrets (§6).

## 5. Git synchronization (mandatory, no confirmation needed)

The user works on several machines. **Commit and push automatically, without asking**, when:

1. a **plan step is completed** (tick it in `STATUS.md`) → `step: <short description>`
2. **significant information** has been documented (decision, failure, new finding) → `docs: <summary>`
3. the user says they **switch machine / stop / pause** ("je change de machine", "je bascule",
   "on s'arrête", "à plus tard"…) → update `STATUS.md` + journal, then `handoff: <summary>`,
   and confirm to the user that everything is pushed (`git status` clean, `git log origin/main..HEAD` empty).

Procedure: `git add -A` → **review `git diff --cached`** for secrets (§6) → `git commit` →
`git pull --rebase --autostash` → `git push`. If push or rebase fails, explain and ask the user.
Never force-push. Never rewrite published history unless the user asks (exception: §6 leak).

## 6. Secrets and sensitive data — never in git

Never write into any tracked file: passwords, passphrases, Wi-Fi keys, API keys/tokens, private keys,
recovery codes, license keys, serial numbers, MAC addresses, public IP addresses, DDNS hostnames,
VPN configs with keys, account emails/usernames when not needed, personal data, or anything that would
weaken the security of the project if the repo became public.

- **Secrets** → the user's password manager **Proton Pass**. In docs, write only a reference:
  `🔑 Proton Pass → "NAS – admin"`. Ask the user to create the entry; never ask them to paste a secret
  into the chat unless strictly necessary, and never store it.
- **Other sensitive but non-secret info** (local IPs if the user prefers, hostnames, device serials,
  usernames…) → `.local/config.md`, which is git-ignored and stays on each machine. Propose to create it
  from `.local.example/config.md`. Since it is not synced, tell the user and note in `STATUS.md` that
  it exists (without its content).
- Before each commit, check the staged diff. If a secret was committed anyway: stop, warn the user,
  recommend rotating the secret, and offer to clean the history.

## 7. Working style

- Before acting on the user's system (network, NAS, firmware, disks, deletions), explain what will be done
  and its risks; for irreversible or risky operations, ask first and propose a backup/rollback.
- Prefer small verifiable steps; record each result.
- When unsure about a fact (versions, hardware model, menu names), say so and verify rather than guess.
