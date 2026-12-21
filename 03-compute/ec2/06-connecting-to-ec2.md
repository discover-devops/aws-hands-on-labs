# 6. Connecting to EC2: SSH Key Pairs, EC2 Instance Connect and Session Manager

[Back to EC2](README.md) | [Previous: User data and metadata](05-user-data-and-metadata.md) | [Next: Pricing models](07-pricing-models.md)

---

![Connect options](diagrams/07-connect-options.drawio.svg)

## Option 1: SSH with a key pair (the classic way)

A **key pair** has two parts:

- The **public key**, which AWS puts on the instance (in `~/.ssh/authorized_keys`)
- The **private key** (`.pem` file), which you download **once** and keep safe

```bash
chmod 400 mybank-key.pem
ssh -i mybank-key.pem ec2-user@<public-ip>
```

| AMI | Default user name |
|---|---|
| Amazon Linux | `ec2-user` |
| Ubuntu | `ubuntu` |
| Red Hat | `ec2-user` |
| Debian | `admin` |

**Needs:** port **22** open in the security group (ideally only from your own IP), a public IP (or a VPN or bastion), and the private key file.

**Risks:** keys get lost, shared or copied around, and port 22 is open to attack. If you lose the private key, AWS can't give it back to you.

For **Windows** instances, you use the key pair to **decrypt the Administrator password**, and then connect with **RDP** (port 3389).

---

## Option 2: EC2 Instance Connect (easiest for labs)

- Click **Connect** in the console, and a terminal opens **in your browser**.
- AWS pushes a **temporary SSH public key** (valid for 60 seconds) to the instance, so you don't need to manage a `.pem` file.
- Access is controlled by **IAM** permissions.
- Needs port 22 open from the **EC2 Instance Connect IP range** (use the prefix list `com.amazonaws.<region>.ec2-instance-connect` in the security group) and a public IP.
- Pre-installed on Amazon Linux and recent Ubuntu AMIs.

## Option 3: EC2 Instance Connect Endpoint (private subnets)

- Reach instances in **private subnets**, with **no public IP** and **no bastion host**.
- You create one endpoint in the VPC, and connect through it from the console or the CLI.
- We used this in the [VPC lab](../../02-networking/vpc/lab/01-build-custom-vpc.md).

## Option 4: AWS Systems Manager Session Manager (best for production)

- **No inbound port 22 at all**, and no SSH keys.
- The **SSM Agent** on the instance connects **out** to Systems Manager. (It's pre-installed on Amazon Linux, Ubuntu and Windows AMIs.)
- The instance needs an **IAM role** with the `AmazonSSMManagedInstanceCore` policy, plus outbound access to Systems Manager (through a NAT Gateway or VPC interface endpoints).
- Every session can be **logged** to CloudWatch Logs or S3 for auditing.
- Access is controlled by **IAM**.

---

## Which one to use?

| Situation | Best choice |
|---|---|
| Learning labs, quick checks | **EC2 Instance Connect** |
| Private instance, quick access | **EC2 Instance Connect Endpoint** |
| Production servers, audit required | **Session Manager** |
| Automation tools that need SSH (for example Ansible) | **Key pair**, with port 22 open only from trusted IPs |

**Real-world example:** Banks and fintech companies often **forbid port 22** in production entirely. Engineers use Session Manager, and every command they type is recorded for the auditors.

---

[Previous: User data and metadata](05-user-data-and-metadata.md) | [Next: Pricing models](07-pricing-models.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
