# 2. Subnets: Public and Private, Across Availability Zones

[Back to VPC](README.md) | [Previous: VPC and CIDR](01-what-is-vpc-and-cidr.md) | [Next: Internet Gateway and route tables](03-internet-gateway-and-route-tables.md)

---

## What is a subnet?

> **A subnet is a smaller range of IP addresses inside your VPC. Every subnet lives in exactly ONE Availability Zone.**

You split the VPC into subnets to **separate** things (web tier, app tier, database tier) and to **spread** them across AZs.

![Step 2: subnets](diagrams/03-step2-subnets.drawio.svg)

Our MyBank plan:

| Subnet | AZ | CIDR | Will hold |
|---|---|---|---|
| `mybank-public-a` | ap-south-1a | `10.0.1.0/24` | Load balancer, NAT Gateway, web server |
| `mybank-public-b` | ap-south-1b | `10.0.2.0/24` | Load balancer (second AZ) |
| `mybank-private-a` | ap-south-1a | `10.0.11.0/24` | App servers, databases |
| `mybank-private-b` | ap-south-1b | `10.0.12.0/24` | App servers, databases (second AZ) |

**Tip:** a simple numbering pattern (1, 2 for public; 11, 12 for private) makes troubleshooting much easier.

---

## Public vs private subnet

This confuses many beginners. A subnet is **not** public because of its name. It is public because of its **route table**:

| | **Public subnet** | **Private subnet** |
|---|---|---|
| Route table has `0.0.0.0/0 -> Internet Gateway` | **Yes** | No |
| Can be reached from the internet | Yes (if the resource has a public IP and the security group allows it) | **No** |
| Can reach the internet | Yes, directly | Only through a **NAT Gateway** (outbound only) |
| What goes here | Load balancers, NAT Gateways, bastion hosts | App servers, databases, caches |

We add these routes in topics 3 and 4.

**Real-world example:** In a banking app, only the **load balancer** sits in the public subnets. The servers that hold customer data sit in **private** subnets and can't be reached from the internet at all.

---

## 5 reserved IP addresses per subnet

AWS reserves **5 IP addresses** in every subnet. For `10.0.1.0/24`:

| Address | Reserved for |
|---|---|
| `10.0.1.0` | Network address |
| `10.0.1.1` | The VPC router |
| `10.0.1.2` | The Amazon DNS server |
| `10.0.1.3` | Reserved by AWS for future use |
| `10.0.1.255` | Broadcast address (VPCs don't support broadcast, so AWS reserves it) |

So a `/24` subnet gives you **256 - 5 = 251** usable IPs. **Interview favourite.**

---

## Auto-assign public IPv4

Each subnet has a setting **"Enable auto-assign public IPv4 address"**. If it's on, every instance launched there gets a public IP automatically.

- Turn it **on** for public subnets where instances need to be reached directly.
- Keep it **off** for private subnets.
- Remember that public IPv4 addresses are **charged per hour**, even when they are attached to a running instance. Don't give public IPs to things that don't need them.

---

[Previous: VPC and CIDR](01-what-is-vpc-and-cidr.md) | [Next: Internet Gateway and route tables](03-internet-gateway-and-route-tables.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
