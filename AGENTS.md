# Agent guidelines

This repo manages the octoDNS GitHub org with OpenTofu: repos, branch
protection, tag rulesets, org membership, and teams.

## Layout

| File | Contents |
| --- | --- |
| `main.tf` | Provider versions and state encryption |
| `repos.tf` | Repos, vulnerability alerts, branch protection, and tag rulesets |
| `teams.tf` | Teams, team membership, and team access to repos |
| `membership.tf` | Org admins and members |
| `python-versions.tf` | Required CI check names |
| `terraform.tfstate` | Encrypted state, committed to the repo |

## Run OpenTofu

OpenTofu runs in Docker through the scripts in `script/`. Don't expect a
local `tofu` binary.

| Script | Action |
| --- | --- |
| `./script/bootstrap` | Builds the image and runs `tofu init` |
| `./script/plan` | Runs `tofu plan` and writes `tofu.plan` |
| `./script/apply` | Applies `tofu.plan` |
| `./script/tofu` | Runs any other `tofu` command |

The scripts read `.env`, which isn't committed. It sets `GITHUB_TOKEN`,
`GITHUB_OWNER`, and `TF_VAR_state_passphrase`. Never print or commit its
values.

An apply changes the live GitHub org. Don't run `./script/apply` unless
the user asks you to. If you can't run the scripts, for example because
you can't reach the Docker socket, ask the user to run them and share the
output.

If `.terraform.tfstate.lock.info` exists, a plan or apply is in progress.
Wait for it to finish. Don't remove the lock or start another run.

## Make a change

1. Check that `terraform.tfstate` has no uncommitted changes.
1. Create a branch and make the change.
1. Run `./script/plan` and review the output. Confirm that it contains
   only the changes you expect.
1. Open a PR. Summarize the plan in the description, for example
   `Plan: 6 to add, 0 to change, 0 to destroy`.
1. Run `./script/apply`.
1. Commit the updated `terraform.tfstate` to the PR.
1. Merge the PR.

## Commit the state file with each PR

The state lives in `terraform.tfstate`, which is committed to this repo.
OpenTofu encrypts it, so it's safe to commit.

Every PR that leads to an apply must include the updated
`terraform.tfstate`, committed before the PR merges.

If an apply happens after the PR merges, open a follow-up PR with the
state right away. Until the state is on `main`, other checkouts plan
against stale state.

If `terraform.tfstate` has uncommitted changes when you start, an earlier
apply wasn't committed. Raise it with the user rather than discarding the
changes.

The whole file changes on every write, so the diff isn't reviewable. The
`serial` field at the top of the file increases with each write.

## Add a repo

1. Add the name and description to `var.repos` in `repos.tf`.
1. Add the name to one of these lists:
   - `repos_providers`: repos built from `octodns-template`, whether or
     not they're providers. The `ci`, `package`, and `changelog` checks
     are required on `main`.
   - `repos_other`: everything else. No checks are required.
1. Keep the provider entries in alphabetical order.

Each repo in `var.repos` also gets a `version-tags` ruleset, vulnerability
alerts, and access for the `review` and `automation` teams.

The `octodns` repo has its own resources, which aren't driven by
`var.repos`.

## Reference resources, not names

When a resource belongs to a repo, reference the repo resource:

```hcl
repository = github_repository.repo[each.key].name
```

Don't use `each.key` or a literal name. Without the reference, OpenTofu
doesn't know that the resource depends on the repo. For a new repo, it
creates both in parallel and the dependent resource fails with a 404.

## Intentional behavior

- The required `ci (<version>)` checks come from `.ci-config.json` in
  `octodns/octodns`, which `python-versions.tf` fetches on each plan. A
  change to that file shows up as branch protection changes on every
  provider repo.
- Topics on the repos in `var.repos` aren't managed. The `lifecycle`
  block ignores them.
- Archived repos don't get vulnerability alerts, because GitHub rejects
  changes to them.
- `import` blocks are temporary. Remove them after they're applied.
