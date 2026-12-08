"use client";

import { useEffect, useMemo, useRef, useState, type FormEvent, type ReactNode } from "react";
import Image from "next/image";
import { sampleMenuItems, sampleRestaurant } from "@/lib/demo-data";
import { createSearchRequest, searchRestaurants } from "@/lib/search-client";
import {
  RESTRICTIONS,
  SEVERITIES,
  severityInfo,
  type MealSuggestion,
  type IngredientDisclosure,
  type Need,
  type Citation,
  type Person,
  type RestrictionType,
  type RestaurantResult,
  type Severity,
  type SearchResponse,
} from "@/lib/types";

type Screen = "welcome" | "person" | "needs" | "severity" | "group" | "results" | "restaurant" | "meal";
type Removal = { kind: "need"; id: string } | { kind: "person"; id: string };
type ResultMode = "best" | "partial" | "none";
type SampleMenuItem = (typeof sampleMenuItems)[number];
type ExitPrompt = null | "person" | "group";
type AppHistoryEntry = {
  app: "food-with-friends";
  screen: Screen;
  personId?: string;
  needId?: string;
  overlay?: "restriction-details" | "filter";
};
const APP_HISTORY_KEY = "foodWithFriends";
type PersistedAppState = {
  screen: Screen;
  people: Person[];
  draft: Person | null;
  editingPersonId: string | null;
  activeNeedId: string | null;
  selectedNeeds: Need[];
  customText: string;
  customSeverity: Severity;
  customOpen: boolean;
  restrictionDetailsOpen: boolean;
  selectedRestaurant: RestaurantResult | null;
  selectedMeal: MealSuggestion | SampleMenuItem | null;
  resultMode: ResultMode;
  liveResponse: SearchResponse | null;
  personByRequestId: Record<string, Person>;
  searchError: boolean;
  appliedCategories: string[];
  pendingCategories: string[];
  filterExpanded: boolean;
  searching: boolean;
};
const SESSION_KEY = "food-with-friends-session-v2";
const logoSrc = `${process.env.NEXT_PUBLIC_BASE_PATH ?? ""}/food-with-friends-logo.png`;

function copyPerson(person: Person): Person {
  return { ...person, needs: person.needs.map((need) => ({ ...need })) };
}

function needsMatch(left: Need[], right: Need[]): boolean {
  if (left.length !== right.length) return false;
  return left.every((need) => right.some((other) =>
    need.id === other.id && need.type === other.type && need.label === other.label && need.severity === other.severity,
  ));
}

function personMatches(left: Person, right: Person): boolean {
  return left.id === right.id && left.name === right.name && needsMatch(left.needs, right.needs);
}

function appHistoryEntryFrom(state: unknown): AppHistoryEntry | null {
  if (!state || typeof state !== "object") return null;
  const entry = (state as Record<string, unknown>)[APP_HISTORY_KEY];
  if (!entry || typeof entry !== "object") return null;
  const candidate = entry as Partial<AppHistoryEntry>;
  const validScreens: Screen[] = ["welcome", "person", "needs", "severity", "group", "results", "restaurant", "meal"];
  return candidate.app === "food-with-friends" && candidate.screen && validScreens.includes(candidate.screen)
    ? candidate as AppHistoryEntry
    : null;
}

function categoryMatches(restaurant: RestaurantResult, selected: string[]): boolean {
  return selected.every((category) => restaurant.cuisineTypes.includes(category));
}

function restaurantPreview(restaurant: RestaurantResult, names: Record<string, Person>, onlyPeople?: string[]) {
  const allowed = onlyPeople ? new Set(onlyPeople) : null;
  const entries = restaurant.people.filter((entry) => !allowed || allowed.has(entry.personId));
  const previews: Array<{ meal: MealSuggestion; personName: string }> = [];
  const seen = new Set<string>();

  for (const entry of entries) {
    if (!entry.meals.length) continue;
    previews.push({ meal: entry.meals[0], personName: names[entry.personId]?.name ?? "Group member" });
    seen.add(entry.personId);
    if (previews.length === 2) return previews;
  }
  for (const entry of entries) {
    if (seen.has(entry.personId)) {
      const nextMeal = entry.meals[1];
      if (nextMeal) previews.push({ meal: nextMeal, personName: names[entry.personId]?.name ?? "Group member" });
    }
    if (previews.length === 2) break;
  }
  return previews;
}

function mergePartialRestaurants(groups: SearchResponse["partialGroups"]): RestaurantResult[] {
  const byRestaurant = new Map<string, RestaurantResult>();
  for (const group of groups) {
    for (const restaurant of group.restaurants) {
      const existing = byRestaurant.get(restaurant.id);
      if (!existing) {
        byRestaurant.set(restaurant.id, {
          ...restaurant,
          people: [...restaurant.people],
        });
        continue;
      }

      const peopleById = new Map<string, RestaurantResult["people"][number]>();
      for (const person of existing.people) {
        peopleById.set(person.personId, { ...person, meals: [...person.meals] });
      }
      for (const person of restaurant.people) {
        const existingPerson = peopleById.get(person.personId);
        if (!existingPerson) {
          peopleById.set(person.personId, { ...person, meals: [...person.meals] });
          continue;
        }
        const uniqueMeals = new Map([...existingPerson.meals, ...person.meals].map((meal) => [meal.id, meal] as const));
        const rank = (meal: MealSuggestion) => meal.servingRole === "full_meal" ? 0 : meal.servingRole === "side" ? 1 : 2;
        existingPerson.meals = [...uniqueMeals.values()].sort((left, right) => rank(left) - rank(right));
      }

      existing.people = [...peopleById.values()];
      existing.sources = [...new Map([...existing.sources, ...restaurant.sources].map((source) => [source.id, source] as const)).values()];
      existing.warnings = [...new Set([...existing.warnings, ...restaurant.warnings])];
      existing.allergyNotes = [...new Map([...existing.allergyNotes, ...restaurant.allergyNotes].map((note) => [note.id, note] as const)).values()];
    }
  }
  return [...byRestaurant.values()];
}

function ingredientDisclosureText(disclosure: IngredientDisclosure): string {
  switch (disclosure) {
    case "complete_ingredient_list":
      return "These ingredients are from the source's definitive ingredient list for this item or configuration.";
    case "description_only":
      return "These ingredients are mentioned in the menu description; the list may be incomplete.";
    case "not_stated":
      return "The reviewed source does not state the ingredients.";
    case "unknown":
      return "Ingredient information is unknown from the available evidence.";
  }
}

const newId = () => globalThis.crypto?.randomUUID?.() ?? `id-${Date.now()}-${Math.random().toString(16).slice(2)}`;

function formatRestaurantCities(cities: string[]): string {
  return cities.length > 0 ? cities.join(", ") : "City not verified";
}

function formatCuisineTypes(cuisines: string[]): string {
  return cuisines.map((cuisine) => cuisine.replaceAll("_", " ").replace(/(^|\s)\S/g, (letter) => letter.toUpperCase())).join(", ");
}

function SeverityMarker({ value }: { value: Severity }) {
  return (
    <svg className={`severity-marker marker-${value}`} viewBox="0 0 24 24" aria-hidden="true" focusable="false">
      <path d="M10.25 4.8c.78-1.35 2.72-1.35 3.5 0l7.1 12.3c.78 1.35-.19 3.05-1.75 3.05H4.9c-1.56 0-2.53-1.7-1.75-3.05z" />
      <text x="12" y="17">!</text>
    </svg>
  );
}

function Dialog({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div className="dialog-backdrop" role="presentation">
      <section className="dialog" role="alertdialog" aria-modal="true" aria-labelledby="dialog-title">
        <h2 id="dialog-title">{title}</h2>{children}
      </section>
    </div>
  );
}

function RestrictionDetailsDialog({ onClose }: { onClose: () => void }) {
  const closeButtonRef = useRef<HTMLButtonElement>(null);
  const onCloseRef = useRef(onClose);
  onCloseRef.current = onClose;

  useEffect(() => {
    closeButtonRef.current?.focus();
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") onCloseRef.current();
    };
    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, []);

  return <div className="dialog-backdrop restriction-details-backdrop" role="presentation" onMouseDown={(event) => {
    if (event.target === event.currentTarget) onClose();
  }}>
    <section className="dialog restriction-details-dialog" role="dialog" aria-modal="true" aria-labelledby="restriction-details-title">
      <button ref={closeButtonRef} className="icon-button restriction-details-close" type="button" onClick={onClose} aria-label="Close restriction level details">×</button>
      <h2 id="restriction-details-title">Restriction level details</h2>
      <div className="severity-options">
        {SEVERITIES.map((item) => <div className="severity-option severity-option-readonly" key={item.value}>
          <span className="severity-option-marker"><SeverityMarker value={item.value} /><span className="severity-short-label">{item.shortLabel}</span></span>
          <span><span className="severity-title">{item.title}{item.value === 2 ? " · Default" : ""}</span><span className="severity-description">{item.description}</span></span>
        </div>)}
      </div>
    </section>
  </div>;
}

