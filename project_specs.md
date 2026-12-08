# Food with Friends

## Product overview

Food with Friends is a mobile-forward web app that helps a group choose restaurants where everyone can find something suitable for their dietary needs. The first version will focus on restaurants throughout Utah Valley and use real restaurant and menu information where feasible.

## Group and dietary needs

- One organizer enters the dietary needs for the whole group.
- The organizer must enter a name or nickname for each person. Results use it to identify who each suggested meal is for.
- Names or nicknames must be unique within the group.
- Keep names/nicknames in the current browser tab only; do not send them to the backend or AI provider. Preserve the group, in-progress person drafts, and current screen across reloads, and clear their local browser copy when the tab closes. For search, send an opaque per-search person ID and that person's restrictions, then map response IDs to names held locally. Backend retention of search restrictions has not been decided; do not promise that the search service does not retain them.
- Each person can have multiple dietary needs. The app should offer common options and let the organizer add a custom restriction when needed.
- Show specific restriction choices directly in the main list; do not require selecting a broad category and then expanding it.
- Suggested common options include vegetarian, vegan, gluten-free, dairy-free, peanuts, tree nuts, shellfish, fish, eggs, soy, sesame, and wheat. The list can be refined as needed.

### Group setup flow

- On a fresh browser tab with no saved session data, show **Welcome**. **Get started** opens the single **My group** screen; do not go directly to the first person's details.
- The empty My group screen offers **Add group member**. This opens the person details flow for the first person and works the same way for later group members. Disable **Search Restaurants** until at least one person has been added.
- Require a unique **Name** before saving a person, including when they have no dietary needs. The field is required but has no asterisk.
- On a person's details screen, **Add dietary needs** opens a multi-select screen. Show all specific restriction choices there. Use larger square selection controls that fill when selected.
- Existing needs appear checked with their current severity. Unchecking an existing need removes it when the organizer taps **Done**; the **X** on the person's details screen also removes that need.
- Each restriction row shows all four short severity labels: **Preference**, **Avoid**, **No contact**, and **Room-level**. Highlight the current selection; a new need defaults to **Avoid**. Tapping a severity label also selects the need.
- Put a **Restriction level details** button beside **Done** on the dietary-needs selection screen. On narrow phones, place it on a second row below **Done**. It opens a read-only popup showing the four colored triangle markers, short labels, and explanations; the levels themselves are not clickable in this popup.
- Close the restriction-level popup with its **X**, a tap outside, Escape, or browser/phone Back. Browser/phone Back closes the popup first without leaving the dietary-needs screen.
- Put **Done** at the top of the multi-select screen. Tapping it applies all selections and returns to the person's details screen. A person may have no dietary needs; an empty needs list is valid.
- Expand **Custom** to show a custom-need text field and the four severity choices. The organizer may choose a severity while entering the need; if none is chosen, use **Avoid**. When Custom opens, scroll the field into view and focus it so the mobile keyboard can open. Its checkmark adds the custom need to pending selections without leaving the multi-select screen; **Done** applies it with the other selections.
- If the organizer presses **Back** from the multi-select screen with pending changes, offer **Save and return**, **Discard changes**, or **Keep editing**.
- A person's details screen shows each need, its triangle, and its short severity label. Tapping the severity label opens the explanations and lets the organizer change that level. Each need has an **X** with a confirmation prompt that names the need, for example, “Remove peanuts?”
- The person's save button reads **Save [name]'s information** and returns to My group. Tapping a person's name on My group opens their details to review or edit them. Tapping the person's **X** asks for confirmation and names the person, for example: “Are you sure you want to remove [name]?”
- On My group, label the search action **Search Restaurants**. The button opens restaurant results when enabled.
- Use explicit text labels for the group and dietary-needs add actions: **Add group member** and **Add dietary needs**.
- Show the short label beside each need's triangle in both person details and the group summary. Use green for **Preference**, yellow for **Avoid** (default), orange for **No contact**, and red for **Room-level**. Provide accessible text so meaning does not rely on color alone.

### Navigation, privacy, and readability

- On reload, restore the current screen and all entered data, including an in-progress person draft. Show Welcome only when there is no group data in the current tab session.
- Browser/phone Back and Forward navigate through the screens the user visited in the app, including screens left by **Done** or saving a person. Restore this navigation history across reloads. Back from **Welcome** may leave the app. If the filter panel or restriction-level popup is open, Back closes it first and stays on the current screen.
- When Back would leave a person or dietary-needs screen, show the existing save/discard confirmation only if there are actual unsaved changes. If the current values have not changed from the saved/draft values, let the user leave without a prompt.
- Tapping the logo returns to My group. If there are unsaved person edits, ask for confirmation before leaving the editor.
- Show this privacy note on every screen except the dietary-needs selection screen: “Your group’s names stay in this browser tab. When you search, dietary needs are sent to the search service. Other app users can’t see your group’s information. The browser clears its local copy when you close the tab.”
- Do not claim that search restrictions are not retained by the backend; that retention behavior is not yet known.
- On mobile, smaller secondary text must be at least 14px, including source details and safety notes.

