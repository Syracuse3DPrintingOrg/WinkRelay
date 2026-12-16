# Notes for agents working in this repository

The README and `docs/` are the guide for people setting up a Relay. Keep
them written for that reader.

## Commits and attribution

- No AI attribution anywhere: not in commit messages, pull request, issue or
  release text, code comments or workflow comments. That means no
  co-author trailers naming an assistant, no "generated with" footers and no
  session links. The `## AI use` section at the end of the README is the
  owner's own statement and stays as it is.
- Commits use the configured identity, which is GitHub's noreply address,
  never a personal address.
- Turn the hooks on in every new clone:

  ```sh
  git config core.hooksPath .githooks
  ```

  `.githooks/commit-msg` and `.githooks/pre-push` run
  `scripts/attribution-check.sh` on each commit and push.
- The Attribution workflow (`.github/workflows/attribution.yml`) runs the
  same check on every push and pull request.
