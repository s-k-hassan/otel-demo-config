# Datadog Backend Deployment for OTel Astronomy Store

A Terraform deployment for Datadog for the OTel Astronomy Store. 

## What is created

This repo creates several components within Datadog:
- A custom system and services for 22 services within the OTel Store 
- Custom log pipelines for each of the services
- A sample set of monitors that include one that will recurringly trigger based on the ratio of recommendations created over time, to show monitor and alerts
- A team to own the service (you will need to add users manually)

## Deployment

If deploying from this directory, create a copy the example variables file with `cp variables.auto.tfvars.example variables.auto.tfvars` and update with your credentials. Note that you will need to confirm the `env` tag for your OTel deployment to make sure these are correctly represented as the monitors filter by this for alerting. Once updated, run `terraform init` followed by `terraform apply` to deploy the resources into your environment.