# CCC 2026 – Final Project

Three-tier web application ("Three Data") on Google Cloud, incrementally secured,
governed, converted to Infrastructure as Code and made observable.
Course: Cloud Computing Continuum, SDU, autumn 2026.

## Group 6

- Niels-Just Neve Sonne
- Peter Gynther Wibroe Leth
- Christian Bendt Bendix
- Tobias Gaifort Hansen
- Josefine Juul Christensen
- Daniel Fríði Lykke Mortensen

Supervisor: Mahyar T. Moghaddam

**GCP project id:** `cloud-computing-continuum-51`  **Region:** `europe-west1` (Cloud SQL in `europe-west4`, see report §8)

## Hand-in (18 December 2026)

The portfolio report, the screen recordings and the individual essays are handed in as files
alongside the report. This repository holds the code, the Terraform, the CI pipeline, the
§8 diagrams and the AI dossier that the report refers to.

## Repository layout

```
app/backend/        Flask REST API (Cloud Run)         – from the course GitLab repo
app/frontend/       Remix frontend (Cloud Run)         – from the course GitLab repo
terraform/          §6 Infrastructure as Code
docs/exercises/     One markdown file per exercise section – drafts of the portfolio
docs/architecture/  §8 diagrams (draw.io sources + PNG exports)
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

## Proof of completion

Screen recordings (§2, §3) are too large for Git and are handed in alongside the report.
Screenshots for §4–§7 are in Appendix C of the report. §8 has no video; its diagrams are
in `docs/architecture/`.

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
