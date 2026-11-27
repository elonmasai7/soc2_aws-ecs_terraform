# aws-soc2-terraform-platform

SOC 2-ready AWS platform as code: ECS Fargate, WAF, encrypted RDS, full audit logging and alerting, keyless CI/CD, and Vanta integration.

**Author and maintainer:** [@elonmasai7](https://github.com/elonmasai7)

## Architecture

```
Internet ─► Route 53 ─► WAFv2 ─► ALB (TLS 1.3, HTTP→HTTPS)                 public subnets x3
                                  │
                                  ▼  tasks accept traffic from the ALB only
                       ECS Fargate (non-root, read-only filesystem)         private subnets x3
                        │   └─ AWS APIs over VPC endpoints (ECR, Logs, Secrets Manager, S3)
                        ▼  5432, TLS enforced
                 RDS PostgreSQL, Multi-AZ, KMS, 35-day backups              data subnets x3, no internet route

Account:  CloudTrail · Config · GuardDuty · Security Hub (CIS 1.4 + FSBP) · Inspector · Access Analyzer
Alerting: 14 CIS metric alarms · high-severity findings · availability alarms ─► SNS ─► email
CI/CD:    GitHub OIDC · PR plan · approval-gated apply · image scan · automatic rollback
```

## Repository layout

```
bootstrap/                one-time Terraform state bucket and key
environments/prod/        root module: wiring, security groups, variables, outputs
modules/
  secure_bucket/          hardened S3 bucket: encryption, versioning, TLS-only, lifecycle
  kms_key/                rotating customer-managed key with an explicit policy
  network/                VPC, subnets by tier, NAT, flow logs, VPC endpoints
  security_baseline/      CloudTrail, Config, GuardDuty, Security Hub, Inspector, alarms
  database/               RDS PostgreSQL, monitoring, alarms
  application/            ECR, ACM, ALB, WAF, ECS Fargate, autoscaling, alarms
  github_oidc/            plan, apply and deploy roles for GitHub Actions
  vanta/                  read-only auditor role
examples/application/     deploy workflow and hardened Dockerfile for the application repository
.github/                  infrastructure pipeline and CODEOWNERS
```

### Design conventions

- One file per concern. Every module has `versions.tf`, `variables.tf`, `outputs.tf`, plus resource files named for what they hold.
- Shared building blocks (`secure_bucket`, `kms_key`) replace copy-pasted resources.
- Security group topology lives in one file, `environments/prod/security_groups.tf`, so the trust boundary reads top to bottom.
- Repeated resources use `for_each` over a map, never copy-paste. Variables are typed, described and validated.
- Code carries no comments. Names, structure and `description` fields explain intent.

## Prerequisites

- A public Route 53 hosted zone for your domain
- Root user MFA enabled with no access keys, and an administrator created in IAM Identity Center
- Terraform 1.10 or later, two GitHub repositories (infrastructure and application), a Vanta account
- Default region `eu-west-1`. Confirm it meets your data-residency requirements

## Deploy

1. Create the state bucket.
   ```
   cd bootstrap
   terraform init
   terraform apply -var state_bucket_name=<unique-name>
   ```
2. Edit `environments/prod/backend.hcl` with the bucket name from the `state_bucket` output.
3. In Vanta, open Connections > AWS and copy the External ID, then `export TF_VAR_vanta_external_id=...`.
4. Copy `terraform.tfvars.example` to `terraform.tfvars` and fill it in, including `state_kms_key_arn` from the bootstrap output.
5. Apply.
   ```
   cd environments/prod
   terraform init -backend-config=backend.hcl
   terraform plan
   terraform apply
   ```
   The service reports failed deployments until the first image exists. Step 7 resolves that.
6. Confirm the SNS subscription from the email sent to `alert_email`. Alerts are not delivered until you do.
7. Configure GitHub.
   - Infrastructure repository: variables `TF_PLAN_ROLE_ARN` and `TF_APPLY_ROLE_ARN` (from `github_role_arns`), secret `VANTA_EXTERNAL_ID`, environment `prod` with required reviewers, and branch protection on `main`.
   - Application repository: copy `examples/application/deploy.yml` to `.github/workflows/`, set variable `APP_DEPLOY_ROLE_ARN`, and create environment `prod` with required reviewers. Use `examples/application/Dockerfile` as the hardening reference.
8. Push the application to `main`. The image is built, scanned, pushed with an immutable tag, and rolled out with automatic rollback.
9. In Vanta, paste `vanta_role_arn` into the AWS connection, then connect GitHub, your identity provider, MDM, HR and ticketing. Commit `.terraform.lock.hcl`.

## Application contract

- Listen on port 8080 and answer `GET /healthz` with a 2xx or 3xx status
- Run as a non-root user. The root filesystem is read-only, so write only to `/tmp` through a volume
- Receive `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_SSLMODE` as environment variables and `DB_USER`, `DB_PASSWORD` as injected secrets
- Build for `X86_64`, or set `container.cpu_architecture = "ARM64"` and build for arm64
- Grant the application AWS permissions on the task role in `modules/application/ecs_iam.tf`, scoped to specific resources

## SOC 2 control mapping

| Criteria | Implemented by | Vanta evidence |
|---|---|---|
| CC6.1 Encryption at rest | Rotating customer-managed keys for logs, database, images and state; default EBS encryption; encrypted buckets | AWS encryption tests |
| CC6.1 Encryption in transit | ALB TLS 1.3 policy, HTTPS redirect, `rds.force_ssl`, TLS-only bucket policies | Configuration tests |
| CC6.2, CC6.3 Access | Identity Center, keyless CI through OIDC, scoped deploy role, password policy | Identity provider and IAM tests |
| CC6.6 Boundaries | Three-tier network, data tier without internet route, security-group-to-security-group rules, WAF managed rules and rate limit | Security group and public-resource tests |
| CC7.1 Vulnerability management | Inspector continuous ECR scanning, scan on push, image scan in CI | Vulnerability tests |
| CC7.2 Monitoring | CloudTrail to S3 and CloudWatch, flow logs, WAF and ALB logs, GuardDuty, Container Insights, enhanced RDS monitoring | Logging tests |
| CC7.3, CC7.4 Incident response | 14 CIS alarms, GuardDuty and Security Hub high findings to SNS, incident response policy in Vanta | Alerts and policy |
| CC8.1 Change management | Git, pull requests with CODEOWNERS, CI validation and scanning, approval-gated apply, immutable image tags, circuit-breaker rollback | GitHub integration |
| A1.2 Availability and recovery | Three AZs, Multi-AZ database, 35-day backups, deletion protection, autoscaling, health alarms | Backup tests |
| C1.1 Confidentiality | Private data tier, secrets in Secrets Manager outside Terraform state, Access Analyzer, data classification tag | Storage and tagging tests |

## What Terraform cannot evidence

Policies and the risk assessment (Vanta templates), security awareness training, background checks, quarterly access reviews, vendor management, a tested restore, an incident response exercise, an annual penetration test, and a business continuity plan. Terraform covers the technical controls. Vanta tracks the rest.

## Scanner results

Checkov scan: 458 checks pass, 12 fail. Findings are handled as follows.

Accepted and suppressed in `.checkov.yaml`, each a false positive or a deliberate design:

| Check | Reason |
|---|---|
| CKV_AWS_260 | Port 80 on the ALB exists only to redirect to HTTPS |
| CKV2_AWS_5 | Security groups are attached through module inputs in a different directory |
| CKV2_AWS_3 | GuardDuty is enabled in this region. The check expects an organization setup |
| CKV_AWS_192, CKV2_AWS_76 | The known-bad-inputs rule group, which includes Log4j, is applied through a dynamic block the scanner cannot evaluate |
| CKV_AWS_109, 111, 356 | Key policies use `kms:*` on `*`, which refers to the key itself and is the standard account-administration statement |

Accepted and suppressed in `.trivyignore.yaml`: the public ALB, ports 443 and 80, HTTPS-only egress, and SSE-S3 on the load balancer log bucket, which AWS does not allow to use a customer-managed key. That last entry covers the whole `secure_bucket` module file, so review any new bucket added through it.

Open items, intentionally not implemented and visible in scans:

| Check | Position |
|---|---|
| CKV_AWS_18 | S3 server access logging is not enabled. CloudTrail already records management events. Add a log target bucket if your auditor requires it |
| CKV_AWS_144, CKV2_AWS_62 | No cross-region replication or bucket notifications. Add when a recovery-time objective demands it |
| CKV_AWS_158 | The WAF log group uses default CloudWatch encryption because WAF log delivery to a customer-managed key needs extra key-policy validation |
| CKV_AWS_252 | CloudTrail has no SNS notification. CloudWatch alarms and EventBridge rules already alert |
| CKV_AWS_394 | Availability zones are taken in sorted order. Pin explicit zones if you need strict stability |

## Known limits

- The code has not been applied or run through `terraform validate` against AWS. It was checked with `tofu fmt`, a static cross-module wiring check, and Checkov. Run `terraform validate` and read the plan before the first apply, and expect a few provider-version adjustments.
- The Vanta trust account ID and extra permissions must be confirmed on Vanta's AWS setup page.
- The ALB log bucket policy uses the regional ELB account principal, correct for `eu-west-1`. Newer regions need the `logdelivery.elasticloadbalancing.amazonaws.com` service principal.
- The apply role holds AdministratorAccess. Narrow OIDC trust, required reviewers and the IAM alarms are the compensating controls.
- A single account gives no blast-radius isolation between environments. A multi-account landing zone is the upgrade path.
- Pin GitHub Actions to commit SHAs before an audit.

## License

MIT. Copyright (c) 2026 elonmasai7. See [LICENSE](LICENSE).