function SeverityChoices({
  value,
  onChange,
  label,
}: {
  value?: Severity;
  onChange: (value: Severity) => void;
  label: string;
}) {
  return (
    <div className="severity-choices" role="group" aria-label={`Restriction level for ${label}`}>
      {SEVERITIES.map((item) => <button
        className={`severity-choice marker-${item.value}`}
        type="button"
        key={item.value}
        aria-pressed={value === item.value}
        aria-label={`${item.shortLabel}: ${item.title}. ${item.description}`}
        title={`${item.shortLabel}: ${item.title}`}
        onClick={() => onChange(item.value)}
      >{item.shortLabel}</button>)}
    </div>
  );
}

function isUnknownAllergenWarning(warning: string): boolean {
  return warning.startsWith("The allergen status for this menu item is not confirmed");
}

function isUnreviewedCatalogWarning(warning: string): boolean {
  return warning.includes("has not been independently checked");
}

function SourceLinks({
  sources,
  citations = [],
}: {
  sources: RestaurantResult["sources"];
  citations?: Citation[];
}) {
  const grouped = new Map<string, {
    url: string;
    labels: Set<string>;
    checkedDates: Set<string>;
    descriptions: Set<string>;
    locations: Set<string>;
  }>();
  const getGroup = (url: string) => {
    try {
      const normalizedUrl = new URL(url);
      normalizedUrl.hash = "";
      if (normalizedUrl.pathname.length > 1) normalizedUrl.pathname = normalizedUrl.pathname.replace(/\/+$/, "");
      const key = normalizedUrl.toString();
      let group = grouped.get(key);
      if (!group) {
        group = { url, labels: new Set(), checkedDates: new Set(), descriptions: new Set(), locations: new Set() };
        grouped.set(key, group);
      }
      return group;
    } catch {
      let group = grouped.get(url);
      if (!group) {
        group = { url, labels: new Set(), checkedDates: new Set(), descriptions: new Set(), locations: new Set() };
        grouped.set(url, group);
      }
      return group;
    }
  };
  for (const source of sources) {
    const group = getGroup(source.url);
    if (source.label.trim()) group.labels.add(source.label.trim());
    if (source.lastCheckedOn.trim() && source.lastCheckedOn !== "Not recorded") group.checkedDates.add(source.lastCheckedOn.trim());
  }
  for (const citation of citations) {
    const group = getGroup(citation.url);
    if (citation.label.trim()) group.labels.add(citation.label.trim());
    if (citation.lastCheckedOn.trim() && citation.lastCheckedOn !== "Not recorded") group.checkedDates.add(citation.lastCheckedOn.trim());
    if (citation.excerpt?.trim()) group.descriptions.add(citation.excerpt.trim());
    if (citation.sourceLocation?.trim()) group.locations.add(citation.sourceLocation.trim());
  }
  if (!grouped.size) return <p className="muted">No source links available.</p>;
  return (
    <ul className="source-list">
      {[...grouped.entries()].map(([key, source]) => (
        <li key={key}>
          <a href={source.url} target="_blank" rel="noreferrer">{[...source.labels].join(" · ") || "Restaurant source"} ↗</a>
          {source.checkedDates.size > 0 && <span className="source-meta">Checked {[...source.checkedDates].join("; ")}</span>}
          {source.locations.size > 0 && <span className="source-meta">Sections: {[...source.locations].join("; ")}</span>}
          {source.descriptions.size > 0 && <span className="source-meta">Evidence: {[...source.descriptions].join("; ")}</span>}
        </li>
      ))}
    </ul>
  );
}

