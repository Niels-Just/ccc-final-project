# Chat log B.6 – A-7 (also FL-8): §7 monitoring and alerts

- Tool: Claude Code (agentic mode), every action approved live by Niels
- Session: 616e2c5f-46b6-4993-aeea-e25f892a6a7e; excerpt 2026-11-16 11:49 – 14:15 (Europe/Copenhagen). Only the parts behind the dossier entries are included.
- Exported 2026-11-23. Sanitised: tool outputs and model reasoning omitted, long replies shortened to their opening and closing; personal e-mails masked.
- Cleaned 2026-11-23: questions asked only for our own understanding and requests for step-by-step guides removed; each cut is marked.

[… part of the session not related to the dossier entries omitted …]

### Claude · 2026-11-16 11:49
Paste the code into `app/backend/app.py` in two places:

**1. At the top**, add `import json` to the other imports:
```python
from flask import Flask, request, Response
import datetime
import json          # ← add
import logging
```

**2. At the bottom**, paste the following just above `if __name__ == "__main__":`:
```python
@app.route("/health")
def health():
    return "OK", 200


@app.after_request
def log_questions(resp):
    if request.path == "/questions":
        print(json.dumps({"severity": "INFO", "event": "questions_request",
                          "method": request.method, "status": resp.status_code}), flush=True)
    return resp


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8080, debug=True)
```

What the two pieces do:
- **`/health`** returns `OK` with status 200. The uptime check calls it.
- **`log_questions`** runs after every request. When the path is `/questions`, it prints one JSON line. Cloud Run picks that line up as a structured log with `jsonPayload.event = "questions_request"`, and your log-based metric counts those lines.

Save the file (⌘S), then run the two `gcloud` commands in the Cloud Shell terminal to build and deploy. To check it worked:
- **`/health`:** open `BACKEND_URL/health` in your browser. You should see `OK`. This only works after you've set ingress to "All".
- **The log:** call `/questions` once. Then filter **Logging → Logs Explorer** for `jsonPayload.event="questions_request"`, and the line should show up.

[… part of the session not related to the dossier entries omitted …]

### Claude · 2026-11-16 12:30
> Action: Bash: Check local app.py changes, git state, and tools — `cd "~/5.Semester/Cloud Computing Continuum/ccc-final-project" && grep -n "health\|log_questions\|import json" app/backend/app.py; git status --short; git branch --s …`
> Action: Bash: Show local app.py diff and current branch — `cd "~/5.Semester/Cloud Computing Continuum/ccc-final-project" && git diff app/backend/app.py; git branch --show-current`
Your local `app.py` already has the change, but the `if __name__ == "__main__":` block ended up in the file twice. I'll remove the extra copy:
> Action: Edit: ~/5.Semester/Cloud Computing Continuum/ccc-final-project/app/backend/app.py
> Action: Bash: Verify app.py compiles with one main block — `cd "~/5.Semester/Cloud Computing Continuum/ccc-final-project" && python3 -m py_compile app/backend/app.py && echo ok; grep -c '__main__' app/backend/app.py`
[… middle of the reply omitted …]
```
   ```
3. **Uptime check:** Cloud Run Service `backend`, path `/health`. Under More target options, choose **Authentication: Service Agent (OIDC)**. Let the Console grant the invoker role when it asks; otherwise the check fails with 403.
4. **Log-based metric `questions_requests`:** filter `resource.labels.service_name="backend"` with `jsonPayload.event="questions_request"`. Then the **custom dashboard**.

Two things for your report:
- **The service account fix:** this was a real misconfiguration from exercise 5, so it's worth an entry in your failure journal.
- **No public ingress needed:** the uptime check works with auth, so you didn't have to open anything up.

The `app.py` change still needs its own branch and a PR. Tell me when you want that.
> Action: … 12 further read-only checks omitted

[… part of the session not related to the dossier entries omitted …]

### User · 2026-11-16 13:50
I have already created that

### Claude · 2026-11-16 13:50
> Action: Bash: Inspect alert policies and notification channels — `P=cloud-computing-continuum-51; H="Authorization: Bearer $(gcloud auth print-access-token)"; curl -s -H "$H" "https://monitoring.googleapis.com/v3/projects/$P/alertPolicies" | pyth …`
I checked your policy from here. It's set up with a mistake:

| Setting | Status |
|---|---|
| Name `backend-5xx--alert`, enabled, 1 email channel | ✅ |
| 1 min window, sum, above 5 | ✅ |
| **Filters** | ❌ **Missing.** It counts **every** request from **every** Cloud Run service, including 200s, uptime checks and the frontend. |

The `service_name` and `5xx` filters weren't saved. As it stands, the alert would fire on normal traffic.

**Fix:**
1. Go to **Monitoring → Alerting**, click `backend-5xx--alert`, then **Edit** at the top.
2. Click the condition **Cloud Run Revision – Request Count**.
3. Under the metric, click **+ Add filter**:
[… middle of the reply omitted …]

Tell me when it's saved. I'll check the filter again, then send the 8 broken requests to trigger the incident.
> Action: Bash: Check whether alert filters are saved — `curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" "https://monitoring.googleapis.com/v3/projects/cloud-computing-continuum-51/alertPolicies" | python3 -c " impor …`
Both filters are set correctly in the editor, but they aren't saved yet. I checked, and the saved policy still has no filters.

To save:
1. Click **Review alert** in the left menu, the last item under Alert details.
2. Scroll to the bottom and click **Save policy**.

