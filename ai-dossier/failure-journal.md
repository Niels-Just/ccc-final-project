# A.2 Failure journal (≥ 3 team entries)

| ID | What the AI got wrong | How we caught it | Fix / outcome |
|----|-----------------------|------------------|---------------|
| FL-1 | | | |
| FL-4 | Left out the connector size; `validate` passed, but Google rejected it on `apply` (A-4) | `apply` error: "A Connector must specify either max_throughput or max_instances" | Added min/max instances; deleted the broken leftover connector by hand |
| FL-5 | Used the short IAM database user name, but the API needs the full service-account email (A-4) | `apply` error 400: "not in valid format" | Full email for the user, short name for the app |
| FL-6 | Left out Private Google Access on the subnet, so the frontend's requests to the backend hung for about 2 minutes (A-4) | The page kept loading; Cloud Run logs showed 500 after 127 s | `private_ip_google_access = true` |
| FL-7 | Didn't account for the IAM database user having no MySQL privileges (A-4) | Backend logs: "Access denied … to database 'quiz'" | `cloudsqlsuperuser` role added by hand in Cloud SQL; can't be done with the Google provider |
