data "aws_caller_identity" "current" {}

resource "aws_ecr_repository" "this" {
  for_each = var.create_repositories ? toset(var.ecr_repo_names) : toset([])

  name = each.value

  image_tag_mutability = var.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.scan_on_pushing
  }

  tags = merge(var.tags, lookup(var.repository_tags, each.value, {}))
}

data "aws_iam_policy_document" "ecs_ecr_read_perms" {
  statement {
    sid = "ECRRead"

    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetAuthorizationToken",
      "ecr:GetDownloadUrlForLayer",
      "ecr:GetRepositoryPolicy",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
      "ecr:DescribeImages",
      "ecr:BatchGetImage",
    ]

    principals {
      identifiers = var.allowed_read_principals
      type        = "AWS"
    }
    condition {
      test     = "StringLike"
      variable = "aws:PrincipalOrgID"
      values   = [var.organization_id]
    }
  }
}

data "aws_iam_policy_document" "ecr_read_and_write_perms" {
  statement {
    sid = "ECRRead"

    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetAuthorizationToken",
      "ecr:GetDownloadUrlForLayer",
      "ecr:GetRepositoryPolicy",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
      "ecr:DescribeImages",
      "ecr:BatchGetImage",
    ]

    principals {
      identifiers = var.allowed_read_principals
      type        = "AWS"
    }
    condition {
      test     = "StringLike"
      variable = "aws:PrincipalOrgID"
      values   = [var.organization_id]
    }
  }

  statement {
    sid = "ECRWrite"

    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
      "ecr:DescribeImages",
    ]

    principals {
      identifiers = var.allowed_write_principals
      type        = "AWS"
    }
    condition {
      test     = "StringLike"
      variable = "aws:PrincipalOrgID"
      values   = [var.organization_id]
    }
  }
}

# With create_repositories = false the repositories come from elsewhere (such as a replication
# rule, which creates a repository on the first image it copies). A listed repository that does
# not exist yet is skipped rather than failing the apply; the next apply picks it up.
data "aws_ecr_repositories" "existing" {
  count = var.create_repositories ? 0 : 1
}

locals {
  managed_repo_names = var.create_repositories ? toset(var.ecr_repo_names) : toset([
    for r in var.ecr_repo_names : r if contains(data.aws_ecr_repositories.existing[0].names, r)
  ])
}

resource "aws_ecr_repository_policy" "this" {
  for_each = local.managed_repo_names

  repository = each.value

  policy = length(var.allowed_write_principals) > 0 ? data.aws_iam_policy_document.ecr_read_and_write_perms.json : data.aws_iam_policy_document.ecs_ecr_read_perms.json

  depends_on = [aws_ecr_repository.this]
}

resource "aws_ecr_replication_configuration" "example" {
  count = var.create_replication ? 1 : 0

  replication_configuration {
    rule {
      destination {
        region      = var.secondary_region
        registry_id = data.aws_caller_identity.current.account_id
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.secondary_region != null
      error_message = "secondary_region is required when create_replication is true."
    }
  }
}

# The resource gained count; existing states keep it without a destroy and create.
moved {
  from = aws_ecr_replication_configuration.example
  to   = aws_ecr_replication_configuration.example[0]
}

locals {
  # Build the effective policy map: repos with overrides use their dedicated policy,
  # all other repos use the default lifecycle_policy (if set).
  lifecycle_policies = {
    for repo in local.managed_repo_names : repo => lookup(var.lifecycle_policy_overrides, repo, var.lifecycle_policy)
    if lookup(var.lifecycle_policy_overrides, repo, var.lifecycle_policy) != ""
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = local.lifecycle_policies
  repository = each.key
  policy     = each.value

  depends_on = [aws_ecr_repository.this]
}
