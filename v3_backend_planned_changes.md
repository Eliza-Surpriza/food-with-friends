# Backend plan: reduce restaurant search response time

## Summary

Improve the time users wait for restaurant search results. First measure time spent in request handling, catalog reads and assembly, the AI request, and response validation/building. Then prioritize catalog reuse and smaller, carefully scoped AI requests while preserving the product's allergy evidence and uncertainty requirements.

## Problem and goals

Search currently does substantial work before returning results. The Edge Function loads published catalog data for each search, including multiple related tables and paginated menu items, builds an in-memory catalog, sends a large catalog in one AI request, and waits for a complete structured response. The current code allows a 90-second AI timeout and up to 16,000 output tokens.

Goals:

- Reduce median and tail search latency, including cold-start behavior.
- Identify whether database access, catalog assembly, AI input/output, or another phase is the main source of delay before selecting optimizations.
- Keep results grounded in published, source-backed catalog information. Never improve speed by treating missing or unknown allergen information as safe, dropping warnings, or weakening output validation.
- Keep the user informed while a search is running and retain the existing error behavior.

## Users and permissions

The search is initiated by the group organizer and currently uses a public, read-only Edge Function with published catalog access. Do not add participant names to backend requests or logs. Dietary restrictions are already sent for search; their retention behavior remains undecided and must not be represented as changed by this work.

## Scope

In scope: latency instrumentation, published-catalog read and assembly performance, model request size and output size, cold starts and service-region placement, and user-visible waiting states where needed.

Out of scope: changing restaurant ranking or allergy evidence rules, sourcing new restaurant data, changing the frontend flow beyond useful loading feedback, or changing restriction retention policy.

## Requirements and behavior

1. Record per-request duration for request parsing, catalog reads, catalog assembly, model request, response parsing/validation, response construction, and total time. Capture cold/warm indicator where available, catalog item/restaurant counts, model input size, and output size. Do not log names, raw restrictions, or full prompts/responses.
2. Establish latency baselines for median and high-percentile requests, both cold and warm, and set targets after observing production-like measurements.
3. Evaluate caching a shared, read-only representation of the published catalog so each request does not have to reload and rebuild it. Define cache lifetime, safe invalidation after catalog publication, size limits, and behavior when cache is unavailable. Never cache a group's personalized results as shared catalog data.
4. Review database work for avoidable sequential reads, repeated scans, and over-fetching. Menu item pagination is currently sequential; catalog assembly also repeatedly scans facts, links, and locations. Consider bulk keyed lookups, query-side joins/RPC, or indexed lookups where measurements show a benefit. Preserve published-record filters, evidence links, and row limits.
5. Reduce model context conservatively. Build a candidate set using catalog facts and the submitted restrictions before calling the model, excluding only items/components with an explicit published `contains` conflict for that person. Keep unknown or incomplete evidence eligible when otherwise relevant, preserve restaurant-level preparation notes, and retain source facts needed for final validation and display. Do not assume an allergen is absent from missing data.
6. Reconcile AI result count with the product requirement: return up to four distinct suitable options per person, targeting at least three when available, with full meals ranked before side fallbacks. The current prompt asks for every relevant item, which can increase both generation time and response size. Ensure the cap does not hide group coverage or remove the only supported options.
7. Measure model choices and request settings against a fixed quality review set before changing the configured model or reducing output limits. Compare latency, valid structured-output rate, completeness, evidence grounding, group coverage, and allergy-rule adherence. Keep strict schema and server-side catalog validation.
8. Check whether the Edge Function, database, and model endpoint are deployed in compatible regions. Reduce avoidable network distance where supported, and measure cold starts separately from warm calls.
9. Show a clear in-progress search state in the client and prevent duplicate submissions while the same search is pending. Keep the existing timeout/error state. Consider progressive results only if partial model output can be validated and presented without implying completeness or safety.
10. Change user-facing uncertainty language so it describes the actual evidence gap or ordering change instead of applying the same generic warning to every menu item. Remove blanket labels such as **Uncertain**, **Allergen status not confirmed**, and **Information not independently checked** when they do not explain a specific action or source limitation. The word **Uncertain** should appear only when the suggestion requires a substitution or removal, such as ordering without a bun.
11. For a suggested substitution or removal, state the exact change plainly wherever the item is summarized and on its detail view (for example, "Order without the bun"). Keep the original restaurant menu item name unchanged, and distinguish the named menu item from its proposed modified order. Do not imply that the change resolves cross-contact or other preparation concerns.
12. When ingredient or allergen evidence is incomplete, conflicting, or not independently reviewed, do not silently present the item as confirmed or safe. Present a concise, specific explanation tied to the available evidence (for example, that the menu does not provide a complete ingredient list and the user should ask the restaurant about the relevant ingredient and preparation). Keep source links, checked dates, evidence excerpts, and ingredient-disclosure basis available in the item details. Avoid blanket status phrases that users cannot act on.
13. Keep backend evidence and match states distinct from user-facing labels. Internal status may continue to represent unknown evidence and modifications for filtering, validation, and warnings, but rendering must follow the copy rules above. A modification by itself is not evidence that an item is suitable, and removing an ingredient does not establish cross-contact safety.
14. Use the menu item name, description, and listed ingredients to identify ingredient clues relevant to a person's restrictions. Keep a clear distinction between an ingredient explicitly stated by a source and one inferred from wording. Use conservative, documented ingredient mappings; for example, bread may indicate likely wheat/gluten, while dairy depends on the actual recipe, and fries suggest potatoes but do not establish fryer contents or preparation. Do not turn a food-category guess into a confirmed ingredient fact.
15. If the item name, description, or ingredient list suggests that an ingredient conflicts with a person's restriction, exclude the item when the menu does not support removing or substituting that ingredient. If the menu supports the exact removal or substitution, the item may be included only with that exact change stated clearly and **Uncertain** shown as specified above. Do not assume a restaurant will make a change that its menu does not support.
16. If there is no clue in the available item information that it contains the restricted allergen, include it as an option to check, without treating missing information as proof that the allergen is absent. On the restaurant detail view, state plainly that the menu does not provide straightforward information for that restriction and advise checking the current restaurant website or calling before ordering. Retain direct source links when available. These options may be shown in results but must not count as confirmed suitable options or group coverage until supported evidence is available.

