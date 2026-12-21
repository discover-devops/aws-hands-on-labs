# Lab 2: AWS VPC Peering Step by Step in the Console

[Back to VPC labs](README.md)

## Goal

Create two isolated VPCs. Prove they **can't** talk. Peer them, add routes on **both** sides, and prove they **can**.

![VPC peering](../diagrams/07-vpc-peering.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | About 30 minutes |
| Region | `ap-south-1` (Mumbai) |
| Cost | Very small: two `t3.micro` instances and their public IPv4 addresses. No NAT Gateway. The peering connection itself has no hourly charge. |

## What we will create

| Resource | VPC A | VPC B |
|---|---|---|
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| Public subnet | 1, in ap-south-1a | 1, in ap-south-1a |
| Instance | `app-a` | `shared-b` |
| Peering | `pcx-a-to-b` | (accepter) |

This time we use the **"VPC and more"** wizard to build each VPC quickly. You built every piece by hand in Lab 1, so now you know what the wizard does for you.

---

## Part 1 - Create VPC A and VPC B with the wizard

1. **VPC -> Create VPC**.
2. **Resources to create:** **VPC and more**
3. **Name tag auto-generation:** `vpc-a`
4. **IPv4 CIDR block:** `10.0.0.0/16`
5. **Number of Availability Zones:** 1
6. **Number of public subnets:** 1, **Number of private subnets:** 0
7. **NAT gateways:** None, **VPC endpoints:** None
8. Look at the **Preview** on the right: one subnet, one route table to an Internet Gateway.
9. **Create VPC**.

Repeat with **Name tag** `vpc-b` and **CIDR** `10.1.0.0/16`.

> **Important:** the CIDRs must **not overlap**. Peering `10.0.0.0/16` with another `10.0.0.0/16` is impossible.

---

## Part 2 - Security groups

| Name | VPC | Inbound rules |
|---|---|---|
| `app-a-sg` | vpc-a | **SSH** 22 from the prefix list `com.amazonaws.ap-south-1.ec2-instance-connect` |
| `shared-b-sg` | vpc-b | **All ICMP - IPv4** from `10.0.0.0/16` (VPC A's CIDR) |

`shared-b-sg` uses VPC A's **CIDR** as the source. In the same Region you can also reference a security group from the peered VPC, but the CIDR is simpler for this lab.

---

## Part 3 - Launch one instance in each VPC

| Field | `app-a` | `shared-b` |
|---|---|---|
| AMI / type | Amazon Linux 2023 / `t3.micro` | Amazon Linux 2023 / `t3.micro` |
| Key pair | Proceed without a key pair | Proceed without a key pair |
| VPC / subnet | vpc-a / its public subnet | vpc-b / its public subnet |
| Auto-assign public IP | Enable | Enable |
| Security group | `app-a-sg` | `shared-b-sg` |

Note the **private IP** of `shared-b`, for example `10.1.0.15`.

---

## Part 4 - Prove they can't talk

1. Connect to `app-a`: **Connect -> EC2 Instance Connect -> Connect using a Public IP -> Connect**.
2. Run:

```bash
ping -c 3 -W 2 10.1.0.15      # use shared-b's private IP
```

**Expected result:**

```
3 packets transmitted, 0 received, 100% packet loss
```

**Why?** VPCs are isolated. VPC A's route table has no route to `10.1.0.0/16`.

---

## Part 5 - Create and accept the peering connection

1. **VPC -> Peering connections -> Create peering connection**.
2. **Name:** `pcx-a-to-b`
3. **VPC ID (Requester):** `vpc-a-vpc`
4. **Account:** My account, **Region:** This Region
5. **VPC ID (Accepter):** `vpc-b-vpc`
6. **Create peering connection**.
7. Select it -> **Actions -> Accept request -> Accept request**.

**Check:** status = **Active**.

Now ping again from `app-a`. **It still fails.** Why? There are no **routes** yet.

---

## Part 6 - Add routes on BOTH sides

1. **Route tables** -> select the public route table of **vpc-a** (name like `vpc-a-rtb-public`).
   **Routes -> Edit routes -> Add route:** `10.1.0.0/16` -> **Peering Connection** -> `pcx-a-to-b`. Save.
2. Select the public route table of **vpc-b**.
   **Add route:** `10.0.0.0/16` -> **Peering Connection** -> `pcx-a-to-b`. Save.

---

## Part 7 - Prove they can talk now

From `app-a`:

```bash
ping -c 3 10.1.0.15
```

**Expected result:**

```
3 packets transmitted, 3 received, 0% packet loss
```

**Try this:** delete the route in **vpc-b** only, and ping again. It fails, because the reply can't find its way back. Add the route back. **Routes are needed on both sides.**

---

## Part 8 - Cleanup

1. **EC2** -> terminate `app-a` and `shared-b`.
2. **VPC -> Peering connections** -> select `pcx-a-to-b` -> **Actions -> Delete peering connection**.
3. **VPC -> Your VPCs** -> delete `vpc-a-vpc`, then `vpc-b-vpc` (with their subnets, route tables, Internet Gateways and security groups).

---

## What you proved

- Two VPCs are isolated by default.
- A peering connection alone is **not enough**. You also need **routes on both sides** and **security group rules**.
- CIDRs must not overlap.
- Traffic uses **private IPs** and never goes over the internet.

Next: [Interview questions](../interview-questions.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
