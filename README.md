# aws-soc2-terraform-platform

> SOC 2-ready AWS platform as code: ECS Fargate, WAF, encrypted RDS, full audit logging and alerting, keyless CI/CD, and Vanta integration.

**Author & maintainer:** [@elonmasai7](https://github.com/elonmasai7)

## AWS SOC 2 Platform (single account, containers): Terraform + Vanta

Production-oriented baseline: ECS Fargate behind ALB + WAF, private encrypted RDS,
full audit logging and alerting, keyless CI/CD, and a read-only role for Vanta.

## Architecture
```
Internet ──► Route53 ──► WAFv2 ──► ALB (TLS 1.3, HTTP→HTTPS redirect)      PUBLIC subnets x3
                                    │  SG: only ALB → tasks:8080
                                    ▼
                         ECS Fargate service (non-root, read-only FS)       PRIVATE subnets x3
                          │      │       └─ AWS APIs via VPC endpoints (ECR, Logs, Secrets, S3)
                          │      └─ 443 out via NAT (third-party APIs only)
                          ▼ 5432 (TLS enforced)
                   RDS Postgres Multi-AZ, KMS, 35d backups                  DATA subnets x3 (no internet route)

Account-wide: CloudTrail (multi-region, validated) → S3 + CloudWatch · Config · GuardDuty
              Security Hub (CIS 1.4 + FSBP) · Inspector (ECR) · Access Analyzer
              CIS metric alarms + high-severity findings → SNS → your inbox
CI/CD:        GitHub OIDC (no static keys) · PR plan · approval-gated apply · image scan · auto-rollback deploys
```

## Layout
```
bootstrap/                  one-time: encrypted, versioned Terraform state bucket
envs/prod/                  root module: wiring, variables, outputs, tfvars example
modules/network/            VPC, 3 tiers, NAT, flow logs, VPC endpoints
modules/security_baseline/  KMS, CloudTrail, Config, GuardDuty, Security Hub, Inspector, alarms
modules/data/               RDS Postgres + alarms
modules/app/                ECR, ACM, ALB, WAF, ECS Fargate, autoscaling, alarms
modules/github_oidc/        plan / apply / app-deploy roles (OIDC)
modules/vanta/              read-only auditor role
examples/                   app deploy workflow + hardened Dockerfile (copy into the app repo)
.github/                    infra pipeline + CODEOWNERS
```

## Prerequisites
- AWS account with a **public Route53 hosted zone** for your domain (ACM validates through it)
- Root user: MFA enabled, no access keys. Create an admin via **IAM Identity Center** (console, one-time)
- Two GitHub repos (infra + app), Terraform >= 1.10, Vanta account
- Region: default `eu-west-1`. Chosen for service coverage; confirm it satisfies your data-residency needs

## Deploy, step by step
1. **State:** `cd bootstrap && terraform init && terraform apply -var state_bucket_name=<unique-name>`
   Note outputs `state_bucket` and `state_kms_key_arn`.
2. Put the bucket name into `envs/prod/versions.tf` (backend block).
3. **Vanta:** Connections → AWS → copy the External ID. `export TF_VAR_vanta_external_id=...`
4. `cp envs/prod/terraform.tfvars.example envs/prod/terraform.tfvars` and fill it in.
5. `cd envs/prod && terraform init && terraform plan` — read it. Then `terraform apply`.
   First apply creates the OIDC roles, ECR, ALB and service. The service will report failed
   deployments until the first image exists (expected; step 7 fixes it).
6. **Confirm the SNS email subscription** (link sent to `alert_email`) or you will receive no alerts.
7. **GitHub setup**
   - Infra repo: variables `TF_PLAN_ROLE_ARN`, `TF_APPLY_ROLE_ARN`; secret `VANTA_EXTERNAL_ID`;
     environment `prod` with **required reviewers**; branch protection on `main`
     (PR required, approvals, CODEOWNERS review, status checks, no force-push, no admin bypass).
   - App repo: copy `examples/deploy-app.yml` to `.github/workflows/`; variable `APP_DEPLOY_ROLE_ARN`;
     environment `prod` with required reviewers. Use `examples/Dockerfile` as the hardening reference.
8. Push the app to `main` → image built, scanned, pushed (immutable SHA tag), rolled out; failed deploys auto-roll back.
9. **Vanta:** paste `vanta_role_arn` into the AWS connection, select your region, connect. Then connect
   GitHub, your IdP, MDM, HRIS and ticketing, and commit `.terraform.lock.hcl`.

## Application contract (what your container must do)
- Listen on `8080`, answer `GET /healthz` with 2xx/3xx, run as a non-root user
- Root filesystem is **read-only** (write only to `/tmp` via a volume if you need to)
- Env: `DB_HOST DB_PORT DB_NAME DB_SSLMODE`; secrets injected: `DB_USER DB_PASSWORD`
- Build for `X86_64` (or set `cpu_architecture = "ARM64"` and build arm64)
- Extra AWS permissions go on the **task role** (`modules/app/ecs.tf`), specific resources, never `*`

## SOC 2 control mapping
| Criteria | Implemented by | Vanta evidence |
|---|---|---|
| CC6.1 Encryption at rest | CMKs w/ rotation: logs, RDS, ECR, state; EBS default encryption; S3 SSE | AWS encryption tests |
| CC6.1 Encryption in transit | ALB TLS 1.3 policy, HTTP→HTTPS, `rds.force_ssl`, TLS-only bucket policies | Config tests |
| CC6.2/6.3 Access | Identity Center (manual), keyless CI via OIDC, scoped deploy role, password policy | IdP + IAM tests |
| CC6.6 Boundaries | 3-tier network, DB has no internet route, SG-to-SG rules, WAF managed rules + rate limit, default SG closed | SG / public-resource tests |
| CC6.7 Data in transit | VPC endpoints, private data path | Network tests |
| CC7.1 Vulnerability mgmt | Inspector continuous ECR scan, scan-on-push, Trivy in CI, Security Hub | Vulnerability tests |
| CC7.2 Monitoring | CloudTrail (S3+CWL), flow logs, WAF logs, ALB logs, GuardDuty, Container Insights | Logging tests |
| CC7.3/7.4 Incident response | 14 CIS alarms, GuardDuty/Security Hub high findings → SNS; IR policy in Vanta | Alerts + policy |
| CC8.1 Change management | Git, PR + CODEOWNERS, CI validate/scan/plan, approval-gated apply, immutable image tags, circuit-breaker rollback | GitHub integration |
| A1.2 Availability / recovery | 3 AZs, Multi-AZ RDS, 35-day backups, deletion protection, autoscaling, health alarms | Backup tests |
| C1.1 Confidentiality | Private data tier, secrets in Secrets Manager (never in state), Access Analyzer, tags | S3 / tagging tests |

## What Terraform cannot do (auditors will ask)
Policies and the **risk assessment** (Vanta templates), security awareness training, background checks,
quarterly access reviews, vendor management, **a tested restore** (do one, keep the ticket), an incident
response tabletop, annual pen test, and a BCP/DR plan. Terraform gives you evidence for the technical
controls only; Vanta tracks the rest.

## Operating notes
- **Rolling out infra changes to the task definition** (cpu, env, secrets): apply Terraform, then the next app
  deploy picks up the newest revision automatically, because CI renders from the latest active revision.
- **Break-glass:** ECS Exec is disabled by default. Enable per-incident via a reviewed PR, then revert.
- **Destroy protection:** RDS, ALB, log buckets are protected. Removing them needs a deliberate PR.
- **Cost levers:** `single_nat_gateway = true` (loses AZ resilience), smaller `instance_class`,
  drop interface endpoints you don't need. The big fixed costs are NAT x3, Multi-AZ RDS, WAF, Config, endpoints.

## Known limits (please read)
- Not applied or `validate`d against real AWS from this environment. Formatting and cross-module wiring were
  checked statically. Run `terraform validate` and review `plan` before the first apply and expect to fix a few
  provider-version details.
- Trivy findings I expect and suppressed inline with reasons: public ALB, port 80 redirect, SSE-S3 on ALB logs.
  Anything else it flags, treat as real.
- ALB log bucket policy uses the regional ELB account principal (right for eu-west-1). Newer regions need the
  `logdelivery.elasticloadbalancing.amazonaws.com` service principal instead.
- Single account means no blast-radius isolation between prod and non-prod. A multi-account landing zone is the
  upgrade path when you grow or your auditor asks for it.
- Pin GitHub Actions to commit SHAs before audit (Dependabot can maintain them).

## License
MIT. Copyright (c) 2026 elonmasai7. See [LICENSE](LICENSE).
