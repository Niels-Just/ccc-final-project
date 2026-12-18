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

**When assigning IAM roles to your teammates, what did you learn about the principle of least privilege?**
Roles add up. As long as the Owner role was still assigned, every test just worked, so Owner had to be removed before the narrower roles made any difference. Finding the minimum set also took longer than expected. Deploying from source needed three different roles (Cloud Run Source Developer, Service Account User and Service Usage Consumer), and the error messages only hinted at one missing role at a time. It is more work up front, but it means a compromised account can do far less damage.

**Why is giving everyone the Editor role considered a security risk?**
Editor can create, change and delete almost everything in the project. If one person's credentials leak, or someone runs the wrong command, the whole project is exposed. It also makes it hard to see who is responsible for what, since everyone can do everything.

**How did using a dedicated service account improve security between frontend and backend?**
Before this, both services ran as the default compute service account, and the backend accepted anyone calling from inside the VPC. Now the backend only accepts requests with a token for the frontend's own service account. A test call from a VM inside the backend VPC got a 403, even though the network allowed it. So access now depends on who is calling and not only on where the request comes from.

**Why is it valuable to require authentication even for the frontend?**
It removes the last place where anyone could call the system without an identity. The tests showed the different layers quite clearly. A request with no token was rejected. A valid token is not enough on its own if the caller lacks the invoker role. And impersonating the service account first required the Token Creator role. The downside is that normal users can't just open the app in a browser anymore. In a real setup, IAP or a load balancer in front would handle the login.

**How can organization policies prevent misconfigurations across many projects?**
They stop the mistake before it happens instead of catching it afterwards. With `sql.restrictPublicIp` set on the organization, no project can create a Cloud SQL instance with a public IP, and a project owner can't turn the rule off. That is more reliable than hoping everyone remembers, or relying on firewalls that only help once the resource already exists. Other useful policies are `gcp.resourceLocations` to keep data in the EU, and `iam.allowedPolicyMemberDomains` so outside accounts can't be added. Setting these at organization or folder level is least privilege applied to configuration: the people building things don't also get to remove the safety rules.

## Architecture Evolution

Exercises 3 and 4 secured the app at the network level, with a private database, an internal-only backend and two separate VPCs connected through peering and firewall rules. Exercise 5 adds identity on top of that. Each service now has its own service account, the backend only trusts the frontend, the frontend only trusts authorised callers, and access can even be limited in time with IAM conditions. Being inside the network is no longer enough by itself; every call has to show who it comes from.

This mostly improves security and makes it easier to trace who did what. The price is usability and day-to-day management. There are more roles to keep track of, the frontend now needs a proper login layer, and IAM changes take a moment to apply and are easy to get wrong when clicked together by hand. That last part is something Exercise 6 helps with, since Terraform defines the service accounts and permissions as code that can be reviewed and recreated.
