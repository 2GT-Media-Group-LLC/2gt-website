---
layout: post
title: "I'm Ripping Out UniFi for MikroTik. Here's Why!"
date: 2026-12-10
categories: [Networking, Homelab]
tags: [Mikrotik, MikroTikManager, UniFi, Ubiquiti, RouterOS, CAPsMAN, WiFi, VLANs, OpenSource, SelfHosted, Sponsored]
description: "I built MikroTik Manager, and I've been running UniFi at home the whole time. Not anymore. I ripped out every UniFi switch and AP, replaced them with MikroTik, and managed all of it with MTM. No WinBox, no CLI. Here's how it went."
banner:
  image: https://img.youtube.com/vi/bK3H1Whfl-w/maxresdefault.jpg
  opacity: 0.618
---

![](//youtu.be/bK3H1Whfl-w)

I built **MTM**, a MikroTik network management platform that people all over the world are running on their production networks. And this whole time, I've been running **UniFi** at home.

Yeah, I know.

Not anymore. Every UniFi switch and AP in my house came out, MikroTik went in, and my software is the only thing managing it. **No WinBox. No CLI.** If it breaks, I fix it in the code.

Time to eat my own dog food.

---

Hey there homelabbers, self-hosters, IT-pros, and engineers. Rich here!

I've said it probably a million times by now: **MikroTik makes fantastic hardware.** It's affordable and it's fast as hell. You can get a 400-gig switch for $1,295. And in my experience, their gear is as reliable as anything I've ever run.

Where MikroTik falls on its face is **management**. There's no single pane of glass, and no friendly, safe or easy way to manage all your devices in one place. So I built the thing I wanted, [open-sourced it]({% post_url 2026-04-13-mikrotik-manager-open-source-release %}), and since April a bunch of great humans from around the world have helped shape it into what it is today.

## Disclosure

A few months after MTM launched, **MikroTik** reached out, and I floated the idea for this project. I figured they'd say, "That's cool, but no thanks." Instead, they were stoked, and they sent me **a lot of the gear in this post**. They're not paying me, and they don't expect a damn thing in return. But free gear is free gear, so the video is marked as sponsored. (The access points I bought myself.)

Honestly? I think they're just as curious as you are to see whether this blows up in my face.

Here's the plan: a quick look at what MTM has become, the UniFi gear coming out, the MikroTik gear going in, and then a tour of my new network. Along the way, we'll find out whether what I built actually survives, and what I learned.

---

## What Is MikroTik Manager?

Short version: **MTM is a self-hosted control plane for your entire MikroTik fleet.** Routers, switches and APs, all from one web interface. It runs in Docker on your own hardware, and nothing leaves your network.

The first commit was in April, after the video MTM was spawned from. **Stable 1.0** landed November 1st, after more than 130 betas. **Stable 1.1** went live on November 30th. For this project I ran **1.2 beta**, which may very well be stable by the time you read this.

### Built So You Can't Lock Yourself Out

There are plenty of tools that can *show* you a MikroTik network, and I've seen a ton of other vibecoded dashboards and monitoring tools out there. What makes MTM different is the effort that's gone into making one management system that gives you all the features you want *and* keeps you from breaking your network or locking yourself out.

That's a real problem with RouterOS. It applies every change instantly. No transaction, no "you sure about that?", and no rollback. MikroTik's own bridge VLAN documentation literally warns you that turning on VLAN filtering might lock you out of the device. That's the problem I built MTM around, and it has three layers of protection:

1. **[Change Guard](https://2gt-media-group-llc.github.io/mikrotik-manager/latest/change-guard/).** This is the big one. Before a risky change, the device saves a restore point and arms its own revert. If MTM can't reach it afterward on a fresh connection, the device rolls itself back. Your device recovers, and nobody has to drive to the site.
2. **Lockout prediction.** Before you hit apply, MTM simulates your change against the live device and tells you if you're about to cut yourself off, and why, down to the port and VLAN. If it predicts a lockout, it refuses.
3. **Config Health.** It finds settings RouterOS *accepted* and then quietly never applied.

### What's New in 1.1 and the 1.2 Beta

There's way more than I can cover without this turning into a changelog, so here's what I think matters most:

- **Firewall zones.** This is the big one. Group your interfaces into zones, set what can talk to what in a matrix, and MTM writes and maintains the RouterOS rules for you. Expand **Show RouterOS rules** sometime and look at everything it wrote so you didn't have to. There are presets for home, office with guest Wi-Fi, management networks and DMZ. If you're coming from UniFi, you'll appreciate this one.
- **Security got a lot of love.** A ban-after-failed-logins feature that works like fail2ban, straight from RouterOS's own logs. Block a client for an hour, a day, a week, or for good. And you can change the password MTM uses on *every* device at once, and it tests the new one before saving anything.
- **A rebuilt topology map.** A tiered layout with the gateway on top, then core, access and APs. Port labels on links, a compact view, and export to PNG or SVG. There's even a **view-only topology account**, so you can throw it up on a NOC screen if you're running this in production.
- **Traffic by application.** Traffic now names what your network is actually doing: YouTube, Netflix, Zoom, Steam, Microsoft 365 and over 50 more, with who's using each and where it's going. It's best effort, since RouterOS can't see inside your connections, but it's damn good for a router that doesn't do DPI. Every device also gets a **Graphs** tab with every chart on one time range.
- **Connecting sites.** MTM can build a **site-to-site IPsec tunnel** between two routers for you, put routers on a **ZeroTier** network, and turn on MikroTik's own **Back To Home** VPN across your fleet, with per-user configs and QR codes.
- **Creature comforts.**
  - Alerts understand dependencies, so when a switch dies you get one alert, not one for every device behind it.
  - You can restore just *part* of a backup without duplicating anything that's already there.
  - You can open a RouterOS support file right in your browser, without it going anywhere.
  - The whole UI got tighter, with compact rows and a cleaner sidebar.

It scales, too. One user was polling **126 devices** and hitting timeouts, so he profiled it and fixed the bottlenecks himself, one at a time. Database CPU went from around **365% down to 13%**.

### The Real Story

Honestly, this is the real story of MTM. Go look at the thank-you list in the [release notes](https://2gt-media-group-llc.github.io/mikrotik-manager/latest/release-notes/). **Twenty-two people** have leaned in with code, ideas, issues and more. Ron asked for basically the entire firewall zones feature and tested nearly every beta. Aziz is behind the new topology map and the Graphs tab. Steven, Kevin and a bunch more sent code. MTM has also had an outside security review, and the fixes are published as advisories. (I wrote more about the 1.1 crew in the [1.1 announcement]({% post_url 2026-11-21-mikrotik-manager-1-1-release-candidate %}).)

All of that support made me realize this stopped being just *my* project a long time ago.

Alright. Enough about the software. Let's look at the gear.

---

## The UniFi Network: What's Going Out

Here's how my all-UniFi network was laid out, top to bottom:

- **Edge firewall: UniFi EFG** (Enterprise Fortress Gateway), sitting right below my ISP. This is the one piece that's **staying**. More on that in a second.
- **Core: USW Pro Aggregation.** I call it my core switch because everything aggregates back up into it. It's being replaced by a **MikroTik CCR2216**, with twelve 25-gig ports and two 100-gig ports. That's fewer physical ports than the Pro Agg, but I never needed that many, and the Pro Agg was mostly 10-gig SFP+ anyway.
- **Top of rack: USW Enterprise 24 PoE.** This is the fullest switch in my network. It's where all the miscellaneous IPMIs, IoT devices and cameras plug in, so it needs PoE. I need more than 24 ports, so I landed on the **MikroTik CRS354**: 48 ports and a 700-watt PoE budget. It doubles my port count and easily covers all my PoE needs.
- **Garage and first floor: UniFi U6 LR** access point, replaced by one of two **MikroTik cAP ax** APs.
- **My wife's office: UniFi US 8 60W**, replaced by a **MikroTik RB5009UPr**. Hanging off it are a UniFi **in-wall HD** AP, replaced by a **MikroTik wAP ax** I already owned, and a **U7 Pro XG** AP, replaced by the second **cAP ax**.
- **Workbench: USW Flex Mini** (feeding my NVR and my Prusa 3D printer), replaced by a **MikroTik CRS310**.
- **Studio: US 8 60W and US 8**, replaced by an **RB5009UPr** and a **CRS310**.

### The Full Swap

| Location | Out (UniFi) | In (MikroTik) |
| --- | --- | --- |
| Edge firewall | EFG | *EFG (staying)* |
| Core | USW Pro Aggregation | CCR2216-1G-12XS-2XQ |
| Top of rack | USW Enterprise 24 PoE | CRS354-48P-4S+2Q+RM |
| Office | US 8 60W | RB5009UPr+S+IN |
| Workbench | USW Flex Mini | CRS310-8G+2S+IN |
| Studio | US 8 60W, US 8 | RB5009UPr+S+IN, CRS310-8G+2S+IN |
| Access points | U6 LR, U7 Pro XG, IW HD | cAP ax (x2), wAP ax |

It's not a straight speed upgrade everywhere. My **top-of-rack switch goes from twelve 2.5-gig ports to gigabit copper**. But that switch is IPMI, IoT and cameras, and none of that needs more than a gig. Anything that does gets an SFP+ cage with a multi-gig RJ45 module, for up to 10 gig.

What I *do* get:

- **Double the ports** and almost **double the PoE budget** in the rack
- **Native 25-gig in the core** for every server
- **2.5-gig on my workbench and in the studio**, where it actually matters

### Before You Hit the Comments

**"Why are you keeping the EFG if you're 'fully moving to MikroTik'?"** Because MikroTik doesn't make a dedicated firewall product. Every RouterOS device has firewall functionality built in, and it works great. Hell, zone-based firewall management is one of the headline features of MTM 1.1! But I want a single, dedicated firewall at my edge. Call me old-fashioned. **MikroTik, if you're listening: make one!**

**"Wait, you're giving up Wi-Fi 7?"** Yep. My UniFi Wi-Fi was a mix of Wi-Fi 5, 6 and 7, and I'm replacing all of it with **Wi-Fi 6** MikroTik APs. That gets rid of Wi-Fi 5, but I lose Wi-Fi 7, because MikroTik doesn't have a Wi-Fi 7 AP available in the US right now that suits my needs. Huge bummer, but I'll survive. The day they ship a ceiling- or wall-mounted Wi-Fi 7 AP, I'll swap it in.

---

## Rip and Replace

I started at the edges and worked my way in:

1. **My wife's office first**, because if that goes down mid-workday, I'm a dead man.
2. **The studio.**
3. **My office.**
4. **Top of rack.**
5. **The core, last**, because that's the one that takes the whole house down.

I'd pre-configured every switch, so all I had to do was swap port for port and power it up. I'm thankful to say it all went smoothly. The internet was flowing again shortly afterward, and my family didn't run me out of town with torches and pitchforks.

## No WinBox, No CLI: Adopting a New Device

The big promise of this project was doing the *entire* change without touching any of the traditional MikroTik tools. No WinBox, no SSH, no The Dude. Just MTM, start to finish. So let's rewind and walk through adopting one of these switches, an **RB5009UPr**.

Here's the annoying thing about new MikroTik gear: every device ships with a default static IP of **192.168.88.1**. That means you either use WinBox for initial setup, or spin up a 192.168.88.x subnet just to reach the device's web UI. MTM gets around that by **using another MikroTik device on your network as a proxy**.

The adoption flow looks like this:

1. **Discover it.** Power on the new device and head to **Devices → All Devices**. Discovery runs automatically on a timer, but you can hit **Discover** to force it. The new device shows up below the device list with its default name, "MikroTik."
2. **Click Adopt Device.**
3. **Pick a proxy device.** Choose an existing MikroTik that will add a temporary interface on the 88.x subnet so MTM can push the config through. I used my switch named 2GT-NW-BigSwitch.
4. **Enter the first-time password.** It's unique to each device, and it's on the sticker on the bottom and on the paper insert in the box.
5. **Set the network config.** This is where MTM's guardrails show up again. When I typed in an IP address for the device, MTM flagged that the address was **already in use** on my network. Bad IP fixed, I entered the gateway and left the management VLAN blank.
6. **Name it and adopt.** I named it 2GT-NW-KOFFICE, left the box checked to purge the old default address config, and hit **Adopt Device**. MTM pushes the configuration, the window closes, and the new device shows up in the list.

Getting adoption working early in development was a huge task, because MikroTik makes it *so* difficult to reach a brand-new device. If you're not a seasoned MikroTik user, it's downright impossible without downloading WinBox and fumbling your way through. I'm pretty pleased with this workflow, especially since the goal has always been to be as simple as UniFi and Meraki.

## Setting Up VLANs and Ports

A freshly adopted switch has no VLANs, and it needs them to work on my network. Here's what that takes in MTM:

**Turn on VLAN filtering.** On the **Bridges** tab, go to VLAN filtering and click **Turn on**. (Remember, that's the exact setting MikroTik's docs warn can lock you out. This is where Change Guard and lockout prediction earn their keep.)

**Copy VLANs from an existing switch.** On the **VLANs** tab, you could click **Add VLAN** and create each one by hand. But that doesn't make much sense on an established network with VLANs already in use. Instead:

1. Click **Copy from Switch** and pick a switch to copy from. I used my top-of-rack switch.
2. MTM shows every VLAN active on that switch. Uncheck any you don't want. I kept them all.
3. Click **Assign Ports**. You can add the new switch's ports to each VLAN right here, but I prefer doing that from the Ports tab, so I left them alone.
4. Click **Review Plan** to see a summary of exactly what's about to be applied, then apply it. Done. Easy-peasy!

**Configure ports.** The **Ports** tab shows a drawn faceplate of the switch. Double-click a port to configure it. For my first port, I went to **VLAN Configuration**, set **Mode** to **Access** (an untagged native port), and picked VLAN 1212, my client VLAN, as the native VLAN. Click **Apply** and you're done.

---

## The Wi-Fi Wall: Why CAPsMAN Didn't Work

Then I hit a wall pretty quickly, and that wall was wireless.

Out of the box, MTM lets you configure wireless on each AP individually. That's fine with one AP. Once you have more, you're doing a lot of duplicate work on every AP in your network.

MikroTik's answer to that is **CAPsMAN**, a controller-based approach: you set up a CAPsMAN controller, and every AP that joins it magically gets your wireless config. MTM can create and configure CAPsMAN controllers, so I tried it. And once again, I found that MikroTik's approach was counterintuitive and wasn't going to work for me. I ran into four problems:

1. **SSID VLANs don't work on APs with VLAN filtering on.** The controller sets the SSID's VLAN, but because my APs' bridges filter VLANs, all the Wi-Fi traffic went out untagged on the bridge's default VLAN. Fixing that would mean reworking every AP's bridge, which is not something I want MTM doing.
2. **A controller can't manage its own radios.** MikroTik's docs say a controller can't run its own radios as one of its own APs. Forcing it with radio provisioning worked, but it wiped the radio's settings and its extra SSIDs. On an AP that was already provisioned, I lost all my configuration and had to rebuild it from backups. MTM's wizard now sets the controller up as controller-only.
3. **Legacy CAPsMAN is hard to undo.** The older, pre-wifi-package CAPsMAN has no way to *clear* a setting, so switching an AP back to both bands failed for me. I fixed that in a later release, and made already-joined radios pick up rule changes. But it was fragile ground.
4. **It's a single point of failure.** Everything depends on the CAPsMAN controller. And MTM already talks to every AP directly, so why not just have MTM manage them?

### So I Built Site Wi-Fi

So I said, screw it. I'm going to build this the way you'd expect from UniFi, Meraki or Juniper. And **[Site Wi-Fi](https://2gt-media-group-llc.github.io/mikrotik-manager/1.2/site-wifi/)** was born.

- **Define a site's SSIDs once**: name, password, band and VLAN. MTM writes them to every AP in that site as plain local SSIDs, no matter which Wi-Fi package the AP runs.
- **No controller to depend on.** If MTM goes down, your Wi-Fi keeps running.
- **VLANs just work**, even on APs that filter VLANs on their bridge, which is the exact thing CAPsMAN choked on.
- **It only adds.** MTM never touches SSIDs that are already there, so you won't wipe out any special configs you've made.
- **It's careful.** Each AP is written one at a time under Change Guard, and it stops at the first failure.

And if you still want real CAPsMAN, the wizard is still there, now with fixes for all the pain I just described.

---

## A Tour of the New Network

With everything swapped, here's my network, fully under MTM:

- **The dashboard** is my new single pane of glass, with every MikroTik device in the house in one place.
- **The topology map** is the one that got me. For months, with a mix of UniFi and MikroTik, I had to draw a lot of these links by hand because MTM couldn't see through the UniFi gear. As the UniFi came out and the MikroTik went in, **the map drew itself.** Every switch, every AP and every link, right where it belongs.
- **Site Wi-Fi** has all three APs running the same SSIDs, and **Clients** shows every client and which AP and port it's on.
- **Traffic** shows what my network is actually doing, and the **Firmware** page shows every device's firmware in one place.

Honestly? I'm a little shocked I built this. It does practically everything my UniFi setup did. I can proudly say I'm eating my own dog food!

## The Verdict: Did It Survive?

I started out by asking whether MTM would actually survive once all this was deployed and I was off UniFi. I adopted, configured and deployed all my new MikroTik gear without ever launching WinBox, touching the CLI, or doing some elaborate IP-addressing dance to reach a device.

**So the short answer is a resounding yes!**

Is it perfect? No:

- I had to build a whole site-wide SSID feature that didn't exist, because CAPsMAN kinda sucks, in my opinion.
- I found a ton of little annoyance bugs along the way.
- I'm still waiting on MikroTik for Wi-Fi 7.

None of that is a deal breaker, and I fixed all of it.

There's still lots of polish to do, especially on the GUI, to match the maturity of UniFi, Meraki and the rest. They've been at it for many years, and I'm about eight months in. **If there are any gifted UI/UX people out there who want to lean in, I'll definitely listen!**

I had this wild feeling during the deployment, watching this thing come alive. When I started building MTM, I had exactly two MikroTik devices: a small 8-port 10-gig switch that Branden gave me back in the day, and one access point. That was it. I built basically all of 1.0 on those two boxes. So for months I had features I knew *should* work but couldn't actually see working, because I didn't have the pieces. Watching that topology draw itself was a stunning moment where I saw the vision come alive. I'm still blown away by how mature and complete MTM has become.

So thank you to MikroTik for the gear, and to the developers, testers and helpers around the world who've made this thing a reality.

## Try MTM Yourself

If you have MikroTik gear, give MTM a try and tell me how it works for you. And if you thought UniFi was the only way to get that self-hosted, glorious single pane of glass, go get yourself some MikroTik gear and give MTM a shot.

- **GitHub:** [MikroTik Manager](https://github.com/2GT-Media-Group-LLC/mikrotik-manager)
- **Docs and release notes:** [2gt-media-group-llc.github.io/mikrotik-manager](https://2gt-media-group-llc.github.io/mikrotik-manager/latest/)

If 1.2 isn't stable yet when you read this, grab the beta image to get everything shown here. There's a lot more in store for MTM, so keep an eye on the channel. I'll do an update in a few months on how it's gone.

### The Gear

*Heads up: 2GT participates in the Amazon Affiliates program, so we may earn an affiliate commission on any purchase made through these links.*

- **Core:** [MikroTik CCR2216](https://link.amazon/B0jkHN5t6)
- **Top of rack:** [MikroTik CRS354](https://link.amazon/B0cp84o1i)
- **Office switches:** [MikroTik RB5009UPr](https://link.amazon/B0hcZ8nRa)
- **Edge switches:** [MikroTik CRS310](https://link.amazon/B01mZ4T7Z)
- **Ceiling APs:** [MikroTik cAP ax](https://link.amazon/B0bPc4ULL)
- **Wall AP:** [MikroTik wAP ax](https://link.amazon/B0hbbN72i)

As always, a huge thank you to my Patreon supporters and YouTube Members for making projects like this possible. And come join the Discord community to chat with me and a bunch of like-minded homelabbers, geeks and nerds. See you on the next one!
