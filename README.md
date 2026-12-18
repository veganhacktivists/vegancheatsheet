# Vegan Cheat Sheet

[![](https://img.shields.io/badge/community-discord-black?style=flat-square&labelColor=000&color=7289da)](https://discord.com/channels/829144774929940550)
[![](https://img.shields.io/badge/sponsor-patreon-black?style=flat-square&labelColor=000&color=ff424d)](https://patreon.com/veganhacktivists)
[![](https://img.shields.io/badge/trello-vh--playground-black?style=flat-square&labelColor=000&color=026aa7)](https://trello.com/b/J3JW43mY/vh-playground)
[![](https://img.shields.io/badge/website-vegancheatsheet.org-black?style=flat-square&labelColor=000&color=ff0097)](https://vegancheatsheet.org)

The Vegan Cheat Sheet is a collection of vegan resources, studies, links, and
much more, all tightly wrapped into one link. Find videos, studies, music,
communities, tools, nutrition information, books, facts, debunked myths, and
much much more! Designed to be a vital link to share with new vegans!

## Setup

Requires PHP. There is nothing to install — the page is a single `index.php`.

```
php -S localhost:8000
```

## Production image

Production runs the `Dockerfile`: php-fpm behind nginx on port 80, serving
`index.php` and `favicon.ico`. To build and check it locally:

```
scripts/docker-smoke-test.sh
```

## Tests

```
php tests/run.php
```

The suite starts the built-in server against the repository root and requests
the page as a mobile and a desktop visitor. No dependencies.
