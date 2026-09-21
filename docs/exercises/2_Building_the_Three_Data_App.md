# 2 – Building the Three Data App (Storage and Databases)

**Recording:** `docs/recordings/2_Building_the_Three_Data_App.mp4`
Must show: Cloud SQL (MySQL) instance created, backend deployed on Cloud Run, frontend calling it.

## Description

<!-- 2.1 Cloud SQL instance, database, user
     2.2 Push backend image to Artifact Registry, SA permissions, deploy to Cloud Run (env vars!), test GET/POST /questions
     2.3 Set API_ADDRESS in frontend Dockerfile, deploy frontend to Cloud Run -->

## Reflection

- Why do we separate the database, backend, and frontend into different services instead of running everything together?
- How does using a managed service like Cloud SQL change your responsibilities compared to running your own database?
- Which 1 or 2 quality attributes were impacted by the shift to a model+modelview architecture?
- Own thoughts: challenges, surprises, lessons learned, alternatives (e.g. App Engine?)

## Architecture Evolution

<!-- Baseline: public IP DB <- Cloud Run backend (public) <- Cloud Run frontend (public) -->