## User flows

Organizer taps **Search Restaurants**. The client shows a clear loading state while the backend measures and performs the search. On success, show the validated results. On timeout or service failure, keep the existing error message and allow the organizer to try again.

## States and edge cases

- Cold start, cache miss, cache refresh, and cache failure.
- Large catalog or group request, slow database, slow model response, model timeout, malformed/incomplete model output, and function restart during a request.
- Catalog publication or correction while a cached snapshot is in use; ensure stale allergy information is not retained beyond the chosen invalidation window.
- Candidate pruning must retain no-clue items as options to check, while excluding items with a likely conflicting ingredient unless the exact removal/substitution is supported. Preserve room-level warnings, customization facts, and options needed for partial group matches.
- Do not use a blanket user-facing **Uncertain** label for unknown catalog evidence. Explain the concrete evidence gap; reserve **Uncertain** for suggestions requiring a substitution or removal and show the exact change.
- Inferred ingredient clues must remain distinguishable from source-stated ingredients. Missing mention is not evidence that an allergen is absent; tell users to check the current restaurant website or call when the menu lacks straightforward information.
- Concurrent searches must not mutate or leak personalized data through a shared cache.

## Risks and mitigation

- A stale cache could show outdated menu or allergy facts. Use versioned or explicitly invalidated published snapshots, a documented freshness bound, and a safe fallback to the database.
- Candidate pruning could omit viable options. Exclude only explicit conflicts, compare results against representative groups, and retain unknown options with warnings.
- Removing generic uncertainty labels could make incomplete evidence appear confirmed. Replace them with concise evidence-specific disclosure and a direct confirmation action; never convert unknown evidence into a positive claim.
- A proposed bun removal or other modification could be mistaken for an allergy accommodation. Name the exact requested change and retain any separate ingredient, preparation, or cross-contact caveat.
- Ingredient-name heuristics could be wrong because recipes and preparation vary. Keep inferred clues separate from published facts, avoid treating category names as complete ingredient lists, and preserve a clear restaurant-confirmation step. Excluding an item based on a clue may reduce recall; including a no-clue item may expose users to an undisclosed ingredient, so present it only as needing verification and do not count it as confirmed coverage.
- Smaller model outputs or a different model could reduce coverage or evidence quality. Gate changes on latency and quality measurements, with strict schema and backend validation retained.
- More timing logs could expose sensitive data. Log timings and aggregate counts only; do not log participant names, raw restrictions, or request/response contents.
- Parallel reads or a consolidated database query could increase database load or complexity. Adopt only when measurements show a user-visible improvement and verify access is still limited to published records.

## Acceptance criteria