export default function Home() {
  const [screen, setScreen] = useState<Screen>("welcome");
  const [hydrated, setHydrated] = useState(false);
  const [people, setPeople] = useState<Person[]>([]);
  const [draft, setDraft] = useState<Person | null>(null);
  const [editingPersonId, setEditingPersonId] = useState<string | null>(null);
  const [activeNeedId, setActiveNeedId] = useState<string | null>(null);
  const [selectedNeeds, setSelectedNeeds] = useState<Need[]>([]);
  const [nameError, setNameError] = useState("");
  const [customText, setCustomText] = useState("");
  const [customSeverity, setCustomSeverity] = useState<Severity>(2);
  const [customError, setCustomError] = useState("");
  const [customOpen, setCustomOpen] = useState(false);
  const [restrictionDetailsOpen, setRestrictionDetailsOpen] = useState(false);
  const [focusCustomOnOpen, setFocusCustomOnOpen] = useState(false);
  const [removePrompt, setRemovePrompt] = useState<Removal | null>(null);
  const [exitPrompt, setExitPrompt] = useState<ExitPrompt>(null);
  const [needsExitPrompt, setNeedsExitPrompt] = useState(false);
  const [selectedRestaurant, setSelectedRestaurant] = useState<RestaurantResult | null>(null);
  const [selectedRestaurantIsSample, setSelectedRestaurantIsSample] = useState(false);
  const [selectedMeal, setSelectedMeal] = useState<MealSuggestion | SampleMenuItem | null>(null);
  const [resultMode, setResultMode] = useState<ResultMode>("best");
  const [liveResponse, setLiveResponse] = useState<SearchResponse | null>(null);
  const [personByRequestId, setPersonByRequestId] = useState<Record<string, Person>>({});
  const [searchError, setSearchError] = useState(false);
  const [searching, setSearching] = useState(false);
  const [appliedCategories, setAppliedCategories] = useState<string[]>([]);
  const [pendingCategories, setPendingCategories] = useState<string[]>([]);
  const [filterExpanded, setFilterExpanded] = useState(false);
  const customInputRef = useRef<HTMLInputElement>(null);
  const restrictionDetailsButtonRef = useRef<HTMLButtonElement>(null);
  const restrictionDetailsWasOpenRef = useRef(false);
  const pendingBrowserTargetRef = useRef<AppHistoryEntry | null>(null);
  const skipNextPopRef = useRef(false);
  const activeOverlayRef = useRef<AppHistoryEntry["overlay"] | null>(null);
  const currentAppStateRef = useRef({
    screen,
    people,
    draft,
    editingPersonId,
    selectedNeeds,
    customText,
    customOpen,
    selectedRestaurant,
    selectedMeal,
    resultMode,
    liveResponse,
    searchError,
    filterExpanded,
    restrictionDetailsOpen,
  });
  currentAppStateRef.current = {
    screen,
    people,
    draft,
    editingPersonId,
    selectedNeeds,
    customText,
    customOpen,
    selectedRestaurant,
    selectedMeal,
    resultMode,
    liveResponse,
    searchError,
    filterExpanded,
    restrictionDetailsOpen,
  };

  const buildHistoryEntry = (target: Screen, personId?: string, needId?: string, overlay?: AppHistoryEntry["overlay"]): AppHistoryEntry => ({
    app: "food-with-friends",
    screen: target,
    ...((personId ?? (["person", "needs", "severity"].includes(target) ? currentAppStateRef.current.draft?.id : undefined)) ? {
      personId: personId ?? currentAppStateRef.current.draft?.id,
    } : {}),
    ...(needId ? { needId } : {}),
    ...(overlay ? { overlay } : {}),
  });

  const navigateToScreen = (target: Screen, personId?: string, needId?: string) => {
    if (hydrated && target !== currentAppStateRef.current.screen) {
      if (currentAppStateRef.current.restrictionDetailsOpen) {
        activeOverlayRef.current = null;
        setRestrictionDetailsOpen(false);
      }
      if (currentAppStateRef.current.filterExpanded) {
        activeOverlayRef.current = null;
        setFilterExpanded(false);
      }
      const entry = buildHistoryEntry(target, personId, needId);
      const existing = window.history.state && typeof window.history.state === "object" ? window.history.state : {};
      window.history.pushState({ ...existing, [APP_HISTORY_KEY]: entry }, "", window.location.href);
    }
    setScreen(target);
  };

  const pushOverlayHistoryEntry = (overlay: NonNullable<AppHistoryEntry["overlay"]>) => {
    const existingEntry = appHistoryEntryFrom(window.history.state);
    const entry = buildHistoryEntry(currentAppStateRef.current.screen, existingEntry?.personId, existingEntry?.needId, overlay);
    const existing = window.history.state && typeof window.history.state === "object" ? window.history.state : {};
    window.history.pushState({ ...existing, [APP_HISTORY_KEY]: entry }, "", window.location.href);
  };

  const closeOverlayWithHistory = (overlay: NonNullable<AppHistoryEntry["overlay"]>) => {
    if (appHistoryEntryFrom(window.history.state)?.overlay === overlay) window.history.back();
    else {
      activeOverlayRef.current = null;
      if (overlay === "filter") setFilterExpanded(false);
      else setRestrictionDetailsOpen(false);
    }
  };

  const restoreHistoryEntry = (entry: AppHistoryEntry, draftOverride?: Person) => {
    const current = currentAppStateRef.current;
    if (entry.screen === "welcome" && current.people.length > 0) {
      const groupEntry = buildHistoryEntry("group");
      const existing = window.history.state && typeof window.history.state === "object" ? window.history.state : {};
      window.history.replaceState({ ...existing, [APP_HISTORY_KEY]: groupEntry }, "", window.location.href);
      setScreen("group");
      return;
    }
    if (["person", "needs", "severity"].includes(entry.screen)) {
      const person = (draftOverride?.id === entry.personId ? draftOverride : null)
        ?? (current.draft?.id === entry.personId ? current.draft : null)
        ?? current.people.find((item) => item.id === entry.personId)
        ?? null;
      if (!person) {
        setDraft(null);
        setEditingPersonId(null);
        setSelectedNeeds([]);
        setActiveNeedId(null);
        setScreen("group");
        return;
      }
      const copy = copyPerson(person);
      setDraft(copy);
      setEditingPersonId(current.people.some((item) => item.id === person.id) ? person.id : null);
      setSelectedNeeds(entry.screen === "needs" && current.draft?.id === person.id
        ? current.selectedNeeds.map((need) => ({ ...need }))
        : copyPerson(person).needs);
      setActiveNeedId(entry.screen === "severity" ? entry.needId ?? null : null);
    } else if (entry.screen === "group") {
      setActiveNeedId(null);
    }
    activeOverlayRef.current = entry.overlay ?? null;
    setRestrictionDetailsOpen(entry.overlay === "restriction-details");
    setFilterExpanded(entry.overlay === "filter");
    setScreen(entry.screen);
  };

  useEffect(() => {
    try {
      const raw = window.sessionStorage.getItem(SESSION_KEY);
      if (raw) {
        const state = JSON.parse(raw) as Partial<PersistedAppState>;
        if (state && typeof state === "object" && Array.isArray(state.people)) {
          const validScreens: Screen[] = ["welcome", "person", "needs", "severity", "group", "results", "restaurant", "meal"];
          if (state.screen && validScreens.includes(state.screen)) setScreen(state.screen);
          setPeople(state.people);
          setDraft(state.draft ?? null);
          setEditingPersonId(state.editingPersonId ?? null);
          setActiveNeedId(state.activeNeedId ?? null);
          setSelectedNeeds(state.selectedNeeds ?? state.draft?.needs ?? []);
          setCustomText(state.customText ?? "");
          setCustomSeverity(state.customSeverity ?? 2);
          setCustomOpen(state.customOpen ?? false);
          setRestrictionDetailsOpen(state.restrictionDetailsOpen ?? false);
          setSelectedRestaurant(state.selectedRestaurant ?? null);
          setSelectedMeal(state.selectedMeal ?? null);
          setResultMode(state.resultMode ?? "best");
          setLiveResponse(state.liveResponse ?? null);
          setPersonByRequestId(state.personByRequestId ?? {});
          setSearchError(state.searchError ?? Boolean(state.searching));
          setSearching(false);
          setAppliedCategories(state.appliedCategories ?? []);
          setPendingCategories(state.pendingCategories ?? state.appliedCategories ?? []);
          setFilterExpanded(state.filterExpanded ?? false);
        }
      }
    } catch {
      try {
        window.sessionStorage.removeItem(SESSION_KEY);
      } catch {
        // Keep the app usable if browser storage is unavailable.
      }
    } finally {
      setHydrated(true);
    }
  }, []);

  useEffect(() => {
    if (!hydrated) return;
    const state: PersistedAppState = {
      screen,
      people,
      draft,
      editingPersonId,
      activeNeedId,
      selectedNeeds,
      customText,
      customSeverity,
      customOpen,
      restrictionDetailsOpen,
      selectedRestaurant,
      selectedMeal,
      resultMode,
      liveResponse,
      personByRequestId,
      searchError,
      appliedCategories,
      pendingCategories,
      filterExpanded,
      searching,
    };
    try {
      window.sessionStorage.setItem(SESSION_KEY, JSON.stringify(state));
    } catch {
      // Keep the app usable if browser storage is unavailable or full.
    }
  }, [hydrated, screen, people, draft, editingPersonId, activeNeedId, selectedNeeds, customText, customSeverity,
    customOpen, restrictionDetailsOpen, selectedRestaurant, selectedMeal, resultMode, liveResponse, personByRequestId, searchError,
    appliedCategories, pendingCategories, filterExpanded, searching]);

  useEffect(() => {
    if (!hydrated) return;
    const currentEntry = appHistoryEntryFrom(window.history.state);
    activeOverlayRef.current = currentEntry?.overlay ?? null;
    if (currentEntry?.overlay === "restriction-details") setRestrictionDetailsOpen(true);
    if (currentEntry?.overlay === "filter") setFilterExpanded(true);
    const activeOverlay = currentEntry?.overlay
      ?? (restrictionDetailsOpen ? "restriction-details" : filterExpanded ? "filter" : undefined);
    const currentRoute = buildHistoryEntry(screen, draft?.id ?? editingPersonId ?? undefined, activeNeedId ?? undefined, activeOverlay);
    const existingState = window.history.state && typeof window.history.state === "object" ? window.history.state : {};

    if (!currentEntry) {
      const previousScreen: Partial<Record<Screen, Screen>> = {
        person: "group",
        needs: "person",
        severity: "person",
        results: "group",
        restaurant: "results",
        meal: "restaurant",
      };
      const parent = previousScreen[screen] ?? (screen === "group" ? "group" : undefined);
      if (parent) {
        const parentEntry = buildHistoryEntry(parent, ["person", "needs", "severity"].includes(parent) ? draft?.id ?? editingPersonId ?? undefined : undefined);
        window.history.replaceState({ ...existingState, [APP_HISTORY_KEY]: parentEntry }, "", window.location.href);
        window.history.pushState({ ...existingState, [APP_HISTORY_KEY]: currentRoute }, "", window.location.href);
      } else {
        window.history.replaceState({ ...existingState, [APP_HISTORY_KEY]: currentRoute }, "", window.location.href);
      }
    } else if (!pendingBrowserTargetRef.current) {
      window.history.replaceState({ ...existingState, [APP_HISTORY_KEY]: currentRoute }, "", window.location.href);
    }

    const handlePopState = (event: PopStateEvent) => {
      if (skipNextPopRef.current) {
        skipNextPopRef.current = false;
        return;
      }
      const current = currentAppStateRef.current;
      const target = appHistoryEntryFrom(event.state);

      if (current.restrictionDetailsOpen || current.filterExpanded || activeOverlayRef.current) {
        activeOverlayRef.current = null;
        setRestrictionDetailsOpen(false);
        setFilterExpanded(false);
        return;
      }

      const original = current.editingPersonId
        ? current.people.find((person) => person.id === current.editingPersonId)
        : null;
      const personChanges = current.screen === "person" && current.draft
        ? original
          ? !personMatches(current.draft, original)
          : current.draft.name.length > 0 || current.draft.needs.length > 0
        : false;
      const needChanges = current.screen === "needs" && current.draft
        ? !needsMatch(current.selectedNeeds, current.draft.needs)
          || (current.customOpen && current.customText.trim().length > 0)
        : false;

      if (target && (personChanges || needChanges)) {
        pendingBrowserTargetRef.current = target;
        if (needChanges) setNeedsExitPrompt(true);
        else setExitPrompt("group");
        return;
      }
      if (target) restoreHistoryEntry(target);
    };

    window.addEventListener("popstate", handlePopState);
    return () => window.removeEventListener("popstate", handlePopState);
  }, [hydrated]);

  useEffect(() => {
    if (!hydrated || pendingBrowserTargetRef.current) return;
    const current = appHistoryEntryFrom(window.history.state);
    if (!current) return;
    const overlay = restrictionDetailsOpen
      ? "restriction-details"
      : filterExpanded
        ? "filter"
        : current.overlay;
    const entry = buildHistoryEntry(screen, draft?.id ?? editingPersonId ?? undefined, activeNeedId ?? undefined, overlay);
    const existingState = window.history.state && typeof window.history.state === "object" ? window.history.state : {};
    window.history.replaceState({ ...existingState, [APP_HISTORY_KEY]: entry }, "", window.location.href);
  }, [hydrated, screen, draft?.id, editingPersonId, activeNeedId, restrictionDetailsOpen, filterExpanded]);

  useEffect(() => {
    if (!hydrated || screen !== "needs" || !customOpen || !focusCustomOnOpen) return;
    const frame = window.requestAnimationFrame(() => {
      customInputRef.current?.scrollIntoView({ block: "center", behavior: "smooth" });
      customInputRef.current?.focus({ preventScroll: true });
      setFocusCustomOnOpen(false);
    });
    return () => window.cancelAnimationFrame(frame);
  }, [hydrated, screen, customOpen, focusCustomOnOpen]);

  useEffect(() => {
    if (restrictionDetailsWasOpenRef.current && !restrictionDetailsOpen && screen === "needs") {
      restrictionDetailsButtonRef.current?.focus();
    }
    restrictionDetailsWasOpenRef.current = restrictionDetailsOpen;
  }, [restrictionDetailsOpen, screen]);

  const activeNeed = useMemo(
    () => draft?.needs.find((need) => need.id === activeNeedId) ?? null,
    [draft, activeNeedId],
  );

  if (!hydrated) return null;

  const beginPerson = () => {
    const person = { id: newId(), name: "", needs: [] };
    setDraft(person);
    setEditingPersonId(null);
    setSelectedNeeds([]);
    setNameError("");
    setCustomText("");
    setCustomSeverity(2);
    navigateToScreen("person", person.id);
  };

  const openPerson = (person: Person) => {
    setDraft(copyPerson(person));
    setEditingPersonId(person.id);
    setSelectedNeeds(copyPerson(person).needs);
    setNameError("");
    navigateToScreen("person", person.id);
  };

  const openNeeds = () => {
    if (!draft) return;
    setSelectedNeeds(copyPerson(draft).needs);
    setCustomOpen(false);
    setFocusCustomOnOpen(false);
    setCustomText("");
    setCustomSeverity(2);
    setCustomError("");
    setNeedsExitPrompt(false);
    navigateToScreen("needs", draft.id);
  };

  const toggleNeed = (type: RestrictionType, label: string) => {
    const existing = selectedNeeds.find((need) => need.type === type && need.label.toLocaleLowerCase() === label.toLocaleLowerCase());
    setSelectedNeeds((current) => existing
      ? current.filter((need) => need.id !== existing.id)
      : [...current, { id: newId(), type, label, severity: 2 }]);
    setCustomError("");
  };

  const chooseNeedSeverity = (type: RestrictionType, label: string, severity: Severity) => {
    setSelectedNeeds((current) => {
      const existing = current.find((need) => need.type === type && need.label.toLocaleLowerCase() === label.toLocaleLowerCase());
      return existing
        ? current.map((need) => need.id === existing.id ? { ...need, severity } : need)
        : [...current, { id: newId(), type, label, severity }];
    });
  };

  const addCustomNeed = (event: FormEvent) => {
    event.preventDefault();
    const label = customText.trim();
    if (!label) {
      setCustomError("Enter a name for this need.");
      return;
    }
    if (selectedNeeds.some((need) => need.label.toLocaleLowerCase() === label.toLocaleLowerCase())) {
      setCustomError("This need is already selected.");
      return;
    }
    setSelectedNeeds((current) => [...current, { id: newId(), type: "custom", label, severity: customSeverity }]);
    setCustomText("");
    setCustomSeverity(2);
    setCustomError("");
    setCustomOpen(false);
    setFocusCustomOnOpen(false);
  };

  const needsForCommit = (includeCustomText: boolean): Need[] | null => {
    const label = includeCustomText && customOpen ? customText.trim() : "";
    if (!label) return selectedNeeds;
    if (selectedNeeds.some((need) => need.label.toLocaleLowerCase() === label.toLocaleLowerCase())) {
      setCustomError("This need is already selected.");
      return null;
    }
    return [...selectedNeeds, { id: newId(), type: "custom", label, severity: customSeverity }];
  };

  const saveSelectedNeeds = (includeCustomText = true, shouldNavigate = true): Person | null => {
    if (!draft) return null;
    const needs = needsForCommit(includeCustomText);
    if (!needs) return null;
    const updated = copyPerson({ ...draft, needs });
    setDraft(updated);
    setSelectedNeeds(copyPerson(updated).needs);
    setCustomText("");
    setCustomError("");
    setNeedsExitPrompt(false);
    if (shouldNavigate) navigateToScreen("person", draft.id);
    return updated;
  };

  const discardSelectedNeeds = (shouldNavigate = true) => {
    if (draft) setSelectedNeeds(copyPerson(draft).needs);
    setCustomText("");
    setCustomError("");
    setNeedsExitPrompt(false);
    if (shouldNavigate && draft) navigateToScreen("person", draft.id);
  };

  const savePerson = (personToSave: Person | null = draft, shouldNavigate = true): boolean => {
    if (!personToSave) return false;
    setDraft(personToSave);
    const name = personToSave.name.trim();
    if (!name) {
      setNameError("Please enter a name.");
      navigateToScreen("person", personToSave.id);
      return false;
    }
    const isDuplicate = people.some((person) =>
      person.id !== editingPersonId && person.name.trim().toLocaleLowerCase() === name.toLocaleLowerCase(),
    );
    if (isDuplicate) {
      setNameError("That name is already used in this group.");
      navigateToScreen("person", personToSave.id);
      return false;
    }
    const saved = { ...personToSave, name };
    setPeople((current) => editingPersonId
      ? current.map((person) => person.id === editingPersonId ? saved : person)
      : [...current, saved]);
    setDraft(null);
    setEditingPersonId(null);
    setSelectedNeeds([]);
    setNameError("");
    if (shouldNavigate) navigateToScreen("group");
    return true;
  };

  const personHasUnsavedChanges = () => {
    if (!draft) return false;
    const original = editingPersonId ? people.find((person) => person.id === editingPersonId) : null;
    const draftIsChanged = original
      ? !personMatches(draft, original)
      : draft.name.length > 0 || draft.needs.length > 0;
    const needsAreChanged = screen === "needs" && !needsMatch(selectedNeeds, draft.needs);
    const customTextIsPending = screen === "needs" && customOpen && customText.trim().length > 0;
    return draftIsChanged || needsAreChanged || customTextIsPending;
  };

  const discardPersonDraft = (shouldNavigate = true) => {
    setDraft(null);
    setEditingPersonId(null);
    setSelectedNeeds([]);
    setCustomText("");
    setCustomError("");
    setExitPrompt(null);
    if (shouldNavigate) navigateToScreen("group");
  };

  const returnToGroup = () => {
    if (personHasUnsavedChanges()) {
      setExitPrompt("group");
      return;
    }
    discardPersonDraft();
  };

  const handleLogoClick = () => {
    returnToGroup();
  };

  const handleNeedsBack = () => {
    if (draft && (!needsMatch(selectedNeeds, draft.needs) || (customOpen && customText.trim().length > 0))) setNeedsExitPrompt(true);
    else if (draft) navigateToScreen("person", draft.id);
  };

  const confirmPersonSaveAndExit = () => {
    const needs = screen === "needs" ? needsForCommit(true) : null;
    if (screen === "needs" && !needs) {
      setExitPrompt(null);
      return;
    }
    const personToSave = screen === "needs" && draft && needs ? { ...draft, needs } : draft;
    setExitPrompt(null);
    savePerson(personToSave);
  };

  const finishBrowserNavigation = (entry: AppHistoryEntry, personOverride?: Person) => {
    pendingBrowserTargetRef.current = null;
    setExitPrompt(null);
    setNeedsExitPrompt(false);
    restoreHistoryEntry(entry, personOverride);
  };

  const confirmExitSave = () => {
    const target = pendingBrowserTargetRef.current;
    if (!target) {
      confirmPersonSaveAndExit();
      return;
    }
    const needs = screen === "needs" ? needsForCommit(true) : null;
    if (screen === "needs" && !needs) return;
    const personToSave = screen === "needs" && draft && needs ? { ...draft, needs } : draft;
    if (!savePerson(personToSave, false)) return;
    finishBrowserNavigation(target);
  };

  const confirmExitDiscard = () => {
    const target = pendingBrowserTargetRef.current;
    if (!target) {
      discardPersonDraft();
      return;
    }
    discardPersonDraft(false);
    finishBrowserNavigation(target);
  };

  const confirmNeedsSave = () => {
    const target = pendingBrowserTargetRef.current;
    if (!target) {
      saveSelectedNeeds();
      return;
    }
    const updated = saveSelectedNeeds(true, false);
    if (updated) finishBrowserNavigation(target, updated);
  };

  const confirmNeedsDiscard = () => {
    const target = pendingBrowserTargetRef.current;
    if (!target) {
      discardSelectedNeeds();
      return;
    }
    const baseline = draft ? copyPerson(draft) : undefined;
    discardSelectedNeeds(false);
    finishBrowserNavigation(target, baseline);
  };

  const keepBrowserEditing = () => {
    if (!pendingBrowserTargetRef.current) {
      setExitPrompt(null);
      setNeedsExitPrompt(false);
      return;
    }
    pendingBrowserTargetRef.current = null;
    setExitPrompt(null);
    setNeedsExitPrompt(false);
    skipNextPopRef.current = true;
    window.history.forward();
  };

  const confirmRemoval = () => {
    if (!removePrompt) return;
    if (removePrompt.kind === "need" && draft) {
      setDraft({ ...draft, needs: draft.needs.filter((need) => need.id !== removePrompt.id) });
    } else if (removePrompt.kind === "person") {
      setPeople((current) => current.filter((person) => person.id !== removePrompt.id));
    }
    setRemovePrompt(null);
  };

  const search = async () => {
    setSelectedRestaurant(null);
    setSelectedRestaurantIsSample(false);
    setSelectedMeal(null);
    setLiveResponse(null);
    setPersonByRequestId({});
    setSearchError(false);
    setResultMode("best");
    setAppliedCategories([]);
    setPendingCategories([]);
    setFilterExpanded(false);
    navigateToScreen("results");
    const endpoint = process.env.NEXT_PUBLIC_SEARCH_FUNCTION_URL;
    if (!endpoint) return;

    setSearching(true);
    try {
      const { request, personByRequestId: localPeople } = createSearchRequest(people);
      const response = await searchRestaurants(endpoint, request);
      setLiveResponse(response);
      setPersonByRequestId(Object.fromEntries(localPeople.entries()));
    } catch {
      setSearchError(true);
    } finally {
      setSearching(false);
    }
  };

  const openSampleRestaurant = () => {
    setSelectedRestaurant(sampleRestaurant);
    setSelectedRestaurantIsSample(true);
    navigateToScreen("restaurant");
  };

  const openLiveRestaurant = (restaurant: RestaurantResult) => {
    setSelectedRestaurant(restaurant);
    setSelectedRestaurantIsSample(false);
    navigateToScreen("restaurant");
  };

  const changeSeverity = (value: Severity) => {
    if (!draft || !activeNeedId) return;
    setDraft({
      ...draft,
      needs: draft.needs.map((need) => need.id === activeNeedId ? { ...need, severity: value } : need),
    });
    setActiveNeedId(null);
    navigateToScreen("person", draft.id);
  };

  const partialGroups = people.length >= 3
    ? [people.slice(0, 2), people.slice(1, 3)]
    : people.map((person) => [person]);

  const demoPartialGroups = (people.length >= 3 ? partialGroups : partialGroups.slice(0, 2)).map((group, groupIndex) => ({
    people: group,
    restaurants: [sampleRestaurant, { ...sampleRestaurant, id: `${sampleRestaurant.id}-again-${groupIndex}` }],
  }));
  const unfilteredResultRestaurants = liveResponse
    ? liveResponse.outcome === "full"
      ? [...liveResponse.matches, ...liveResponse.partialGroups.flatMap((group) => group.restaurants)]
      : liveResponse.outcome === "partial"
        ? liveResponse.partialGroups.flatMap((group) => group.restaurants)
        : []
    : resultMode === "none"
      ? []
      : resultMode === "partial"
        ? demoPartialGroups.flatMap((group) => group.restaurants)
        : [sampleRestaurant];
  const availableCategories = [...new Set(unfilteredResultRestaurants.flatMap((restaurant) => restaurant.cuisineTypes))]
    .sort((a, b) => a.localeCompare(b));
  const filteredLiveMatches = (liveResponse?.outcome === "full" ? liveResponse.matches : [])
    .filter((restaurant) => categoryMatches(restaurant, appliedCategories));
  const filteredLivePartialGroups = (liveResponse && (liveResponse.outcome === "partial" || liveResponse.outcome === "full") ? liveResponse.partialGroups : [])
    .map((group) => ({ ...group, restaurants: group.restaurants.filter((restaurant) => categoryMatches(restaurant, appliedCategories)) }))
    .filter((group) => group.restaurants.length > 0)
    .sort((a, b) => b.personIds.length - a.personIds.length);
  const filteredLivePartialRestaurants = mergePartialRestaurants(filteredLivePartialGroups);
  const filteredDemoPartialGroups = demoPartialGroups
    .map((group) => ({ ...group, restaurants: group.restaurants.filter((restaurant) => categoryMatches(restaurant, appliedCategories)) }))
    .filter((group) => group.restaurants.length > 0);
  const filterResultsEmpty = appliedCategories.length > 0 && (
    liveResponse?.outcome === "full"
      ? filteredLiveMatches.length === 0 && filteredLivePartialRestaurants.length === 0
      : liveResponse?.outcome === "partial"
        ? filteredLivePartialRestaurants.length === 0
        : !liveResponse && resultMode !== "none"
          ? resultMode === "partial" ? filteredDemoPartialGroups.length === 0 : !categoryMatches(sampleRestaurant, appliedCategories)
          : false
  );

  const togglePendingCategory = (category: string) => {
    setPendingCategories((current) => current.includes(category)
      ? current.filter((item) => item !== category)
      : [...current, category]);
  };

  const applyCategories = () => {
    setAppliedCategories([...pendingCategories]);
    closeOverlayWithHistory("filter");
  };

  const clearCategories = () => {
    setAppliedCategories([]);
    setPendingCategories([]);
    closeOverlayWithHistory("filter");
  };

  const toggleFilterExpanded = () => {
    if (filterExpanded) {
      closeOverlayWithHistory("filter");
      return;
    }
    setPendingCategories([...appliedCategories]);
    activeOverlayRef.current = "filter";
    setFilterExpanded(true);
    pushOverlayHistoryEntry("filter");
  };

  const openRestrictionDetails = () => {
    if (restrictionDetailsOpen) return;
    activeOverlayRef.current = "restriction-details";
    setRestrictionDetailsOpen(true);
    pushOverlayHistoryEntry("restriction-details");
  };

  const closeRestrictionDetails = () => closeOverlayWithHistory("restriction-details");

  const filterControls = availableCategories.length > 0 ? <CategoryFilter
    categories={availableCategories}
    expanded={filterExpanded}
    selected={pendingCategories}
    appliedCount={appliedCategories.length}
    onToggleExpanded={toggleFilterExpanded}
    onToggleCategory={togglePendingCategory}
    onApply={applyCategories}
    onClear={clearCategories}
  /> : null;

  const header = (
    <header className="topbar">
      <button className="brand" type="button" onClick={handleLogoClick} aria-label="Food with Friends home">
        <Image className="brand-logo" src={logoSrc} alt="" width={40} height={40} />
        <span>Food with Friends</span>
      </button>
      {["results", "restaurant", "meal"].includes(screen) && (
        <button className="header-action" type="button" onClick={() => navigateToScreen("group")}>Edit group</button>
      )}
    </header>
  );

  let content: ReactNode;
  if (screen === "welcome") {
    content = <section className="welcome"><div className="welcome-art" aria-hidden="true"><Image src={logoSrc} alt="" width={124} height={120} priority /></div>
      <h1>Welcome</h1>
      <p className="lead">Welcome to Food with Friends! Enter names and dietary needs for everyone in your group, and we'll find meals at Utah Valley restaurants for each of you.</p>
      <button className="button button-primary button-full" onClick={() => navigateToScreen("group")}>Get started</button>
    </section>;
  } else if (screen === "person" && draft) {
    content = <>
      <button className="back-link" onClick={returnToGroup}><span aria-hidden="true">←</span> Back to My group</button>
      <label className="field-label" htmlFor="person-name">Name</label>
      <input id="person-name" type="text" maxLength={32} autoComplete="off" required aria-required="true" value={draft.name}
        onChange={(event) => { setDraft({ ...draft, name: event.target.value }); setNameError(""); }}
        aria-invalid={Boolean(nameError)} aria-describedby="name-error" />
      <p className="error" id="name-error" role="alert">{nameError}</p>
      <div className="section-row"><h2>Dietary needs</h2></div>
      {draft.needs.length > 0 && <div className="need-list">
        {draft.needs.map((need) => {
          const severity = severityInfo(need.severity);
          return <div className="need-row" key={need.id}>
            <span className="need-name">{need.label}</span>
            <button className="severity-button" onClick={() => { setActiveNeedId(need.id); navigateToScreen("severity", draft.id, need.id); }}
              aria-label={`Change restriction level for ${need.label}. Current level: ${severity.shortLabel}. ${severity.title}`}>
              <SeverityMarker value={need.severity} /><span className="severity-short-label">{severity.shortLabel}</span>
            </button>
            <button className="icon-button" onClick={() => setRemovePrompt({ kind: "need", id: need.id })} aria-label={`Remove ${need.label}`}>×</button>
          </div>;
        })}
      </div>}
      <button className="add-row" onClick={openNeeds}><span className="add-circle" aria-hidden="true">+</span><span>Add dietary needs</span></button>
      <footer className="actions"><button className="button button-primary button-full" onClick={() => savePerson()} disabled={!draft.name.trim()} aria-label={`Save ${draft.name.trim() || "person"}'s information`}>
        Save {draft.name.trim() ? `${draft.name.trim()}'s` : "person's"} information
      </button></footer>
    </>;
  } else if (screen === "needs" && draft) {
    content = <>
      <div className="needs-topbar">
        <button className="back-link" onClick={handleNeedsBack}><span aria-hidden="true">←</span> Back</button>
        <div className="needs-actions">
          <button ref={restrictionDetailsButtonRef} className="button button-secondary restriction-details-trigger" type="button" onClick={openRestrictionDetails}>Restriction level details</button>
          <button className="button button-primary needs-done" onClick={() => saveSelectedNeeds()}>Done</button>
        </div>
      </div>
      <h1>Dietary needs</h1>
      <p className="small">Select needs and choose a level for each one.</p>
      <div className="restriction-list">
        {RESTRICTIONS.map((restriction) => {
          const selected = selectedNeeds.find((need) => need.type === restriction.type && need.label === restriction.label);
          return <article className={`restriction-row${selected ? " is-selected" : ""}`} key={restriction.type}>
            <button className="restriction-toggle" type="button" aria-pressed={Boolean(selected)} onClick={() => toggleNeed(restriction.type, restriction.label)}>
              <span className="selection-square" aria-hidden="true">{selected ? "✓" : ""}</span>
              <span>{restriction.label}</span>
            </button>
            <SeverityChoices
              value={selected?.severity}
              label={restriction.label}
              onChange={(severity) => chooseNeedSeverity(restriction.type, restriction.label, severity)}
            />
          </article>;
        })}
        {selectedNeeds.filter((need) => need.type === "custom").map((need) => <article className="restriction-row is-selected" key={need.id}>
          <button className="restriction-toggle" type="button" aria-pressed="true" onClick={() => toggleNeed("custom", need.label)}>
            <span className="selection-square" aria-hidden="true">✓</span><span>{need.label}</span>
          </button>
          <SeverityChoices value={need.severity} label={need.label} onChange={(severity) => chooseNeedSeverity("custom", need.label, severity)} />
        </article>)}
      </div>
      <section className={`custom-selector${customOpen ? " is-open" : ""}`}>
        <button className="custom-selector-toggle" type="button" aria-expanded={customOpen} onClick={() => {
          const opening = !customOpen;
          setCustomOpen(opening);
          setFocusCustomOnOpen(opening);
          setCustomError("");
        }}>
          <span>Custom</span><span aria-hidden="true">{customOpen ? "−" : "+"}</span>
        </button>
        {customOpen && <form className="custom-box" onSubmit={addCustomNeed}>
          <label className="field-label" htmlFor="custom-need">Custom need</label>
          <input ref={customInputRef} id="custom-need" type="text" maxLength={60} value={customText}
            onChange={(event) => { setCustomText(event.target.value); setCustomError(""); }} aria-describedby="custom-error" />
          <SeverityChoices value={customSeverity} label="custom need" onChange={setCustomSeverity} />
          <p className="error" id="custom-error" role="alert">{customError}</p>
          <button className="button button-primary button-full custom-add" type="submit" aria-label="Add custom need to selections">✓</button>
        </form>}
      </section>
    </>;
  } else if (screen === "severity" && draft && activeNeed) {
    content = <>
      <button className="back-link" onClick={() => { setActiveNeedId(null); navigateToScreen("person", draft.id); }}><span aria-hidden="true">←</span> Back</button>
      <h1>{activeNeed.label} restriction level</h1>
      <div className="severity-options">
        {SEVERITIES.map((item) => <button className="severity-option" key={item.value} aria-pressed={activeNeed.severity === item.value} onClick={() => changeSeverity(item.value)}>
          <span className="severity-option-marker"><SeverityMarker value={item.value} /><span className="severity-short-label">{item.shortLabel}</span></span>
          <span><span className="severity-title">{item.title}{item.value === 2 ? " · Default" : ""}</span><span className="severity-description">{item.description}</span></span>
        </button>)}
      </div>
    </>;
  } else if (screen === "group") {
    content = <>
      <div className="section-row"><h1>My group</h1></div>
      {!people.length && <p className="lead">Add group members to find restaurant options for everyone.</p>}
      <div className="people-grid">{people.map((person) => <article className="person-card" key={person.id}>
        <button className="person-card-open" type="button" onClick={() => openPerson(person)} aria-label={`Edit ${person.name}'s information`}>
          <span className="person-card-heading"><span className="person-name">{person.name}</span>
            <svg className="person-edit-icon" viewBox="0 0 20 20" aria-hidden="true" focusable="false"><path d="m3.5 13.7-.7 3.5 3.5-.7L16.7 6.1l-2.8-2.8L3.5 13.7Z" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinejoin="round" /><path d="m12.8 4.4 2.8 2.8" fill="none" stroke="currentColor" strokeWidth="1.7" /></svg>
          </span>
          {person.needs.length ? <span className="summary-needs">{person.needs.map((need) => <span className="summary-chip" key={need.id}>
            <SeverityMarker value={need.severity} /><span className="severity-short-label">{severityInfo(need.severity).shortLabel}</span><span aria-hidden="true">·</span>{need.label}
          </span>)}</span> : <span className="summary-empty">No dietary needs</span>}
        </button>
        <button className="icon-button person-remove" onClick={() => setRemovePrompt({ kind: "person", id: person.id })} aria-label={`Remove ${person.name}`}>×</button>
      </article>)}</div>
      <button className="add-row" onClick={beginPerson}><span className="add-circle" aria-hidden="true">+</span><span>Add group member</span></button>
      <footer className="group-foot"><button className="button button-primary button-search" onClick={search} disabled={!people.length}>Search Restaurants</button></footer>
    </>;
  } else if (screen === "results") {
    if (searching) {
      content = <><p className="eyebrow">Searching</p><h1>Finding restaurant ideas</h1><div className="loading-indicator" role="status" aria-label="Searching"><span /></div><p className="searching-note">Wait just a moment while our AI uses available menu information to suggest meal ideas for your group.</p></>;
    } else if (searchError) {
      content = <>
        <h1>Search unavailable</h1><p className="lead" role="alert">There was an error. Please try again later.</p>
        <button className="button button-primary" onClick={search}>Try again</button>
      </>;
    } else if (liveResponse) {
      content = <>
        {liveResponse.outcome === "none" ? <>
          <h1>No matches</h1><p className="lead">Edit your group and try again.</p>
          <button className="button button-primary" onClick={() => navigateToScreen("group")}>Edit group</button>
        </> : liveResponse.outcome === "partial" ? <>
          <div className="results-heading"><h1>Options that do not cover everyone in the group</h1>{filterControls}</div>
          <p className="lead">These restaurants have menu suggestions for some group members, but not everyone.</p>
          {filterResultsEmpty ? <FilterEmptyState onClear={clearCategories} /> : <div className="restaurant-list">{filteredLivePartialRestaurants.map((restaurant) => {
            const covered = restaurant.people.length;
            const total = people.length;
            const coverageLabel = covered === total
              ? `Menu suggestions for all ${total} people in your group`
              : `Menu suggestions for ${covered} of ${total} people in your group`;
            return <RestaurantCard key={restaurant.id} restaurant={restaurant} personNames={personByRequestId} coverageLabel={coverageLabel} onClick={() => openLiveRestaurant(restaurant)} />;
          })}</div>}
        </> : <>
          <div className="results-heading"><h1>Best matches</h1>{filterControls}</div>
          {filterResultsEmpty ? <FilterEmptyState onClear={clearCategories} /> : <div className="restaurant-list">{filteredLiveMatches.map((restaurant) => <RestaurantCard key={restaurant.id} restaurant={restaurant} personNames={personByRequestId} onClick={() => openLiveRestaurant(restaurant)} />)}</div>}
          {filteredLivePartialRestaurants.length > 0 && <section className="partial-section">
            <h2>Options that do not cover everyone in the group</h2>
            <p className="lead">These restaurants have menu suggestions for some group members, but not everyone.</p>
            <div className="restaurant-list">{filteredLivePartialRestaurants.map((restaurant) => {
              const covered = restaurant.people.length;
              const total = people.length;
              const coverageLabel = `Menu suggestions for ${covered} of ${total} people in your group`;
              return <RestaurantCard key={restaurant.id} restaurant={restaurant} personNames={personByRequestId} coverageLabel={coverageLabel} onClick={() => openLiveRestaurant(restaurant)} />;
            })}</div>
          </section>}
        </>}
      </>;
    } else content = <>
      <div className="prototype-note"><strong>Preview only.</strong> These sample cards are not matched to your group's needs and are not recommendations.</div>
      {resultMode === "none" ? <>
        <h1>No matches</h1><p className="lead">Edit your group and try again.</p>
        <button className="button button-primary" onClick={() => navigateToScreen("group")}>Edit group</button>
      </> : resultMode === "partial" ? <>
        <div className="results-heading"><h1>No matches for everyone</h1>{filterControls}</div>
        {filterResultsEmpty ? <FilterEmptyState onClear={clearCategories} /> : filteredDemoPartialGroups.map((group, groupIndex) => <section className="partial-section" key={groupIndex}>
          <h2>{group.people.map((person) => person.name).join(" & ")}</h2>
          <div className="restaurant-list">{group.restaurants.map((restaurant) => <RestaurantCard key={restaurant.id} restaurant={restaurant} samplePreviews onClick={openSampleRestaurant} />)}</div>
        </section>)}
      </> : <>
        <div className="results-heading"><h1>Example results</h1>{filterControls}</div>
        <p className="small">Sample menu record for layout review</p>
        {filterResultsEmpty ? <FilterEmptyState onClear={clearCategories} /> : <RestaurantCard restaurant={sampleRestaurant} samplePreviews onClick={() => openSampleRestaurant()} />}
      </>}
      <div className="preview-controls" aria-label="Preview result states">
        <span>Preview state</span>
        <button onClick={() => setResultMode("best")} aria-pressed={resultMode === "best"}>Example</button>
        <button onClick={() => setResultMode("partial")} aria-pressed={resultMode === "partial"}>Partial</button>
        <button onClick={() => setResultMode("none")} aria-pressed={resultMode === "none"}>None</button>
      </div>
    </>;
  } else if (screen === "restaurant" && selectedRestaurant) {
    const isSampleRestaurant = selectedRestaurantIsSample;
    content = <>
      <button className="back-link" onClick={() => navigateToScreen("results")}><span aria-hidden="true">←</span> Back to results</button>
      {isSampleRestaurant && <div className="prototype-note"><strong>Sample menu only.</strong> No suitability has been determined for anyone in your group.</div>}
      <h1>{selectedRestaurant.name}</h1>
      <p className="restaurant-meta">{formatRestaurantCities(selectedRestaurant.cities)}{selectedRestaurant.price ? ` · ${selectedRestaurant.price}` : ""}</p>
      {selectedRestaurant.cuisineTypes.length > 0 && <p className="restaurant-meta">Cuisine: {formatCuisineTypes(selectedRestaurant.cuisineTypes)}</p>}
      {isSampleRestaurant ? <section className="meal-section">
        <h2>Sample menu items</h2>
        <div className="meal-row" aria-label="Sample menu items">
          {sampleMenuItems.map((item) => <button className="meal-card" key={item.id} onClick={() => { setSelectedMeal(item); navigateToScreen("meal"); }}>
            <span className="meal-card-name">{item.name}</span><span className="meal-role">{item.servingRole.replace("_", " ")}</span>
          </button>)}
        </div>
      </section> : selectedRestaurant.people.map((entry) => {
        const person = personByRequestId[entry.personId];
        return <section className="meal-section" key={entry.personId}>
          <h2>Suggestions for {person?.name ?? "group member"}</h2>
          {entry.meals.length ? <div className="meal-row" aria-label={`Meal ideas for ${person?.name ?? "group member"}`}>
            {entry.meals.map((meal) => <button className="meal-card" key={meal.id} onClick={() => { setSelectedMeal(meal); navigateToScreen("meal"); }}>
              <span className="meal-card-name">{meal.name}</span>
              <span className={`meal-status status-${meal.matchStatus}`}>{meal.matchStatus === "as_listed" ? "As listed" : meal.matchStatus === "modification" ? "Modification" : "Uncertain"}</span>
              {meal.warnings.some(isUnknownAllergenWarning) && <span className="meal-card-warning">Allergen status not confirmed</span>}
              {meal.warnings.some(isUnreviewedCatalogWarning) && <span className="meal-card-warning">Information not independently checked</span>}
              <span className="meal-role">{meal.servingRole.replace("_", " ")}</span>
            </button>)}
          </div> : <p className="muted">No menu suggestions for this person.</p>}
        </section>;
      })}
      <section className="detail-section"><h2>Sources</h2><SourceLinks sources={selectedRestaurant.sources} citations={selectedRestaurant.allergyNotes.flatMap((note) => note.citations)} /></section>
      {selectedRestaurant.warnings.length > 0 && <section className="detail-section"><h2>Warnings</h2><ul className="warning-list">{selectedRestaurant.warnings.map((warning) => <li key={warning}>{warning}</li>)}</ul></section>}
      {selectedRestaurant.allergyNotes.length > 0 && <section className="detail-section"><h2>Restaurant allergy and preparation notes</h2>
        <ul className="source-list citation-list">{selectedRestaurant.allergyNotes.map((note) => <li key={note.id}>
          <strong>{note.subject}:</strong> {note.statement}
          {note.location && <span className="source-meta">Applies to: {note.location}</span>}
        </li>)}</ul>
      </section>}
    </>;
  } else if (screen === "meal" && selectedRestaurant && selectedMeal) {
    const meal = selectedMeal;
    const isSampleMeal = "sourceIds" in meal;
    const ingredients = isSampleMeal
      ? meal.ingredients.map((item) => `${item.name}${"status" in item && item.status ? ` — ${item.status}` : ""}`)
      : meal.ingredients.map((item) => item.name);
    const ingredientSourceNotes = isSampleMeal ? [] : [...new Set(meal.citations
      .filter((citation) => citation.factType === "ingredient" && citation.statement)
      .map((citation) => citation.statement!))];
    const mealSources = isSampleMeal
      ? selectedRestaurant.sources.filter((source) => meal.sourceIds.includes(source.id))
      : meal.sources;
    const mealWarnings = isSampleMeal
      ? [
        "Ingredient selections and preparation can vary by location and order.",
        "Unmarked allergen information is unknown; confirm ingredients and cross-contact with the restaurant.",
        ...("allergenStatus" in meal && meal.allergenStatus ? [meal.allergenStatus] : []),
        ...("allergenFacts" in meal ? meal.allergenFacts.map((fact) => `${fact.allergen}: ${fact.status}. ${fact.sourceObservation}`) : []),
      ]
      : meal.warnings;
    const prominentWarnings = mealWarnings.filter((warning) => isUnknownAllergenWarning(warning) || isUnreviewedCatalogWarning(warning));
    const otherWarnings = mealWarnings.filter((warning) => !isUnknownAllergenWarning(warning) && !isUnreviewedCatalogWarning(warning));
    const personEntry = isSampleMeal ? undefined : selectedRestaurant.people.find((entry) => entry.meals.some((item) => item.id === meal.id));
    const personName = personEntry ? personByRequestId[personEntry.personId]?.name : undefined;
    const ingredientDisclosure: IngredientDisclosure = meal.ingredientDisclosure as IngredientDisclosure;
    content = <>
      <button className="back-link" onClick={() => navigateToScreen("restaurant")}><span aria-hidden="true">←</span> Back to {selectedRestaurant.name}</button>
      {isSampleMeal && <div className="prototype-note"><strong>Sample item only.</strong> It has not been assessed against your group's needs.</div>}
      <h1>{meal.name}</h1>
      {prominentWarnings.length > 0 && <section className="detail-section allergy-warning-priority" aria-label="Important allergy information">
        <h2>Important allergy information</h2>
        <ul className="warning-list">{prominentWarnings.map((warning) => <li key={warning}>{warning}</li>)}</ul>
      </section>}
      <p className="meal-detail-person">{selectedRestaurant.name}{personName ? ` · for ${personName}` : ""}</p>
      {!isSampleMeal && meal.imageUrl && <img className="meal-image" src={meal.imageUrl} alt={meal.name} />}
      <section className="detail-section"><h2>Description</h2><p>{meal.description}</p></section>
      {!isSampleMeal && <section className="detail-section"><h2>Match details</h2>
        <p>{meal.matchStatus === "as_listed" ? "Suggested as listed" : meal.matchStatus === "modification" ? "May work with a modification" : "Uncertain — check with the restaurant"}</p>
        {meal.modification && <p><strong>Ask the restaurant:</strong> {meal.modification}</p>}
        {meal.components && meal.components.length > 0 && <>
          <h3>Selected menu choices</h3>
          <ul>{meal.components.map((component) => <li key={component.id}>
            <strong>{component.name}</strong>
            {component.facts.length > 0 && <ul>{component.facts.map((fact) => <li key={fact.id}>{fact.statement}</li>)}</ul>}
          </li>)}</ul>
        </>}
        <p>{meal.recommendationReason}</p>
      </section>}
      <section className="detail-section"><h2>Ingredients</h2>
        {ingredients.length > 0 ? <ul>{ingredients.map((ingredient) => <li key={ingredient}>{ingredient}</li>)}</ul>
          : ingredientSourceNotes.length > 0 ? <ul>{ingredientSourceNotes.map((note) => <li key={note}>The reviewed menu information says: {note}</li>)}</ul>
          : <p className="muted">No ingredient details listed.</p>}
        <p className="ingredient-note">{ingredientDisclosureText(ingredientDisclosure)}</p>
      </section>
      {meal.price && <section className="detail-section"><h2>Price</h2><p>{meal.price}</p></section>}
      <section className="detail-section"><h2>Sources</h2><SourceLinks sources={mealSources} citations={isSampleMeal ? [] : meal.citations} /></section>
      {otherWarnings.length > 0 && <section className="detail-section"><h2>Warnings</h2><ul className="warning-list">
        {otherWarnings.map((warning) => <li key={warning}>{warning}</li>)}
      </ul></section>}
    </>;
  } else {
    content = <section><h1>Welcome</h1><button className="button button-primary" onClick={() => navigateToScreen("welcome")}>Continue</button></section>;
  }

  return <div className="app"><div className="device">{header}<main><div className={`content screen-${screen}`}>{content}</div>
    {screen !== "needs" && <p className="privacy-note">Your group’s names stay in this browser tab. When you search, dietary needs are sent to the search service. Other app users can’t see your group’s information. The browser clears its local copy when you close the tab.</p>}
  </main></div>
    {restrictionDetailsOpen && <RestrictionDetailsDialog onClose={closeRestrictionDetails} />}
    {removePrompt && <Dialog title={removePrompt.kind === "need"
      ? `Remove ${draft?.needs.find((need) => need.id === removePrompt.id)?.label ?? "this need"}?`
      : `Are you sure you want to remove “${people.find((person) => person.id === removePrompt.id)?.name ?? "this person"}”?`}>
      <div className="dialog-actions"><button className="button button-secondary" onClick={() => setRemovePrompt(null)}>Cancel</button><button className="button button-danger" onClick={confirmRemoval}>Remove</button></div>
    </Dialog>}
    {exitPrompt && <Dialog title={`Save ${draft?.name.trim() ? `${draft.name.trim()}'s` : "this person's"} changes before returning to My group?`}>
      <div className="dialog-actions">
        <button className="button button-primary" onClick={confirmExitSave}>Save and return</button>
        <button className="button button-danger" onClick={confirmExitDiscard}>Discard changes</button>
        <button className="button button-secondary" onClick={keepBrowserEditing}>Keep editing</button>
      </div>
    </Dialog>}
    {needsExitPrompt && <Dialog title="Save your dietary-need changes before returning?">
      <div className="dialog-actions">
        <button className="button button-primary" onClick={confirmNeedsSave}>Save and return</button>
        <button className="button button-danger" onClick={confirmNeedsDiscard}>Discard changes</button>
        <button className="button button-secondary" onClick={keepBrowserEditing}>Keep editing</button>
      </div>
    </Dialog>}
  </div>;
}

function FilterEmptyState({ onClear }: { onClear: () => void }) {
  return <section className="filter-empty" role="status">
    <h2>No restaurants match all selected categories</h2>
    <button className="button button-secondary" onClick={onClear}>Clear filters</button>
  </section>;
}

function CategoryFilter({
  categories,
  expanded,
  selected,
  appliedCount,
  onToggleExpanded,
  onToggleCategory,
  onApply,
  onClear,
}: {
  categories: string[];
  expanded: boolean;
  selected: string[];
  appliedCount: number;
  onToggleExpanded: () => void;
  onToggleCategory: (category: string) => void;
  onApply: () => void;
  onClear: () => void;
}) {
  return <div className="category-filter">
    <button className="filter-trigger" type="button" aria-expanded={expanded} onClick={onToggleExpanded}>
      Filter{appliedCount ? ` · ${appliedCount}` : ""}<span aria-hidden="true">{expanded ? "−" : "+"}</span>
    </button>
    {expanded && <section className="filter-panel" aria-label="Filter restaurants by category">
      <h2>Restaurant categories</h2>
      <div className="filter-options">
        {categories.map((category) => <label className="filter-option" key={category}>
          <input type="checkbox" checked={selected.includes(category)} onChange={() => onToggleCategory(category)} />
          <span>{formatCuisineTypes([category])}</span>
        </label>)}
      </div>
      <div className="filter-actions">
        <button className="button button-primary" onClick={onApply}>Apply</button>
        <button className="button button-secondary" onClick={onClear}>Clear filters</button>
      </div>
    </section>}
  </div>;
}

function RestaurantCard({
  restaurant,
  personNames = {},
  onlyPeopleIds,
  coverageLabel,
  samplePreviews = false,
  onClick,
}: {
  restaurant: RestaurantResult;
  personNames?: Record<string, Person>;
  onlyPeopleIds?: string[];
  coverageLabel?: string;
  samplePreviews?: boolean;
  onClick: () => void;
}) {
  const previews = restaurantPreview(restaurant, personNames, onlyPeopleIds);
  return <button className="restaurant-card" onClick={onClick}>
    <span className="restaurant-card-content"><span className="restaurant-title">{restaurant.name}</span><span className="restaurant-meta">{formatRestaurantCities(restaurant.cities)}{restaurant.price ? ` · ${restaurant.price}` : ""}</span>{coverageLabel && <span className="restaurant-meta">{coverageLabel}</span>}{restaurant.cuisineTypes.length > 0 && <span className="restaurant-meta">{formatCuisineTypes(restaurant.cuisineTypes)}</span>}
      {previews.length > 0 && <span className="restaurant-previews" aria-label="Suggested menu previews">
        {previews.map(({ meal, personName }) => <span className="restaurant-preview" key={`${personName}-${meal.id}`}><span className="preview-meal-name">{meal.name}</span><span className="preview-person">For {personName}</span></span>)}
      </span>}
      {samplePreviews && <span className="restaurant-previews sample-previews" aria-label="Sample menu previews, not matched to group members">
        {sampleMenuItems.slice(0, 2).map((item) => <span className="restaurant-preview" key={item.id}><span className="preview-meal-name">{item.name}</span><span className="preview-person">Sample only · not matched</span></span>)}
      </span>}
    </span>
    <span className="chevron" aria-hidden="true">›</span>
  </button>;
}
