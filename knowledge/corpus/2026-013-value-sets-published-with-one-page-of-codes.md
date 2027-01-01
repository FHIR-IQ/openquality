---
id: corpus-2026-013
title: Forty-five published value sets hold only their first page of codes
scope: corpus
type: defect
measurementPeriod: 2026
status: open
categories: [terminology]
reporter: claude
---

## Summary

The upstream repository `dqm-content-qicore-2025` ships expanded value sets. In 45 of
1,529 files the expansion stops at about 1,000 codes, while `expansion.total` says there
are more. An engine that loads such a file treats every code past the first page
as not in the set, and gives no error.

## Detail

Counted on 2026-12-31 at commit `c0d733412bcc868feaba91d0f87b2e6e607e57a7`, in
`input/vocabulary/valueset/external/`. The CQL in this repository refers to 17 of the
45. Some of them:

| Value set | OID | Codes in the file | Total stated | Used by |
|---|---|---|---|---|
| Major Surgical Procedure | 2.16.840.1.113883.3.3157.4056 | 1,002 | 11,539 | STEMI |
| Cancer | 2.16.840.1.113883.3.526.3.1010 | 1,001 | 7,563 | pain intensity |
| General Surgery | 2.16.840.1.113883.3.117.1.7.1.255 | 1,000 | 3,608 | both VTE measures |
| Major Injuries | 2.16.840.1.113762.1.4.1147.120 | 1,000 | 3,412 | falls with injury |
| Advanced Illness | 2.16.840.1.113883.3.464.1003.110.12.1082 | 1,000 | 1,997 | every measure that uses the shared frailty library |

One upstream test case shows the effect: `DENXPass-SCIPGenSurgRank1ProRvltDTDrgEnc` in
the VTE prophylaxis measure uses procedure 0F150D3, which is in General Surgery but
past the first page. With the whole set, the case passes.

The other cases gave the same counts with whole sets. A passing test deck therefore
does not show that value sets are complete.

## Resolution

Open upstream. In this repository, `oq test` and `oq score` used such files as if they
were whole until this was found. They now compare the number of codes with
`expansion.total`. A set that falls short is rebuilt from the definitions and member
sets it lists. If that cannot be shown to be whole, the next `--valuesets` directory
is tried, and otherwise the measure is blocked.

If you load value sets into any engine, make the same comparison first. VSAC returns
long expansions in pages.
