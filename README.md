<div align="center">

# Three-Tier AWS Infrastructure

### An end-to-end, production-style cloud infrastructure, designed, deployed, and automated on AWS

</div>

## About

This project demonstrates the design and implementation of a production-style three-tier infrastructure on **Amazon Web Services (AWS)**.

The goal was to build a scalable, highly available, and automated cloud environment while understanding the complete infrastructure lifecycle: from network architecture and infrastructure provisioning to configuration management, CI/CD, and observability.

The project combines multiple DevOps and cloud engineering tools to manage infrastructure in a structured and repeatable way.

## Architecture

<div align="center">

<img src="images/architecture.png" alt="Three-Tier AWS Infrastructure Architecture" width="100%"/>

</div>

The infrastructure is deployed across multiple Availability Zones, separating the application and database layers into private networks while exposing the application through a public Application Load Balancer.

## How a Request Travels Through the Infrastructure

To understand what the infrastructure actually does, let's follow a single request: a user opens the application in the browser and sends `GET /`.

<div align="center">

<img src="images/request-flow.svg" alt="Life of a request" width="100%"/>

</div>

| Step | What happens | Security Group involved |
|:---:|---|---|
| **1** | The user's browser resolves the Load Balancer DNS name and sends the request over the internet. | None yet |
| **2** | The request enters the VPC through the **Internet Gateway**, the only door between the internet and our network. | None |
| **3** | The **Application Load Balancer** (in the public subnets) receives it. The security group `sg-alb` allows inbound **HTTP/HTTPS (80/443)** from anywhere, so the request is accepted. The ALB picks a **healthy** target using its health checks. | `sg-alb` |
| **4** | The ALB forwards the request to an **EC2 instance in a private subnet** (in one of the Availability Zones, managed by the Auto Scaling Group). The security group `sg-app` only accepts traffic **coming from `sg-alb`**, so nobody can reach the servers directly. | `sg-app` |
| **5** | The application needs data, so it queries **Amazon RDS** in the private database subnets. The security group `sg-db` only accepts traffic **coming from `sg-app`** on the database port. | `sg-db` |
| **6** | The response travels back along the same path to the user. Security groups are **stateful**, so return traffic is allowed automatically. | All |

### Why Security Groups Are Chained

Each layer only trusts the layer directly in front of it. Instead of opening ports to IP ranges, every rule references the **previous security group** as its source.

<div align="center">

<img src="images/security-groups-chain.svg" alt="Security groups chain" width="100%"/>

</div>

If someone tries to reach an app server or the database directly from the internet, there is no rule that allows it, so the packet is dropped. The only path to the data is through the Load Balancer and the application.

## Automation Tools

Everything above is created and maintained by code. Here is what each tool does and where its code lives in this repo.

### 01 · Infrastructure as Code: Terraform

<div align="center">

<img src="images/terraform.svg" alt="Terraform workflow" width="100%"/>

</div>

Terraform lets us **describe** the infrastructure in code instead of clicking in the AWS console. We write what we want (VPC, subnets, route tables, security groups, ALB, Auto Scaling, RDS), Terraform compares it with what exists, and creates or updates only what is needed. Running it again always gives the same result.

[![View Terraform Code](https://img.shields.io/badge/View%20Terraform%20Code-0969da?style=flat)](./Terraform)

### 02 · Image Building: Packer

<div align="center">

<img src="images/packer.svg" alt="Packer workflow" width="100%"/>

</div>

Packer builds a **custom Amazon Machine Image (AMI)** with everything already installed. Instead of configuring each server after it starts, new instances launched by the Auto Scaling Group boot from the ready-made image, so they are identical and start quickly.

[![View Packer Code](https://img.shields.io/badge/View%20Packer%20Code-0969da?style=flat)](./packer)

### 03 · Configuration Management: Ansible

<div align="center">

<img src="images/ansible.svg" alt="Ansible workflow" width="100%"/>

</div>

Ansible handles the **inside of the servers**: installing software, setting up the application, and preparing the environment. We write the desired state in a playbook and Ansible applies it over SSH, with no agent to install.

[![View Ansible Code](https://img.shields.io/badge/View%20Ansible%20Code-0969da?style=flat)](./Ansible)

### 04 · CI/CD Automation: GitHub Actions

<div align="center">

<img src="images/cicd-pipeline.svg" alt="CI/CD pipeline" width="100%"/>

</div>

GitHub Actions ties everything together. When a change is made to the **backend code**, the workflow runs automatically:

1. A new **Docker image** of the backend is built and pushed to the container registry.
2. A **deploy command** is sent to the infrastructure.
3. The infrastructure **rebuilds the containers** and pulls the **latest backend image**.

So going from a code change to updated, running containers needs no manual steps.

[![View Workflows](https://img.shields.io/badge/View%20Workflows-0969da?style=flat)](https://github.com/MHM-X/flask-server/blob/main/.github/workflows/backend-cicd.yml)

### 05 · Observability & Monitoring: Amazon CloudWatch

<div align="center">

<img src="images/cloudwatch.svg" alt="CloudWatch monitoring" width="100%"/>

</div>

CloudWatch collects **metrics and logs** from the ALB, EC2 instances, and RDS, and raises **alarms** when something crosses a threshold. That gives us visibility into the health of the system, and lets us react (notify the team or scale) before users notice a problem.

[![View Monitoring Code](https://img.shields.io/badge/View%20Monitoring%20Code-0969da?style=flat)](./Terraform)

## Technology Stack

<p align="center">
  <img src="https://skillicons.dev/icons?i=aws,terraform,ansible,docker,github,githubactions" alt="Technology Stack"/>
</p>

<div align="center">

**Built as a hands-on journey into production-style cloud infrastructure and DevOps engineering.**

</div>
