# Application Load Balancer (ALB) — Layer 7 Load Balancing on AWS

[← Back to Elastic Load Balancing](../README.md) · [Go to the ALB Lab →](lab/README.md)

---

## Context

MyBank is growing. The home page, the loans page and the payments API are now built by different teams and run on different servers.
We need a load balancer that can **read the HTTP request** and send it to the right group of servers.
That is the **Application Load Balancer**.

## Concept

ALB works at **Layer 7 (HTTP/HTTPS)**. It opens the request and reads it before deciding where to send it.

![ALB path-based routing](../diagrams/03-building-blocks.drawio.svg)

### What ALB can look at (listener rule conditions)

| Condition | Example |
|---|---|
| **Path** | `/loans/*` → loans target group |
| **Host header** | `api.mybank.com` → API target group |
| **HTTP header** | `User-Agent` contains `Mobile` → mobile target group |
| **HTTP method** | `POST` → write servers |
| **Query string** | `?version=beta` → beta target group |
| **Source IP** | Office IP range → admin target group |

### What ALB can do (rule actions)

| Action | Example |
|---|---|
| **Forward** | Send to a target group (or split by weight: 90% v1, 10% v2 — canary release) |
| **Redirect** | `HTTP:80` → `HTTPS:443` |
| **Fixed response** | Return `503 — Under maintenance` without touching any server |
| **Authenticate** | Log in users with Cognito or any OIDC provider before forwarding |

### Rules are checked by priority

Rules have a **priority number**. The lowest number is checked first. The first rule that matches wins.
If nothing matches, the **default action** runs.

### Other key facts

- Needs subnets in **at least 2 Availability Zones**.
- **Cross-zone load balancing is always on.**
- Default routing algorithm: **round robin**. Also: least outstanding requests, weighted random.
- Targets: **EC2 instances, IP addresses, Lambda functions**.
- Supports **HTTPS termination** (certificate from ACM), **HTTP/2, gRPC, WebSocket**.
- Can be protected with **AWS WAF**.
- The server sees the ALB's IP as the source. The real user IP is in the **`X-Forwarded-For`** header.
- **No static IP.** Always use the **DNS name**.

## Lab

👉 [**ALB Lab — MyBank with Server A and Server B**](lab/README.md)

---

### 🚀 Keep Learning with Rahul Chaubey

| | |
|---|---|
| ▶️ **YouTube** | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| 🌐 **Website** | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| 💬 **Telegram** | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| 💼 **LinkedIn** | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

⭐ If this repo helped you, give it a star — it helps other learners find it.
