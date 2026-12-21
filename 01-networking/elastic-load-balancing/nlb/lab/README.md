# Lab: AWS Network Load Balancer (NLB) Step by Step in the Console - MyBank Demo

[<- Back to NLB concept](../README.md)

## Goal

Put **Server A** and **Server B** behind a **Network Load Balancer** and see how a **Layer 4** load balancer behaves differently from an ALB:

1. NLB gives **one IP per AZ**.
2. With **cross-zone load balancing OFF** (default), each AZ's node sends traffic **only to servers in its own AZ**.
3. With cross-zone **ON**, every node can use every server.
4. The server sees the **real client IP** (client IP preservation).

![NLB at Layer 4](../../diagrams/06-layer4-vs-layer7.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | ~40 minutes |
| Cost | Small. NLB is charged per hour + usage. **Do the cleanup at the end.** |
| Region used in this guide | Asia Pacific (Mumbai) `ap-south-1`. Any region is fine. |
| VPC | The **default VPC** |
| Tools | AWS Console + AWS CloudShell |

> This lab is **self-contained**. It creates everything again from zero. It does not need the ALB lab.

## What we will create

| # | Resource | Name |
|---|---|---|
| 1 | Security group for the NLB | `mybank-nlb-sg` |
| 2 | Security group for the web servers | `mybank-nlb-web-sg` |
| 3 | EC2 instance in AZ-a | `nlb-server-a` |
| 4 | EC2 instance in AZ-b | `nlb-server-b` |
| 5 | Target group (TCP) | `mybank-nlb-tg` |
| 6 | Network Load Balancer | `mybank-nlb` |

---

## Part 1 - Create the security groups

### 1.1 NLB security group

1. **EC2** console -> **Security Groups** -> **Create security group**.
2. **Name:** `mybank-nlb-sg` , **Description:** `Allow TCP 80 from internet to NLB` , **VPC:** default VPC.
3. **Inbound rules** -> **Add rule** -> **Type:** `HTTP` (TCP 80) , **Source:** `Anywhere-IPv4`.
4. **Create security group**.

### 1.2 Web server security group

1. **Create security group**.
2. **Name:** `mybank-nlb-web-sg` , **Description:** `Allow HTTP only from mybank-nlb-sg` , **VPC:** default VPC.
3. **Inbound rules:**
   - **Type:** `HTTP` , **Source:** `Custom` -> select `mybank-nlb-sg`
   - **Type:** `SSH` , **Source:** `Custom` -> select the prefix list `com.amazonaws.ap-south-1.ec2-instance-connect`
4. **Create security group**.

> Note: Because the NLB has a security group, the servers can trust **the NLB's security group** as the source - even though the packets carry the real client IP. The same rule also allows the NLB's **health checks**.

---

## Part 2 - Launch the two servers

Follow the same steps as the ALB lab, with these values:

| Field | Server A | Server B |
|---|---|---|
| **Name** | `nlb-server-a` | `nlb-server-b` |
| **AMI** | Amazon Linux 2023 | Amazon Linux 2023 |
| **Instance type** | `t3.micro` | `t3.micro` |
| **Key pair** | Proceed without a key pair | Proceed without a key pair |
| **Subnet** | default subnet in **`ap-south-1a`** | default subnet in **`ap-south-1b`** |
| **Auto-assign public IP** | Enable | Enable |
| **Security group** | `mybank-nlb-web-sg` | `mybank-nlb-web-sg` |
| **User data** | [`mybank-user-data.sh`](../../scripts/mybank-user-data.sh) with `SERVER_NAME="Server A"` | same script with `SERVER_NAME="Server B"` |

Steps in the console: **Instances** -> **Launch instances** -> fill the fields -> **Network settings -> Edit** for subnet and security group -> **Advanced details -> User data** -> **Launch instance**.

Wait for **Running** and **2/2 checks passed**.

---

## Part 3 - Create the target group (TCP)

1. **Target Groups** -> **Create target group**.
2. **Choose a target type:** **Instances**
3. **Target group name:** `mybank-nlb-tg`
4. **Protocol : Port:** **`TCP`** : `80`  <- this is the Layer 4 part
5. **IP address type:** `IPv4` , **VPC:** default VPC
6. **Health checks:**
   - **Health check protocol:** `HTTP` (NLB's default is TCP; HTTP is a stronger check because it tests the app, not only the port)
   - **Health check path:** `/health.html`
7. **Advanced health check settings:** Healthy threshold `2` , Unhealthy threshold `2` , Timeout `6` , Interval `10`.
8. **Next** -> tick `nlb-server-a` and `nlb-server-b` , port `80` -> **Include as pending below** -> **Create target group**.

---

## Part 4 - Create the Network Load Balancer

1. **Load Balancers** -> **Create load balancer** -> under **Network Load Balancer** click **Create**.
2. **Basic configuration**
   - **Load balancer name:** `mybank-nlb`
   - **Scheme:** **Internet-facing**
   - **Load balancer IP address type:** **IPv4**
3. **Network mapping**
   - **VPC:** default VPC
   - Tick **`ap-south-1a`** and **`ap-south-1b`**, choose the default subnet in each.
   - **IPv4 address:** leave **Assigned by AWS**. (In real projects you can choose your own **Elastic IP** here, so the IP never changes.)
4. **Security groups**
   - Remove `default`. Select **`mybank-nlb-sg`**.
   - Don't skip this. If you create an NLB **without** a security group, you can **never** add one later.
5. **Listeners and routing**
   - **Protocol:** `TCP` , **Port:** `80`
   - **Default action:** forward to `mybank-nlb-tg`
6. **Create load balancer**. Wait for **State = Active**.
7. **Target Groups** -> `mybank-nlb-tg` -> **Targets** -> wait for both to be **`healthy`**.

---

## Part 5 - Test: one IP per AZ, cross-zone OFF

Open **CloudShell** and run (use your own DNS name):

```bash
NLB=mybank-nlb-1234567890abcdef.elb.ap-south-1.amazonaws.com

# If 'dig' is missing:  sudo dnf install -y bind-utils
dig +short $NLB
```

**Expected output** - two public IPs, **one per AZ**:

```
13.200.11.22
65.0.33.44
```

Now call **each IP directly**, 5 times:

```bash
for ip in $(dig +short $NLB); do
  echo "--- NLB node $ip ---"
  for i in $(seq 1 5); do
    curl -s http://$ip/ | grep -o "Served by: Server [AB]"
  done
done
```

**Expected output** (cross-zone is OFF):

```
--- NLB node 13.200.11.22 ---
Served by: Server A
Served by: Server A
Served by: Server A
Served by: Server A
Served by: Server A
--- NLB node 65.0.33.44 ---
Served by: Server B
Served by: Server B
Served by: Server B
Served by: Server B
Served by: Server B
```

The node in AZ-a uses **only** Server A. The node in AZ-b uses **only** Server B.
(Your IPs will be different, and the order of the two blocks may be swapped.)

> Note: **Why is this risky?** If AZ-a had 1 server and AZ-b had 9 servers, the single server in AZ-a would get **half** of all traffic.

---

## Part 6 - Turn cross-zone load balancing ON

1. **Load Balancers** -> `mybank-nlb` -> **Attributes** tab -> **Edit**.
2. Turn on **Cross-zone load balancing** -> **Save changes**.
3. Wait ~1 minute. Run the same loop again.

**Expected output** - now each node uses **both** servers:

```
--- NLB node 13.200.11.22 ---
Served by: Server B
Served by: Server A
Served by: Server A
Served by: Server B
Served by: Server A
--- NLB node 65.0.33.44 ---
Served by: Server A
Served by: Server B
Served by: Server B
Served by: Server A
Served by: Server B
```

> The pattern is **not** a clean A, B, A, B like ALB. NLB uses a **flow hash** on each new connection, so the spread is random-looking. Over many connections it evens out.

> Cost note: With NLB, traffic that crosses AZs can add **inter-AZ data transfer** cost. That's one reason it's off by default. (ALB has cross-zone always on.)

---

## Part 7 - Test: the browser "sticks" to one server

1. Open `http://<NLB DNS name>` in your browser.
2. Refresh many times quickly.
3. You often see the **same server** again and again.

**Why?** Your browser keeps the **same TCP connection** open. NLB balances **connections**, not requests. One connection -> one target. (An ALB balances **each request**, so refresh changes the server.)

---

## Part 8 - Test: the server sees the real client IP

1. In **CloudShell**, find CloudShell's public IP:

```bash
curl -s https://checkip.amazonaws.com
```

2. Send a few requests through the NLB:

```bash
for i in $(seq 1 5); do curl -s http://$NLB/ > /dev/null; done
```

3. Connect to **`nlb-server-a`** -> **Connect** -> **EC2 Instance Connect** -> **Connect**, and run:

```bash
sudo tail -5 /var/log/httpd/access_log
```

You see **CloudShell's public IP** in the log - the **real client IP**.
In the ALB lab, the same log showed the **ALB's private IP**. This is **client IP preservation**.

(You will also see the NLB's private IP on the `/health.html` lines - those are the health checks.)

---

## Part 9 - Cleanup (do not skip )

1. **Load Balancers** -> `mybank-nlb` -> **Actions** -> **Delete load balancer** -> type `confirm`.
2. **Target Groups** -> `mybank-nlb-tg` -> **Actions** -> **Delete**.
3. **Instances** -> `nlb-server-a`, `nlb-server-b` -> **Instance state** -> **Terminate (delete) instance**.
4. Wait 2-3 minutes.
5. **Security Groups** -> delete **`mybank-nlb-web-sg` first**, then **`mybank-nlb-sg`**.

---

## What you proved

- NLB gives **one IP per AZ** (you can use Elastic IPs for a fixed address).
- With cross-zone **off**, each AZ node only uses its own AZ's targets.
- NLB balances **connections** (flow hash), not individual HTTP requests.
- The server sees the **real client IP**.
- The target group uses **TCP** - the NLB never reads the URL path.

Next: [GWLB concept](../../gwlb/README.md) , [When to use what](../../README.md#8-when-to-use-what) , [Interview questions](../../interview-questions.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
