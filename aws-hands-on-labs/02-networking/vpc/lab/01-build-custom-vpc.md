# Lab 1: Build a Custom AWS VPC from Zero in the Console (Public and Private Subnets, IGW, NAT Gateway)

[Back to VPC labs](README.md)

## Goal

Build the MyBank network by hand, one piece at a time, and **test after each step**:

1. A web server in a **public** subnet that the internet can reach
2. An app server in a **private** subnet that the internet **cannot** reach
3. Connect to the private server **without a bastion host** (EC2 Instance Connect Endpoint)
4. Prove the private server has **no internet**, then add a **NAT Gateway** and prove it has outbound internet
5. Block web traffic with a **NACL deny** rule, then remove it

![Target architecture](../diagrams/05-step4-nat-gateway.drawio.svg)

In this lab we build one NAT Gateway and one server of each kind, in AZ-a, to save cost. The diagram shows the full two-AZ design.

## Lab facts

| Item | Value |
|---|---|
| Time | About 60 minutes |
| Region | Asia Pacific (Mumbai) `ap-south-1`. Any Region is fine. |
| Cost | NAT Gateway (hourly + per GB) and its Elastic IP. Public IPv4 on the web server. **Clean up the same day.** |
| Log in as | Your admin IAM user (from the [IAM module](../../../01-iam-and-account-setup/README.md)), not root |

## What we will create

| Resource | Name | Value |
|---|---|---|
| VPC | `mybank-vpc` | `10.0.0.0/16` |
| Subnet | `mybank-public-a` | `10.0.1.0/24`, ap-south-1a |
| Subnet | `mybank-public-b` | `10.0.2.0/24`, ap-south-1b |
| Subnet | `mybank-private-a` | `10.0.11.0/24`, ap-south-1a |
| Subnet | `mybank-private-b` | `10.0.12.0/24`, ap-south-1b |
| Internet Gateway | `mybank-igw` | |
| Route table | `mybank-public-rt` | `0.0.0.0/0 -> mybank-igw` |
| Route table | `mybank-private-rt` | `0.0.0.0/0 -> mybank-nat` (added in Part 8) |
| Security groups | `mybank-web-sg`, `mybank-eice-sg`, `mybank-app-sg` | |
| EC2 | `mybank-web` (public), `mybank-app` (private) | |
| EC2 Instance Connect Endpoint | `mybank-eice` | in `mybank-private-a` |
| NAT Gateway | `mybank-nat` | in `mybank-public-a` |

---

## Part 1 - Create the VPC

1. Open the **VPC** console. Check the Region (top right) is **Mumbai**.
2. **Your VPCs -> Create VPC**.
3. **Resources to create:** **VPC only**
4. **Name tag:** `mybank-vpc`
5. **IPv4 CIDR block:** **IPv4 CIDR manual input**, `10.0.0.0/16`
6. **IPv6 CIDR block:** **No IPv6 CIDR block**
7. **Tenancy:** Default
8. Click **Create VPC**.
9. Select the VPC, then **Actions -> Edit VPC settings**. Tick **Enable DNS hostnames** and click **Save**. (A custom VPC has this turned off by default. It gives instances public DNS names.)

**Check:** `mybank-vpc` is listed with CIDR `10.0.0.0/16`.

---

## Part 2 - Create the four subnets

1. **Subnets -> Create subnet**.
2. **VPC ID:** `mybank-vpc`
3. Fill in the first subnet, then click **Add new subnet** for each of the others:

| Subnet name | Availability Zone | IPv4 subnet CIDR block |
|---|---|---|
| `mybank-public-a` | ap-south-1a | `10.0.1.0/24` |
| `mybank-public-b` | ap-south-1b | `10.0.2.0/24` |
| `mybank-private-a` | ap-south-1a | `10.0.11.0/24` |
| `mybank-private-b` | ap-south-1b | `10.0.12.0/24` |

4. Click **Create subnet**.
5. Select `mybank-public-a`, then **Actions -> Edit subnet settings**. Tick **Enable auto-assign public IPv4 address** and click **Save**. Repeat for `mybank-public-b`.

**Check:** each subnet shows **251** available IPv4 addresses (256 - 5 reserved).

> **Teaching point:** right now **all four** subnets are private. None of them has a route to the internet. The names are just labels.

---

## Part 3 - Create and attach the Internet Gateway

1. **Internet gateways -> Create internet gateway**.
2. **Name tag:** `mybank-igw` -> **Create internet gateway**.
3. On the next page, click **Attach to a VPC** (or **Actions -> Attach to VPC**), choose `mybank-vpc`, and click **Attach internet gateway**.

**Check:** state = **Attached**.

---

## Part 4 - Create the public route table

