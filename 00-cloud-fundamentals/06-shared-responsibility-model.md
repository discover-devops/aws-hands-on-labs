# 6. AWS Shared Responsibility Model

[Back to Cloud Fundamentals](README.md) | [Previous: Deployment models](05-deployment-models.md) | [Next: AWS global infrastructure](07-aws-global-infrastructure.md)

---

## Context

A common mistake from beginners: *"My app is on AWS, so AWS will keep it secure."*

That is only half true. Security in the cloud is **shared**. AWS secures some parts, and **you** must secure the rest. Most cloud data leaks happen because of a **customer** mistake, for example an S3 bucket left open to the public, not because AWS was hacked.

---

## The model

![Shared responsibility](diagrams/09-shared-responsibility.drawio.svg)

### AWS: security OF the cloud

AWS protects the infrastructure that runs all services:

- Physical data centers: guards, gates, cameras, power, cooling
- Hardware: servers, disks, network devices
- The hypervisor (Nitro) and the virtualization layer
- The global network between Regions and AZs
- The software of managed services (for example, the database engine patching in RDS)

### Customer: security IN the cloud

You protect what you put in the cloud and how you configure it:

- **Your data:** encryption, backups, who can read it
- **Identity:** IAM users, roles, passwords, MFA, access keys
- **Network rules:** security groups, NACLs, which ports are open
- **OS on EC2:** patching and hardening the guest OS
- **Your application code**

---

## The line moves with the service model

Remember topic 4 (IaaS, PaaS, SaaS). The more AWS manages, the less you must secure.

| Service | Type | Who patches the OS? | What you still must do |
|---|---|---|---|
| **EC2** | IaaS | **You** | OS patches, security groups, IAM, data |
| **RDS** | Managed database | **AWS** | Database users, network access, encryption settings, backups policy |
| **S3** | Managed storage | **AWS** | Bucket policies, block public access, encryption |
| **Lambda** | Serverless | **AWS** | Function code, IAM role permissions |

**Rule:** AWS never manages **your data**, **your IAM** or **your configuration** for you. Those are always yours.

---

## Real-world examples of customer-side mistakes

- An S3 bucket set to **public**, so anyone on the internet can download customer files
- **Access keys pushed to a public GitHub repo**, and attackers use them to start expensive servers for crypto mining
- A security group with **SSH (port 22) open to 0.0.0.0/0** and a weak password
- An EC2 instance **never patched** for years

In all these cases AWS did its part. The customer did not.

---

[Previous: Deployment models](05-deployment-models.md) | [Next: AWS global infrastructure](07-aws-global-infrastructure.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