Use these restriction levels for each need:

1. **Preference** — “I'd rather not have it.” The person might be open to suggestions that include it as an ingredient.
2. **Avoid** — “I won't eat this.” Default level.
3. **No contact** — “I can't eat anything that touches this.” Cross-contamination is a concern.
4. **Room-level** — “I can't be in a room with this.” Most severe; potentially life-threatening.

## Restaurant search and recommendations

- Search all restaurants in Utah Valley; do not ask for the user's location.
- The main result view is a ranked list. A map could be a useful addition.
- Restaurant result cards show a few meal examples that fit the available space, with the person each meal is for. When possible, favor examples for different group members. Tapping a restaurant opens its details for more options.
- The highest ranking priority is whether every group member has at least one suitable menu item. People do not need to share the same dish.
- If no restaurant works for everyone, show partial matches grouped by the people each restaurant works for. A restaurant may appear in more than one group, and groups covering more people appear first.
- If no restaurant works for anyone in the group, show a **No matches** state with an option to edit the group and search again.
- Show a complete border around the **Uncertain** label on restaurant result cards.
- While restaurant search is in progress, show this note under the loading animation: “Wait just a moment while our AI uses available menu information to suggest meal ideas for your group.”
- Selecting a restaurant opens its detail page. Show each person's meal ideas in a horizontally scrollable row; the page itself can scroll vertically for more information.
- Keep an **Edit group** control available on the results, restaurant, and meal pages so the organizer can revise the group at any point during browsing.
- Selecting a meal idea opens a separate meal detail page with its exact restaurant-sourced name, description, ingredients, price, sources, and warnings. Do not append the serving role, category, or configuration to the name or title; put those details in separate fields and the description. Show an image when available and omit the image area otherwise. Identify who the meal is for and whether it works as listed or needs a modification. The description states whether the item is a full meal, a side (and that it is not a full meal), or unclear based on the menu.
- Show specific menu items for specific people, including the person's name or nickname.
- Show items that appear suitable as listed separately from items that may work with a modification. Clearly state the suggested modification, such as omitting cheese.
- Represent each restaurant chain as one catalog entry with known local locations/cities beneath it. Show the cities where known locations exist; do not imply every menu item is available at every location. Show the most specific price information available and its location scope when known.
- Store maintainer-reviewed cuisine/style labels per restaurant (for example Mexican, sushi, pizza, or burgers) and return them with restaurant search results. These descriptive labels are not allergy evidence and also provide the options for a combined restaurant-category filter.
- Keep the combined category filter visually modest as a **Filter** button beside the result list. Tapping it expands the options; users can select multiple categories and tap **Apply**. A restaurant must match all selected categories. If none match, offer **Clear filters** to restore the unfiltered results.
- When collecting sources, capture explicit restaurant-level allergy and preparation notes, such as a designated fryer or a shared/open-kitchen statement. Save each as a source-linked fact with its check date and supporting excerpt; it does not require a person to review it before use. Show when information has not been independently checked, preserve uncertainty, and advise users to confirm practices directly. Do not infer that the restaurant or food is safe or unsafe from a note alone.
- When useful menu information is uncertain or incomplete, include the restaurant with a clear warning and rank it below restaurants with stronger evidence of suitable dishes.
- For a room-level restriction, show the restaurant with a strong warning so the user can decide whether to consider it; do not automatically hide it.
- When information is uncertain, tell the user to check with the restaurant before relying on the recommendation.
- Use an AI recommendation service to select and rank menu items from the published catalog for the current group's restrictions. Catalog information does not require human review before use. Preserve the restaurant-sourced menu name exactly in the API response and frontend title; do not append labels such as “Full Meal,” “Side,” or “configurable menu item.” Put serving role and configuration details in the description or their separate fields. AI may suggest a clearly stated modification, such as asking for a salad without croutons, and should say whether the item appears to be a full meal, a side, or unclear.
- Treat a menu item as the named offering shown on the restaurant's menu. If the restaurant says it is customizable, state that in its description with supporting evidence; keep the item name unchanged.
- Return at least three distinct suitable options per person when that many are available, up to four. Rank full meals before sides; when fewer than three suitable full meals are available, sides may fill the remaining options. If no suitable full meal is available, recommend suitable sides and label each clearly. Never describe a side as a full meal. Group coverage remains the highest restaurant-ranking priority.
- AI recommendations must use catalog facts, not invented menu knowledge. For each key ingredient, allergen, modification, or meal-role statement, show a direct link to the supporting menu or allergen guide when available. Do not fabricate citations.
- Identify how ingredient information was obtained: definitive ingredient list for the exact item/configuration, ingredients mentioned in menu text (which may be incomplete), a source checked by the collection process that does not state ingredients, or unknown when evidence is missing, insufficient, conflicting, or unreviewed. Display the disclosure status below the ingredient list in smaller, muted text and link the supporting evidence. Do not claim that a source is silent unless the source was checked.
- If no allergen guide or supporting source is available, say so and show the source that is available; do not imply that the missing guide confirmed anything.
- For a known ingredient conflict, do not label the dish suitable as listed for a person who will not eat that ingredient. AI may offer an order-time modification as a separate suggestion, but must not describe removing an ingredient after serving as proof that the conflict is gone.
- AI suggestions are not safety guarantees. If cross-contact matters, ingredient removal alone is not enough; preparation information must be available and users should still confirm details with the restaurant. Preserve uncertainty when evidence is missing or conflicting.
- AI must run behind a server-side endpoint so provider credentials are not exposed in browser code. A static-only host requires a separate secure backend for this feature.
- If the search service returns an error, times out, or cannot be reached, show: **“There was an error. Please try again later.”** Keep this error state separate from the successful **No matches** state.

