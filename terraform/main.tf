# §6.2 – Define your infrastructure in code.
#
# Resources to add (mirror the manual work from §2–4):
#   - VPC networks vpc-frontend (10.10.1.0/24) and vpc-backend (10.20.1.0/24)
#   - Serverless VPC Access connector per VPC (ranges must not overlap the subnets)
#   - VPC peering vpc-frontend <-> vpc-backend + ingress firewall rule
#   - Cloud SQL MySQL instance, private IP only, in vpc-backend
#   - Cloud Run backend (internal ingress, connected to vpc-backend connector)
#   - Cloud Run frontend (all-traffic egress through vpc-frontend connector)
#   - Service accounts and roles/run.invoker bindings from §5
#
# Keep the layout: one file per concern (network.tf, database.tf, cloudrun.tf, iam.tf)
# once this grows beyond a few resources.
