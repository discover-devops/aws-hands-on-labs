# Lab 2: Create a Custom AMI (Golden Image) and Launch a Copy

[Back to EC2 labs](README.md)

## Goal

1. Build a web server, and bake it into a **custom AMI**
2. Launch a **new instance from that AMI**, with **no user data**, and see the software is already there
3. Discover what **should not** be baked into an AMI
4. Clean up correctly: **deregister** the AMI **and delete** its snapshot

![AMI flow](../diagrams/04-ami-flow.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | About 30 minutes |
| Region | `ap-south-1` (Mumbai), default VPC |
| Cost | Two `t3.micro` instances for a short time, plus a small EBS snapshot |

---

## Part 1 - Build the source server

Do [Lab 1](01-launch-web-server.md) **Parts 1, 2 and 3** (security group, launch with user data, test the page). Skip the other parts. Name the instance `mybank-ami-source`.

When the MyBank page loads, note its **Instance ID**: **Source ID = ____________**

Now add something we will look for later. Connect with **EC2 Instance Connect** and run:

```bash
echo "<h2>MyBank build v1 - baked into the AMI</h2>" | sudo tee /var/www/html/version.html
```

Check: `http://<public-ip>/version.html` shows "MyBank build v1".

---

## Part 2 - Create the AMI

1. Select `mybank-ami-source` -> **Actions -> Image and templates -> Create image**.
2. **Image name:** `mybank-web-v1`
3. **Image description:** `MyBank web server with Apache, build v1`
4. **Reboot instance:** leave it **ticked** (the default). AWS stops the OS briefly so the disk is in a clean, consistent state.
5. **Create image**.
6. Go to **EC2 -> Images -> AMIs**. The status is `pending`. Wait until it's **`available`** (a few minutes).
7. Go to **EC2 -> Elastic Block Store -> Snapshots**. A new snapshot was created for the AMI.

> **Teaching point:** an AMI is a **pointer** to one or more EBS **snapshots**, plus settings.

---

## Part 3 - Launch a copy from your AMI

1. **EC2 -> Images -> AMIs** -> select `mybank-web-v1` -> **Launch instance from AMI**.
2. **Name:** `mybank-ami-copy`
3. **Instance type:** `t3.micro`, **Key pair:** Proceed without a key pair
4. **Network settings -> Edit:** default VPC, subnet in **`ap-south-1b`** (a different AZ), auto-assign public IP **Enable**, security group `mybank-ec2-web-sg`
5. **Advanced details -> User data:** leave it **empty**.
6. **Launch instance**.

### Test

When it's running, open:

- `http://<copy-public-ip>/version.html`: shows **"MyBank build v1 - baked into the AMI"**
- `http://<copy-public-ip>/`: the MyBank page loads **immediately**, with no install time

Apache was **already installed and enabled** in the image.

---

## Part 4 - The surprise: what NOT to bake

Look closely at the home page of the **copy**.

- The **Instance ID** is the **Source ID** from Part 1, not the copy's own ID.
- The **AZ** says `ap-south-1a`, but the copy is in **ap-south-1b**.

**Why?** The home page was written **once**, by user data on the **source** instance. We baked that file into the AMI, so every copy shows the old values.

> **Teaching point:** bake the **stable** parts (OS patches, packages, the app) into the AMI. Generate **instance-specific** things (IDs, IPs, hostnames, environment config) **at boot**, with user data or a startup script. This is the golden-AMI rule that Auto Scaling setups depend on.

---

## Part 5 - Optional: copy the AMI to another Region

1. Select `mybank-web-v1` -> **Actions -> Copy AMI**.
2. **Destination Region:** Asia Pacific (Hyderabad) `ap-south-2`.
3. **Copy AMI**.
4. Switch the console to Hyderabad. **EC2 -> AMIs** shows the copy (`pending`, then `available`).

This is how you prepare for **disaster recovery** in a second Region. (Remember to clean it up in Hyderabad too.)

---

## Part 6 - Cleanup (two-step AMI deletion)

1. **Instances** -> terminate `mybank-ami-source` and `mybank-ami-copy`.
2. **AMIs** -> select `mybank-web-v1` -> **Actions -> Deregister AMI**.
3. **Snapshots** -> select the snapshot that belonged to the AMI (check the description, which mentions the AMI ID) -> **Actions -> Delete snapshot**.
4. If you did Part 5, repeat steps 2 and 3 in **Hyderabad**.
5. **Security Groups** -> delete `mybank-ec2-web-sg`, after the instances are terminated.

> **Common mistake:** deregistering the AMI but forgetting the snapshot. The snapshot is still **billed**.

---

## What you proved

- A custom AMI captures the **software and files** of an instance.
- Instances from the AMI start **ready to work**, with no install step.
- **Instance-specific** values must be generated at boot, not baked.
- Deleting an AMI is **two steps**: deregister, then delete the snapshot.

Next: [Lab 3 - EBS volumes and snapshots](03-ebs-volumes-and-snapshots.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
