# Centralized root access: member accounts created from now on have no root user credentials,
# and the management account can run privileged root tasks in a member account (sts:AssumeRoot)
# without anyone holding its root password. Without this, a member account's root user can be
# taken over through password recovery on the account's email address.
# Requires trusted access for IAM: bootstrap/enable-trusted-access.sh.
resource "aws_iam_organizations_features" "root_access" {
  enabled_features = [
    "RootCredentialsManagement",
    "RootSessions",
  ]
}
