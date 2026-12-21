# 4. Cloud Service Models: IaaS vs PaaS vs SaaS

[Back to Cloud Fundamentals](README.md) | [Previous: Virtualization](03-virtualization.md) | [Next: Deployment models](05-deployment-models.md)

---

## Context

"Using the cloud" can mean very different things:

- Renting a **raw server** and installing everything yourself
- Uploading your **code** and letting the provider run it
- Just **using a finished app** in your browser

These are the 3 main **service models**. The difference is simple: **who manages which layer**.

---

## The stack: who manages what?

Every application needs these layers, from the bottom (hardware) to the top (your app).

![IaaS PaaS SaaS](diagrams/07-iaas-paas-saas.drawio.svg)

Blue = **you** manage it. Orange = the **cloud provider** manages it.

| Layer | On-premises | IaaS | PaaS | SaaS |
|---|---|---|---|---|
| Applications | You | You | You | Provider |
| Data | You | You | You | Provider |
| Runtime | You | You | Provider | Provider |
| Middleware | You | You | Provider | Provider |
| Operating System | You | You | Provider | Provider |
| Virtualization | You | Provider | Provider | Provider |
| Servers | You | Provider | Provider | Provider |
| Storage | You | Provider | Provider | Provider |
| Networking | You | Provider | Provider | Provider |

**Rule to remember:** as you move from left to right, **you manage less** and **you control less**.

---

## IaaS: Infrastructure as a Service

> **You rent the basic building blocks: virtual servers, storage and networks. You manage everything from the OS upwards.**

- **You manage:** OS, patches, runtime, app, data
- **Provider manages:** physical servers, storage, network, virtualization
- **AWS examples:** **EC2**, EBS, VPC
- **Other examples:** Azure Virtual Machines, Google Compute Engine
- **Choose it when:** you need full control, for example a special OS setting, custom software, or moving an existing app "as is" (lift and shift)

**Real-world example:** A company moves its old on-premises Java app to the cloud without changing the code. It runs the app on EC2, exactly like before, but without owning any hardware.

---

## PaaS: Platform as a Service

> **You bring your code. The provider runs the platform: servers, OS, runtime and scaling.**

- **You manage:** your application code and your data
- **Provider manages:** everything else, including OS patching and the runtime
- **AWS examples:** **AWS Elastic Beanstalk**. Managed services like **Amazon RDS** are similar in spirit: you use the database, and AWS patches and runs it.
- **Other examples:** Heroku, Google App Engine, Azure App Service
- **Choose it when:** developers want to focus on code, not servers

**Real-world example:** A small startup team of 3 developers uploads its Python app to Elastic Beanstalk. AWS creates the servers, the load balancer and auto scaling. The team never logs in to a server.

---

## SaaS: Software as a Service

> **You just use a finished application over the internet. The provider runs everything.**

- **You manage:** only your own data and user settings
- **Provider manages:** everything, including the app itself
- **Examples:** Gmail, Microsoft 365, Zoom, Salesforce, Netflix (for the viewer)
- **Choose it when:** you need a ready tool, not something to build

**Real-world example:** When you open Gmail, you don't think about servers, databases or patches. You just send email. That is SaaS.

---

## Bonus: FaaS / Serverless

> **You write a small function. It runs only when an event happens. There are no servers to manage at all, and you pay per execution.**

- **AWS example:** **AWS Lambda**
- **Real-world example:** A user uploads a photo to S3, and a Lambda function makes a thumbnail automatically, within milliseconds.

"Serverless" does not mean there are no servers. It means **you don't see or manage them**.

---

## Quick comparison

| | IaaS | PaaS | SaaS |
|---|---|---|---|
| You get | Virtual hardware | A platform to run your code | A finished app |
| Control | Highest | Medium | Lowest |
| Effort for you | Highest | Medium | Lowest |
| Who uses it | System admins, DevOps, architects | Developers | End users, business teams |
| Example | EC2 | Elastic Beanstalk | Gmail, Microsoft 365 |

---

[Previous: Virtualization](03-virtualization.md) | [Next: Deployment models](05-deployment-models.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
