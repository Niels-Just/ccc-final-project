# 3 – Securing the Three Data App (Network 1)

**Recording:** `docs/recordings/3_Securing_the_Three_Data_App.mp4`

## Description

<!-- 3.1 Remove public IP from Cloud SQL, enable private IP
     3.2 Backend ingress = internal only; frontend egress routed to VPC; Private Google Access on subnet;
         same VPC/region/subnet for both services -->

## Reflection

- Why was it important to remove the public IP from the Cloud SQL instance?
- When you restricted backend access to internal-only, what happened to the frontend connection? Why?
- How do private networking and VPCs improve security compared to relying on public endpoints?
- What troubleshooting steps were necessary to ensure the frontend and backend could still communicate securely?

## Architecture Evolution

<!-- Compare with §2: private IP + Serverless VPC Access, internal ingress -->
