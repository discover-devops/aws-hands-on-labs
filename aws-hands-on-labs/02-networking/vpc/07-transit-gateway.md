# 7. AWS Transit Gateway: One Hub for Many VPCs and On-Premises

[Back to VPC](README.md) | [Previous: VPC peering](06-vpc-peering.md) | [Next: VPC endpoints](08-vpc-endpoints.md)

---

## Context

MyBank grows. Now it has VPCs for **prod**, **dev**, **test**, **shared services** and **security**, in several accounts, plus the **head office data center** connected by VPN. With peering, every new VPC needs a new link to every other VPC, and peering can't carry the VPN traffic across.

---

## What is a Transit Gateway (TGW)?

> **A Transit Gateway is a regional network hub. Each VPC (and each VPN or Direct Connect link) connects ONCE to the hub, and the hub routes traffic between all of them.**

![Transit Gateway](diagrams/08-transit-gateway.drawio.svg)

- **Hub and spoke:** 10 VPCs = 10 attachments, instead of 45 peering connections.
- **Transitive routing:** traffic can go VPC A -> TGW -> VPC C. (Peering can't do this.)
- Connects **VPCs**, **Site-to-Site VPN**, **Direct Connect** (through a Direct Connect gateway) and **other Transit Gateways** (inter-Region peering).
- Works **across accounts**: you share the TGW with other accounts using AWS Resource Access Manager (RAM).

---

## TGW route tables: control who talks to whom

A Transit Gateway has its own route tables. With them you can build **segmentation**, for example:

- **Prod** and **dev** can both reach **shared services**
- But **prod** and **dev** **cannot** reach each other

This is a common design in banks and large companies, where production must be isolated from development.

---

## VPC peering vs Transit Gateway

| | **VPC peering** | **Transit Gateway** |
|---|---|---|
| Topology | 1-to-1 links | Hub and spoke |
| Transitive routing | No | **Yes** |
| On-premises (VPN / DX) sharing | No | **Yes** |
| Cost | No hourly charge, data transfer only | Charged **per attachment per hour** plus **per GB processed** |
| Latency | Lowest (direct) | One extra hop through the hub |
| Best for | A **few** VPCs, high-traffic pairs | **Many** VPCs, hybrid networks, central control |

**Rule of thumb:** 2 or 3 VPCs, use peering. Many VPCs or on-premises connectivity, use Transit Gateway.

> **No lab for this topic.** A Transit Gateway is charged per attachment per hour, and the concept is clear from the diagram. You will see it in real projects and in architecture interviews.

---

[Previous: VPC peering](06-vpc-peering.md) | [Next: VPC endpoints](08-vpc-endpoints.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
