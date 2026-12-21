# 7. EC2 Pricing Models: On-Demand, Savings Plans, Reserved, Spot and Dedicated

[Back to EC2](README.md) | [Previous: Connecting to EC2](06-connecting-to-ec2.md) | [Next: Elastic IP, placement groups, hibernate](08-elastic-ip-placement-groups-hibernate.md)

---

## Context

The same `m7g.large` instance can cost very different amounts depending on **how you buy it**. Choosing the right pricing model is one of the biggest ways to cut an AWS bill.

---

## The pricing models

| Model | How it works | Discount vs On-Demand | Best for |
|---|---|---|---|
| **On-Demand** | Pay per second (Linux) or per hour, no commitment | None (the reference price) | Short-term, unpredictable, spiky workloads; testing |
| **Savings Plans** | Commit to spending a fixed amount per hour (for example USD 10/hour) for **1 or 3 years** | **Up to 72%** | Steady workloads. The **modern, flexible** choice. |
| **Reserved Instances (RI)** | Commit to a specific instance type in a Region for 1 or 3 years | Up to 72% | Steady workloads (older model; Savings Plans are usually simpler) |
| **Spot Instances** | Use AWS's spare capacity. AWS can **take it back** with a **2-minute warning**. | **Up to 90%** | Fault-tolerant, flexible work: batch jobs, CI builds, big data, rendering |
| **Dedicated Hosts** | A whole physical server just for you | Usually more expensive | Licences tied to physical cores or sockets (some Windows Server, SQL Server, Oracle licences), compliance |
| **Dedicated Instances** | Your instances run on hardware not shared with other customers | More expensive | Compliance rules that forbid shared hardware |
| **On-Demand Capacity Reservations** | Reserve capacity in a specific AZ, with no term commitment | None by itself (can combine with Savings Plans) | Guaranteed capacity for a big planned event |

### Savings Plans: two types

- **Compute Savings Plans:** the most flexible. They apply to any instance family, size, Region or OS, and also to **Fargate** and **Lambda**. Up to 66% off.
- **EC2 Instance Savings Plans:** locked to one instance family in one Region, but with a bigger discount (up to 72%).

Paying **all upfront** and choosing **3 years** gives the biggest discount.

---

## Mixing models: how real companies do it

![Pricing models mix](diagrams/08-pricing-models.drawio.svg)

**Real-world example: a streaming app**

- **Base load** (the servers that always run, 24x7): covered by a **Savings Plan**.
- **Daily evening peak** (more viewers from 7 PM to 11 PM): **On-Demand**, added by Auto Scaling.
- **Nightly video encoding and analytics jobs**: **Spot**, because if an instance is taken back, the job just restarts on another one.

This mix can cut the compute bill a lot compared to running everything On-Demand.

---

## Spot in more detail

- You pay the current **Spot price**, which changes slowly with supply and demand. It's always far below On-Demand.
- When AWS needs the capacity back, you get a **2-minute interruption notice** (through instance metadata and EventBridge), and then the instance is stopped, hibernated or terminated.
- **Don't** use Spot for: a single database server, or anything that can't handle being interrupted.
- **Do** use Spot with: Auto Scaling groups using **many instance types and AZs** (more capacity pools mean fewer interruptions), EKS worker nodes for stateless apps, CI/CD runners, and batch jobs.

---

## Other cost facts

- **Linux** On-Demand instances are billed **per second**, with a 60-second minimum.
- A **stopped** instance has no compute charge, but its **EBS volumes** and **Elastic IPs** are still billed.
- **Data transfer out** to the internet costs money. Data **in** is free.
- Use **AWS Cost Explorer** and **Compute Optimizer** to find idle and oversized instances.

---

[Previous: Connecting to EC2](06-connecting-to-ec2.md) | [Next: Elastic IP, placement groups, hibernate](08-elastic-ip-placement-groups-hibernate.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