1. **Route tables -> Create route table**.
2. **Name:** `mybank-public-rt`, **VPC:** `mybank-vpc` -> **Create route table**.
3. **Routes** tab -> **Edit routes -> Add route**:
   - **Destination:** `0.0.0.0/0`
   - **Target:** **Internet Gateway** -> `mybank-igw`
4. **Save changes**.
5. **Subnet associations** tab -> **Edit subnet associations** -> tick `mybank-public-a` and `mybank-public-b` -> **Save associations**.

**Check:** the Routes tab shows two routes: `10.0.0.0/16 -> local` and `0.0.0.0/0 -> igw-...`.

> **Now** `mybank-public-a` and `mybank-public-b` are really public. The private subnets still use the VPC's **main** route table, which only has the local route.

---

## Part 5 - Create the security groups

**EC2 -> Security Groups -> Create security group.** For each one, choose **VPC: `mybank-vpc`**.

| Name | Description | Inbound rules |
|---|---|---|
| `mybank-web-sg` | Web server | **HTTP** 80 from **Anywhere-IPv4** and **SSH** 22 from **Custom** -> prefix list `com.amazonaws.ap-south-1.ec2-instance-connect` |
| `mybank-eice-sg` | Instance Connect Endpoint | **None** (leave the default outbound rule: all traffic) |
| `mybank-app-sg` | App server | **SSH** 22 from **Custom** -> `mybank-eice-sg` and **All ICMP - IPv4** from **Custom** -> `mybank-web-sg` |

Create `mybank-web-sg` and `mybank-eice-sg` first, so that you can select them as sources in `mybank-app-sg`.

---

## Part 6 - Launch the web server in the public subnet

1. **EC2 -> Instances -> Launch instances**.
2. **Name:** `mybank-web`
3. **AMI:** Amazon Linux 2023, **Instance type:** `t3.micro`
4. **Key pair:** Proceed without a key pair
5. **Network settings -> Edit:**
   - **VPC:** `mybank-vpc`
   - **Subnet:** `mybank-public-a`
   - **Auto-assign public IP:** Enable
   - **Firewall:** **Select existing security group** -> `mybank-web-sg`
6. **Advanced details -> User data:**

```bash
#!/bin/bash
dnf install -y httpd
echo "<h1>MyBank web server - public subnet 10.0.1.0/24</h1>" > /var/www/html/index.html
systemctl enable --now httpd
```

7. Click **Launch instance**.

### Test

Wait for **2/2 checks passed**, copy the **Public IPv4 address**, and open `http://<public-ip>` in your browser.

**Expected result:** "MyBank web server - public subnet 10.0.1.0/24"

**Try this:** remove the `0.0.0.0/0` route from `mybank-public-rt`, and the page stops loading. Add it back. This proves the **route table** is what makes a subnet public.

---

## Part 7 - Launch the app server in the private subnet and connect to it

### 7.1 Launch it

Launch another instance:

| Field | Value |
|---|---|
| Name | `mybank-app` |
| AMI / type | Amazon Linux 2023 / `t3.micro` |
| Key pair | Proceed without a key pair |
| VPC / Subnet | `mybank-vpc` / `mybank-private-a` |
| Auto-assign public IP | **Disable** |
| Security group | `mybank-app-sg` |

Note its **Private IPv4 address**, for example `10.0.11.25`.

### 7.2 Create an EC2 Instance Connect Endpoint (no bastion host needed)

1. **VPC -> Endpoints -> Create endpoint**.
2. **Name:** `mybank-eice`
3. **Type:** **EC2 Instance Connect Endpoint**
4. **VPC:** `mybank-vpc`, **Security groups:** `mybank-eice-sg`, **Subnet:** `mybank-private-a`
5. **Create endpoint**. Wait until the status is **Available** (a few minutes).

### 7.3 Connect

1. **EC2 -> Instances** -> select `mybank-app` -> **Connect**.
2. On the **EC2 Instance Connect** tab, choose **Connect using a Private IP** (EC2 Instance Connect Endpoint) and select `mybank-eice`.
3. Click **Connect**. A terminal opens in your browser.

### 7.4 Prove there is no internet

In the `mybank-app` terminal:

```bash
curl -m 10 https://checkip.amazonaws.com
```

**Expected result:** after about 10 seconds:

```
curl: (28) Connection timed out after 10001 milliseconds
```

**Why?** The private subnet's route table has only the local route. There is no path to the internet.

---

## Part 8 - Add a NAT Gateway and give the private subnets outbound internet

### 8.1 Create the NAT Gateway

