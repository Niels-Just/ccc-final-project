# 7 – Configuring system checks and alerts (Observability and Monitoring)

**Recording:** `docs/recordings/7_Observability_and_Monitoring.mp4`

## Description

### 7.1 Alerting and uptime checks
<!-- Logs widget with httpRequest.status >= 500; alerting policy (>5 in 1 min, email channel);
     /health endpoint returning 200; uptime check on /health -->

### 7.2 Custom metrics and dashboards
<!-- Structured logging of each /questions request; log-based metric; custom dashboard with
     custom metric + request count, latency, CPU; compare with default Cloud Run dashboard -->

## Reflection

- Why is it important to monitor 500-level errors separately from other status codes?
- How does an uptime check differ from an alerting policy on logs?
- What risks would you face if you relied only on manual testing instead of monitoring?
- How do custom metrics complement the default system metrics provided by Cloud Run?
- If you had to present this dashboard to a non-technical stakeholder, which parts would be most useful and why?

## Architecture Evolution
