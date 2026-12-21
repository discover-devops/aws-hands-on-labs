# 8. Elastic IP, Placement Groups, Hibernate and Other EC2 Features

[Back to EC2](README.md) | [Previous: Pricing models](07-pricing-models.md) | [Labs](lab/README.md)

---

## Elastic IP address

> **An Elastic IP is a static public IPv4 address that stays in your account until you release it.**

- A normal public IP **changes** when you stop and start an instance. An Elastic IP **doesn't**.
- You can move it from one instance to another in seconds. This was an old way to fail over.
- It's **charged per hour**, whether attached or idle (like all public IPv4 addresses).
- **Better design in most cases:** put a **load balancer** (with a DNS name) or **Route 53** in front of your instances, instead of depending on one fixed IP.

**When it's really needed:** a partner must **whitelist** your IP address, or you're running a NAT Gateway.

---

## Placement groups

Normally AWS decides where in the data center your instances run. A **placement group** lets you influence that.

![Placement groups](diagrams/09-placement-groups.drawio.svg)

| Strategy | How instances are placed | Use for | Trade-off |
|---|---|---|---|
| **Cluster** | Close together, in **one AZ**, often on the same rack | HPC, ML training, apps needing the **lowest latency** and highest network speed between nodes | If the rack fails, all of them fail |
| **Spread** | Each on **different hardware** (its own rack) | A small number of **critical** instances that must not fail together | Max **7 running instances per AZ** per group |
| **Partition** | Divided into partitions, and each partition uses its own set of racks | Large distributed systems that know about racks: **Kafka, Cassandra, HDFS** | More setup |

---

## Hibernate

> **Hibernate saves the contents of RAM to the encrypted EBS root volume, and then stops the instance. On start, RAM is restored, and apps continue where they left off.**

- Faster "warm start" for apps that take a long time to load data into memory.
- The **root volume must be encrypted** and big enough to hold the RAM.
- It must be **enabled at launch**. You can't turn it on later.
- Supported only on certain instance families and sizes, and for a limited time (up to 60 days) in hibernation.

---

## Other features worth knowing

| Feature | What it does |
|---|---|
| **Launch templates** | Save all launch settings (AMI, type, SG, user data, role). Used by Auto Scaling. **Preferred** over the old launch configurations. |
| **Termination / stop protection** | Prevents accidental terminate or stop |
| **Detailed monitoring** | CloudWatch metrics every **1 minute** instead of 5 (extra cost) |
| **Status checks** | **System** status check (AWS hardware or network problem) and **instance** status check (your OS problem). **Attached EBS** status check too. |
| **Auto-recovery** | If the system status check fails, AWS can move the instance to healthy hardware automatically, keeping its IPs and EBS volumes |
| **Nitro Enclaves** | Isolated environments inside an instance for very sensitive data processing |

---

[Previous: Pricing models](07-pricing-models.md) | [Labs](lab/README.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