1. **VPC -> NAT gateways -> Create NAT gateway**.
2. **Name:** `mybank-nat`
3. **Availability mode:** **Zonal**
4. **Subnet:** `mybank-public-a` (the NAT Gateway must sit in a **public** subnet)
5. **Connectivity type:** **Public**
6. **Elastic IP allocation ID:** click **Allocate Elastic IP**
7. **Create NAT gateway**. Wait until the state is **Available** (1 to 3 minutes).
8. Note the NAT Gateway's **Primary public IPv4 address**.

### 8.2 Create the private route table

1. **Route tables -> Create route table**. **Name:** `mybank-private-rt`, **VPC:** `mybank-vpc`.
2. **Routes -> Edit routes -> Add route:** `0.0.0.0/0` -> **NAT Gateway** -> `mybank-nat`. Save.
3. **Subnet associations -> Edit** -> tick `mybank-private-a` and `mybank-private-b` -> Save.

### 8.3 Test again

Back in the `mybank-app` terminal:

```bash
curl -m 10 https://checkip.amazonaws.com
```

**Expected result:** an IP address, for example:

```
13.234.56.78
```

It is **the NAT Gateway's public IP** from step 8.1, not the app server's. The internet only ever sees the NAT Gateway.

```bash
sudo dnf -y check-update | head -5
```

Package downloads now work too.

> **Teaching point:** the app server can go **out**, but you still can't reach it **in** from the internet. It has no public IP, and its subnet doesn't route to the IGW.

### 8.4 Ping from the web server to the app server

Connect to `mybank-web` (**Connect -> EC2 Instance Connect -> Connect using a Public IP -> Connect**).

```bash
ping -c 3 10.0.11.25      # use your app server's private IP
```

**Expected result:** 3 replies. The **local** route lets both subnets talk, and `mybank-app-sg` allows ICMP from `mybank-web-sg`.

---

## Part 9 - Block the website with a NACL (and see "deny" in action)

1. **VPC -> Network ACLs**. Find the NACL associated with `mybank-public-a` (the VPC's default NACL).
2. **Inbound rules -> Edit inbound rules -> Add new rule:**
   - **Rule number:** `90`
   - **Type:** HTTP (80)
   - **Source:** `0.0.0.0/0`
   - **Allow/Deny:** **Deny**
3. Save. Refresh `http://<web-public-ip>`.

**Expected result:** the page no longer loads. Rule 90 is checked **before** rule 100 (allow all), and the first match wins.

4. **Delete rule 90**, save, and the website works again.

> **Teaching point:** a security group **can't** do this, because it has no deny rules. A NACL can.

---

## Part 10 - Optional: add a free S3 gateway endpoint

1. **VPC -> Endpoints -> Create endpoint**.
2. **Name:** `mybank-s3-endpoint`, **Type:** **AWS services**
3. Search `s3` and pick `com.amazonaws.ap-south-1.s3` with type **Gateway**.
4. **VPC:** `mybank-vpc`, **Route tables:** tick `mybank-private-rt`, **Policy:** Full access
5. **Create endpoint**.
6. Open `mybank-private-rt` -> **Routes**. A new route appears: destination `pl-xxxxxxxx` (the S3 prefix list) -> target `vpce-xxxxxxxx`.

S3 traffic from the private subnets now goes through the endpoint, not through the NAT Gateway.

---

## Part 11 - Cleanup (do not skip)

Delete in **this order**:

1. **EC2 -> Instances** -> terminate `mybank-web` and `mybank-app`.
2. **VPC -> Endpoints** -> delete `mybank-eice` and `mybank-s3-endpoint`.
3. **VPC -> NAT gateways** -> select `mybank-nat` -> **Actions -> Delete NAT gateway**. Wait until the state is **Deleted** (a few minutes).
4. **VPC -> Elastic IPs** -> select the NAT's address -> **Actions -> Release Elastic IP addresses**. (Deleting the NAT Gateway does **not** release it, and an idle Elastic IP is still charged.)
5. **VPC -> Your VPCs** -> select `mybank-vpc` -> **Actions -> Delete VPC**. The console lists the subnets, route tables, Internet Gateway and security groups it will delete with it. Type `delete` and confirm.

If the VPC deletion fails, something is still using it. The error message tells you what (usually an instance that is still terminating, or a network interface).

---

## What you proved

- A subnet is public **only** because its route table points `0.0.0.0/0` to an **Internet Gateway**.
- Private instances have **no internet** until a **NAT Gateway** route is added, and then only **outbound**.
- The internet sees the **NAT Gateway's IP**, never the private instance.
- You can reach a private instance with **EC2 Instance Connect Endpoint**, with no bastion and no public IP.
- Security groups can reference **other security groups**.
- A **NACL deny** rule is checked in number order, and can block what a security group allows.

Next: [Lab 2 - VPC peering](02-vpc-peering.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
