# CCC 2026 – Final Project

Three-tier web application ("Three Data") on Google Cloud, incrementally secured,
governed, converted to Infrastructure as Code and made observable.
Course: Cloud Computing Continuum, SDU, autumn 2026.

## Team

| Name | GitHub | Role |
|------|--------|------|
| Niels Just | @Niels-Just | |
|  |  |  |
|  |  |  |

**GCP project id:** `TODO`  **Region:** `europe-west1` (TODO)

## Repository layout

```
app/backend/        Flask REST API (Cloud Run)         – from the course GitLab repo
app/frontend/       Remix frontend (Cloud Run)         – from the course GitLab repo
terraform/          §6 Infrastructure as Code
docs/exercises/     One markdown file per exercise section – drafts of the portfolio
docs/architecture/  §8 diagrams (8_Architecture_Conceptual.png, 8_Architecture_GCP.png)
docs/recordings/    Proof-of-completion screen recordings (see naming below)
ai-dossier/         Interaction log, failure journal, model comparison (Appendix A)
essays/             Individual reflective essays (one per member)
.github/workflows/  CI pipeline: terraform fmt/validate + security scanning
```

## Deliverables and deadlines

| Component | Weight | When |
|-----------|--------|------|
| Mid-course evaluation – Security Review Board (§2–5) | 20% | 19 Oct 2026 |
| Final evaluation – Architecture & Operations Review (§6–10) | 30% | 30 Nov 2026 |
| Portfolio report (7–10 pages, excl. figures/appendices) | 30% | 18 Dec 2026 |
| AI dossier | 10% | with portfolio |
| Individual reflective essay (~2400 chars) | 10% | with portfolio |

## Proof recordings

Save recordings in `docs/recordings/`, named after the section:

```
2_Building_the_Three_Data_App.mp4
3_Securing_the_Three_Data_App.mp4
4_Secure_Cross_VPC_Communication.mp4
5_Setting_Up_Access_Controls.mp4        (5.4 has no video – reflection only)
6_Convert_to_Terraform.mp4
7_Observability_and_Monitoring.mp4
```

§8 has no video; provide diagrams in `docs/architecture/` instead.
Large recordings: consider Git LFS or link to a shared drive from the exercise doc.

## Working rules (from the course GenAI policy)

1. **Never** commit or paste credentials: no service-account keys, tokens, kubeconfigs,
   `terraform.tfstate`, or unsanitised logs. Treat every AI prompt as public.
2. AI-generated infrastructure code reaches `main` **only via a pull request** that passes
   the CI pipeline and is reviewed by a teammate who did not generate it.
3. Agentic tools run only under live supervision; a named member approves every action.
4. Every significant AI interaction is logged in `ai-dossier/`. Undisclosed use is misconduct.
5. You own what you ship – anyone may be asked to explain or modify any part of the project.

## Getting started

```bash
# Backend
cd app/backend
python3.11 -m venv .venv && source .venv/bin/activate
pip install --upgrade pip setuptools wheel -r requirements.txt
python app.py                     # http://localhost:8080

# Frontend
cd app/frontend
npm install && npm run dev        # http://localhost:5173

# Infrastructure (§6)
cd terraform
cp terraform.tfvars.example terraform.tfvars   # fill in project id etc.
terraform init && terraform plan
```