## Menu information, sources, and trust

- Use real restaurant and menu data where feasible.
- Prefer official restaurant menus, websites, and statements. Third-party sources, such as delivery apps and restaurant listings, can help find candidate dishes but may be incomplete or out of date.
- Give users the information needed to judge each menu detail themselves: source link, publisher/source type, last-checked date, supporting excerpt and location, whether a person independently checked it, and known uncertainty or conflict. Do not provide a confidence score or level.
- For allergen facts, report source-backed information such as a stated allergen presence, or say that the information is unknown/unclear. If a definitive complete ingredient list covers the exact item/configuration, it may be stated that a named allergen is not listed in that ingredient list; keep the recommendation uncertain and explain that this does not establish preparation or cross-contact. Do not turn that into “does not contain,” allergen-free, or a safety guarantee. Never infer absence from a blank marker, incomplete list, or source silence. Keep ingredient disclosure (including “not stated”) separate from this evidence-based observation.
- Show sources and warnings at both the restaurant level and the individual meal level.
- Explain the evidence and uncertainty around ingredients and cross-contamination. A menu description alone may not establish whether a dish is safe, particularly for severe restrictions.
- For displayed ingredients, distinguish a definitive ingredient list from menu-description mentions, checked-source silence, and unknown or conflicting evidence. State the basis next to the ingredient information and do not treat a list of description mentions as complete.
- Include published information even when it has not been independently reviewed by a person. Put a clear warning near the top of the meal details. Continue to exclude a configuration with a published fact that explicitly says it contains an allergen the person avoids; unknown or incomplete information remains available with a prominent warning, never as a safety claim.
- Clearly advise users to confirm uncertain ingredients, preparation practices, and cross-contamination concerns directly with the restaurant.

## Later features

- Price filters are not an immediate need and may be added later.
- Let users choose a meal preference, such as full meals only or allowing side dishes as fallbacks. Until then, return up to four suitable options, target at least three when available, and rank full meals before sides. Whether this choice applies per person or to the whole group remains open.
- Saving dietary profiles for reuse may be added later; searches can be temporary in the first version.
- People can rate a restaurant based on how it took care of their allergy needs.

## Change history

| Date and time | Change |
| --- | --- |
| 2026-11-30 11:54 America/Denver | Added agreed v2 group flow, session persistence and privacy note, multi-select needs, mobile text sizing, result previews, and category filters. |
| 2026-11-18 15:02 America/Denver | Added evidence-linked AI menu recommendations, modification suggestions, meal-versus-side labels, and server-side hosting requirements. |
| 2026-11-18 15:10 America/Denver | Set full-meal priority with clearly labeled side fallbacks and deferred user meal-preference controls. |
| 2026-11-30 14:50 America/Denver | Set a three-option target when available and ranked full meals before sides, allowing sides to fill a short list. |
| 2026-11-18 18:28 America/Denver | Kept names local while sending opaque participant IDs and restrictions; added search-error copy and meal-role detail descriptions. |
| 2026-11-18 19:20 America/Denver | Required ingredient displays to identify whether they come from a definitive list, a menu description, or no stated/unknown information. |
| 2026-11-18 19:32 America/Denver | Added short restriction-level labels beside severity triangles and in the group summary. |
| 2026-11-18 19:35 America/Denver | Required menu item titles to preserve the restaurant's name and keep serving-role labels in the description. |
| 2026-11-18 19:45 America/Denver | Replaced the free-text ingredient caveat with the backend's evidence-backed disclosure categories. |
| 2026-11-18 20:04 America/Denver | Removed confidence levels and required user-visible source, evidence, review, and uncertainty details for independent assessment. |
| 2026-11-18 20:38 America/Denver | Added chain-level entries with known cities, customizable menu descriptions, and allergen reporting that preserves evidence without asserting allergen absence. |
| 2026-11-29 12:57 America/Denver | Added restaurant cuisine labels and source-backed restaurant-level allergy and preparation notes for warning display. |
| 2026-11-30 16:21 America/Denver | Removed the human-review requirement for this version; use published sourced information and clearly flag unreviewed and unknown details. |
| 2026-11-30 16:32 America/Denver | Updated menu recommendation requirements to use published information without a human-review gate and disclose unknown or unchecked facts prominently. |
| 2026-11-30 21:10 America/Denver | Permitted a qualified “not listed in the complete ingredient list” statement when exact-item ingredient evidence supports it; require uncertainty and preserve preparation/cross-contact unknowns. |
