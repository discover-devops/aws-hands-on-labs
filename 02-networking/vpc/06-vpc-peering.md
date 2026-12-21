# 6. VPC Peering: Connect Two VPCs Privately

[Back to VPC](README.md) | [Previous: Security groups vs NACLs](05-security-groups-vs-nacls.md) | [Next: Transit Gateway](07-transit-gateway.md)

---

## Context

MyBank has its app in **VPC A**. A separate team runs shared services (logging, an internal API) in **VPC B**. VPCs are isolated by default, so A can't talk to B.

We don't want this traffic to go over the internet. We want a **private** connection.

---

## What is VPC peering?

> **A VPC peering connection is a private network link between exactly two VPCs. Instances in both VPCs talk using private IPs, as if they were on the same network.**

- Traffic stays on the **AWS private network**. It never goes over the internet.
- Works between VPCs in the **same account or different accounts**, and in the **same Region or different Regions** (inter-Region peering).
- There's **no hourly charge** for the peering connection itself. You pay for data transfer (traffic between AZs or Regions).
- No gateway or extra hardware in the middle, so there is no single point of failure and no bandwidth bottleneck.

![VPC peering](diagrams/07-vpc-peering.drawio.svg)

---

## How to set it up (4 steps)

1. **Request:** VPC A creates a peering request to VPC B.
2. **Accept:** the owner of VPC B accepts it.
3. **Routes on BOTH sides:**
   - In VPC A's route table: `10.1.0.0/16 -> pcx-xxxx`
   - In VPC B's route table: `10.0.0.0/16 -> pcx-xxxx`
4. **Security groups:** allow traffic from the other VPC's CIDR (or reference the peer's security group, when both are in the same Region).

**The most common mistake:** forgetting the route on **one** side. Traffic goes out, but the reply can't come back.

---

## Rules and limits

| Rule | Meaning |
|---|---|
| **No overlapping CIDRs** | Two VPCs that both use `10.0.0.0/16` can't be peered. That's why CIDR planning matters. |
| **Not transitive** | If A is peered with B, and B is peered with C, then A **cannot** reach C through B. You need a direct A-C peering. |
| **No edge-to-edge routing** | A can't use B's Internet Gateway, NAT Gateway or VPN connection. |
| **1-to-1** | Each peering connects exactly two VPCs. |

### The scaling problem

Because peering is not transitive, connecting **every** VPC to **every other** VPC (a full mesh) needs `n x (n - 1) / 2` connections:

| VPCs | Peering connections needed |
|---|---|
| 3 | 3 |
| 5 | 10 |
| 10 | 45 |
| 50 | 1,225 |

At more than a handful of VPCs, this becomes unmanageable. That's the problem **Transit Gateway** solves.

---

[Previous: Security groups vs NACLs](05-security-groups-vs-nacls.md) | [Next: Transit Gateway](07-transit-gateway.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
