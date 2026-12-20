# jackrabbit-review

A review of the current branch or a GitHub PR by five reviewers with different focuses, merged and then checked
against the code.

Ask in natural language, for example, "Once the tests pass, do a Jackrabbit review against
develop." On agents that support automatic skill selection, the model decides whether to
load the skill from your message. Ask for Jackrabbit by name. If the model misses it, use
`/jackrabbit-review against develop` where slash commands are supported.

To review a PR without switching branches, say "Run a Jackrabbit review on PR #42" or
give its GitHub URL. Ask separately for comments if you want the findings posted.
See [the usage guide](help.md) for examples and options.

## Skill files

- `SKILL.md`: the orchestration.
- `help.md`: what `/jackrabbit-review help` shows. Keep it in step with `SKILL.md`.
- `jackrabbit-review-config.yaml`: the default settings; `scripts/settings.sh` layers the
  user's and the repository's settings files over it.
- `prompts/lens-{state,data,boundary,conformance,geometry}.md`: the five reviewer prompts. A
  change to them is tested against recorded cases before it is kept (`update-jackrabbit-review`).
- `prompts/merge.md`: combines the five reports without dropping anything.
- `prompts/verify.md`: tries to refute each merged finding against the code and settles reach.
- `scripts/prepare.sh`, `scripts/verify-batches.sh`: resolve the base, create the run directory
  inside the reviewed repository's git directory, render the prompts.
- `scripts/pr-target.sh` resolves PR metadata. `scripts/pr-check.sh` and `scripts/post-review.sh`
  check the target and post findings when requested.
- `opencode/jackrabbit-reviewer.md`: the opencode agent the stages run on, without a fixed
  model. Copy it to `~/.config/opencode/agent/`.