Before you save, you can screenshot this chart for the report. The spike at about 1:40 PM shows the 5xx requests from earlier, and the dashed red line is the threshold of 5.

Tell me when it's saved. I'll check it and then trigger the 500s.

### User · 2026-11-16 13:58
its saved now

### Claude · 2026-11-16 13:58
> Action: Bash: Verify alert filters are saved — `curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" "https://monitoring.googleapis.com/v3/projects/cloud-computing-continuum-51/alertPolicies" | python3 -c " impor …`
Filters saved. Triggering 8 broken POSTs now:
> Action: Bash: Send 8 broken POSTs to trigger 5xx alert — `URL=https://backend-488113153985.europe-west1.run.app; T=$(gcloud auth print-identity-token); for i in $(seq 8); do curl -s -o /dev/null -w "%{http_code} " -X POST -H "Authorizatio …`
The policy is now saved with both filters (`service_name = "backend"` and `response_code_class = "5xx"`). I've sent 8 broken requests, and all 8 returned **500**, which is above the threshold of 5.

**What to do now:**
1. Wait about **2–5 minutes**. Cloud Run metrics arrive in Monitoring with a short delay.
[… middle of the reply omitted …]

**Next: step 3, the uptime check.**
1. Go to **Cloud Run → `backend` → Observability**, then click **+ Create uptime check**.
2. Check that **Protocol: HTTPS** is set and `backend` / `europe-west1` are already filled in. Set **Path: `/health`**.
3. Open **More target options**. Under **Authentication**, choose **Service Agent Authentication**. Click **Grant** if it asks for permission.
4. Click **Continue**, then **Continue** again (keep the default response validation).
5. **Alert & notification:** optional. Tick your email if you want.
6. Set the title to `backend-health`. Click **Test**, which should show 200 OK, then **Create**.

Tell me when it's created. I'll check from here that the probes reach `/health`.

### User · 2026-11-16 14:04
it gave 403 forbidden

### Claude · 2026-11-16 14:04
The probes need to be allowed to call `backend`. Granting the invoker role was already part of the approved plan (step 6), so I'm adding it now:
> Action: Bash: Grant uptime-check service agent invoker on backend — `gcloud run services add-iam-policy-binding backend --region europe-west1 --project cloud-computing-continuum-51 --member="serviceAccount:service-488113153985@gcp-sa-monitoring-noti …`
> Action: Bash: Check whether an uptime check exists — `curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" "https://monitoring.googleapis.com/v3/projects/cloud-computing-continuum-51/uptimeCheckConfigs" | python3 -c "  …`
I've given the uptime checks' Google service agent the **Cloud Run Invoker** role on `backend`, so the probes are now allowed to call it. No uptime check has been saved yet, so do this:

1. Wait about **1 minute**. IAM changes take a moment to apply.
[… middle of the reply omitted …]

**What to do:**
1. Wait about 10 min, then refresh **Monitoring → Uptime checks → backend Cloud Run Uptime Check**.
2. 📸 Take a screenshot when the regions show green ✓ and the latency chart has data.
3. Optional evidence: open **Logs Explorer** with `httpRequest.requestUrl:"/health"`. The `200` rows from `GoogleStackdriverMonitoring-UptimeChecks` show it working right away.

Meanwhile, go on to **step 4a, the log-based metric**:
1. Go to **☰ → Logging → Log-based Metrics → + Create metric**.
2. Choose **Counter** and name it `questions_requests`.
3. Paste this filter:
   ```
   resource.type="cloud_run_revision"
   resource.labels.service_name="backend"
   jsonPayload.event="questions_request"
   ```
4. Optional label: name `method`, type String, field `jsonPayload.method`.
5. Click **Create metric**.

[… part of the session not related to the dossier entries omitted …]

### Claude · 2026-11-16 14:15
> Action: Bash: Verify log-based metric config — `gcloud logging metrics list --project cloud-computing-continuum-51 --format="value(name,filter,labelExtractors)"`
The metric is set up correctly. It needs requests made **after** its creation, so I'm sending 30 `/questions` calls in the background now (one every 4 s, about 2 min):
> Action: Bash: Generate 30 /questions requests for the metric — `URL=https://backend-488113153985.europe-west1.run.app; T=$(gcloud auth print-identity-token); for i in $(seq 30); do curl -s -o /dev/null -w "%{http_code} " -H "Authorization: Bear …`
While that runs, you can do **step 4b, the custom dashboard**. This is the last task in the exercise.

1. Go to **☰ → Monitoring → Dashboards → + Create dashboard**. Click the title at the top left and rename it to `three-data`.
[… middle of the reply omitted …]
Use **Request_latencies** (1 metric), the row just above the one you have selected. Go back one step and click **Request_latencies → Request Latencies** (`run.googleapis.com/request_latencies`). This is the standard Cloud Run latency metric. The default dashboard's "Request latencies" chart uses it too, which makes your comparison direct.

The **Request_latency** group (6 metrics) splits the same latency into parts: routing, pending, user execution, and so on. That's the "Latency breakdown" chart, which is more detail than you need here.

After picking it:
1. Add the filter `service_name = backend`.
2. Set **Aggregation** to **95th percentile**. If that option only appears under the aligner, open **⚙ / Show advanced** and set the aligner to **95th percentile** there.
3. Set the title to `Request latency (p95)`, then click **Apply**.

[… part of the session not related to the dossier entries omitted …]

