# 4. NAT Gateway: Internet Access for Private Subnets

[Back to VPC](README.md) | [Previous: Internet Gateway](03-internet-gateway-and-route-tables.md) | [Next: Security groups vs NACLs](05-security-groups-vs-nacls.md)

---

## Context

The MyBank app servers live in **private** subnets, so nobody on the internet can reach them. Good. But they still need to go **out** to the internet sometimes:

- Download OS updates (`dnf update`)
- Install packages from PyPI or npm
- Call an external payment API or an SMS gateway

How do private servers go out, **without** anyone being able to come in?

---

## What is a NAT Gateway?

> **A NAT Gateway lets instances in private subnets start connections to the internet, but blocks connections started FROM the internet.**

NAT = Network Address Translation. The NAT Gateway replaces the private IP of the request with **its own public IP** (an Elastic IP). The reply comes back to the NAT Gateway, which sends it to the right private instance.

![Step 4: NAT Gateway](diagrams/05-step4-nat-gateway.drawio.svg)

**How the traffic flows**

1. The app server (`10.0.11.25`) calls `https://pypi.org`.
2. The private subnet's route table says: `0.0.0.0/0 -> NAT Gateway`.
3. The NAT Gateway (in the **public** subnet) swaps the source IP for its Elastic IP.
4. The public subnet's route table sends it to the **Internet Gateway**, and out to the internet.
5. The reply returns to the NAT Gateway, which forwards it to `10.0.11.25`.

PyPI only ever sees the NAT Gateway's Elastic IP. It can't start a connection to the app server.

---

## Zonal NAT Gateway (the classic setup)

- You create it **in a public subnet** of **one AZ**, with an Elastic IP.
- It is highly available **inside that AZ only**.
- **Best practice for production:** one NAT Gateway **per AZ**, with each private subnet routing to the NAT in its own AZ. If AZ-a fails, AZ-b's servers still have internet access.
- For learning, one NAT Gateway is enough (like our lab).

## Regional NAT Gateway (new in November 2025)

AWS added a **regional availability mode**:

- You don't place it in a public subnet. You just choose the VPC.
- It **automatically expands** to every AZ where you have workloads, and shrinks when they go away.
- You don't have to create one NAT per AZ or edit route tables when you add AZs.

Zonal mode is still the default, and it's the one you will see in most existing projects and exams. Our lab uses **zonal** mode, because it clearly shows why a NAT Gateway sits in a public subnet.

---

## NAT Gateway vs NAT instance

| | **NAT Gateway** | **NAT instance** (old way) |
|---|---|---|
| Managed by | AWS | You (an EC2 instance that you patch) |
| Availability | High (inside its AZ, or regional mode) | You build HA yourself |
| Bandwidth | Scales automatically | Limited by the instance size |
| Security groups | Not attached to the NAT Gateway | Yes |
| Use today | **Yes, the standard choice** | Rarely, only to save cost in tiny setups |

---

## Cost warning

A NAT Gateway is one of the most common surprise bills for learners:

- It's charged **per hour** while it exists, **plus per GB** of data it processes.
- Its **Elastic IP** is charged per hour too.
- **Delete the NAT Gateway and release the Elastic IP** right after your lab.

**Real-world tip:** if private servers mainly talk to **S3** or **DynamoDB**, add a free **gateway VPC endpoint** (topic 8). That traffic then skips the NAT Gateway, which saves a lot of data-processing cost.

---

[Previous: Internet Gateway](03-internet-gateway-and-route-tables.md) | [Next: Security groups vs NACLs](05-security-groups-vs-nacls.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
