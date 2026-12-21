# 5. Security Groups vs Network ACLs: The Two Firewalls in a VPC

[Back to VPC](README.md) | [Previous: NAT Gateway](04-nat-gateway.md) | [Next: VPC peering](06-vpc-peering.md)

---

## Context

Routing decides **where** traffic can go. Firewalls decide **whether it's allowed**. A VPC has two layers of firewall:

- **Network ACL (NACL):** at the **subnet** edge
- **Security group (SG):** around each **instance** (each network interface)

Traffic must pass **both**.

![Security group vs NACL](diagrams/06-security-group-vs-nacl.drawio.svg)

---

## Security groups

> **A security group is a stateful virtual firewall attached to an instance's network interface.**

- **Allow rules only.** You can't write a "deny" rule. Anything not allowed is blocked.
- **Stateful:** if a request is allowed **in**, the reply is automatically allowed **out** (and the other way round). You don't write rules for return traffic.
- **All rules are checked** together. There is no order.
- Default for a new security group: **no inbound** rules (everything in is blocked) and **all outbound** allowed.
- The source of a rule can be an IP range **or another security group**. This is very powerful.

**Real-world pattern (MyBank three-tier app):**

| Security group | Inbound rule | Meaning |
|---|---|---|
| `alb-sg` | HTTPS 443 from `0.0.0.0/0` | The internet can reach the load balancer |
| `app-sg` | 8080 from `alb-sg` | Only the load balancer can reach the app servers |
| `db-sg` | 3306 from `app-sg` | Only the app servers can reach the database |

No IP addresses are needed. When the app tier scales from 2 to 20 servers, the rules still work.

---

## Network ACLs

> **A network ACL is a stateless firewall at the subnet boundary.**

- **Allow AND deny** rules.
- **Stateless:** return traffic is **not** automatic. You must allow it explicitly in the other direction.
- Rules have **numbers** and are checked **in order, lowest first**. The first match wins. The last rule (`*`) denies everything that didn't match.
- Every subnet has exactly **one** NACL. The **default NACL allows all** traffic in and out.
- A custom NACL that you create **denies all** until you add rules.

### Why stateless matters: ephemeral ports

When a user's browser connects to your web server on port 80, the reply goes back to a random **high port** on the user's machine (an **ephemeral port**, usually somewhere in 1024 to 65535). A NACL must allow **outbound** traffic to those ports, or the reply is dropped. A security group handles this automatically.

### When do you use NACLs?

Most teams leave NACLs at the default (allow all) and do the real work in security groups. Use NACLs for:

- **Blocking** a specific bad IP or range quickly (security groups can't deny)
- An extra subnet-level safety layer that compliance teams sometimes require

---

## Side-by-side comparison

| | **Security group** | **Network ACL** |
|---|---|---|
| Level | Instance (network interface) | Subnet |
| State | **Stateful** | **Stateless** |
| Rules | Allow only | Allow and deny |
| Order | All rules checked | In number order, first match wins |
| Default | No inbound, all outbound | Default NACL: allow all |
| Source can be another SG? | Yes | No, only IP ranges |
| Typical use | Main firewall for every resource | Block specific IPs, extra layer |

**Interview one-liner:** *"Security groups are stateful, instance-level and allow-only. NACLs are stateless, subnet-level, allow-and-deny, and evaluated in number order."*

---

[Previous: NAT Gateway](04-nat-gateway.md) | [Next: VPC peering](06-vpc-peering.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
