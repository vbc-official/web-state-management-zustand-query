#!/usr/bin/env python3
"""Python runner and input validator for web-state-management-zustand-query."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
