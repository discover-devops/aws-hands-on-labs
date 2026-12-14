# AWS Load Balancer Interview Questions (ALB vs NLB vs GWLB)

Short, clear answers. Try to answer by yourself first, then read.

[← Back to Elastic Load Balancing](README.md)

---

## Basics

**1. Why do we need a load balancer?**
To give users **one entry point**, spread traffic over **many servers**, and **stop sending traffic to unhealthy servers**. It removes the single point of failure and lets you scale.

**2. What are the types of load balancers in AWS?**
Application (ALB, Layer 7), Network (NLB, Layer 4), Gateway (GWLB, Layer 3). Classic (CLB) is old, previous generation.

**3. What is a listener?**
A process that checks for connections on a **protocol + port**, for example `HTTPS:443`. Each listener has rules (ALB) or a default action.

**4. What is a target group?**
A group of backends (instances, IPs, Lambda, or an ALB) that do the same job. Health checks are set on the **target group**, not on the load balancer.

**5. How does a load balancer know a target is healthy?**
It sends health checks (for example `GET /health.html`) at a fixed interval. After *N* failures in a row (unhealthy threshold), the target is marked unhealthy and gets no traffic. After *N* successes in a row (healthy threshold), it is healthy again.

**6. A target shows `unhealthy`. What do you check?**
In this order:
1. Security group of the target allows the health check port **from the LB's security group**.
2. The app is running and the **health check path** really exists (`curl localhost/health.html`).
3. The **success code** matches (ALB default is only `200`; a `301` redirect fails).
4. The **port** in the target group is right.
5. Network ACLs are not blocking.

**7. What does `unused` mean?**
The target is not getting traffic because, for example, the instance is stopped, or its AZ is not enabled on the load balancer, or the target group is not used by any listener.

---

## ALB vs NLB

**8. What is the main difference between ALB and NLB?**
ALB works at **Layer 7**. It reads HTTP (path, host, headers) and routes smartly. NLB works at **Layer 4**. It reads only IP and port, so it is faster and supports TCP/UDP, static IPs, and very high volume.

**9. You need path-based routing (`/orders`, `/payments`). Which one?**
ALB.

**10. A partner wants to whitelist a fixed IP for your API. Which one?**
NLB, with an **Elastic IP per AZ**. (ALB has no static IP.)

**11. You need both a static IP and path-based routing. What do you do?**
Put an **NLB in front of an ALB** (ALB as the NLB's target). Or use **AWS Global Accelerator** in front of the ALB.

**12. Your app is a game server using UDP. Which one?**
NLB. ALB does not support UDP.

**13. How does the backend server get the real client IP?**
- **ALB:** from the `X-Forwarded-For` HTTP header. The packet's source IP is the ALB's private IP.
- **NLB:** client IP is **preserved** by default for instance targets, so the server sees it directly.

**14. What is cross-zone load balancing? What are the defaults?**
It lets an LB node in one AZ send traffic to targets in other AZs, so all targets get an equal share.
**ALB: always on (free).** **NLB and GWLB: off by default.**

**15. Which routing algorithms does ALB support?**
Round robin (default), least outstanding requests, weighted random. NLB uses a **flow hash**: one connection always goes to the same target.

**16. Can you attach a security group to an NLB?**
Yes, but **only at creation time**. If you create an NLB without a security group, you can't add one later.

**17. Can a Lambda function be a target?**
Yes, for **ALB only**.

---

## Advanced / Scenario

**18. What is connection draining (deregistration delay)?**
When you remove a target, the LB stops sending new requests to it, but lets running requests finish. Default **300 seconds**.

**19. What is stickiness? When can it hurt?**
Stickiness sends the same user to the same target (ALB uses a cookie). It helps when the session is stored on the server. It can hurt because load is no longer even. Better fix: store sessions outside the server (ElastiCache / DynamoDB).

**20. Where does SSL/TLS termination happen?**
On the **listener** (HTTPS on ALB, TLS on NLB) with a certificate from **ACM**. The LB decrypts, so backends don't need to. You can re-encrypt to the backend if needed.

**21. Internet-facing vs internal load balancer?**
Internet-facing has public IPs and sits in **public subnets**. Internal has only private IPs and is used between tiers inside the VPC.

**22. Does traffic go through the Internet Gateway before the load balancer?**
Yes. Internet → **IGW** → **LB node in a public subnet** → target (private IP). The IGW is only the VPC door; it does not balance.

**23. What is a Gateway Load Balancer used for?**
To send traffic **transparently** through a fleet of virtual appliances (firewall, IDS/IPS). It works at Layer 3, uses **GENEVE on port 6081**, and you reach it through **GWLB endpoints** placed as a next hop in route tables.

**24. What can you protect with AWS WAF?**
ALB (also CloudFront, API Gateway). **Not NLB.**

**25. Why does my NLB send all my browser refreshes to one server?**
NLB balances **connections**, not requests. Your browser reuses the same TCP connection, so the flow hash keeps choosing the same target. Also, cross-zone is off by default, so each AZ's node only uses targets in its own AZ.

---

### 🚀 Keep Learning with Rahul Chaubey

| | |
|---|---|
| ▶️ **YouTube** | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| 🌐 **Website** | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| 💬 **Telegram** | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| 💼 **LinkedIn** | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

⭐ If this repo helped you, give it a star — it helps other learners find it.
