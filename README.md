# Azure Outage Simulation and Recovery Automation

A rebuild of a project I first created while working as a data centre engineer, using generic scenarios that apply to any data centre. It simulates an outage in Azure, detects it automatically, alerts the team, and points them to a runbook (a step-by-step guide) for what to do next.

## The problem it solves

On solo 12-hour night shifts in a data centre, there was no runbook for what to do if the site lost power (a blackout) or ran on unstable or reduced power (a brownout). The hardest part was not knowing the first step or having a written plan of action. This project exists so that nobody has to work it out alone at 3 AM.

## Background

The original version was built in Azure Cloud Shell using Bash and Bicep, with the runbook in an Azure DevOps Wiki. It was adopted by my team as a template for other emergency scenarios, such as fire events and air handling unit failures.

This repository rebuilds it from scratch as a personal project, with generic scenarios and no employer data, using tools I have learned since: Terraform, Docker, GitHub Actions and Prometheus.

## How the original worked

1. A virtual machine (a computer running in Microsoft Azure) is set up.
2. An alert rule (an Azure Activity Log Alert) watches for the "Deallocate Virtual Machine" event, which triggers when the machine is switched off.
3. Switching the machine off simulates an outage, and the alert fires. It triggers two action groups (lists of who or what gets notified): one sends an in-app notification, and the other starts an automated workflow (a Logic App).
4. The alert passes the details of the incident to the workflow as a small data message (a JSON payload sent over a webhook).
5. The workflow runs two steps in order: it emails the team the details with a link to the runbook, and it saves a record of the incident to cloud storage (Blob storage) so there is a history to look back on.

## What changes in this rebuild

| Area | Original | This rebuild |
|---|---|---|
| Setting things up | Bash and Bicep in Cloud Shell | Terraform. The setup is written down in files so it can be built or removed with one command. |
| Releasing changes | Done by hand from Cloud Shell | GitHub Actions checks every change automatically, and a person approves it before it goes live |
| Alerts | Created by hand in the Azure portal | The same design, written as Terraform files, so it can be recreated exactly and every change is recorded |
| Outage testing | Stopping the machine by hand | A script that causes the outage and checks that the alert really fires |
| What gets switched off | The virtual machine | The virtual machine, and also a small program in a container (Docker) running on it, so that both kinds of failure can be tested |
| Spotting problems | Azure alerts only | Azure alerts plus Prometheus, which checks that the program itself is still working |
| Runbooks | An Azure DevOps Wiki page and a flowchart | Markdown files in this repository, with every edit tracked. The alert email links to them. |

## Why two kinds of monitoring

Azure's Activity Log Alert only notices when someone does something to the machine, such as switching it off. If the program running on the machine crashes while the machine itself stays on, Azure notices nothing wrong.

Prometheus checks the program itself. It asks it on a regular schedule "are you still working?", and treats silence as a warning sign. But if Prometheus runs on the same machine and the machine is switched off, Prometheus goes down with it, so Azure's alert covers that case since it's monitoring the machine. Together the two tools cover both situations.

## The tools used

| Tool | What it is | What it does here |
|---|---|---|
| Azure | Microsoft's cloud platform | Hosts the machine, the alerts, the workflow and the storage |
| Terraform | A tool that builds cloud resources from written descriptions | Creates and removes everything with one command |
| Docker | A way of packaging a program so it runs the same everywhere | Packages the small program that gets switched off in the test |
| GitHub Actions | An automatic checker that runs when code is uploaded | Checks each change and waits for a person to approve it |
| Prometheus | A tool that regularly checks whether programs are still working | Spots when the program stops working, even if the machine is still on |
| Grafana | A tool that draws charts from monitoring data | Shows the program going down and coming back |
| Python and Bash | Scripting languages | Run the outage test |
| Git and GitHub | Tools that record every change to a project | Keep a full history and a public copy of the work |

## Project status

- [x] Project plan and README
- [ ] Infrastructure in Terraform (resource group, network, virtual machine, storage)
- [ ] Containerised service running on the virtual machine
- [ ] Alert rules, action groups and the automated workflow defined as code
- [ ] Outage simulation script and recovery test
- [ ] GitHub Actions pipeline with an approval step
- [ ] Blackout and brownout runbooks in Markdown
- [ ] Prometheus to detect the program failing, with alerts sent through the same workflow
- [ ] Grafana chart showing an outage and the recovery

## Planned structure

    terraform/           infrastructure and alert definitions
    app/                 the containerised service
    scripts/             the outage simulation script
    runbooks/            incident response procedures/steps
    monitoring/          Prometheus and Grafana settings
    .github/workflows/   the automated checks and approval step

## Cost and safety

This runs in a personal Azure subscription on the free tier and credit. Resources are destroyed after each session with terraform destroy, so nothing is left running. No credentials, state files or real company data are stored in this repository.

## Challenges from the original

- Resources such as virtual machines and network interfaces depend on each other, so they had to be created in the right order.
- Activity Log Alerts default to severity 4 (Verbose, the lowest priority), so I added a CRITICAL P1/P2 section to the automated emails to make real outages stand out.

## Known limit

- Powering down a virtual machine simulates a power failure to test detection, notification, recovery, and recording, without reproducing a physical outage.

## What I'm learning

This section will be filled in as each milestone is completed.
