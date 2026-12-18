# Application code

The backend (Flask) and frontend (Remix) come from the course repository
(`gitlab.sdu.dk/cloud-computing-continuum-2026/3-three-data`). Our changes:

- The backend connects to Cloud SQL through the Cloud SQL Python connector with IAM login (§3).
- The backend has a `/health` endpoint and writes one structured log line per `/questions` request (§7).
- The frontend's `API_ADDRESS` points at our backend (§2.3).
- `backend/questions.http` holds the test requests we used in §2.2.
