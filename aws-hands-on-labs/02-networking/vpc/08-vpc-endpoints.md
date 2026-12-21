# 8. VPC Endpoints: Reach AWS Services Without the Internet

[Back to VPC](README.md) | [Previous: Transit Gateway](07-transit-gateway.md) | [Labs](lab/README.md)

---

## Context

A MyBank app server in a **private** subnet uploads daily statements to **S3**. S3 is a public AWS service, so by default the traffic goes:

```
App server -> NAT Gateway -> Internet Gateway -> S3 public endpoint
```

That works, but:

- The traffic leaves your VPC through the internet path.
- The NAT Gateway charges **per GB** for every statement uploaded.
- A compliance team may say: "Customer data must never use an internet path."

The fix is a **VPC endpoint**.

---

## What is a VPC endpoint?

> **A VPC endpoint lets resources in your VPC reach AWS services (and some partner services) privately, over the AWS network, without an Internet Gateway, NAT Gateway or public IP.**

![VPC endpoints](diagrams/09-vpc-endpoints.drawio.svg)

There are two main types.

### Gateway endpoint

- Supports **only S3 and DynamoDB**.
- Works by adding a **route** to your route table (destination = an AWS **prefix list** for the service, target = the endpoint).
- **Free.**
- Can't be reached from on-premises or from a peered VPC.

### Interface endpoint (powered by AWS PrivateLink)

- Supports **most AWS services**: SQS, SNS, Secrets Manager, ECR, CloudWatch, STS, KMS, Systems Manager and many more. S3 is supported too.
- Creates an **elastic network interface (ENI) with a private IP** in your subnet. Your app talks to that private IP.
- Uses **private DNS**, so your code keeps using the normal service name (for example `sqs.ap-south-1.amazonaws.com`) and it resolves to the private IP.
- Protected by a **security group**.
- Charged **per hour per AZ**, plus **per GB**.

---

## Comparison

| | **Gateway endpoint** | **Interface endpoint** |
|---|---|---|
| Services | S3, DynamoDB | Most AWS services (and S3) |
| How | Route table entry | ENI with a private IP in your subnet |
| Cost | **Free** | Hourly + per GB |
| Security group | No | Yes |
| Reachable from on-premises | No | Yes (over VPN / Direct Connect) |

**Real-world example:** A company running EKS in private subnets adds interface endpoints for **ECR**, **STS** and **CloudWatch Logs**, plus a gateway endpoint for **S3**. Container images and logs then never touch the NAT Gateway. That's more secure, and the NAT bill drops a lot.

---

## Endpoint policies

You can attach an **endpoint policy** (an IAM-style JSON policy) to an endpoint, for example: "through this endpoint, allow access **only** to the bucket `mybank-statements`." This stops data from being copied to some other bucket.

---

[Previous: Transit Gateway](07-transit-gateway.md) | [Labs](lab/README.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
