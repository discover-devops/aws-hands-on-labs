# Gateway Load Balancer (GWLB) — Firewall Inspection on AWS Explained

[← Back to Elastic Load Balancing](../README.md)

> 📝 **No hands-on lab here.** A GWLB needs a third-party virtual appliance (Palo Alto, Fortinet, Check Point, etc.) behind it. We focus on **why it exists** and **how the traffic flows**.

---

## Context

MyBank is a regulated bank. The security team says:

> "Every packet coming from the internet must pass through our **firewall** before it reaches any MyBank server. And the firewall must **scale** and be **highly available**."

Old way: run one or two big firewall EC2 instances and point route tables at them.
Problems: a **single point of failure**, hard to **scale**, and painful to **fail over**.

We need something that can **load balance a fleet of firewalls**, without changing the packets. That is the **Gateway Load Balancer**.

## Concept

![GWLB traffic flow](../diagrams/07-gwlb-traffic-flow.drawio.svg)

### The pieces

| Piece | Simple meaning |
|---|---|
| **Appliance VPC** (security VPC) | A separate VPC where the firewall team runs the firewall instances. |
| **Virtual appliances** | The firewall / IDS / IPS EC2 instances. They are the **targets** of the GWLB. |
| **Gateway Load Balancer** | Sits in the appliance VPC. Spreads traffic over the healthy appliances. |
| **GENEVE, UDP port 6081** | GWLB wraps each original packet in a GENEVE "envelope" and sends it to the appliance. The original packet is **not changed**. |
| **GWLB endpoint** (GWLBe) | A VPC endpoint in the **application VPC**. It is the private "door" to the GWLB. You use it as a **next hop in route tables**. |
| **Route tables** | They force the traffic through the endpoint. This is how inspection is made **mandatory**. |

### How the traffic flows (inbound, from the internet)

1. **User** → Internet → **Internet Gateway** of the MyBank VPC.
2. An **IGW route table** (edge association) says: *to reach the app subnet, go to the **GWLB endpoint***.
3. **GWLB endpoint** → sends the packet privately to the **GWLB** in the appliance VPC.
4. **GWLB** picks a healthy **firewall** and sends the packet to it, wrapped in **GENEVE (6081)**.
5. The **firewall inspects** it. Allowed → sends it back to the GWLB. Blocked → dropped.
6. **GWLB** → back to the **GWLB endpoint**.
7. The endpoint subnet's route table → **app server** (or the ALB in front of it).
8. The **reply** takes the same path back. The GWLB keeps **flow stickiness**, so both directions of a connection go through the **same firewall** (symmetric flow).

### Key facts

| Feature | GWLB |
|---|---|
| OSI layer | **Layer 3** — listens for **all IP packets on all ports** |
| Protocol to appliances | **GENEVE on UDP 6081** |
| Listener | One listener, no port/protocol to choose |
| Flow stickiness | 5-tuple (default), 3-tuple or 2-tuple |
| Cross-zone load balancing | Off by default |
| Security group | Not supported on the GWLB itself |
| Who sells the appliances | AWS Marketplace partners (Palo Alto, Fortinet, Check Point, Cisco, …) |

### "Bump-in-the-wire"

GWLB is **transparent**. The user and the server don't know a firewall is in the middle.
The source and destination IPs stay the same. That's why it's called a **bump in the wire**.

### ALB / NLB vs GWLB — the main difference

- **ALB / NLB** are the **destination** of the traffic: users connect **to** them.
- **GWLB** is **in the path** of the traffic: packets pass **through** it on the way to the real destination.

## When to use it

- Central **firewall inspection** for many VPCs (often together with **Transit Gateway**).
- **IDS / IPS**, deep packet inspection, compliance needs (banks, insurance, government).
- When you want to **scale** a third-party firewall fleet with health checks and no single point of failure.

> If you only need AWS-managed firewall rules, look at **AWS Network Firewall** — it uses GWLB technology under the hood, but AWS manages the appliances for you.

---

### 🚀 Keep Learning with Rahul Chaubey

| | |
|---|---|
| ▶️ **YouTube** | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| 🌐 **Website** | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| 💬 **Telegram** | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| 💼 **LinkedIn** | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

⭐ If this repo helped you, give it a star — it helps other learners find it.
