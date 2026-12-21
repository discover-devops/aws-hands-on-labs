# 2. What is Cloud Computing?

[Back to Cloud Fundamentals](README.md) | [Previous: Life before cloud](01-life-before-cloud.md) | [Next: Virtualization](03-virtualization.md)

---

## Simple definition

> **Cloud computing is renting computing resources (servers, storage, databases, networking, software) over the internet, when you need them, and paying only for what you use.**

You don't buy the hardware. You don't run the data center. A cloud provider like **AWS**, **Microsoft Azure** or **Google Cloud** does that. You just use it.

**Simple comparison:** it is like electricity. You don't build a power plant at home. You plug in, use what you need, and pay the bill at the end of the month.

---

## The 5 essential characteristics (NIST definition)

The US National Institute of Standards and Technology (NIST) defines cloud computing with 5 essential characteristics. If a service does not have these, it is not really "cloud".

![Cloud characteristics](diagrams/03-cloud-characteristics.drawio.svg)

| Characteristic | Simple meaning | AWS example |
|---|---|---|
| **On-demand self-service** | You create resources yourself, any time, without calling anyone | Launch an EC2 instance from the console in 2 minutes |
| **Broad network access** | You reach it over the network from any device | Console, CLI, mobile app, API calls from anywhere |
| **Resource pooling** | The provider's huge hardware pool is shared by many customers, safely isolated | Your EC2 instance and another company's may run on the same physical host |
| **Rapid elasticity** | Scale up or down quickly, often automatically | Auto Scaling adds 10 servers during an IPL match and removes them after |
| **Measured service** | Usage is measured, and you pay for what you use | EC2 is billed per second, S3 per GB stored |

---

## What did the cloud change?

Go back to the problems from topic 1. The cloud fixes each one.

| Before cloud (on-premises) | With cloud |
|---|---|
| Weeks to get a server | **Minutes** |
| Big money up front (**CapEx**) | Pay as you go (**OpEx**: operating expense) |
| Guess capacity for 5 years | Scale up and down **when you need it** |
| Run power, cooling and hardware yourself | The provider runs the data centers |
| New country = new data center | Pick another **Region** in a few clicks |
| Idle servers waste money | **Turn them off** and stop paying |

### The 6 advantages of cloud computing (as AWS describes them)

1. **Trade fixed expense for variable expense.** Pay only when you use it, instead of buying servers up front.
2. **Benefit from massive economies of scale.** AWS buys hardware for millions of customers, so the price per unit is lower than you could get alone.
3. **Stop guessing capacity.** Scale up or down based on real demand.
4. **Increase speed and agility.** New resources in minutes, so teams can try ideas quickly.
5. **Stop spending money running and maintaining data centers.** Focus on your product, not on cooling and cables.
6. **Go global in minutes.** Deploy your app in other Regions close to your users.

### Real-world examples

- **Live sports streaming:** During a big cricket match, viewers can jump from a few lakh to crores within minutes. With the cloud, the platform adds thousands of servers for the match and removes them afterwards. On-premises, they would have to own those servers all year.
- **Startups:** A new startup can launch on AWS with almost no up-front cost, and grow as users come. Many of today's big Indian apps started this way.
- **Netflix:** It runs its streaming platform on AWS, across many Regions, and scales up every evening when people start watching.

---

## Cloud is not always cheaper

Be honest with yourself and with interviewers. The cloud is **flexible**. It is not automatically **cheap**.

- If you leave big servers running 24x7 and never turn them off, the bill can be higher than on-premises.
- You save money by **right-sizing**, **auto scaling**, **turning things off** and using pricing options like Reserved Instances, Savings Plans and Spot.

---

[Previous: Life before cloud](01-life-before-cloud.md) | [Next: Virtualization](03-virtualization.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
