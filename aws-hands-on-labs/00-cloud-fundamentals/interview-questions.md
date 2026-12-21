# Cloud Computing Fundamentals: Interview Questions

[Back to Cloud Fundamentals](README.md)

Try to answer by yourself first. Then read the short answer.

---

## Cloud basics

**1. What is cloud computing?**
Renting computing resources (servers, storage, databases, networking, software) over the internet, on demand, and paying only for what you use.

**2. What were the main problems with on-premises IT?**
Big up-front cost (CapEx), guessing capacity years ahead, weeks to get a server, running power, cooling and hardware yourself, low server utilization, and difficulty going global.

**3. What are the 5 essential characteristics of cloud computing (NIST)?**
On-demand self-service, broad network access, resource pooling, rapid elasticity and measured service.

**4. What is the difference between CapEx and OpEx?**
CapEx (capital expense) is paying up front for assets like servers. OpEx (operating expense) is paying as you go for what you use. The cloud moves IT spending from CapEx to OpEx.

**5. What is elasticity? How is it different from scalability?**
Scalability is the ability to handle more load by adding resources. Elasticity is doing that **automatically**, both up and down, as demand changes, so you don't pay for idle capacity.

**6. Is the cloud always cheaper than on-premises?**
No. It is more flexible. It saves money only if you right-size, scale down, turn off unused resources and use the right pricing options (Savings Plans, Reserved, Spot).

---

## Virtualization

**7. What is virtualization?**
Creating many virtual machines on one physical machine. Each VM has its own OS and resources, but they share the same hardware.

**8. What is a hypervisor? What are its types?**
Software that creates and runs VMs. Type 1 (bare metal) runs directly on hardware, for example ESXi, Hyper-V, KVM or Nitro. Type 2 (hosted) runs on top of an OS, for example VirtualBox.

**9. Which hypervisor does EC2 use?**
Modern EC2 instances use the AWS Nitro System, a lightweight KVM-based hypervisor plus dedicated Nitro hardware cards. Older instances used Xen.

**10. What is the difference between a VM and a container?**
A VM has its own full guest OS and shares only the hardware. A container shares the host OS kernel and carries only the app and its libraries. Containers are smaller and start in seconds. VMs give stronger isolation.

**11. Name some types of virtualization.**
Server, storage, network, desktop, application, and OS-level (containers).

---

## Service and deployment models

**12. Explain IaaS, PaaS and SaaS with AWS examples.**
IaaS: you rent virtual infrastructure and manage the OS and above (EC2). PaaS: you bring code and the provider runs the platform (Elastic Beanstalk). SaaS: you use a finished app (Gmail, Microsoft 365).

**13. In IaaS, who patches the operating system?**
The customer.

**14. Is AWS Lambda IaaS, PaaS or SaaS?**
It is FaaS (Function as a Service), also called serverless. It is closest to PaaS: you give only the code, and AWS runs everything else.

**15. What is the difference between public, private and hybrid cloud?**
Public: the provider owns shared hardware (AWS). Private: one organization's own cloud infrastructure. Hybrid: on-premises and public cloud connected together, with VPN or Direct Connect.

**16. What is the difference between hybrid cloud and multi-cloud?**
Hybrid = on-premises plus a public cloud. Multi-cloud = more than one public cloud provider.

---

## Security and global infrastructure

**17. Explain the shared responsibility model.**
AWS is responsible for security **of** the cloud (data centers, hardware, hypervisor, network). The customer is responsible for security **in** the cloud (data, IAM, security groups, OS patches on EC2, app code).

**18. An S3 bucket was left public and data leaked. Whose fault is it?**
The customer's. Bucket configuration is the customer's responsibility.

**19. What is the difference between a Region and an Availability Zone?**
A Region is a geographic area (for example Mumbai). An AZ is one or more isolated data centers inside a Region. A Region has multiple AZs.

**20. Why should you deploy across multiple AZs?**
So the app survives the failure of a whole data center. This gives high availability.

**21. How do you choose an AWS Region?**
Compliance (data residency rules), latency (close to users), service availability, and price.

**22. What is an edge location?**
A small AWS site close to users. It caches content for CloudFront and serves DNS for Route 53, so responses are faster.

**23. Can an EBS volume in ap-south-1a attach to an EC2 instance in ap-south-1b?**
No. EBS volumes are AZ-level. To move the data, take a snapshot and create a new volume from it in the other AZ.

**24. Name one global AWS service and one Regional service.**
Global: IAM (also Route 53, CloudFront). Regional: S3 (also VPC, DynamoDB, Lambda).

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
