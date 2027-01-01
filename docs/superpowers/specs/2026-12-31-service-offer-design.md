# Open Quality as a service: offer design

Date: 2026-12-31
Status: Approved by the maintainer on 2026-12-31: open things free, help paid first, hosted
usage later if people ask. The questions for rights owners, Databricks and a lawyer are open.

Extends the approved [Open Quality on Databricks](2026-12-31-databricks-marketplace-design.md),
whose stages, listings and decisions stand. Questions marked **[rights]** are for a
lawyer or the rights owner. Nothing here is legal advice.

## Goals

1. Anyone can find, read, check and run the measures free.
2. People who need more can pay, without the open part getting worse.
3. Agents get tools and skills for developing and for running a measure.
4. Billing is built only after someone has asked to buy.

## Non-goals

- Charging for the catalogue, notices, known issues or the runner.
- Receiving real patient data on anything we host.
- Selling value set contents, or HEDIS logic in any form.
- Reported scores or clinical advice.

## What is known

### Charging on Databricks Marketplace

**Databricks' own pages disagree about payment.**

- The consumer guide says "No commercial transactions are handled directly on Databricks
  Marketplace" [1]. Providers settle the agreement outside it [2].
- The consumer terms dated November 2026 describe a "transactable Marketplace": Databricks
  invoices the customer as the provider's agent, with Stripe as payment processor, for
  eligible consumers [3]. In June, Databricks said this would launch "later this year", for
  a small fee [4].
- We found no provider instructions, fee, or launch notice, and read the November and
  December release notes only in part. **Not verified:** whether it is live, or open to FHIR IQ.

So plan for payment outside Marketplace, and ask.

| Option | How it works | Who bills |
|---|---|---|
| Free, instant access | Customer accepts the terms and installs | Nobody |
| Free trial | We found no timed-trial setting. Providers offer a sample, or a key that expires | Nobody |
| Paid | Marked `PAID`, normally with request access; approved once the deal is done [2, 5] | The provider, unless the new route is open to us |
| Private exchange | Only invited members see the listing [2] | As above |

Access type is fixed when a listing is created [5], so a paid offer is a separate listing.

| Listing type | What access control covers |
|---|---|
| Tables, files, notebooks, models, metric views | The share, granted on approval |
| Agent skills | The share. Databricks customers only [2] |
| MCP server | The listing. The server's own sign-in must control use. Request access for this type is **not verified** |
| App | Runs in the customer's workspace on their compute, after a Databricks security review [1] |

A public provider needs an approved application, a Premium workspace with Unity Catalog, a
profile, and rights to everything listed [6, 7]. FHIR IQ has the approval and three public
AINPI listings.

Customers may count eligible partner invoices towards up to 10% of a Databricks commitment
[8]. Our eligibility is **not verified**.

Ways to take payment ourselves:

- **Contract and invoice:** nothing to build, suits help and large buyers, but slow.
- **Card checkout (such as Stripe) with API keys:** self-service and fits usage limits, but
  brings accounts, tax, refunds and support.
- **Cloud marketplace:** buyers may use existing budgets, but it adds an approval and fees.

### Measure notices

Counted from `measures/cms-fhir-2026/*/openquality.yaml` at commit `a8e55673`. All 52
measures carry notices. **19 limit commercial use and 33 do not mention it.**

| Owner | Measures | Limits commercial use |
|---|---|---|
| NCQA | 9 | 9 |
| American Academy of Ophthalmology | 3 | 3 |
| American College of Cardiology and American Heart Association | 3 | 3 |
| Alara Imaging | 3 | 3 |
| American Society of Clinical Oncology | 1 | 1 |
| CMS | 19 | 0 |
| The Joint Commission (notice says public domain) | 7 | 0 |
| Oregon Urology | 2 | 0 |
| CDC, American Academy of Neurology, MN Community Measurement, Academy of Nutrition and Dietetics, LUGPA | 1 each | 0 |

Owner is the one the notice names, or the manifest's steward where it names none. One CMS
measure lists American Institutes for Research as steward.

