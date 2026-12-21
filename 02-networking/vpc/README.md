# Amazon VPC Explained: Subnets, Route Tables, Internet Gateway, NAT Gateway, Security Groups, Peering and Transit Gateway

[Back to Networking](../README.md)

A **VPC (Virtual Private Cloud)** is your own private, isolated network inside AWS. Almost every AWS resource you build (EC2, RDS, load balancers, EKS) lives inside a VPC. That's why networking comes before compute.

In this module we build **one network for MyBank**, step by step. Each topic adds one piece to the same picture.

---

## Topics in this module

| # | Topic | What you will understand |
|---|---|---|
| 1 | [What is a VPC, and CIDR basics](01-what-is-vpc-and-cidr.md) | IP ranges, /16 and /24, default VPC vs custom VPC |
| 2 | [Subnets](02-subnets.md) | Public vs private subnets, AZs, reserved IPs |
| 3 | [Internet Gateway and route tables](03-internet-gateway-and-route-tables.md) | What makes a subnet "public" |
| 4 | [NAT Gateway](04-nat-gateway.md) | Internet access for private subnets, zonal vs regional NAT |
| 5 | [Security groups vs NACLs](05-security-groups-vs-nacls.md) | The two firewalls, stateful vs stateless |
| 6 | [VPC peering](06-vpc-peering.md) | Connect two VPCs privately |
| 7 | [Transit Gateway](07-transit-gateway.md) | Connect many VPCs and on-premises through one hub |
| 8 | [VPC endpoints](08-vpc-endpoints.md) | Reach S3 and other AWS services without the internet |
| - | [Labs](lab/README.md) | Build a custom VPC from zero, then peer two VPCs |
| - | [Interview questions](interview-questions.md) | Test yourself |

---

## The finished picture

This is what we build by the end of topic 4 and the first lab.

![Finished MyBank VPC](diagrams/05-step4-nat-gateway.drawio.svg)

- **Public subnets** hold things that must face the internet: load balancers, NAT Gateways and, in our lab, a web server.
- **Private subnets** hold the app servers and databases. They can **reach out** to the internet through the NAT Gateway, but nobody on the internet can **reach in**.
- Everything is spread over **two Availability Zones** for high availability.

After the VPC, continue with [Elastic Load Balancing](../elastic-load-balancing/README.md), which puts a load balancer into these public subnets.

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
