import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "005",
  "slug": "web-state-management-zustand-query",
  "title": "Client and Server State with TanStack Query and Zustand",
  "description": "Separates asynchronous server state from synchronous client UI state using TanStack Query for caching/mutations and Zustand for lightweight store slices with selector-based subscriptions.",
  "category": "Frontend & Web Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "State Inventory",
      "detail": "List of server resources (API endpoints) and client UI states (modals, filters, selections, persisted preferences)."
    },
    {
      "field": "Package Versions",
      "detail": "Installed versions of `@tanstack/react-query` (v4/v5) and `zustand` (v4/v5), plus SSR framework if applicable."
    },
    {
      "field": "Freshness & Offline Needs",
      "detail": "Expected `staleTime`, `gcTime`, polling intervals, and whether mutations require optimistic UI."
    },
    {
      "field": "Auth & Multi-Tab Rules",
      "detail": "How logout clears caches and whether state must persist to `localStorage` or sync across browser tabs."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Classify State Ownership",
      "actions": [
        "Audit every state variable and assign it to one of four owners: Server Cache (TanStack Query), URL (`searchParams`), Local Component (`useState`), or Client Store (Zustand).",
        "Remove redundant `isLoading` / `error` / `data` boilerplate from client stores."
      ]
    },
    {
      "stepTitle": "Build Typed Query Key Factories and Hooks",
      "actions": [
        "Create hierarchical query key factories (e.g., `orderKeys.all`, `orderKeys.list(filters)`, `orderKeys.detail(id)`).",
        "Configure `QueryClient` defaults (`staleTime`, `retry` policy excluding 4xx errors) and wrap fetchers in typed custom hooks."
      ]
    },
    {
      "stepTitle": "Implement Mutations with Invalidation or Optimistic Rollback",
      "actions": [
        "Use `useMutation` with `onSuccess` invalidating targeted query keys via `queryClient.invalidateQueries`.",
        "For instant UI feedback, implement `onMutate` (`cancelQueries`, snapshot previous cache, `setQueryData`), `onError` rollback, and `onSettled` refetch."
      ]
    },
    {
      "stepTitle": "Structure Modular Zustand Stores",
      "actions": [
        "Create focused stores or slice-based stores with actions colocated inside the store definition.",
        "Use `persist` middleware selectively with `partialize` so ephemeral flags never pollute `localStorage`, and handle SSR hydration safely."
      ]
    },
    {
      "stepTitle": "Verify Cache Lifecycle and Render Performance",
      "actions": [
        "Ensure user sign-out calls `queryClient.clear()` and resets sensitive Zustand slices.",
        "Inspect TanStack Query Devtools and React Profiler to verify deduped requests and minimal component re-renders."
      ]
    }
  ],
  "rules": [
    "Selector Rule: never call `const state = useStore()` without a selector; always select primitives or use `useShallow` for multi-field picks.",
    "4xx Retry Rule: disable automatic query retries on HTTP 400, 401, 403, and 404 responses to avoid hammering failing endpoints.",
    "SSR Isolation Rule: in Next.js or SSR apps, instantiate `QueryClient` and Zustand stores per request or via Context Provider to prevent cross-user state leakage."
  ],
  "pitfalls": [
    "Syncing TanStack Query `data` into Zustand inside a `useEffect`, creating stale dual sources of truth and extra render cycles.",
    "Using unstable inline objects in query keys without deterministic property serialization, or forgetting filter params in the key.",
    "Returning new object/array literals from a Zustand selector without `useShallow`, triggering infinite re-render loops in Zustand v5."
  ],
  "checklist": [
    "Typed query key factory and custom query/mutation hooks.",
    "Global `QueryClient` configuration with error-aware retry and logout reset.",
    "Focused Zustand store(s) with atomic selectors and safe persistence.",
    "Verified optimistic mutation rollback and zero duplicate network fetches."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
