# 1. What is a VPC? IP Addresses and CIDR Basics

[Back to VPC](README.md) | [Next: Subnets](02-subnets.md)

---

## Context

In a traditional data center, the network team buys routers, switches and firewalls, and plans IP addresses for every server. In AWS you do the same thing, **in software**, in a few minutes. That software network is a **VPC**.

---

## What is a VPC?

> **A VPC is a logically isolated private network that you create in one AWS Region.**

- You choose its **IP address range** (CIDR block).
- It spans **all Availability Zones** in that Region.
- It is **isolated**: by default, nothing in another VPC (even in your own account) can talk to it.
- You control the **subnets**, **routing**, **gateways** and **firewalls** inside it.

![Step 1: empty VPC](diagrams/02-step1-empty-vpc.drawio.svg)

**Real-world example:** A bank may run separate VPCs for **production**, **testing** and **development**. A mistake in the test VPC can't touch production, because the networks are isolated.

---

## IP address and CIDR basics

An IPv4 address has 4 numbers (octets), each from 0 to 255, for example `10.0.1.25`. Each octet is 8 bits, so the whole address is 32 bits.

**CIDR notation** (Classless Inter-Domain Routing) describes a **range** of addresses:

```
10.0.0.0/16
```

The number after the slash says **how many bits are fixed** (the network part). The remaining bits are free for hosts.

![CIDR basics](diagrams/01-cidr-basics.drawio.svg)

| CIDR | Fixed bits | Free bits | Number of IPs | Typical use |
|---|---|---|---|---|
| `/16` | 16 | 16 | 65,536 | A whole VPC (the biggest AWS allows) |
| `/20` | 20 | 12 | 4,096 | A large subnet |
| `/24` | 24 | 8 | 256 | A normal subnet |
| `/28` | 28 | 4 | 16 | The smallest AWS allows |

**Easy rule:** each step **up** in the number after the slash **halves** the size. `/24` = 256, `/25` = 128, `/26` = 64.

**Remember:** a **bigger number** after the slash means a **smaller** network.

---

## Private IP ranges (RFC 1918)

Use these ranges for your VPC. They are reserved for private networks and are never used on the public internet:

| Range | CIDR |
|---|---|
| 10.0.0.0 to 10.255.255.255 | `10.0.0.0/8` |
| 172.16.0.0 to 172.31.255.255 | `172.16.0.0/12` |
| 192.168.0.0 to 192.168.255.255 | `192.168.0.0/16` |

---

## Plan your CIDR carefully

You can't easily change a VPC's main CIDR later. Before you create a VPC, think ahead:

- **Don't overlap.** If you may ever connect this VPC to another VPC or to your office network (with peering, Transit Gateway or VPN), their ranges **must not overlap**. Two VPCs that both use `10.0.0.0/16` can never be peered.
- **Leave room to grow.** A `/16` VPC with `/24` subnets gives you 256 possible subnets.
- **Use a simple pattern**, for example: prod = `10.0.0.0/16`, test = `10.1.0.0/16`, dev = `10.2.0.0/16`.

You can add **secondary CIDR blocks** to a VPC later if you run out of addresses. VPCs can also use **IPv6**.

---

## Default VPC vs custom VPC

Every Region in your account comes with a **default VPC**, so you can launch an EC2 instance immediately.

| | **Default VPC** | **Custom VPC** |
|---|---|---|
| Created by | AWS, automatically | You |
| CIDR | `172.31.0.0/16` | Whatever you choose |
| Subnets | One **public** subnet in every AZ | Only the ones you create |
| Internet Gateway | Already attached | You add it if needed |
| Instances get a public IP | Yes, by default | Only if you enable it |
| Good for | Quick tests and learning | **Real projects** |

In real projects you always build a **custom VPC** with public **and** private subnets. That's what our lab does.

---

[Next: Subnets](02-subnets.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
