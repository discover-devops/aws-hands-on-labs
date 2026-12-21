# AWS VPC Interview Questions

[Back to VPC](README.md)

Try to answer by yourself first. Then read the short answer.

---

## Basics

**1. What is a VPC?**
A logically isolated private network in one AWS Region, where you control the IP range, subnets, routing, gateways and firewalls.

**2. Is a VPC Regional or global? What about a subnet?**
A VPC is Regional and spans all AZs in the Region. A subnet is in exactly one AZ.

**3. What VPC sizes are allowed?**
An IPv4 CIDR block from /16 (65,536 IPs) to /28 (16 IPs).

**4. How many usable IPs are in a /24 subnet? Why?**
251. AWS reserves 5 in every subnet: network address, VPC router, DNS, one for future use, and broadcast.

**5. What is the difference between the default VPC and a custom VPC?**
The default VPC is created by AWS in every Region with CIDR 172.31.0.0/16, a public subnet in every AZ and an attached IGW. A custom VPC has only what you create. Real projects use custom VPCs.

**6. Why does CIDR planning matter?**
Overlapping CIDRs can't be peered or routed together, and the main CIDR is hard to change later.

---

## Routing and gateways

**7. What makes a subnet public?**
Its route table has a route `0.0.0.0/0 -> Internet Gateway`. The name doesn't matter.

**8. What does the "local" route do?**
It lets all subnets in the VPC reach each other. It's added automatically and can't be removed.

**9. If two routes match a destination, which one is used?**
The most specific one (the longest prefix).

**10. How many Internet Gateways can a VPC have?**
One.

**11. An EC2 instance in a public subnet can't be reached from the internet. What do you check?**
IGW attached, route `0.0.0.0/0 -> IGW` on the subnet's route table, a public IP or Elastic IP on the instance, a security group allowing the port, a NACL allowing the traffic (inbound and the ephemeral return ports), and the OS firewall and app actually listening.

**12. What does a NAT Gateway do?**
It lets instances in private subnets start outbound connections to the internet, while blocking inbound connections started from the internet.

**13. Where do you place a zonal NAT Gateway? Why?**
In a public subnet, because it needs a route to the Internet Gateway.

**14. How do you make NAT highly available?**
One zonal NAT Gateway per AZ, with each private subnet routing to the NAT in its own AZ. Or use a regional NAT Gateway, which expands across AZs automatically.

**15. NAT Gateway vs NAT instance?**
NAT Gateway: managed by AWS, scales automatically, highly available. NAT instance: an EC2 instance you manage, patch and scale yourself. The NAT Gateway is the standard choice.

**16. What is an Elastic IP?**
A static public IPv4 address you keep until you release it. It is charged per hour, attached or not.

---

## Security

**17. Security group vs NACL?**
SG: instance level, stateful, allow rules only, all rules evaluated. NACL: subnet level, stateless, allow and deny rules, evaluated in number order (first match wins).

**18. What does "stateful" mean?**
Return traffic for an allowed request is allowed automatically, with no extra rule.

**19. Why must NACLs allow ephemeral ports?**
Because NACLs are stateless. Replies go back to the client's random high port (roughly 1024 to 65535), so those outbound ports must be allowed explicitly.

**20. How do you block one bad IP address?**
With a NACL deny rule. Security groups can't deny.

**21. How do you allow only the load balancer to reach the app servers?**
In the app servers' security group, allow the app port with the load balancer's security group as the source.

**22. How do you connect to a private instance without a bastion host?**
EC2 Instance Connect Endpoint, or AWS Systems Manager Session Manager.

---

## Connectivity

**23. What is VPC peering? What are its limits?**
A private 1-to-1 connection between two VPCs (same or different account or Region). CIDRs can't overlap, it's not transitive, no edge-to-edge routing, and routes are needed on both sides.

**24. A is peered with B, and B is peered with C. Can A reach C?**
No. Peering is not transitive. Create a direct A-C peering, or use a Transit Gateway.

**25. When do you use Transit Gateway instead of peering?**
When you have many VPCs, need transitive routing, need to share VPN or Direct Connect with many VPCs, or want central routing control and segmentation.

**26. How many peering connections for a full mesh of 10 VPCs?**
45, from n x (n - 1) / 2.

**27. Gateway endpoint vs interface endpoint?**
Gateway: S3 and DynamoDB only, works through a route table entry, free. Interface: most AWS services, an ENI with a private IP in your subnet, has a security group, charged hourly and per GB.

**28. Private servers upload large amounts of data to S3 through a NAT Gateway, and the bill is high. What do you do?**
Add an S3 gateway VPC endpoint. S3 traffic then bypasses the NAT Gateway for free.

**29. How do you connect your office data center to a VPC?**
Site-to-Site VPN (encrypted over the internet, quick to set up) or AWS Direct Connect (a dedicated private line, consistent performance). Often both, with VPN as a backup.

**30. What are VPC Flow Logs?**
Logs of IP traffic going to and from network interfaces in your VPC (accepted and rejected), sent to CloudWatch Logs or S3. Used for troubleshooting and security analysis.

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
