# Agent guidelines

This repo manages the octoDNS GitHub org with OpenTofu.

## Commit the state file with each PR

The state lives in `terraform.tfstate`, which is committed to this repo.
OpenTofu encrypts it, so it's safe to commit.

Every PR that leads to an apply must include the updated
`terraform.tfstate`:

1. Run `./script/plan` and review the output.
1. Run `./script/apply`.
1. Commit the updated `terraform.tfstate` to the PR before it merges.

If an apply happens after the PR merges, open a follow-up PR with the
state right away. Until the state is on `main`, other checkouts plan
against stale state.

Before you start a change, check that `terraform.tfstate` has no
uncommitted changes. If it does, an earlier apply wasn't committed. Raise
it with the user rather than discarding the changes.

The whole file changes on every write, so the diff isn't reviewable. The
`serial` field at the top of the file increases with each write.
