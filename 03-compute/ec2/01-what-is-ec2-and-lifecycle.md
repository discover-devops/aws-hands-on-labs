# 1. What is Amazon EC2? Building Blocks and Instance Lifecycle

[Back to EC2](README.md) | [Next: Instance types](02-instance-types.md)

---

## Context

In [Cloud Fundamentals](../../00-cloud-fundamentals/01-life-before-cloud.md) we saw that getting one physical server used to take weeks. With EC2, you get a virtual server in about two minutes, and you can delete it when you're done.

> **An EC2 instance is a virtual machine running on AWS hardware (on the AWS Nitro System), in an Availability Zone you choose, billed while it runs.**

**Real-world example:** A food-delivery app needs extra servers every day at lunch and dinner time. With EC2 (plus Auto Scaling), it adds servers at 12 PM and 7 PM and removes them afterwards, instead of owning peak-size hardware all day.

---

## The building blocks

![EC2 building blocks](diagrams/01-ec2-building-blocks.drawio.svg)

| Building block | Question it answers | Covered in |
|---|---|---|
| **AMI** | Which OS and software? | [Topic 3](03-amis.md) |
| **Instance type** | How much CPU, RAM and network? | [Topic 2](02-instance-types.md) |
| **EBS volume** | What disk, how big, how fast? | [Topic 4](04-ebs-and-instance-store.md) |
| **VPC, subnet, security group** | Which network, which firewall? | [VPC module](../../02-networking/vpc/README.md) |
| **Key pair and IAM role** | Who can log in? What AWS access does the instance get? | [Topic 6](06-connecting-to-ec2.md), [IAM roles](../../01-iam-and-account-setup/05-iam-roles.md) |
| **User data** | What should run at first boot? | [Topic 5](05-user-data-and-metadata.md) |

**Important:** an EC2 instance lives in **one Availability Zone** (because it's placed in a subnet, and a subnet is in one AZ). For high availability, run instances in **two or more AZs**.

---

## The instance lifecycle

![Instance lifecycle](diagrams/02-instance-lifecycle.drawio.svg)

| State | What it means | Billed for compute? |
|---|---|---|
| `pending` | AWS is finding a host and booting the instance | No |
| `running` | Up and working | **Yes** |
| `rebooting` | Restarting the OS. Same host, same IPs, same data. | Yes |
| `stopping` / `stopped` | Shut down. The EBS disks are kept. | No (but **EBS storage is still billed**) |
| `shutting-down` / `terminated` | Deleted for good | No |

### Stop vs reboot vs terminate (interview favourite)

| | **Reboot** | **Stop, then start** | **Terminate** |
|---|---|---|---|
| Data on EBS volumes | Kept | Kept | Root volume **deleted** by default. Extra volumes are kept by default. |
| Data on instance store | Kept | **Lost** | **Lost** |
| Data in RAM | Lost | Lost | Lost |
| Public IPv4 address | Same | **Changes** (use an Elastic IP to keep one) | Gone |
| Private IPv4 address | Same | Same | Gone |
| Physical host | Same | **Usually moves** to a new host | Gone |

**Tip:** "stop and start" is a quick fix when the underlying hardware has a problem, because the instance usually moves to a healthy host. A reboot does not move it.

### Protect important instances

- **Termination protection:** stops anyone from terminating the instance by mistake from the console or API.
- **Stop protection:** the same idea, for stopping.

Turn these on for anything important, for example a single production database server.

---

[Next: Instance types](02-instance-types.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
