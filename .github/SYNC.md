# Publishing to TawnyDogStack

A push to `main` that changes `skills/jackrabbit-review/` or `LICENSE` automatically proposes the public skill and license in [TawnyDogStack](https://github.com/TawnyDogSoftware/TawnyDogStack). The workflow updates one dedicated PR branch, `sync/jackrabbit-review`. Leave that branch to the automation. The receiving repository validates the package, and a maintainer reviews and merges the PR.

## One-time setup

1. Register a private GitHub App owned by TawnyDogSoftware. Grant repository **Contents** and **Pull requests** read and write access. Leave webhooks disabled. Install it only on **TawnyDogStack**.
2. In the App's **Credentials → Workload federation**, create a [GitHub Actions policy](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/creating-a-workload-federation-policy-for-a-github-app) for `TawnyDogSoftware/jackrabbit-review`, workflow `.github/workflows/sync-tawnydogstack.yml`, branch `main`, events `push` and `workflow_dispatch`. This uses short-lived tokens without storing a private key.
3. Set the Actions repository variable `STACK_SYNC_CLIENT_ID` in **jackrabbit-review** to the App's client ID.
4. Run [Propose Jackrabbit update in TawnyDogStack](https://github.com/TawnyDogSoftware/jackrabbit-review/actions/workflows/sync-tawnydogstack.yml) once on `main` to import the current published version. This manual run also supports recovery after an interrupted publication.

Check that the PR links to the expected public revision and changes only `skills/jackrabbit-review/`. If the package is already current, no new PR is needed. There is no schedule or automatic merge.
