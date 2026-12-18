# Security Policy

This repository is the source for the 2GuysTek website, a static Jekyll site
built on the [`jekyll-theme-yat`](https://github.com/jeffreytse/jekyll-theme-yat)
theme. It has no server-side application, user accounts or database. Even so,
we take reports seriously: problems in templates, embedded content, the build
pipeline or the deployment configuration can still affect visitors.

## Supported versions

Only the current `main` branch and the site that is live now are supported.
We don't backport fixes to older commits or tags.

| Version            | Supported |
| ------------------ | --------- |
| `main` / live site | Yes       |
| Anything older     | No        |

## Reporting a vulnerability

**Please don't open a public issue, pull request or discussion for a security
problem.**

Report it privately in one of these ways:

1. **GitHub private vulnerability reporting (preferred):** go to the
   repository's **Security** tab and choose **Report a vulnerability**. Or go
   straight to
   <https://github.com/2GT-Media-Group-LLC/2gt-website/security/advisories/new>.
2. **Email:** contact@2guystek.com, with `SECURITY` in the subject line.

Please include:

- What the problem is and where it is: the URL, file path or commit.
- Steps to reproduce it, or a proof of concept.
- The impact you think it has.
- Whether you want to be credited, and under what name.

## What to expect

We're a small team, so these are targets we aim for, not guarantees:

- **Acknowledgement** within 5 business days.
- **First assessment** within 10 business days, telling you whether we accept
  the report and how serious we think it is.
- **Fix or mitigation** as soon as we reasonably can. Serious problems come
  first.

We'll keep you updated, and once a fix is live we'll credit you in the
advisory unless you'd rather stay anonymous.

## Scope

**In scope**

- Cross-site scripting or HTML injection caused by the site's layouts,
  includes or published content (`_layouts/`, `_includes/`, `_posts/`,
  `assets/`).
- Malicious, compromised or unsafely loaded third-party scripts that the site
  includes. For example: CDN-hosted JavaScript loaded without integrity
  checks, or analytics, translation and comment widgets.
- Secrets, credentials or private data committed to this repository or its
  history.
- Weaknesses in the GitHub Actions workflow (`.github/workflows/`) that could
  expose secrets or let an untrusted party change what gets built or deployed.
- Misconfiguration of the deployment (`wrangler.jsonc`, `Dockerfile`) that
  exposes files that shouldn't be public.
- Open redirects or subdomain-takeover risks for domains this site uses.

**Out of scope**

- Vulnerabilities in the upstream `jekyll-theme-yat` theme that this site's
  configuration doesn't expose. Report those
  [upstream](https://github.com/jeffreytse/jekyll-theme-yat). If you aren't
  sure whether we're affected, tell us too.
- Problems with third-party platforms we only link to or embed, such as
  YouTube, Discord, social networks, Google Analytics, Google Translate,
  Cloudflare or Docker Hub. Report those to the vendor.
- Denial-of-service or volumetric attacks, and findings that need them.
- Missing security headers, cookie flags or best-practice settings with no
  demonstrated impact.
- Automated scanner output with no proof that it can be exploited.
- Social engineering, phishing or physical attacks against 2GuysTek staff or
  contributors.
- Content disagreements, typos or factual corrections. Please open a normal
  issue for those.

## Safe harbor

We won't pursue or support legal action against anyone who researches
security in good faith and stays within this policy. That means you:

- Avoid privacy violations, data destruction and service disruption.
- Test only against what you own, or against the public site in ways that
  don't harm other visitors.
- Give us reasonable time to fix a problem before you disclose it publicly.
- Don't use what you find for anything beyond showing the problem exists.

If you aren't sure whether something is allowed, ask first at
contact@2guystek.com.
