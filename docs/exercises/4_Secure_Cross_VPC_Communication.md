# 4 – Secure Cross-VPC Communication (Network 2)

**Recording:** `docs/recordings/4_Secure_Cross_VPC_Communication.mp4`

## Description

<!-- 4.1 vpc-frontend (subnet-frontend 10.10.1.0/24), vpc-backend (subnet-backend 10.20.1.0/24)
     4.2 Serverless VPC Access connector per VPC; redeploy frontend (all egress via VPC) and backend (internal ingress);
         Cloud SQL private IP in vpc-backend
     4.3 Test frontend – what breaks?
     4.4 VPC peering both ways, status Active
     4.5 Ingress firewall rule in vpc-backend from frontend subnet; final test -->

## Reflection

- Why must the two VPCs' IP ranges not overlap?
- After migrating services into separate VPCs, why could the frontend no longer reach the backend?
- What was the role of VPC peering in solving this problem, and why did traffic still fail initially?
- How did firewall rules enable communication after peering was established?

## Architecture Evolution
