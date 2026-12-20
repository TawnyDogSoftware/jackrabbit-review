# jackrabbit-review

An agent skill for a deep review of your current branch or a GitHub pull request, meant
to leave nothing for a later review round to find.

Five reviewers work independently, each looking for one kind of defect:

| Reviewer | Looks for |
|---|---|
| state | Client state, async flows and their interleavings, timing, derived state, notifications, retries |
| data | Writes, concurrency, locks, stored records, transforms, queries and ordering, limits, completeness |
| boundary | Permissions, error handling and mapping, hostile or unusual input, connections and resources |
| conformance | Regressions against the base, repository rules, documents against the code, tests, wiring |
| geometry | Measurement, hit tests, choosers among candidates, gestures, scrolling, animation |

A merge step combines their reports without dropping anything. Verifiers then try to refute
every finding against the code, and you get one ranked list: fix, decide, minor, set aside.

By default it only reads and reports in your agent session. Ask it to, and it posts the
findings to the pull request as inline comments with suggested fixes. It never fixes, commits or
pushes, and no reviewer may use GitHub or read earlier review comments: the review comes from
the code alone.

## Use

Ask your agent for a **Jackrabbit review** in natural language. You can name a pull
request or review the current branch as part of a longer task.

> Run a Jackrabbit review on this branch.

> Run a Jackrabbit review on PR #42.

> Once the tests pass, do a Jackrabbit review against develop, one agent at a time.

With automatic skill selection, you don't need a slash command. The model reads your
message and the skill description to decide whether to load Jackrabbit. Ask for it by
name. "Review this carefully" gets an ordinary review. "How do I use Jackrabbit review?"
gets help without starting a review.

If the model misses your request or you prefer to select the skill directly, use the
slash command where supported.

    /jackrabbit-review
    /jackrabbit-review against develop
    /jackrabbit-review help

## Review a pull request

From a Git repository, ask for an open GitHub PR by number or paste its URL. You can
also say "Run a Jackrabbit review on this PR" for the current branch's pull request.

> Do a Jackrabbit review of `https://github.com/owner/repo/pull/42` and post the findings there.

    /jackrabbit-review PR 42

Jackrabbit fetches the PR and reviews the changes from the merge base to its head in a
temporary checkout. You can stay on your branch with local edits. A PR review excludes
those edits and uses the PR's base even if your settings specify another branch.

Findings stay in your session by default. To publish them, ask for comments or enable
`make_pr_comments`. Jackrabbit checks the same PR again before posting. If it has closed
or its head or base has changed, the findings stay local.

PR reviews need [GitHub CLI](https://cli.github.com) (`gh`, signed in) and `jq`.
Reviewers inspect the PR without running its code or tests.

## Options

Use the same wording in a message or after the slash command. There are no flags.

- **Base:** "against develop", "compare with main". Local reviews use the remote's
  default branch unless you specify a base or request PR comments.
- **One agent at a time:** "run the agents in serial". Slower, easier on rate limits.
- **Uncommitted changes:** "also review my uncommitted code". Local branch reviews stop
  if there are uncommitted changes unless you include them.
- **Comments on the pull request:** "make inline comments on the PR for findings", "comment on
  the PR with whatever jackrabbit finds". It posts one GitHub review (a comment, never an
  approval or a request for changes) with an inline comment on each confirmed finding: what
  goes wrong, and a suggested fix in words. Findings whose lines are not in the pull request's
  diff, and the ones it could not confirm, go in the review's summary. For a local review, the
  branch must be pushed and have an open pull request.
- **Models:** "use fable", "fable for the reviewers and opus on high to verify", "run the data
  reviewer on gpt-6 sol". The agent works out what that means where it runs, tells you in one
  line before it starts, and stops instead of substituting if a model is not available.

## Settings

To make any of these the default, write it in a settings file. The later file wins, and what
you say when you start a review wins over all of them:

1. `jackrabbit-review-config.yaml` in the skill's directory: the shipped defaults. An update
   replaces it.
2. `~/.config/jackrabbit-review-config.yaml`: yours, for every repository.
3. `jackrabbit-review-config.yaml` in a repository's root: for that repository.

For example:

    serial: true                 # always one agent at a time
    include_uncommitted: true    # always include uncommitted changes
    make_pr_comments: true       # always post the findings to the pull request
    base: develop                # measure against develop
    models: fable for the reviewers and opus on high to verify

The review says at the start which settings apply and where each came from.

## Output

Everything is kept in the reviewed repository's git directory, under
`.git/jackrabbit-review/<head>-<time>/`: `summary.md` (the ranked list), `merged.md` (the
scenario and fix constraint for every finding), the five reviewer reports and the verdicts.
Nothing is added to the working tree.

## How well it works

The reviewer prompts were developed and scored on 15 real changes from four repositories,
against the defects that later review rounds (review bots and people) found on them. On the
changes the prompts were not tuned on, the current set found every one of the expected defects
(7 of 7). That is a small sample. The scores are for Claude Opus on medium effort in Claude
Code.

## FAQ

### Is it good?

Yes.

### What does it cost?

Seven to nine agent runs: five reviewers, one merge, and one verifier per 14 findings. The five
reviewers take 20 to 30 minutes one after another, less side by side. Use it before opening a
pull request on a change that matters, not on every commit.

### How do I install it?

    npx skills add TawnyDogSoftware/jackrabbit-review

It works with Claude Code and opencode, and with other agents that load skills and can start
subagents.

Requirements: `git` and `bash`. To review or comment on pull requests, also the
[GitHub CLI](https://cli.github.com) (`gh`, signed in with `gh auth login`) and `jq`.

### How do I set it up for opencode?

Also install the reviewer agent once, so the reviewers cannot use the network, GitHub, skills
or further agents:

    mkdir -p ~/.config/opencode/agent
    cp ~/.agents/skills/jackrabbit-review/opencode/jackrabbit-reviewer.md ~/.config/opencode/agent/

Use the path the installer printed if it differs. Add `model:` and `variant:` lines to that file
to choose the reviewers' default model; without them they use the session's model. Without the
agent the review still runs, on opencode's general agent, and says so.

### How do I update it?

    npx skills update jackrabbit-review

This replaces the skill's own `jackrabbit-review-config.yaml`. Your
`~/.config/jackrabbit-review-config.yaml` and the files in your repositories are kept.

## License

MIT. See `LICENSE`.