- A baseline report separates cold and warm total latency and identifies the contribution of each major phase.
- The chosen implementation has a documented target for median and high-percentile latency and demonstrates improvement against the baseline on a representative catalog and group set.
- Search continues to return validated, source-backed recommendations with required evidence disclosures and warnings, group coverage, and up-to-four option behavior.
- User-facing copy does not apply generic **Uncertain**, **Allergen status not confirmed**, or **Information not independently checked** labels across all items. If a suggestion requires a substitution/removal, its exact change is stated clearly and **Uncertain** is used only for that case.
- Incomplete or conflicting evidence remains visible in item details through a concise, source-linked explanation and does not read as a confirmed safety claim.
- Ingredient clues inferred from menu wording are not represented as source-confirmed facts, and absence of a listed allergen is never inferred from silence.
- For no-clue candidates without straightforward allergen information, the restaurant detail view directs users to check the current restaurant website or call; the UI does not present or count the candidate as confirmed suitable.
- Items with a likely conflicting ingredient are excluded unless the menu supports its removal/substitution; when supported, the exact order change is shown and labeled according to the uncertainty copy rule.
- Cache invalidation/freshness and fallback behavior are defined and observable, if caching is adopted.
- Operational telemetry can distinguish catalog-read, model, timeout, and validation failures without logging names, raw restrictions, or prompts.
- The client communicates that search is in progress and prevents accidental duplicate requests.

## Dependencies and decisions

- Current production latency distribution, cold-start frequency, deployed regions, and catalog size are not yet documented; collect them before setting numerical targets.
- Decide catalog cache mechanism, freshness bound, and publication invalidation behavior after checking deployment constraints.
- Decide any model or output-limit changes only after quality evaluation.
- Confirm the four-option maximum against the current backend behavior, which currently requests every distinct relevant item despite the product specification's up-to-four requirement.
- Confirm whether items with incomplete allergen evidence remain eligible for results when the generic warning is replaced by a specific explanation of what the source does and does not establish. The current product specification says to include such items with a prominent warning; this plan proposes clearer, actionable wording rather than hiding the evidence gap.
- Define conservative ingredient mappings and evidence labels for inferred clues. In particular, bread may suggest likely wheat/gluten, but dairy varies by recipe; fries indicate potatoes but do not establish fryer or preparation details.
- Define the exact approved wording and placement for evidence gaps, modifications, and preparation/cross-contact caveats before implementation.
- Search restriction retention remains an open product decision and is not changed here.

## Measurements and operations

Track total and phase latency (median and high percentiles), cold versus warm calls, catalog rows/items and serialized context size, generated output size, timeout/error rates, cache hit/miss/refresh rates if applicable, and duplicate client submissions. Review a fixed quality set covering common and custom restrictions, all severity levels, explicit conflicts, unknown evidence, customization, and partial group matches. Include copy checks confirming that exact order changes are visible, inferred clues are not confused with source facts, and incomplete evidence is disclosed specifically without blanket confusing labels. Keep monitoring after rollout and compare before/after under similar traffic and catalog size.

## Future implementations

- Return a small, fast initial result set and load additional validated recommendations on demand, if the UI and product requirements support staged results.
- Stream progress or validated result groups if the model API and response contract can safely expose incremental results.
- Move catalog preparation to publication time and serve a versioned, precomputed search snapshot if request-time caching is insufficient.

## Future work

- Establish production-like latency baselines and numerical service targets.
- Profile the current Edge Function and database queries using representative catalog and group sizes.
- Implement the highest-impact optimization, then compare latency and recommendation quality before proceeding to the next.
- Expand the Utah County catalog with locally operated, non-national-chain restaurants and food businesses, prioritizing published allergy/dietary details. The following 15 are research leads, not a safety endorsement or confirmation that they are absent from the catalog. Verify current operation, Utah County location, ownership/chain status, menu, and allergy/preparation practices before adding records. Check each restaurant's official menu or contact the restaurant; retain source, publisher, check date, excerpt, review status, and uncertainty per the catalog requirements. Do not convert gluten-free or vegan labels into broader allergy claims.

### Utah County local catalog candidates (researched 2026-12-07)

