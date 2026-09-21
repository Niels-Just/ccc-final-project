# 5 – Setting Up Access Controls (Governance and Security)

**Recording:** `docs/recordings/5_Setting_Up_Access_Controls.mp4` (5.1–5.3; 5.4 is reflection only)

## Description

### 5.1 Managing team access with IAM
<!-- Viewer / Editor / Logging Viewer tests; minimum roles to deploy Cloud Run from source (3 roles);
     minimum role to add a project member (resource manager) -->

### 5.2 Locking down backend access with service accounts
<!-- frontend-invoker-sa, roles/run.invoker on backend, remove broad bindings, prove unauthenticated call fails from a VM in vpc-backend -->

### 5.3 Service-to-service authentication (gcloud CLI)
<!-- frontend --no-allow-unauthenticated; frontend-user-invoker SA; curl without token / with user token / with impersonated SA token;
     IAM condition with date/time window; verify success and failure -->

### 5.4 Organization policies (conceptual)
<!-- Scenario: prevent any project from assigning a public IP to Cloud SQL.
     1. Which constraint? (sql.restrictPublicIp)
     2. Why better than team discipline or firewalls?
     3. Another policy (e.g. gcp.resourceLocations, iam.allowedPolicyMemberDomains, iam.disableServiceAccountKeyCreation)
     4. Why org/folder level, and relation to least privilege? -->

## Reflection

- When assigning IAM roles to your teammates, what did you learn about the principle of least privilege?
- Why is giving everyone the Editor role considered a security risk?
- How did using a dedicated service account improve security between frontend and backend?
- Why is it valuable to require authentication even for the frontend?
- How can organization policies prevent misconfigurations across many projects?

## Architecture Evolution
