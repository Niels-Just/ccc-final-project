# A.3 Model comparison

Task compared: generate the Terraform `main.tf` for §6.2.

On 2026-12-17 we gave the same §6.2 Terraform prompt with zero credentials or real project IDs to Google Gemini 4 Neon and Claude Opus 5.5 in fresh browser sessions. Both outputs were checked offline with terraform fmt -check, terraform validate (Terraform v1.17.3), checkov 3.4.15, and a 10-point rubric covering all seven prompt requirements, FL-5 to FL-7, SSL, backups, and scanner results. Neither stack was deployed with terraform apply against GCP. Gemini pinned hashicorp/google ~> 6.0 (resolved 6.50.0) while Opus allowed >= 6.0, < 8.0 (resolved 7.46.2), and Opus tried to download Terraform inside its browser environment before that command was blocked, so its 65-second timing includes that attempt.

Rows are in `model-comparison.csv`. Scoring: a 10-point rubric covering the seven prompt requirements, FL-5 to FL-7, SSL, backups and scanner results, plus `terraform validate` and Checkov.

## Verdict

I would choose Claude Opus 5.5 for the §6.2 Terraform task, even though it took about twice as long and needed one edit before terraform destroy to turn off Cloud SQL deletion_protection. Both models passed terraform fmt and terraform validate offline, which again showed that validate alone misses real GCP deployment errors. Gemini 4 Neon left out connector scaling limits (FL-5), omitted Private Google Access on the subnet (FL-6, also flagged by Checkov CKV_GCP_74), skipped SSL enforcement and Cloud SQL backups, and omitted deletion_protection = false on both Cloud Run services where the provider defaults to true. Opus 5.5 avoided every one of those traps, added explicit IAM dependencies, and cut Checkov failures from 7 to 4 (CKV_GCP_6 is a false positive against ssl_mode = "ENCRYPTED_ONLY" because Checkov checks the removed require_ssl field). Its main downside for a student test is picking db-custom-1-3840 over Gemini's cheaper db-f1-micro, which is a one-line change before running apply.
