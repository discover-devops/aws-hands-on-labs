# 3. Internet Gateway and Route Tables: What Makes a Subnet Public

[Back to VPC](README.md) | [Previous: Subnets](02-subnets.md) | [Next: NAT Gateway](04-nat-gateway.md)

---

## Route tables

> **A route table is a list of rules that says: "traffic going to THIS address range should be sent to THAT target."**

Every subnet is associated with **exactly one** route table. One route table can be shared by many subnets.

A route has two parts:

| Destination | Target | Meaning |
|---|---|---|
| `10.0.0.0/16` | `local` | Traffic for anything inside the VPC stays inside the VPC |
| `0.0.0.0/0` | `igw-xxxx` | Traffic for **everything else** (the internet) goes to the Internet Gateway |

**Key facts**

- Every route table has the **local route** automatically, and you can't delete it. That's why all subnets in a VPC can talk to each other (if the security groups and NACLs allow it).
- `0.0.0.0/0` means "any IPv4 address". It's called the **default route**.
- When more than one route matches, the **most specific** route wins (the longest prefix). For example, a `/24` route beats a `/16` route, which beats `/0`.
- Every VPC has a **main route table**. Subnets that you don't associate with any other route table use it. **Best practice:** keep the main route table private, and create a separate **public** route table.

---

## Internet Gateway (IGW)

> **An Internet Gateway is the door between your VPC and the internet.**

- You **create** it and **attach** it to one VPC. A VPC can have only **one** IGW.
- AWS manages it. It's **horizontally scaled, redundant and highly available**, and has **no bandwidth limit** that you manage.
- It has **no hourly cost** itself (but data transfer and public IPv4 addresses are charged).
- It does the 1-to-1 translation between an instance's **private IP** and its **public IP**.

![Step 3: Internet Gateway](diagrams/04-step3-internet-gateway.drawio.svg)

---

## The 3 things a public subnet needs

For an EC2 instance to be reachable from the internet, **all** of these must be true:

1. The VPC has an **Internet Gateway attached**.
2. The subnet's **route table** has `0.0.0.0/0 -> IGW`.
3. The instance has a **public IPv4 address** (or an Elastic IP).

And the firewalls must allow the traffic:

4. The **security group** allows the port (for example HTTP 80).
5. The **network ACL** allows it (the default NACL allows everything).

**Troubleshooting tip:** "My instance has a public IP but I can't open the website" is almost always one of these five. Check them in order.

---

## Elastic IP

A normal public IP **changes** when you stop and start the instance. An **Elastic IP** is a static public IPv4 address that you **keep** until you release it.

- Useful when a partner must whitelist your IP, and for NAT Gateways.
- It's charged per hour, whether it's attached or idle. **Release it** when you don't need it.

---

[Previous: Subnets](02-subnets.md) | [Next: NAT Gateway](04-nat-gateway.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
