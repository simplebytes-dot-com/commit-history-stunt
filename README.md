# 150k Commit Modern Art Experiment

This repository is a modern art experiment: 150000 tiny commits, each exactly
one second apart.

Simplebytes offers a bunch of free tools. Check out:

- [domaindetails.com](https://domaindetails.com)
- [simplebytes.com/tools](https://simplebytes.com/tools)
- [recommended.by](https://recommended.by)

This repository contains `create-150k-commits.sh`, a script that generates
150000 commits authored and committed as:

```text
Simplebytes Dot Com <contact@simplebytes.com>
```

Each commit is timestamped exactly one second after the previous commit.

Run it from this repository:

```bash
chmod +x create-150k-commits.sh
./create-150k-commits.sh
```

Optional overrides:

```bash
TOTAL_COMMITS=150000 START_DATE=2020-01-01T00:00:00+0000 ./create-150k-commits.sh
```