- Five NCQA notices (breast, cervical and colorectal screening, blood pressure, glycemic
  status) name vendors "using or embedding" the measure "into any product or service". The
  other four word it differently but also require approval.
- Silence is not permission. Some of the 33 still claim copyright, and two dental measures
  forbid resale of CDT codes.
- Fourteen of the 19 allow copying "without modification". We mark eight of those as
  `derived`, meaning changed at import.
- The upstream repository offers these files under CC0. Which text governs is unresolved.
- `community/glycemic-status-assessment-sql-on-fhir` is marked CC0, names NCQA as steward,
  and carries no notice. Review it before paid use.

### Code sets

VSAC value sets need a free UMLS licence, which restricts redistribution. It limits CPT to
internal research, product development and statistical analysis (Category 3) [9].
Customers bring their own VSAC login. Whether they also need an AMA licence is for the AMA
**[rights]**.

### cql-on-databricks

Its licence allows use, copying and redistribution only within or connecting to Databricks
Services. It does not mention paid services, and Databricks can end it on notice [10]. So:

- A paid offer must not depend on it alone. Our SQL route is the fallback, for the packages
  that have SQL.
- The customer installs it from Databricks' repository. We do not bundle or host it.
- Whether a partner may charge to set it up is for Databricks to answer **[rights]**.

It already ships MCP tools, skills and an app [11]. Our advantage is the corpus, not another
engine: notices, provenance, known issues and test cases.

## Approaches

| | Approach | Trade-off |
|---|---|---|
| **A (recommended)** | **Everything open is free. People pay for help.** | No billing to build. Income depends on our time |
| B | Paid usage of a hosted service | Closest to "pay for more usage", but hosted runs raise the notice and VSAC questions first |
| C | Paid app in the customer's workspace | Needs a security review and overlaps with Databricks' project |

Start with A. Add B, synthetic data only, if people ask. C waits for a customer.

## Tiers

| | Free | Paid |
|---|---|---|
| Catalogue, notices, known issues, MCP reading, skills | Yes, always | Same |
| Running measures on your own machine or workspace | Yes, with your VSAC login and compute | Same, set up with you |
| Mapping your data to the measure inputs | Published instructions | We do it with you |
| Checking results against expected counts | The tools | We investigate differences |
| Support | GitHub issues, best effort | Named contact, agreed response time |
| Hosted runs on synthetic data (later, if asked for) | A daily allowance | A higher limit |

The free tier is the trial.

Paid work happens in the customer's workspace. If our staff could see patient data there, a
contract and a business associate agreement come first **[rights]**.

The 19 restricted measures stay out of paid work until the owner approves in writing. The
other 33, and each community measure, need a recorded rights check first. Measures we write
from public clinical recommendations are the better long-term base, once their sources and
code sets are checked.

### Testing demand before billing

Put one "Tell us what you need" link on each listing and on openquality.us. It asks
which measure, which platform, and whether they want help or more usage. It says not to send
patient data.

Proposed thresholds:

- **Publish the paid listing:** one paid engagement delivered.
- **Build hosted runs:** three organizations ask, and one agrees to a price.
- **Build card checkout:** five paying customers.

## Tools and skills

"Server" means openquality.us. "With the data" means the user's machine or workspace.

| Job | Today | New | Runs |
|---|---|---|---|
| **Develop:** find | MCP `search_measures` | Skill `find-a-measure` (stage 1) | Server |
| Explain | MCP `get_measure`, `get_artifact`, `known_issues` | Skill `explain-a-measure` | Server |
| Draft | `measures/TEMPLATE` | Skill `draft-a-measure` | User's agent |
| Validate | `oq validate` | MCP `validate_package`; the validator must first accept files in memory | Either |
| Test | `oq test`, `oq test-sql` | Skill `test-a-measure` | With the data; synthetic could be hosted later |
| **Execute:** choose | MCP search and known issues | MCP `check_readiness`: notice, value sets needed, SQL or CQL, known issues | Server |
| Load value sets | `oq valuesets` | Skill `load-value-sets` (stage 1) | With the data, using the user's login |
| Run | `oq score`; `get_bundle` for other engines | Skill `run-a-measure` (stage 1); Databricks notebook (stage 2) | With the data, always |
| Explain a result | `oq score` gives counts, rates and who has a gap | `oq explain`: which criteria one patient met, and why | With the data, always |

