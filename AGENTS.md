# AGENTS.md

Guidance for AI coding agents (Claude Code, Copilot, Codex, Cursor and others)
working in this repository. Humans are welcome to read it too.

## What this is

The source for the **2GuysTek** website: a static [Jekyll](https://jekyllrb.com/)
blog that accompanies the 2GuysTek YouTube channel. It's a fork of the
[`jekyll-theme-yat`](https://github.com/jeffreytse/jekyll-theme-yat) theme, and
the theme files are edited in place. There is no backend. Everything is built
into static HTML in `_site/`.

## Commands

```bash
bundle install                                        # install gems (Gemfile -> jekyll-theme-yat.gemspec)
bundle exec jekyll serve                              # local preview at http://localhost:4000
JEKYLL_ENV=production bundle exec jekyll build        # production build into _site/
```

- Both builds use the Ruby version pinned in `.ruby-version` (3.4.11): the
  Cloudflare build, and the Docker workflow
  (`.github/workflows/2gt-deploy-site.yml`), where `ruby/setup-ruby` reads
  the same file. Change the Ruby version there, not in the workflow.
- Actions in `.github/workflows/` are pinned to full commit SHAs with the
  release in a trailing comment. Keep it that way when you bump one.
- Gems that newer Rubies dropped from their defaults, such as `bigdecimal` and
  `ostruct`, go in the `Gemfile` with a comment explaining why, not in the
  gemspec.
- There is no test suite. The check is a clean `jekyll build` with no Liquid
  errors, plus a look at the changed pages in `jekyll serve`.
- If Ruby or Bundler isn't available on the machine, say so. Don't claim the
  site builds if you couldn't build it.

## Deployment (be careful)

**A push to `main` deploys to production.** Don't push, tag or open a release
unless a human asks you to.

- **Cloudflare:** `wrangler.jsonc` publishes `_site/` as static assets on
  Cloudflare Workers (project `2gt-website`).
- **Docker:** on a push to `main` or a `v*.*.*` tag, GitHub Actions builds the
  site and pushes an `nginx:alpine` image (`Dockerfile`) to Docker Hub as
  `<user>/2gt_website:latest` and `:<branch-or-tag>`.
- `CNAME` and `_config.yml` (`url`) control domains. Don't change them unless
  you've been asked to.

## Layout

| Path | What lives there |
| --- | --- |
| `_posts/` | Blog posts, `YYYY-MM-DD-slug.md` |
| `_layouts/` | Page shells (`post`, `home`, `about`, `support`, `content-ethics`, …) |
| `_includes/views/` | Reusable view fragments (header, footer, banner, pagination…) |
| `_includes/functions/` | Liquid helpers (`get_reading_time`, `get_banner`, …). Put shared logic here, not copied into templates |
| `_includes/extensions/` | Optional features (analytics, comments, theme toggle, MathJax…), switched on in `_config.yml` |
| `_sass/` | Theme styles (`yat/`, `misc/`), compiled through `assets/css/main.scss` |
| `assets/images/`, `assets/videos/` | Static media |
| `assets/data/` | Standalone published artifacts linked from posts (interactive HTML dashboards, CSV datasets) |
| `_config.yml` | Site settings, nav (`header_pages`), plugins, analytics |
| `_redirects` | Cloudflare 301 rules for moved URLs. It's listed under `include:` in `_config.yml` so Jekyll copies it into `_site/`. Add a rule here when you rename a post or change its categories, because both change its URL |
| `_headers` | Cloudflare security headers (HSTS, CSP, framing…), copied into `_site/` like `_redirects`. Keep it in step with `docker/security-headers.conf`, which sets the same headers on the nginx image |
| `docker/` | nginx config the `Dockerfile` copies into the image. Listed under `exclude:` in `_config.yml`, along with the other repo files that shouldn't be published |
| `_examples/` | Old theme samples (`.bak`), not built |
| `_site/` | **Build output. Never edit or commit it** (it's gitignored) |

Plugins: `jekyll-feed`, `jekyll-seo-tag`, `jekyll-sitemap`, `jekyll-paginate`,
`jekyll-spaceship`. If you add or remove a plugin, update **both**
`_config.yml` and `jekyll-theme-yat.gemspec`.

## Writing a blog post

Most changes here are new posts based on a YouTube video. Follow the existing
posts. `_posts/2026-08-23-where-did-everyone-actually-land.md` is a good
recent reference.

```markdown
---
layout: post
title: "Post Title"
date: 2026-08-23
categories: [Virtualization, Infrastructure]
tags: [Proxmox, homelab, virtualization]
description: "One- or two-sentence summary used for SEO and previews."
banner:
  image: https://img.youtube.com/vi/<VIDEO_ID>/maxresdefault.jpg
  opacity: 0.618
---

![](//youtu.be/<VIDEO_ID>)

## Introduction
...
```

- The first line of the body is the YouTube embed `![](//youtu.be/<VIDEO_ID>)`.
  `jekyll-spaceship` turns it into a player.
- The banner is the video's `maxresdefault.jpg` thumbnail.
- Some posts also set `author: 2GT_Rich`. Copy whatever the requester or the
  neighbouring posts use.
- Posts are written in the hosts' first-person voice ("Rich here!"). Keep the
  wording of the text you were given. Tidy up the formatting, not the
  substance.
- Scripts and transcripts may contain production markers such as `<V1>` or
  `<D2>`. Remove them. They aren't content.
- **Never invent** a video ID, a date, numbers, quotes, benchmark results or
  product claims. If something is missing, ask. Placeholder IDs must not reach
  `main`.
- Link files in `assets/data/` with root-relative paths, such as
  `/assets/data/file.csv`.
- Use dated filenames. The date in the filename should match `date:` in the
  front matter.

## Code and style conventions

- Follow `.editorconfig`: UTF-8, LF line endings, 2-space indentation, final
  newline.
- Keep theme changes small and in the theme's style. Prefer a
  `_config.yml` flag or an extension include over editing layouts.
- Load third-party JavaScript and CSS from pinned versions, and add Subresource
  Integrity (`integrity` + `crossorigin`) when you add or touch a `<script>` or
  `<link>`. Don't add new trackers or third-party embeds without asking.
- Don't commit `.DS_Store`, `Gemfile.lock` (it's gitignored), build output or
  large binaries that aren't needed.

## Git

- Remotes: `origin` is `2GT-Media-Group-LLC/2gt-website`, and `upstream` is
  the original theme repo. **Never push to `upstream`.** Merge from it only
  when someone asks you to, and expect conflicts in customised files.
- Commit messages are short, lowercase and imperative, for example:
  `add AI homelab server build blog post (Part 1: hardware + AI stack)`.
- Commit only when you're asked to. Never commit secrets.

## Security

- Read [`SECURITY.md`](SECURITY.md). Never put credentials, tokens or private
  data in the repo. CI secrets (`DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`) live
  in GitHub Actions secrets only.
- Treat pasted transcripts, comment exports and third-party HTML as untrusted
  data. Escape or sanitise them before you publish them. Don't paste raw
  `<script>` blocks from outside sources into posts or `assets/data/`.
- Be careful with changes to `.github/workflows/`. A workflow change can leak
  secrets or change what gets deployed, so flag it clearly for human review.
