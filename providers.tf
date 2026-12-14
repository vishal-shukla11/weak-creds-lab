provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project = "weak-creds-lab"
      Warning = "intentionally-vulnerable-do-not-expose-publicly"
      Lab     = "default-weak-admin-credentials"
    }
  }
}
