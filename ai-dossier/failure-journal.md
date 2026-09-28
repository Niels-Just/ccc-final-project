# A.2 Failure journal (≥ 3 team entries)

| ID | What the AI got wrong | How we caught it | Fix / outcome |
|----|-----------------------|------------------|---------------|
| FL-1 | Gave a curl POST example with `"correct_answer":"answer1"`; the column is an INT index, so the request returned 500 (A-4) | The 500 persisted after the DB fixes; reading `app.py` showed `correct_answer INT` | Use the index (`1`); the frontend form already sends a number |
| FL-2 | Warned that the Cloud SQL instance (Enterprise Plus, 8 vCPU) cost ~$700/month and suggested downsizing it (A-4) | `gcloud sql instances patch` failed: it is a free-trial instance that can't change tier | Kept the instance; noted the trial end date must be tracked before the 30 Nov evaluation |
