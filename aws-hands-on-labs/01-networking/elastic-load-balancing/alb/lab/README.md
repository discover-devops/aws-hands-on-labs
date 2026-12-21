# Lab: AWS Application Load Balancer (ALB) Step by Step in the Console - MyBank Demo

[<- Back to ALB concept](../README.md)

## Goal

Put two web servers (**Server A** and **Server B**) behind an **Application Load Balancer**, and prove that:

1. Requests are shared between both servers (**round robin**).
2. When one server becomes sick, the ALB **stops sending traffic to it** (health checks).
3. The ALB can route by **URL path** (`/loans/*` -> only Server B).

![Lab architecture](../../diagrams/05-traffic-flow.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | ~45 minutes |
| Cost | Small. ALB is charged per hour + usage. EC2 `t3.micro` may be Free Tier. **Do the cleanup at the end.** |
| Region used in this guide | Asia Pacific (Mumbai) `ap-south-1`. Any region is fine. |
| VPC | The **default VPC** (it already has public subnets in every AZ + an Internet Gateway) |
| Tools | AWS Console + AWS CloudShell (from the console) |

## What we will create

| # | Resource | Name |
|---|---|---|
| 1 | Security group for the ALB | `mybank-alb-sg` |
| 2 | Security group for the web servers | `mybank-web-sg` |
| 3 | EC2 instance in AZ-a | `mybank-server-a` |
| 4 | EC2 instance in AZ-b | `mybank-server-b` |
| 5 | Target group (both servers) | `mybank-tg` |
| 6 | Application Load Balancer | `mybank-alb` |
| 7 | Target group (Server B only) - Part 8 | `mybank-loans-tg` |

---

## Part 1 - Check the default VPC

1. Open the **VPC** console -> **Your VPCs**.
2. You should see one VPC with **Default VPC = Yes**.
3. Go to **Subnets**. Filter by the default VPC. You should see one subnet per AZ (for example `ap-south-1a`, `ap-south-1b`, `ap-south-1c`).

> **Note:** If you deleted your default VPC, go to **Your VPCs -> Actions -> Create default VPC**.

---

## Part 2 - Create the security groups

### 2.1 ALB security group - open to the internet

1. **EC2** console -> **Network & Security** -> **Security Groups** -> **Create security group**.
2. **Security group name:** `mybank-alb-sg`
3. **Description:** `Allow HTTP from internet to ALB`
4. **VPC:** the default VPC.
5. **Inbound rules** -> **Add rule**:
   - **Type:** `HTTP` , **Source:** `Anywhere-IPv4` (`0.0.0.0/0`)
6. Leave **Outbound rules** as they are (all traffic allowed).
7. Click **Create security group**.

### 2.2 Web server security group - open ONLY to the ALB

1. **Create security group** again.
2. **Security group name:** `mybank-web-sg`
3. **Description:** `Allow HTTP only from mybank-alb-sg`
4. **VPC:** the default VPC.
5. **Inbound rules** -> **Add rule**:
   - **Type:** `HTTP` , **Source:** `Custom` -> start typing `mybank-alb-sg` and select it.
6. **Add rule** (for EC2 Instance Connect from the browser):
   - **Type:** `SSH` , **Source:** `Custom` -> type `ec2-instance-connect` and select the prefix list `com.amazonaws.ap-south-1.ec2-instance-connect` (your region name will be in it).
7. Click **Create security group**.

> **Why?** Users can't reach the servers directly. They can only come **through** the ALB. This is how it's done in real projects.

---

## Part 3 - Launch Server A and Server B

### 3.1 Server A

1. **EC2** console -> **Instances** -> **Launch instances**.
2. **Name:** `mybank-server-a`
3. **Application and OS Images:** **Amazon Linux** -> **Amazon Linux 2023 AMI** (Free tier eligible).
4. **Instance type:** `t3.micro` (or `t2.micro`).
5. **Key pair (login):** **Proceed without a key pair**. We will use EC2 Instance Connect.
6. **Network settings** -> click **Edit**:
   - **VPC:** default VPC
   - **Subnet:** the subnet in **`ap-south-1a`**
   - **Auto-assign public IP:** **Enable** (needed to download Apache from the internet in the default VPC)
   - **Firewall (security groups):** **Select existing security group** -> `mybank-web-sg`
7. Open **Advanced details**. Scroll to **User data**.
8. Copy the whole script from [`scripts/mybank-user-data.sh`](../../scripts/mybank-user-data.sh) and paste it.
   Keep the line:
   ```bash
   SERVER_NAME="Server A"
   ```
9. Click **Launch instance**.

### 3.2 Server B

Repeat 3.1 with **only these changes**:

| Field | Value |
|---|---|
| **Name** | `mybank-server-b` |
| **Subnet** | the subnet in **`ap-south-1b`** (a **different AZ**) |
| **User data** | change the line to `SERVER_NAME="Server B"` |

Wait until both instances show **Instance state = Running** and **Status check = 2/2 checks passed**.

---

## Part 4 - Create the target group

1. **EC2** console -> **Load Balancing** -> **Target Groups** -> **Create target group**.
2. **Choose a target type:** **Instances**
3. **Target group name:** `mybank-tg`
4. **Protocol : Port:** `HTTP` : `80`
5. **IP address type:** `IPv4`
6. **VPC:** the default VPC
7. **Protocol version:** `HTTP1`
8. **Health checks:**
   - **Health check protocol:** `HTTP`
   - **Health check path:** `/health.html`
9. Expand **Advanced health check settings** and set (faster than default, so we can see it live in class):

   | Setting | Lab value | AWS default |
   |---|---|---|
   | Healthy threshold | `2` | 5 |
   | Unhealthy threshold | `2` | 2 |
   | Timeout | `5` seconds | 5 |
   | Interval | `10` seconds | 30 |
   | Success codes | `200` | 200 |

10. Click **Next**.
11. **Register targets:** tick **both** `mybank-server-a` and `mybank-server-b`. Port `80`. Click **Include as pending below**.
12. Click **Create target group**.

> At this point the targets show **`unused`**. That's normal - the target group is not attached to any load balancer yet.

---

## Part 5 - Create the Application Load Balancer

1. **EC2** console -> **Load Balancing** -> **Load Balancers** -> **Create load balancer**.
2. Under **Application Load Balancer**, click **Create**.
3. **Basic configuration**
   - **Load balancer name:** `mybank-alb`
   - **Scheme:** **Internet-facing**
   - **Load balancer IP address type:** **IPv4**
4. **Network mapping**
   - **VPC:** the default VPC
   - **Availability Zones and subnets:** tick **`ap-south-1a`** and **`ap-south-1b`** (the AZs of our two servers). Pick the default public subnet in each.
5. **Security groups**
   - **Remove** the `default` security group (click the ).
   - Select **`mybank-alb-sg`**.
6. **Listeners and routing**
   - **Protocol:** `HTTP` , **Port:** `80`
   - **Default action:** **Forward to target group** -> `mybank-tg`
7. Skip **Optimize with service integrations** and **tags**.
8. Check the **Summary**. Click **Create load balancer**.
9. Wait until **State** changes from `Provisioning` to **`Active`** (2-4 minutes).

---

## Part 6 - Test it

### 6.1 Check target health

1. **Target Groups** -> `mybank-tg` -> **Targets** tab.
2. Both targets should become **`healthy`** (they go `initial` -> `healthy` in ~20-30 seconds).

### 6.2 Test from the browser

1. **Load Balancers** -> `mybank-alb` -> copy the **DNS name**, for example
   `mybank-alb-1234567890.ap-south-1.elb.amazonaws.com`
2. Open `http://<DNS name>` in your browser (**http**, not https).
3. You see the **MyBank** page with **"Served by: Server A"** (blue) or **"Server B"** (green).
4. **Refresh** a few times. The server name and colour change.

### 6.3 Test with CloudShell (best for class)

1. Click the **CloudShell** icon (`>_`) in the top bar of the console.
2. Run (put your own DNS name):

```bash
ALB=mybank-alb-1234567890.ap-south-1.elb.amazonaws.com

for i in $(seq 1 10); do
  curl -s http://$ALB/ | grep -o "Served by: Server [AB]"
done
```

**Expected output** - requests take turns (round robin):

```
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
```

> The order can sometimes repeat a server once (the ALB has a node in each AZ, and each node runs its own round robin). Over many requests, it is about **50 / 50**.

### 6.4 Who does the server think is calling?

1. **Instances** -> select `mybank-server-a` -> **Connect** -> **EC2 Instance Connect** tab -> **Connect**.
2. Run:

```bash
sudo tail -5 /var/log/httpd/access_log
```

You see IPs like `172.31.x.x` - these are the **ALB's private IPs**, not your laptop's IP. The ALB opens a **new connection** to the server. (The real user IP is in the `X-Forwarded-For` header.)

Keep this terminal open for Part 7.

---

## Part 7 - Break a server: see health checks in action

In the **Server A** terminal (EC2 Instance Connect):

```bash
# Hide the health check page -> ALB will get 404
sudo mv /var/www/html/health.html /tmp/health.html
```

1. Go to **Target Groups** -> `mybank-tg` -> **Targets**. Click refresh.
2. After ~20 seconds (2 failures x 10 s), Server A shows **`unhealthy`**. Health status details: `Health checks failed with these codes: [404]`.
3. Run the CloudShell loop again. **Expected output:**

```
Served by: Server B
Served by: Server B
Served by: Server B
...
```

All traffic goes to Server B. Users never saw an error.

### Fix it

```bash
sudo mv /tmp/health.html /var/www/html/health.html
```

After ~20 seconds (2 successes x 10 s), Server A is **`healthy`** again and the loop shows A and B again.

> **Interview fact:** If **all** targets are unhealthy, the ALB "fails open" - it sends traffic to all of them anyway, because sending somewhere is better than sending nowhere.

---

## Part 8 - Path-based routing (Layer 7 power)

Goal: `/loans/*` must go **only to Server B**. Everything else stays round robin.

### 8.1 Create a second target group

1. **Target Groups** -> **Create target group**.
2. **Instances** , **Name:** `mybank-loans-tg` , `HTTP : 80` , default VPC , `HTTP1`.
3. **Health check path:** `/health.html` (same advanced settings as Part 4 if you want it fast).
4. **Next** -> register **only `mybank-server-b`** -> **Include as pending below** -> **Create target group**.

### 8.2 Add a listener rule

1. **Load Balancers** -> `mybank-alb` -> **Listeners and rules** tab.
2. Click the **`HTTP:80`** listener -> **Add rule**.
3. **Name:** `loans-rule` -> **Next**.
4. **Conditions** -> **Add condition** -> **Path** -> `/loans/*` -> **Confirm** -> **Next**.
5. **Actions:** **Forward to target groups** -> `mybank-loans-tg` -> **Next**.
6. **Priority:** `10` -> **Next** -> **Create**.

### 8.3 Test

```bash
echo "--- Home page ---"
for i in $(seq 1 6); do curl -s http://$ALB/ | grep -o "Served by: Server [AB]"; done

echo "--- Loans page ---"
for i in $(seq 1 6); do curl -s http://$ALB/loans/ | grep -o "Served by: Server [AB]"; done
```

**Expected output:**

```
--- Home page ---
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
Served by: Server A
Served by: Server B
--- Loans page ---
Served by: Server B
Served by: Server B
Served by: Server B
Served by: Server B
Served by: Server B
Served by: Server B
```

The ALB **read the URL path** and made a decision. An NLB **can't** do this - it never looks inside the HTTP request.

---

## Part 9 - Cleanup (do not skip )

Delete in **this order** (some items can't be deleted while others still use them):

1. **Load Balancers** -> select `mybank-alb` -> **Actions** -> **Delete load balancer** -> type `confirm` -> **Delete**.
2. **Target Groups** -> select `mybank-tg` and `mybank-loans-tg` -> **Actions** -> **Delete**.
3. **Instances** -> select `mybank-server-a` and `mybank-server-b` -> **Instance state** -> **Terminate (delete) instance**.
4. Wait 2-3 minutes (until the instances are terminated and the ALB's network interfaces are gone).
5. **Security Groups** -> delete **`mybank-web-sg` first** (it points to `mybank-alb-sg`), then delete **`mybank-alb-sg`**.

---

## What you proved

- One DNS name in front of two servers in **two AZs**.
- **Round robin** shares requests between servers.
- **Health checks** remove a broken server automatically and add it back when fixed.
- The server sees the **ALB's IP**, not the user's.
- **Path-based routing** is a Layer 7 feature of ALB.

Next: [NLB Lab](../../nlb/lab/README.md) , [Interview questions](../../interview-questions.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
