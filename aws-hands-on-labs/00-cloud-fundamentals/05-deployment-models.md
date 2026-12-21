# 5. Cloud Deployment Models: Public, Private, Hybrid and Multi-Cloud

[Back to Cloud Fundamentals](README.md) | [Previous: IaaS, PaaS, SaaS](04-service-models-iaas-paas-saas.md) | [Next: Shared responsibility](06-shared-responsibility-model.md)

---

## Context

Service models (IaaS, PaaS, SaaS) answer: **what** do you rent?
Deployment models answer: **where** does the cloud run, and **who owns** the hardware?

![Deployment models](diagrams/08-deployment-models.drawio.svg)

---

## Public cloud

> **The cloud provider owns the hardware. Many customers share it, but each customer is isolated in its own account.**

- **Examples:** AWS, Microsoft Azure, Google Cloud, Oracle Cloud
- **Good:** no up-front cost, huge scale, global reach, pay as you go
- **Watch out:** you must follow the provider's rules and service limits, and you must design for security and cost yourself
- **Real-world example:** Most startups and many large companies run their customer apps fully on a public cloud.

---

## Private cloud

> **Cloud-style infrastructure used by only ONE organization. It is usually in its own data center.**

- **Built with:** VMware vSphere, OpenStack, Microsoft Azure Stack
- **Good:** full control, can meet strict rules about where data must stay
- **Watch out:** you are back to buying hardware (CapEx), and scaling is limited by what you own
- **Real-world example:** Some banks and government departments keep their most sensitive systems in a private cloud because of regulations.

---

## Hybrid cloud

> **A mix: some systems stay on-premises (or in a private cloud), some run in the public cloud, and the two are connected.**

- **Connected by:** Site-to-Site **VPN** (over the internet, encrypted) or **AWS Direct Connect** (a private dedicated line)
- **Good:** move to the cloud step by step, keep sensitive data on-premises, use the cloud for extra capacity
- **AWS examples:** AWS Outposts (AWS hardware in your own data center), AWS Storage Gateway
- **Real-world example:** A bank keeps its core banking database on-premises but runs its mobile app and analytics on AWS.

---

## Multi-cloud

> **Using more than one public cloud provider at the same time.**

- **Example:** the app on AWS, the data analytics on Google Cloud, and Office tools on Microsoft Azure
- **Good:** use the best service from each provider, and avoid depending on only one vendor
- **Watch out:** more complexity, more skills needed, and data transfer between clouds costs money

**Hybrid vs multi-cloud:** Hybrid = on-premises **plus** cloud. Multi-cloud = cloud **plus** cloud. A company can be both at the same time.

---

## Community cloud (just know the term)

A cloud shared by organizations with **common needs**, for example a group of hospitals or government agencies. It is rare in real projects, but it sometimes appears in exams.

---

## Quick comparison

| | Public | Private | Hybrid | Multi-cloud |
|---|---|---|---|---|
| Who owns the hardware | Provider | You | Both | Several providers |
| Up-front cost | None | High | Medium | None |
| Scale | Practically unlimited | Limited to what you own | Mixed | Practically unlimited |
| Control | Medium | Highest | High | Medium |
| Typical user | Startups, most companies | Banks, government | Large enterprises during migration | Large enterprises |

---

[Previous: IaaS, PaaS, SaaS](04-service-models-iaas-paas-saas.md) | [Next: Shared responsibility](06-shared-responsibility-model.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
