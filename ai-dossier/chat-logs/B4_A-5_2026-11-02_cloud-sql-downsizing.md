# Chat log B.4 – A-5 (also FL-4): Cloud SQL downsizing

- Tool: Claude Code (agentic mode), every action approved live by Niels
- Session: ace85f5d-613c-4bd2-a646-a31eefdc547c; excerpt 2026-11-02 11:05 (Europe/Copenhagen). Only the parts behind the dossier entries are included.
- Exported 2026-11-23. Sanitised: tool outputs and model reasoning omitted, long replies shortened to their opening and closing; personal e-mails masked.
- Cleaned 2026-11-23: questions asked only for our own understanding and requests for step-by-step guides removed; each cut is marked.

[… part of the session not related to the dossier entries omitted …]

### User · 2026-11-02 11:05
can you down size the sql database?

### Claude · 2026-11-02 11:05
> Action: Bash: List Cloud SQL instances with their tier and size — `gcloud sql instances list --format="table(name,databaseVersion,region,settings.tier,settings.edition,settings.dataDiskSizeGb,settings.availabilityType,state)" 2>&1`
> Action: AskUserQuestion:
> Action: Bash: Downgrade the SQL instance to Enterprise db-g1-small — `gcloud sql instances patch ccc-db-2026 --edition=ENTERPRISE --tier=db-g1-small --no-enable-data-cache --quiet 2>&1 | tail -5`
The instance is stopped, and Cloud SQL only allows a resize if the same operation also starts it. So I'll resize and start it in one step, then stop it again.
> Action: Bash: Resize while starting, then stop the instance again — `gcloud sql instances patch ccc-db-2026 --edition=ENTERPRISE --tier=db-g1-small --no-enable-data-cache --activation-policy=ALWAYS --quiet 2>&1 | tail -3 && gcloud sql instances patc …`
[… middle of the reply omitted …]
> Action: Bash: Verify final instance size and state — `gcloud sql instances describe ccc-db-2026 --format="value(settings.edition,settings.tier,state,settings.activationPolicy)"`
`ccc-db-2026` is now on the Enterprise edition with 2 vCPU and 4 GB RAM (`db-custom-N4-2-4096`), and it's stopped. While it stays stopped you only pay for the 100 GB disk.

To start it again before you use the app:
```
! gcloud sql instances patch ccc-db-2026 --activation-policy=ALWAYS
```

The backend's connection settings shouldn't need any changes, because it's the same instance. The first request after starting may take a moment while the database comes up.
[… part of the session not related to the dossier entries omitted …]
> Action: … 5 further read-only checks omitted

[… part of the session not related to the dossier entries omitted …]

