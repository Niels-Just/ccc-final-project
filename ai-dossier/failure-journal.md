# A.2 Failure journal (≥ 3 team entries)

| ID | What the AI got wrong | How we caught it | Fix / outcome |
|----|-----------------------|------------------|---------------|
| FL-1 | Its curl example sent `"correct_answer":"answer1"`, but the column is an INT, so POST returned 500 (A-2) | The 500 remained after the database fixes; `app.py` defines `correct_answer INT` | Send the index (`1`) |
| FL-2 | The CI it wrote gave the Gitleaks job no permissions, so the scan failed on every pull request. It had only checked a push to `main` (A-1) | Required check failed on PR #1: "Resource not accessible by integration" | A teammate added read permissions (commit bbd5f08) |
| FL-3 | The CI it wrote linted the backend before the backend existed; the course code fails that lint (3 errors) (A-1) | Required check failed on PR #2 | Lint job removed (commit eb5e773). Trade-off: the backend is no longer linted in CI |
| FL-4 | It told us to deploy to the Terraform service name, but Terraform had been destroyed. `gcloud run services update` silently created a new, empty service with no database settings (A-4) | The deploy output showed revision `00001`; the service list showed the real services had different names | Deleted the empty service and deployed to the real backend. Lesson: check what is running before deploying |
| FL-5 | Its code snippet repeated the `if __name__ == "__main__"` block, so `app.py` ended up with it twice (A-4) | Reviewing the git diff before deploying | Removed the duplicate; `py_compile` passed |
