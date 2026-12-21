# Amazon EC2 Interview Questions

[Back to EC2](README.md)

Try to answer by yourself first. Then read the short answer.

---

## Basics and lifecycle

**1. What is Amazon EC2?**
A service that gives you resizable virtual servers (instances) in AWS, billed for the time they run.

**2. What do you choose when you launch an instance?**
AMI, instance type, storage (EBS), network (VPC, subnet, security group), key pair and IAM role, and optionally user data.

**3. What happens to the public IP, private IP and data when you stop and start an instance?**
The public IP changes (unless it's an Elastic IP). The private IP stays the same. EBS data is kept. Instance store data and RAM are lost. The instance usually moves to a new host.

**4. Reboot vs stop/start?**
A reboot keeps the same host, IPs and instance store data. A stop/start keeps the EBS data and private IP, but changes the public IP, loses instance store data, and usually moves the instance to new hardware.

**5. Are you billed for a stopped instance?**
Not for compute. You are still billed for its EBS volumes and any Elastic IPs.

**6. What is the difference between a system status check and an instance status check?**
System: a problem with AWS hardware, power or network (fix: stop/start, or auto-recovery). Instance: a problem inside your OS (fix: reboot, or repair the OS configuration).

---

## Instance types

**7. How do you read `c7gn.xlarge`?**
c = compute optimized family, 7 = generation, g = Graviton processor, n = extra network bandwidth, xlarge = size.

**8. Name the main instance families and their uses.**
T burstable, M general purpose, C compute-heavy, R/X memory-heavy (databases, caches), I/D storage-heavy, G/P GPUs (AI, graphics).

**9. What is a burstable instance?**
A T-family instance with baseline CPU that earns credits when idle and spends them to burst. In unlimited mode it can keep bursting for an extra charge.

**10. Why choose Graviton?**
Usually better price-performance and lower energy use. The software must support arm64.

**11. How do you change an instance type?**
Stop the instance, change the type, and start it again. This is vertical scaling and involves downtime.

---

## AMIs and storage

**12. What is an AMI?**
A template with the OS, software and settings to launch instances. It's Regional, and backed by EBS snapshots.

**13. Why use a custom (golden) AMI?**
Faster, more reliable launches with identical servers, which matters for Auto Scaling during traffic spikes.

**14. How do you use an AMI in another Region?**
Copy the AMI to that Region.

**15. What is the difference between EBS and instance store?**
EBS is network storage that persists independently of the instance and supports snapshots. Instance store is physically attached, very fast, but temporary: data is lost on stop, terminate or host failure.

**16. Can you attach an EBS volume to an instance in another AZ?**
No. Take a snapshot and create a new volume from it in the target AZ.

**17. gp3 vs io2 Block Express?**
gp3: general-purpose SSD with a 3,000 IOPS / 125 MiB/s baseline at any size, and IOPS and throughput you can raise separately. io2 Block Express: highest, most consistent IOPS and sub-millisecond latency for critical databases.

**18. Why move from gp2 to gp3?**
gp3 is usually cheaper, and its performance doesn't depend on volume size. The change can be done online with Elastic Volumes.

**19. How do snapshots work?**
Point-in-time backups stored in S3. Incremental: only changed blocks after the first snapshot. Regional, and can be copied across Regions and shared.

**20. You increased an EBS volume from 8 to 20 GiB, but `df` still shows 8 GiB. Why?**
The partition and file system must also be grown in the OS (`growpart`, then `xfs_growfs` or `resize2fs`).

**21. Can you shrink an EBS volume?**
No. Create a smaller volume and copy the data.

**22. How do you encrypt an existing unencrypted volume?**
Snapshot it, copy the snapshot with encryption enabled, then create a new volume from the encrypted copy. Turn on encryption by default to avoid this in future.

---

## User data, metadata and access

**23. What is user data? When does it run?**
A script passed at launch that runs as root at the first boot only (by default), through cloud-init.

**24. What is IMDS? Why IMDSv2?**
The Instance Metadata Service at 169.254.169.254 gives an instance its own details and its IAM role credentials. IMDSv2 requires a session token, which protects against SSRF attacks that steal credentials.

**25. Should you store secrets in user data?**
No. Anyone who can view the instance's attributes can read it. Use Secrets Manager or Parameter Store with an IAM role.

**26. You lost your SSH private key. How do you get in?**
Use EC2 Instance Connect or Session Manager if available. Otherwise stop the instance, detach the root volume, attach it to another instance, add a new public key to `authorized_keys`, and reattach it.

**27. Why is Session Manager considered the most secure way to connect?**
No inbound port 22, no SSH keys, access controlled by IAM, and every session can be logged.

---

## Pricing and placement

**28. Explain the EC2 pricing models.**
On-Demand (no commitment), Savings Plans and Reserved Instances (1 or 3 year commitment, up to 72% off), Spot (spare capacity, up to 90% off, 2-minute interruption warning), Dedicated Hosts and Instances (isolated hardware, for licensing and compliance).

**29. Compute Savings Plans vs EC2 Instance Savings Plans?**
Compute: most flexible, across families, Regions, OS, Fargate and Lambda. EC2 Instance: locked to one family in one Region, with a bigger discount.

**30. What workloads fit Spot?**
Fault-tolerant, interruptible work: batch processing, CI/CD, big data, rendering, stateless containers. Not single databases.

**31. When do you need a Dedicated Host?**
For software licences tied to physical cores or sockets, or compliance rules that need a dedicated physical server.

**32. Explain the three placement group strategies.**
Cluster: close together for low latency (HPC). Spread: each instance on separate hardware, max 7 per AZ per group (critical instances). Partition: groups of racks for distributed systems like Kafka and Cassandra.

**33. When do you need an Elastic IP?**
When a fixed public IP is required, for example partner whitelisting. Usually a load balancer or DNS is the better design.

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
