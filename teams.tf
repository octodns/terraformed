resource "github_team" "review" {
  name        = "review"
  description = "Team to group people who do general octoDNS reviews"
  privacy     = "closed"
}

resource "github_team_membership" "review-maintainer" {
  for_each = toset([
    "ross",
    "yzguy",
  ])

  team_id  = github_team.review.id
  username = each.key
  role     = "maintainer"
}

resource "github_team_membership" "review-member" {
  for_each = toset([
    "istr",
    "viranch",
  ])

  team_id  = github_team.review.id
  username = each.key
  role     = "member"
}

resource "github_team_repository" "review-octodns" {
  team_id    = github_team.review.id
  repository = "octodns"
  permission = "maintain"
}

resource "github_team_repository" "review" {
  for_each   = var.repos

  team_id    = github_team.review.id
  repository = github_repository.repo[each.key].name
  permission = "maintain"
}

# AutoDNS

resource "github_team" "autodns" {
  name        = "autodns"
  description = "Team to group people who manage octodns-autodns"
  privacy     = "closed"
}

resource "github_team_membership" "autodns" {
  for_each = toset([
    "beechesII",
    "neubi4",
    "schurzi",
    "z-bsod"
  ])

  team_id  = github_team.autodns.id
  username = each.key
  role     = "member"
}

resource "github_team_repository" "autodns" {
  team_id    = github_team.autodns.id
  repository = github_repository.repo["octodns-autodns"].id
  permission = "maintain"
}

# Automation

resource "github_team" "automation" {
  name        = "automation"
  description = "Automation accounts that review PRs"
  privacy     = "closed"
}

resource "github_team_membership" "automation" {
  team_id  = github_team.automation.id
  username = github_membership.automation.username
  role     = "member"
}

resource "github_team_repository" "automation-octodns" {
  team_id    = github_team.automation.id
  repository = "octodns"
  permission = "push"
}

resource "github_team_repository" "automation" {
  for_each   = var.repos

  team_id    = github_team.automation.id
  repository = github_repository.repo[each.key].name
  permission = "push"
}