| Candidate | Utah County location | Allergy/menu lead to verify | Research source |
| --- | --- | --- | --- |
| Locals | Provo | Independent gluten-free guide describes a dedicated gluten-free restaurant; confirm current practices with the business and check other allergens separately. | [Gluten Free SLC listing](https://www.slcgf.com/locations/locals) |
| Ambrosial Bakery | Provo | Business describes its bakery as 100% gluten-free; confirm other allergens and current rotating menu. | [Official site](https://www.ambrosialbakery.com/) |
| Bismarck Doughnuts | Orem | Business says doughnuts and beignets are gluten-free; its FAQ asks customers with other allergies to contact it. | [Official FAQ](https://bismarckdoughnuts.com/faq/) |
| Good Hope Bakery | Springville | Business describes a dedicated gluten-free, nut-free facility and lists egg, soy, and dairy in some products; it is a bakery/food-business lead, not a dine-in restaurant. | [Official site](https://goodhopebakery.com/) |
| Chicken Boy | Provo | Local restaurant lead with gluten-free fried-chicken reporting; confirm the exact menu, gluten/dairy claims, and preparation practices with the restaurant. | [Official site](https://www.chickenboy.us/), [local restaurant guide](https://provo.com/food/best-of/best-fried-chicken-utah-valley/) |
| Root's Place Burgers & More | American Fork | Official ordering menu offers a gluten-free bun; a local guide reports a dedicated gluten-free fryer, which needs direct confirmation. | [Official ordering menu](https://rootsburgersandmore.com/order/root-s-place-66-n-west-state-street/item-classic-burger_4cf2c957-994b-45be-bbf7-c99a626f29d7), [local guide](https://provo.com/food/roots-place-american-fork/) |
| El Sarten | Provo | Official menu uses allergen labels on selected dishes; capture exactly which dishes and allergens the labels cover. | [Official dinner menu](https://www.elsartens.com/menu?menu=dinner-menu) |
| Pizzeria 712 | Orem | Official menu marks gluten-free, gluten-free modifications, vegan, vegetarian, and nut indicators; verify cross-contact and item-specific details. | [Official menu](https://www.pizzeria712.com/menu) |
| Taste 117 | Provo | Menu offers some dairy-free substitutions and explicitly says the kitchen processes gluten, nuts, and dairy; preserve that limitation prominently in catalog evidence. | [Official menu](https://havetaste.myshopify.com/pages/taste-provo-menu) |
| Savory Thai | Orem | Official menu says gluten-free and vegan options are available; confirm dish-level ingredients, sauces, and preparation. | [Official menu](https://www.savorythaiutah.com/dinner-menu) |
| Elevated Grounds Coffee & Espresso | Lindon | Business lists gluten-free and vegan breakfast/lunch options and milk substitutes; confirm exact items and shared-preparation details. | [Official site](https://www.elevatedgroundsutah.com/) |
| Vegan Sun | Provo | Vegan restaurant with gluten-free options shown in current ordering listings; verify the current menu and ask about soy, nuts, sesame, and shared preparation. Vegan does not mean allergen-free. | [Current ordering menu](https://order.online/store/vegan-sun-provo-892566) |
| Black Sheep Cafe | Provo | Official online menu marks selected items gluten-free; its menu also says to notify staff about allergies. Capture item-specific ingredients and staff guidance separately. | [Official menu](https://www.blacksheepcafe.com/popmenu-order/provo/menus/online-dinner-menu) |
| Communal | Provo | Official menu highlights gluten-free options; confirm current menu and preparation details. Its owners have announced a planned expansion outside Utah County, so recheck local/non-chain fit before cataloging. | [Official menu](https://www.communalrestaurant.com/menu), [expansion report](https://www.axios.com/local/salt-lake-city/2026/10/30/farm-to-table-restaurant-communal-open-sugar-house) |
| MOZZ Sourdough Pizza | Provo | Official menu lists ingredients and allergen indicators and includes a vegan pizza; many items contain wheat and dairy, so use the source facts to exclude incompatible fixed items and verify any supported changes. | [Official Provo menu](https://www.mozzartisanpizza.com/provo) |

Before implementation, compare these names against the live published catalog, verify they are operating and fit the local/non-chain scope, and prioritize dedicated facilities or restaurants with current item-level disclosures. A candidate's existence on this list does not establish that any particular dish is suitable for any restriction.

## Edit history

| Date and time | Change |
| --- | --- |
| 2026-12-07 12:51 America/Denver | Created the backend plan for measuring and reducing search response latency. |
| 2026-12-07 13:42 America/Denver | Added clearer uncertainty and explicit order-change display requirements. |
| 2026-12-07 13:47 America/Denver | Added conservative ingredient inference and restaurant-check guidance for incomplete allergen information. |
| 2026-12-07 14:20 America/Denver | Added exclusion rules for likely allergen ingredients and inclusion guidance for no-clue items. |
| 2026-12-07 15:14 America/Denver | Added 15 researched Utah County local restaurant and food-business candidates for future catalog expansion. |
| 2026-12-07 15:14 America/Denver | Replaced a multi-location lead with Vegan Sun to better fit the non-chain scope. |
