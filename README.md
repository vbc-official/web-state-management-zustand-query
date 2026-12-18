# Client and Server State with TanStack Query and Zustand (Quản lý Client và Server State với TanStack Query và Zustand)

> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-state-management-zustand-query` | **License:** MIT

- **EN:** Separates asynchronous server state from synchronous client UI state using TanStack Query for caching/mutations and Zustand for lightweight store slices with selector-based subscriptions.
- **VI:** **Quản lý Client và Server State với TanStack Query và Zustand** - Tách bạch server state bất đồng bộ và client UI state đồng bộ bằng TanStack Query cho caching/mutations và Zustand cho store nhẹ với selector tối ưu.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Client and Server State with TanStack Query and Zustand** (**Quản lý Client và Server State với TanStack Query và Zustand**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Replacing bloated Redux or Context-based global stores that mix API responses, loading flags, and UI preferences.
- Implementing background refetching, pagination, infinite scroll, or optimistic mutations with automatic rollback.
- Sharing cross-component client UI state (sidebars, multi-select tables, draft filters, modal queues) without re-render cascades.
- Eliminating race conditions and duplicate network requests from manual `useEffect` + `fetch` calls.

**Sample Prompts (EN / VI):**
- *"Use `web-state-management-zustand-query` to execute Client and Server State with TanStack Query and Zustand for my current project."*
- *"Áp dụng skill `web-state-management-zustand-query` (Quản lý Client và Server State với TanStack Query và Zustand) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Client and Server State with TanStack Query and Zustand."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Server state belongs in TanStack Query; never copy query results into Zustand or Redux unless creating an explicit editable draft copy.
- URL search params own shareable filter, sort, and pagination state; Zustand owns ephemeral or persisted client-only UI state.
- Always subscribe to Zustand stores via atomic selectors (`useStore(s => s.count)`) or `useShallow` to avoid whole-store re-renders.
- Centralize query keys in a typed key factory so invalidation and optimistic updates stay consistent.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **State Inventory** | List of server resources (API endpoints) and client UI states (modals, filters, selections, persisted preferences). |
| **Package Versions** | Installed versions of `@tanstack/react-query` (v4/v5) and `zustand` (v4/v5), plus SSR framework if applicable. |
| **Freshness & Offline Needs** | Expected `staleTime`, `gcTime`, polling intervals, and whether mutations require optimistic UI. |
| **Auth & Multi-Tab Rules** | How logout clears caches and whether state must persist to `localStorage` or sync across browser tabs. |

**Sample JSON Payload (`input.json`):**
```json
{
  "State Inventory": "<List of server resources (API endpoints) and cli>",
  "Package Versions": "<Installed versions of `@tanstack/react-query` (v>",
  "Freshness & Offline Needs": "<Expected `staleTime`, `gcTime`, polling interval>",
  "Auth & Multi-Tab Rules": "<How logout clears caches and whether state must >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Selector Rule: never call `const state = useStore()` without a selector; always select primitives or use `useShallow` for multi-field picks.
- 4xx Retry Rule: disable automatic query retries on HTTP 400, 401, 403, and 404 responses to avoid hammering failing endpoints.
- SSR Isolation Rule: in Next.js or SSR apps, instantiate `QueryClient` and Zustand stores per request or via Context Provider to prevent cross-user state leakage.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Syncing TanStack Query `data` into Zustand inside a `useEffect`, creating stale dual sources of truth and extra render cycles.
- [!] Using unstable inline objects in query keys without deterministic property serialization, or forgetting filter params in the key.
- [!] Returning new object/array literals from a Zustand selector without `useShallow`, triggering infinite re-render loops in Zustand v5.

### Verification Checklist
- [ ] Typed query key factory and custom query/mutation hooks.
- [ ] Global `QueryClient` configuration with error-aware retry and logout reset.
- [ ] Focused Zustand store(s) with atomic selectors and safe persistence.
- [ ] Verified optimistic mutation rollback and zero duplicate network fetches.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/web-state-management-zustand-query.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\web-state-management-zustand-query` (Windows) or `~/.gemini/config/plugins/web-state-management-zustand-query` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/web-state-management-zustand-query/` into `.agents/skills/web-state-management-zustand-query` or `.claude/skills/web-state-management-zustand-query`.

### Repository Layout / Cấu trúc tệp
```text
web-state-management-zustand-query/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/web-state-management-zustand-query/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
