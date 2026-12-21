# 5. EC2 User Data and the Instance Metadata Service (IMDSv2)

[Back to EC2](README.md) | [Previous: EBS](04-ebs-and-instance-store.md) | [Next: Connecting to EC2](06-connecting-to-ec2.md)

---

![User data and IMDS](diagrams/06-user-data-and-imds.drawio.svg)

## User data

> **User data is a script you give to an instance at launch. It runs automatically at the first boot, as the root user.**

```bash
#!/bin/bash
dnf install -y httpd
echo "<h1>MyBank web server</h1>" > /var/www/html/index.html
systemctl enable --now httpd
```

**Key facts**

- It runs **once**, at the **first boot** only (by default). A reboot or a stop/start does **not** run it again.
- It runs as **root**, so you don't need `sudo`.
- It's processed by **cloud-init** on Linux. If something goes wrong, check the log on the instance: `/var/log/cloud-init-output.log`.
- The size limit is **16 KB**. For bigger setups, have the script download a larger script, or use a custom AMI or a configuration tool (Ansible).
- **Never put passwords or secrets in user data.** Anyone who can read the instance's settings can read it. Use **Secrets Manager** or **Parameter Store** plus an IAM role.

**Real-world use:** Auto Scaling groups use user data (in the launch template) so that every new server configures itself without anyone logging in.

---

## Instance Metadata Service (IMDS)

> **IMDS is a special internal web address, `http://169.254.169.254`, that an instance can call to learn about itself.**

It can only be reached **from inside the instance**. Useful information it gives:

| Path | Returns |
|---|---|
| `/latest/meta-data/instance-id` | The instance ID, for example `i-0abc123...` |
| `/latest/meta-data/placement/availability-zone` | The AZ, for example `ap-south-1a` |
| `/latest/meta-data/local-ipv4` | The private IP |
| `/latest/meta-data/public-ipv4` | The public IP (if it has one) |
| `/latest/meta-data/instance-type` | For example `t3.micro` |
| `/latest/meta-data/iam/security-credentials/<role-name>` | **Temporary credentials** of the attached IAM role |
| `/latest/user-data` | The user data script |

This is how the AWS CLI and SDKs on an instance get the **IAM role credentials** automatically.

---

## IMDSv2: use it, and turn off IMDSv1

There are two versions:

- **IMDSv1:** a simple GET request. Easy, but less secure.
- **IMDSv2:** you first get a **session token** with a PUT request, then send the token with every GET request.

```bash
# 1. Get a token (valid for 6 hours here)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# 2. Use the token
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id
```

**Why IMDSv2 matters:** in a **Server-Side Request Forgery (SSRF)** attack, an attacker tricks a vulnerable web app into calling a URL for them. With IMDSv1, they could make the app fetch `169.254.169.254/.../security-credentials/...` and steal the role's credentials. IMDSv2's token requirement blocks most of these attacks. (A large bank data breach in 2019 used exactly this kind of attack against IMDSv1.)

**Best practice:** set **Metadata version: V2 only (token required)** on every instance. Current Amazon Linux 2023 AMIs already launch with IMDSv2 required by default, and you can set an account-level default too.

---

[Previous: EBS](04-ebs-and-instance-store.md) | [Next: Connecting to EC2](06-connecting-to-ec2.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
