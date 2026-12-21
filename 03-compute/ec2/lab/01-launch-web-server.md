# Lab 1: Launch an EC2 Web Server, Explore Instance Metadata (IMDSv2) and the Instance Lifecycle

[Back to EC2 labs](README.md)

## Goal

1. Launch a web server that configures itself with **user data**
2. Read the instance's own details from **IMDSv2**
3. See that the **public IP changes** after a stop and start, but not after a reboot
4. **Change the instance type** (vertical scaling)

![EC2 building blocks](../diagrams/01-ec2-building-blocks.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | About 40 minutes |
| Region | `ap-south-1` (Mumbai) |
| VPC | Default VPC |
| Cost | One `t3.micro` instance and its public IPv4 address |

---

## Part 1 - Create a security group

1. **EC2 -> Security Groups -> Create security group**
2. **Name:** `mybank-ec2-web-sg`, **Description:** `Web server lab`, **VPC:** default VPC
3. **Inbound rules:**
   - **HTTP** (80) from **Anywhere-IPv4**
   - **SSH** (22) from **Custom** -> prefix list `com.amazonaws.ap-south-1.ec2-instance-connect` (for browser-based EC2 Instance Connect)
4. **Create security group**

---

## Part 2 - Launch the instance

1. **EC2 -> Instances -> Launch instances**
2. **Name:** `mybank-ec2-lab`
3. **Application and OS Images:** **Amazon Linux 2023 AMI**. Check that the architecture is **64-bit (x86)**.
4. **Instance type:** `t3.micro`
5. **Key pair:** **Proceed without a key pair** (we use EC2 Instance Connect)
6. **Network settings -> Edit:**
   - **VPC:** default, **Subnet:** the default subnet in `ap-south-1a`
   - **Auto-assign public IP:** Enable
   - **Firewall:** **Select existing security group** -> `mybank-ec2-web-sg`
7. **Configure storage:** leave the default (8 GiB **gp3** root volume)
8. Open **Advanced details**:
   - **Metadata version:** **V2 only (token required)** (check that it's set)
   - **User data:** paste this script

```bash
#!/bin/bash
dnf install -y httpd

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
md() { curl -s -H "X-aws-ec2-metadata-token: $TOKEN" "http://169.254.169.254/latest/meta-data/$1"; }

cat > /var/www/html/index.html <<EOF
<html><body style="font-family: Arial; margin: 40px;">
<h1>MyBank - EC2 lab</h1>
<p><b>Instance ID:</b> $(md instance-id)</p>
<p><b>Instance type:</b> $(md instance-type)</p>
<p><b>Availability Zone:</b> $(md placement/availability-zone)</p>
<p><b>Private IP:</b> $(md local-ipv4)</p>
<p><b>Built at:</b> $(date)</p>
</body></html>
EOF

systemctl enable --now httpd
```

9. Click **Launch instance**.

---

## Part 3 - Test the web server

1. **Instances** -> select `mybank-ec2-lab`. Watch the **Instance state** go from `pending` to `running`, and **Status check** to **3/3 checks passed**.
2. Copy the **Public IPv4 address**. Write it down: **IP #1 = ____________**
3. Open `http://<public-ip>` in the browser. (Use **http**, not https.)

**Expected result:** the MyBank page with the instance ID, type `t3.micro`, AZ `ap-south-1a` and the private IP.

> **If the page doesn't load:** wait 2 minutes (user data is still running). Then check the security group allows HTTP 80, and that you used `http://`.

---

## Part 4 - Look inside: user data log and IMDSv2

1. Select the instance -> **Connect** -> **EC2 Instance Connect** tab -> **Connect**.
2. Check what user data did:

```bash
sudo tail -20 /var/log/cloud-init-output.log
```

You see the output of `dnf install` and the script.

3. Try **IMDSv1** (no token):

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://169.254.169.254/latest/meta-data/instance-id
```

**Expected output:**

```
401
```

`401 Unauthorized`: IMDSv1 is turned off, because we chose "V2 only".

4. Now use **IMDSv2** (with a token):

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")

curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id; echo
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone; echo
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4; echo
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/user-data | head -3
```

**Expected output** (your values will differ):

```
i-0a1b2c3d4e5f67890
ap-south-1a
13.233.45.67
#!/bin/bash
dnf install -y httpd

```

> **Teaching point:** anyone with access to the instance can read the user data. That's why you **never** put passwords in it.

---

## Part 5 - Reboot vs stop/start: watch the public IP

### 5.1 Reboot

1. **Instance state -> Reboot instance -> Reboot.**
2. After a minute, check the **Public IPv4 address**. It's the **same** as IP #1.

### 5.2 Stop and start

1. **Instance state -> Stop instance -> Stop.** Watch `stopping` -> `stopped`.
2. While it's stopped, look at the **Public IPv4 address** field: it's **empty**. The **private IP** is still there.
3. **Instance state -> Start instance.**
4. When it's running again, the public IP is **different**: **IP #2 = ____________**
5. Open `http://<IP #2>`. The page still works, but it shows the **old** "Built at" time, because user data ran only at the **first** boot.

> **Teaching points:**
> - The public IP **changes** on stop/start. Use an **Elastic IP** or a **load balancer** if clients need a fixed address.
> - The **EBS root volume** kept all the data (Apache, the web page).
> - User data runs **once**.

---

## Part 6 - Change the instance type (vertical scaling)

1. **Instance state -> Stop instance**, and wait for `stopped`.
2. **Actions -> Instance settings -> Change instance type.**
3. Choose `t3.small` -> **Change**. (`t3.small` has 2 GiB of RAM instead of 1 GiB.)
4. **Start** the instance.
5. Connect with EC2 Instance Connect and check:

```bash
free -h | head -2
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-type; echo
```

**Expected output:** about 1.9 GiB of total memory, and `t3.small`.

> **Teaching point:** vertical scaling needs a **stop**, which means downtime. That's why we prefer **horizontal** scaling (more instances behind a load balancer) for production.

---

## Part 7 - Cleanup

1. **Instances** -> select `mybank-ec2-lab` -> **Instance state -> Terminate (delete) instance**.
2. Wait until it's `terminated`. Check **EC2 -> Volumes**: the root volume is gone too (because **Delete on termination** was on).
3. **Security Groups** -> delete `mybank-ec2-web-sg`.

---

## What you proved

- **User data** configures a server at first boot, and runs only once.
- **IMDSv2** needs a token; IMDSv1 calls get `401` when V2 is required.
- **Reboot** keeps the public IP. **Stop/start** changes it. The EBS data survives both.
- Changing the **instance type** needs a stop: vertical scaling means downtime.

Next: [Lab 2 - Custom AMI](02-custom-ami.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
