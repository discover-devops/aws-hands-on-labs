# 7. AWS Global Infrastructure: Regions, Availability Zones and Edge Locations

[Back to Cloud Fundamentals](README.md) | [Previous: Shared responsibility](06-shared-responsibility-model.md) | [Interview questions](interview-questions.md)

---

## Context

When you launch an EC2 instance, the first thing you choose (top-right of the console) is a **Region**. Then, inside the network settings, you choose an **Availability Zone**. You must understand these before you build anything.

![AWS global infrastructure](diagrams/10-aws-global-infrastructure.drawio.svg)

---

## Region

> **A Region is a separate geographic area where AWS has data centers.** Each Region is fully independent of the other Regions.

- **Examples in India:** `ap-south-1` = Asia Pacific (Mumbai), `ap-south-2` = Asia Pacific (Hyderabad)
- Each Region has its own name code, and most services are **Regional**: an EC2 instance in Mumbai does not appear in the Hyderabad console.
- AWS keeps adding Regions. See the current list on the [AWS Global Infrastructure page](https://aws.amazon.com/about-aws/global-infrastructure/).

### How to choose a Region

| Factor | Question to ask |
|---|---|
| **Compliance** | Does the law say the data must stay in the country? (Common for banks and government in India.) |
| **Latency** | Where are most of my users? Pick the Region closest to them. |
| **Service availability** | Is the service I need available in this Region? New services often launch in a few Regions first. |
| **Price** | Prices differ a little between Regions. |

---

## Availability Zone (AZ)

> **An AZ is one or more separate data centers inside a Region, each with its own power, cooling and network.**

- Every Region has **multiple AZs**, usually 3 or more. Mumbai has `ap-south-1a`, `ap-south-1b` and `ap-south-1c`.
- AZs are **far enough apart** that a fire, flood or power cut in one does not affect the others.
- They are **close enough** to be connected by fast, private, low-latency links.

**Why it matters:** if you run your app in **two or more AZs**, it survives the failure of a whole data center. This is called **high availability**, and we use it in every lab, for example the [load balancer labs](../02-networking/elastic-load-balancing/README.md).

---

## Edge locations

> **Edge locations are small AWS sites in many cities, close to users. They cache content so it loads faster.**

- Used by **Amazon CloudFront** (the CDN), **Route 53** (DNS) and **AWS Global Accelerator**
- There are many more edge locations than Regions, including several cities in India
- **Real-world example:** A video or an image is first served from Mumbai. After that, a viewer in Chennai gets it from the **nearby edge location**, which is much faster.

---

## Other terms you will hear

| Term | Simple meaning |
|---|---|
| **Local Zone** | A small extension of a Region placed in a big city, for ultra-low latency (for example gaming or live video) |
| **Wavelength Zone** | AWS compute inside a telecom 5G network, for mobile apps that need very low latency |
| **AWS Outposts** | AWS hardware installed in **your own** data center (hybrid cloud) |

---

## Global vs Regional vs AZ-level services

| Scope | Meaning | Examples |
|---|---|---|
| **Global** | One for the whole account, not tied to a Region | IAM, Route 53, CloudFront |
| **Regional** | Lives in one Region, spread across AZs by AWS | S3, DynamoDB, VPC, Lambda |
| **AZ-level** | Lives in one specific AZ | EC2 instance, EBS volume, subnet |

**Interview tip:** an **EBS volume** can only attach to an EC2 instance **in the same AZ**. That is why the AZ matters.

---

[Previous: Shared responsibility](06-shared-responsibility-model.md) | [Interview questions](interview-questions.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