Rules for the server:

- No tool accepts patient records. `validate_package` takes draft measure files, rejects
  patient data and test cases, limits size, and stores and logs no content. A filter can miss
  things, so its description also says never to send patient data.
- Results keep the notices. Local tools return counts; patient identifiers stay in a local file.

## First release

**Approved stage 1, unchanged, plus the "Tell us what you need" link.** Three free listings,
the five existing MCP tools and the three planned skills. No accounts, prices or hosted runs.

| Later step | Waits for |
|---|---|
| 1. `explain-a-measure`, `draft-a-measure`, `test-a-measure`, `check_readiness` | Stage 1 published |
| 2. `validate_package` | The in-memory validator and the patient data checks |
| 3. Running on Databricks (approved stage 2), then `oq explain` | The five SQL measures on `main` |
| 4. First paid engagement, by contract and invoice | A named customer, rights checks, a contract reviewed by a lawyer |
| 5. Paid, request-access listing | Step 4 delivered |
| 6. Hosted synthetic runs with an allowance | The demand threshold, VSAC and notice answers, a measured cost per run |
| 7. Self-service payment | Its threshold, and Databricks' answer on Marketplace payment |

Step 6 starts with measures that name their codes directly, which avoids hosting VSAC content.
It also needs a change to `VISION.md`, which lists an execution engine as not a goal this year.

## Cost

- **First release:** stage 1's costs plus one form. Databricks said in 2024 that listing is
  free [12].
- **Paid help:** our time and legal review. Not estimated.
- **Hosted runs:** not measured. Set no price or allowance before measuring.
- **MCP server:** no usage limit today. Add and publish one if traffic becomes a cost.

## Decisions for the maintainer

1. Approve the split: open things free, help paid, hosted usage later.
2. Keep the 19 restricted measures out of paid work until owners approve?
3. Who asks NCQA and the other four owners, and when? Ask too whether a free listing counts as
   commercial when the same company sells help **[rights]**. That affects the approved decision
   to list all 54.
4. Ask Databricks: is Marketplace payment open to us, at what fee, for which listing types,
   and may partners charge for work that uses cql-on-databricks?
5. Accept or change the demand thresholds.
6. Who delivers and supports the first paid engagement?

## Sources

Numbers match the brackets above. All read 2026-12-31.

1. https://docs.databricks.com/aws/en/marketplace/get-started-consumer
2. https://docs.databricks.com/aws/en/marketplace/create-listing and
   https://docs.databricks.com/aws/en/marketplace/manage-requests-provider
3. https://www.databricks.com/legal/marketplace-consumer-terms
4. https://www.databricks.com/blog/becoming-most-comprehensive-data-ai-ecosystem-earth (2026-06-17)
5. https://docs.databricks.com/api/marketplaces/v1/create-listing, and AINPI
   `docs/marketplace-listings.md`, which counted 471 of 524 paid listings as request access
6. https://docs.databricks.com/aws/en/marketplace/get-started-provider
7. https://docs.databricks.com/aws/en/marketplace/provider-policies
8. https://docs.databricks.com/aws/en/assets/files/marketplace-purchase-partner-products-34d350e3f4e8e36a6fc15ae912a8d334.pdf
9. https://uts.nlm.nih.gov/uts/assets/LicenseAgreement.pdf (2026AB) and
   https://www.nlm.nih.gov/vsac/support/faq/faq.html (read as a search extract)
10. https://github.com/databricks-industry-solutions/cql-on-databricks/blob/main/LICENSE.md
    (commit `428c5c6f`)
11. https://github.com/databricks-industry-solutions/cql-on-databricks
12. https://www.databricks.com/blog/top-10-marketplace-questions-answered (2024-11-11)
