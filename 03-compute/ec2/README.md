# Amazon EC2 Explained: Instance Types, AMIs, EBS, User Data, Pricing Models and Hands-On Labs

[Back to Compute](../README.md)

**Amazon EC2 (Elastic Compute Cloud)** gives you virtual servers in the cloud. It is the most-used AWS service, and most other services (load balancers, Auto Scaling, EKS, many databases) are built around it.

You already used EC2 in the networking labs. In this module we look at it properly: what you choose when you launch one, how it is billed, and how to run it well.

---

## Topics in this module

| # | Topic | What you will understand |
|---|---|---|
| 1 | [What is EC2, and the instance lifecycle](01-what-is-ec2-and-lifecycle.md) | The building blocks of an instance, and the stop / start / terminate states |
| 2 | [Instance types](02-instance-types.md) | How to read `m7g.large`, families, burstable instances, Graviton |
| 3 | [AMIs](03-amis.md) | OS templates, custom "golden" AMIs, copying AMIs to other Regions |
| 4 | [EBS volumes and instance store](04-ebs-and-instance-store.md) | Disks for EC2, volume types, snapshots, why a volume is tied to one AZ |
| 5 | [User data and instance metadata](05-user-data-and-metadata.md) | Boot-time scripts, and IMDSv2 |
| 6 | [Connecting to EC2](06-connecting-to-ec2.md) | SSH with key pairs, EC2 Instance Connect, Session Manager |
| 7 | [Pricing models](07-pricing-models.md) | On-Demand, Savings Plans, Reserved, Spot, Dedicated |
| 8 | [Elastic IP, placement groups, hibernate](08-elastic-ip-placement-groups-hibernate.md) | Useful extras you will be asked about |
| - | [Labs](lab/README.md) | Launch a web server, build a custom AMI, work with EBS volumes and snapshots |
| - | [Interview questions](interview-questions.md) | Test yourself |

---

## The big picture

![EC2 building blocks](diagrams/01-ec2-building-blocks.drawio.svg)

Every time you launch an instance, you answer six questions:

1. **Which OS and software?** Pick an **AMI**.
2. **How much CPU and RAM?** Pick an **instance type**.
3. **What disk?** Pick an **EBS volume** size and type.
4. **Which network?** Pick a **VPC, subnet and security group**.
5. **Who can log in, and what can the instance access?** Pick a **key pair** and an **IAM role**.
6. **What should it do at first boot?** Write **user data**.

---

## What comes next

After EC2, the next topic is **Auto Scaling**, which launches and replaces EC2 instances automatically. Then continue with [Elastic Load Balancing](../../02-networking/elastic-load-balancing/README.md), which you can now understand fully.

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
