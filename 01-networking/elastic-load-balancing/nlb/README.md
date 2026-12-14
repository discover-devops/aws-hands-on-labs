# Network Load Balancer (NLB) — Layer 4 Load Balancing on AWS

[← Back to Elastic Load Balancing](../README.md) · [Go to the NLB Lab →](lab/README.md)

---

## Context

MyBank now has two new needs:

- A **payment partner** will call our API only if we give them **one fixed IP address** to whitelist in their firewall.
- Our **UPI-style payment switch** handles a huge number of short TCP connections. Every millisecond matters.

An ALB can't give a fixed IP, and it does extra work reading every HTTP request.
We need a load balancer that is **simple, very fast, and has static IPs**. That is the **Network Load Balancer**.

## Concept

NLB works at **Layer 4 (TCP / UDP / TLS)**. It reads only the **IP addresses and ports**. It never opens the HTTP request.

![Layer 4 vs Layer 7](../diagrams/06-layer4-vs-layer7.drawio.svg)

### How NLB picks a target — flow hash

NLB balances **connections (flows)**, not requests.
A flow is identified by protocol, source IP, source port, destination IP and destination port.
All packets of one flow go to **the same target**, until the connection closes or goes idle (TCP idle timeout, default 350 s).

> That is why your browser may keep showing the **same server** on refresh with NLB: the browser reuses its TCP connection.

### Key facts

| Feature | NLB |
|---|---|
| Protocols | TCP, UDP, TCP_UDP, TLS, QUIC |
| Static IP | **One IP per AZ.** For internet-facing NLB you can attach your own **Elastic IP** per AZ. |
| Client IP | **Preserved** by default for instance targets. The server sees the real user IP. |
| Cross-zone load balancing | **Off by default.** Each AZ's node sends only to targets in its own AZ. You can turn it on. |
| Security groups | Supported, but **only if you add one when you create the NLB**. You can't add one later. |
| Targets | EC2 instances, IP addresses, **an ALB** |
| Health check default | TCP (you can choose HTTP / HTTPS) |
| TLS | Can terminate TLS with an ACM certificate |
| Speed | Built for millions of requests per second with very low latency |
| PrivateLink | NLB is the front of a **VPC endpoint service** — share your service privately with other VPCs/accounts |

### ALB vs NLB in one line

> **ALB = smart (reads HTTP). NLB = fast (reads IP + port).**

## Lab

👉 [**NLB Lab — MyBank at Layer 4**](lab/README.md)

---

### 🚀 Keep Learning with Rahul Chaubey

| | |
|---|---|
| ▶️ **YouTube** | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| 🌐 **Website** | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| 💬 **Telegram** | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| 💼 **LinkedIn** | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

⭐ If this repo helped you, give it a star — it helps other learners find it.
