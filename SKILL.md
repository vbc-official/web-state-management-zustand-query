---
name: web-state-management-zustand-query
description: >-
  Use when: Replacing bloated Redux or Context-based global stores that mix API responses, loading flags, and UI preferences. Separates asynchronous server state from synchronous client UI state using TanStack Query for caching/mutations and Zustand for lightweight store slices with selector-based subscriptions. Produces: Typed query key factory and custom query/mutation hooks. | Kích hoạt khi cần: Quản lý Client và Server State với TanStack Query và Zustand - Tách bạch server state bất đồng bộ và client UI state đồng bộ bằng TanStack Query cho caching/mutations và Zustand cho store nhẹ với selector tối ưu..
---

# Client and Server State with TanStack Query and Zustand (Quản lý Client và Server State với TanStack Query và Zustand)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-state-management-zustand-query`
> **VI Summary:** Tách bạch server state bất đồng bộ và client UI state đồng bộ bằng TanStack Query cho caching/mutations và Zustand cho store nhẹ với selector tối ưu.

## 1. When to Use / Khi nào kích hoạt
- Replacing bloated Redux or Context-based global stores that mix API responses, loading flags, and UI preferences.
- Implementing background refetching, pagination, infinite scroll, or optimistic mutations with automatic rollback.
- Sharing cross-component client UI state (sidebars, multi-select tables, draft filters, modal queues) without re-render cascades.
- Eliminating race conditions and duplicate network requests from manual `useEffect` + `fetch` calls.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Server state belongs in TanStack Query; never copy query results into Zustand or Redux unless creating an explicit editable draft copy.
- URL search params own shareable filter, sort, and pagination state; Zustand owns ephemeral or persisted client-only UI state.
- Always subscribe to Zustand stores via atomic selectors (`useStore(s => s.count)`) or `useShallow` to avoid whole-store re-renders.
- Centralize query keys in a typed key factory so invalidation and optimistic updates stay consistent.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **State Inventory** | List of server resources (API endpoints) and client UI states (modals, filters, selections, persisted preferences). |
| **Package Versions** | Installed versions of `@tanstack/react-query` (v4/v5) and `zustand` (v4/v5), plus SSR framework if applicable. |
| **Freshness & Offline Needs** | Expected `staleTime`, `gcTime`, polling intervals, and whether mutations require optimistic UI. |
| **Auth & Multi-Tab Rules** | How logout clears caches and whether state must persist to `localStorage` or sync across browser tabs. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Classify State Ownership
  - Audit every state variable and assign it to one of four owners: Server Cache (TanStack Query), URL (`searchParams`), Local Component (`useState`), or Client Store (Zustand).
  - Remove redundant `isLoading` / `error` / `data` boilerplate from client stores.

### Step 2: Build Typed Query Key Factories and Hooks
  - Create hierarchical query key factories (e.g., `orderKeys.all`, `orderKeys.list(filters)`, `orderKeys.detail(id)`).
  - Configure `QueryClient` defaults (`staleTime`, `retry` policy excluding 4xx errors) and wrap fetchers in typed custom hooks.

### Step 3: Implement Mutations with Invalidation or Optimistic Rollback
  - Use `useMutation` with `onSuccess` invalidating targeted query keys via `queryClient.invalidateQueries`.
  - For instant UI feedback, implement `onMutate` (`cancelQueries`, snapshot previous cache, `setQueryData`), `onError` rollback, and `onSettled` refetch.

### Step 4: Structure Modular Zustand Stores
  - Create focused stores or slice-based stores with actions colocated inside the store definition.
  - Use `persist` middleware selectively with `partialize` so ephemeral flags never pollute `localStorage`, and handle SSR hydration safely.

### Step 5: Verify Cache Lifecycle and Render Performance
  - Ensure user sign-out calls `queryClient.clear()` and resets sensitive Zustand slices.
  - Inspect TanStack Query Devtools and React Profiler to verify deduped requests and minimal component re-renders.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Selector Rule: never call `const state = useStore()` without a selector; always select primitives or use `useShallow` for multi-field picks.
- 4xx Retry Rule: disable automatic query retries on HTTP 400, 401, 403, and 404 responses to avoid hammering failing endpoints.
- SSR Isolation Rule: in Next.js or SSR apps, instantiate `QueryClient` and Zustand stores per request or via Context Provider to prevent cross-user state leakage.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Syncing TanStack Query `data` into Zustand inside a `useEffect`, creating stale dual sources of truth and extra render cycles.
- [!] Using unstable inline objects in query keys without deterministic property serialization, or forgetting filter params in the key.
- [!] Returning new object/array literals from a Zustand selector without `useShallow`, triggering infinite re-render loops in Zustand v5.

### Verification Checklist
- [ ] Typed query key factory and custom query/mutation hooks.
- [ ] Global `QueryClient` configuration with error-aware retry and logout reset.
- [ ] Focused Zustand store(s) with atomic selectors and safe persistence.
- [ ] Verified optimistic mutation rollback and zero duplicate network fetches.
