# AWS Elastic Load Balancing (ELB) - ALB, NLB and GWLB Explained with Diagrams and Hands-On Labs

> **Context -> Concept -> Lab.** Read the concept first. Then build it yourself in the AWS Console.

Our example app for this whole module is **MyBank**, a simple net-banking web page.
We start with one server, see what breaks, and then fix it step by step with a load balancer.

---

## What you will learn

1. [Life without a load balancer](#1-life-without-a-load-balancer)
2. [What a load balancer does](#2-what-a-load-balancer-does)
3. [Building blocks common to every load balancer](#3-building-blocks-common-to-every-load-balancer)
4. [Health checks - how the load balancer knows a server is healthy](#4-health-checks)
5. [Where the load balancer sits - the traffic flow](#5-where-the-load-balancer-sits--traffic-flow)
6. [Layer 4 vs Layer 7](#6-layer-4-vs-layer-7)
7. [The 3 types: ALB, NLB, GWLB](#7-the-3-types-of-load-balancer)
8. [When to use what](#8-when-to-use-what)
9. [Labs](#9-labs)
10. [Interview questions](interview-questions.md)

---

## 1. Life without a load balancer

### Context

MyBank starts small. One EC2 instance. Users type the server's public IP (or a domain that points to it).

![Life without a load balancer](diagrams/01-life-without-load-balancer.drawio.svg)

### The problems

| Problem | What happens in real life |
|---|---|
| **Single point of failure** | The server crashes or you patch it. The whole bank is down. |
| **No scaling** | Salary day. 10x users log in. One server gets overloaded and becomes slow. |
| **IP address changes** | You stop and start the instance. The public IP changes. Users can't reach you. |
| **You add a 2nd server - now what?** | You have 2 IPs. Which one should users use? Who decides? |
| **No one checks health** | If the app hangs but the server is "running", users still get sent to it. |

We need **one single entry point** that spreads traffic to many servers and stops sending traffic to broken ones.
That entry point is the **load balancer**.

---

## 2. What a load balancer does

![With a load balancer](diagrams/02-with-load-balancer.drawio.svg)

A load balancer is a **traffic manager**. It sits in front of your servers.

- Users talk only to the load balancer (one DNS name, for example `mybank-alb-123.ap-south-1.elb.amazonaws.com`).
- The load balancer sends each request to one of the servers behind it.
- It keeps checking every server. If a server is sick, it stops sending traffic to it.
- You can add or remove servers at any time. Users never notice.

**Key point:** In AWS, Elastic Load Balancing is a **managed service**. AWS runs it in many AZs for you. You don't patch it. You don't scale it. You just configure it.

---

## 3. Building blocks common to every load balancer

Every AWS load balancer (ALB, NLB, GWLB) is built from the same pieces.

![Building blocks](diagrams/03-building-blocks.drawio.svg)

| Block | Simple meaning | MyBank example |
|---|---|---|
| **Load balancer** | The front door. Has a DNS name. Lives in 2+ subnets (2+ AZs). | `mybank-alb` |
| **Listener** | "What do I listen on?" A **protocol + port**. | `HTTP : 80` |
| **Rule** (ALB only) | "If the request looks like X, send it to Y." | `/loans/*` -> loans servers |
| **Default action** | What to do when no rule matches. | Forward to `mybank-tg` |
| **Target group** | A **group of backends** that do the same job. Has its own health check. | `mybank-tg` |
| **Target** | One backend inside a target group. Can be an EC2 instance, an IP address, or a Lambda (ALB only). | Server A, Server B |

The flow is always:

```
Client  ->  Listener (protocol:port)  ->  Rule  ->  Target group  ->  Healthy target
```

### Other common settings (good to know)

| Setting | What it means | Default |
|---|---|---|
| **Routing algorithm** (ALB) | How to pick the next target. `Round robin`, `Least outstanding requests`, or `Weighted random`. | Round robin |
| **Routing algorithm** (NLB) | Flow hash. One TCP/UDP connection always goes to the same target. | Flow hash |
| **Cross-zone load balancing** | Can the load balancer node in AZ-a send traffic to a server in AZ-b? | **ALB: always on.** **NLB / GWLB: off.** |
| **Deregistration delay** (connection draining) | When you remove a target, the LB waits for running requests to finish before it fully removes it. | 300 seconds |
| **Stickiness** | Send the same user to the same target again and again (uses a cookie on ALB). | Off |

---

## 4. Health checks

**How does the load balancer know a server is healthy?** It asks the server again and again.

![Health checks](diagrams/04-health-checks.drawio.svg)

Every few seconds the load balancer sends a small request to each target, for example `GET /health.html`.

- Target answers **200 OK** in time -> a **success**.
- Target answers 404 / 500, or doesn't answer in time -> a No **failure**.
- After enough failures **in a row**, the target becomes **unhealthy**. The LB stops sending users to it.
- It keeps checking. After enough successes **in a row**, the target is **healthy** again and gets traffic back.

### Health check settings (default values from AWS docs)

| Setting | Meaning | ALB default | NLB default |
|---|---|---|---|
| Protocol | How to check | HTTP | TCP |
| Path | Page to call (HTTP/HTTPS only) | `/` | `/` |
| Port | Port to call | Traffic port | Traffic port |
| Healthy threshold | Successes in a row to become healthy | 5 | 5 |
| Unhealthy threshold | Failures in a row to become unhealthy | 2 | 2 |
| Timeout | How long to wait for an answer | 5 s | 6 s (HTTP), 10 s (TCP/HTTPS) |
| Interval | Time between two checks | 30 s | 30 s |
| Success codes | Which HTTP codes mean "OK" | `200` | `200-399` |

**Quick math:** With the defaults, a broken server becomes unhealthy after about 2 x 30 s = **~1 minute**. A fixed server becomes healthy after about 5 x 30 s = **~2.5 minutes**. In our labs we make it faster (interval 10 s, healthy threshold 2), so you can see it live.

### Target health states you will see in the console

| State | Meaning |
|---|---|
| `initial` | Target was just registered. First checks are running. |
| `healthy` | Passing health checks. Gets traffic. |
| `unhealthy` | Failing health checks. Gets **no** traffic. |
| `unused` | Not in use. For example: the instance is stopped, or its AZ is not enabled on the LB. |
| `draining` | Target is being removed. Running requests are allowed to finish. |
| `unavailable` | Health checks are turned off for this target group. |

> **Tip:** Use a separate, light page like `/health.html` for health checks. Don't use a heavy page that calls the database on every check.

---

## 5. Where the load balancer sits - traffic flow

Students often ask: *"Does traffic go to the IGW first or to the load balancer first?"* Here is the full path.

![Traffic flow](diagrams/05-traffic-flow.drawio.svg)

1. **User's laptop** calls `mybank-alb-xxxx.elb.amazonaws.com`. DNS (Route 53) returns the **public IPs of the load balancer nodes**.
2. The packet travels over the **Internet** to AWS.
3. It enters your VPC through the **Internet Gateway (IGW)**. The IGW is just the door of the VPC. It does **not** balance anything.
4. It reaches a **load balancer node** in a **public subnet**. An internet-facing LB needs one public subnet in each AZ you pick (minimum 2 AZs for ALB).
5. The **listener** accepts it. The **rules** pick a **target group**.
6. The LB opens a **new connection** to one **healthy target**, using the target's **private IP**. Targets live in **private subnets** in production.
7. The server answers. The answer goes back **through the load balancer** to the user.

**Important points**

- The servers don't need a public IP. Only the load balancer is public.
- The server's security group should allow traffic **only from the load balancer's security group**, not from the whole internet.
- An **internal** load balancer has no public IPs. It is used between your own tiers (for example, web tier -> app tier).

> Lab note: In our labs we use the **default VPC** to keep it simple, so the servers sit in public subnets. But we still lock them down: their security group allows HTTP **only from the load balancer**.

---

## 6. Layer 4 vs Layer 7

![Layer 4 vs Layer 7](diagrams/06-layer4-vs-layer7.drawio.svg)

Think of a courier parcel.

- **Layer 4 (Transport layer - TCP / UDP):** The LB reads only the **address label**: source IP, destination IP, port. It does **not** open the parcel. Very fast. -> **Network Load Balancer**
- **Layer 7 (Application layer - HTTP / HTTPS):** The LB **opens the parcel and reads the letter**: URL path, host name, headers, cookies, query string. Then it decides. Smarter, a little more work. -> **Application Load Balancer**

| Question | Layer 4 (NLB) | Layer 7 (ALB) |
|---|---|---|
| Can it see the URL path `/loans`? | No No | Yes |
| Can it route by host name (`api.mybank.com`)? | No No | Yes |
| Protocols | TCP, UDP, TLS, TCP_UDP, QUIC | HTTP, HTTPS, gRPC, WebSocket |
| Does the server see the real client IP? | Yes (client IP is kept by default for instance targets) | No It sees the LB's IP. Real IP is in the `X-Forwarded-For` header. |
| Static IP per AZ / Elastic IP? | Yes | No No (use the DNS name) |

---

## 7. The 3 types of load balancer

| | **ALB** - Application | **NLB** - Network | **GWLB** - Gateway |
|---|---|---|---|
| OSI layer | Layer 7 | Layer 4 | Layer 3 (IP packets) |
| Reads | HTTP request (path, host, headers) | IP + port | Every IP packet, all ports |
| Main job | Smart routing for web apps and APIs | Very fast, very high volume TCP/UDP | Send traffic through firewalls / inspection appliances |
| Static IP | No | Yes (one per AZ, can use Elastic IP) | No (you use GWLB endpoints) |
| Targets | Instance, IP, Lambda | Instance, IP, ALB | Instance, IP (the appliances) |
| Security group on LB | Yes | Yes (only if added **at creation**) | No |
| Read more | [ALB ->](alb/README.md) | [NLB ->](nlb/README.md) | [GWLB ->](gwlb/README.md) |

> Note: There is also the **Classic Load Balancer (CLB)**. It is the old, previous-generation one. Don't use it for new work. You only need to know it exists.

---

## 8. When to use what

People get confused here. Ask these questions **in this order**:

```
1. Do I need to send ALL traffic through a firewall / IDS / IPS appliance?
       YES -> GWLB

2. Is it HTTP / HTTPS, and do I want smart routing
   (by path, host name, header, cookie) or HTTPS offload, WAF, Lambda targets?
       YES -> ALB

3. Is it TCP / UDP (not HTTP), OR do I need
   a static IP / Elastic IP, OR millions of connections with very low latency,
   OR the server must see the real client IP, OR I'm exposing a service with PrivateLink?
       YES -> NLB
```

### Real-world examples

| Scenario | Pick | Why |
|---|---|---|
| Swiggy web app: `/orders` goes to the orders service, `/payments` to the payments service | **ALB** | Path-based routing to different microservices |
| PhonePe API with many sub-domains (`api.`, `merchant.`) | **ALB** | Host-based routing + HTTPS certificates |
| Online gaming / video streaming server on UDP | **NLB** | UDP support, very low latency |
| A stock-trading platform where partners must whitelist **one fixed IP** | **NLB** | Elastic IP per AZ |
| A bank that must inspect every packet with a Palo Alto / Fortinet firewall | **GWLB** | Transparent inspection, scales the firewall fleet |
| Need both a static IP **and** path routing | **NLB in front of ALB** | NLB gives the fixed IP; ALB (as an NLB target) does the HTTP routing |

---

## 9. Labs

All labs use the **AWS Console**. Every lab is self-contained: it creates everything from zero and cleans up at the end.

| # | Lab | What you prove |
|---|---|---|
| 1 | [ALB with MyBank - round robin, health checks, path routing](alb/lab/README.md) | Requests switch between Server A and Server B. A sick server is removed automatically. |
| 2 | [NLB with MyBank - Layer 4, cross-zone, client IP](nlb/lab/README.md) | Same app at Layer 4. See how NLB behaves differently. |
| - | [GWLB - concept and traffic flow only](gwlb/README.md) | No lab, because it needs a firewall appliance. |

Then test yourself with the [**interview questions**](interview-questions.md).

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
