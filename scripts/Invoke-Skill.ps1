<#
.SYNOPSIS
PowerShell runner for standalone skill repository web-state-management-zustand-query.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/web-state-management-zustand-query'
)

$ErrorActionPreference = 'Stop'
$SkillId = '005'
$SkillSlug = 'web-state-management-zustand-query'
$RepoUrl = 'https://github.com/vbc-official/web-state-management-zustand-query.git'

$RequiredInputs = @(
    @{ Field = 'State Inventory'; Detail = 'List of server resources (API endpoints) and client UI states (modals, filters, selections, persisted preferences).' },
    @{ Field = 'Package Versions'; Detail = 'Installed versions of `@tanstack/react-query` (v4/v5) and `zustand` (v4/v5), plus SSR framework if applicable.' },
    @{ Field = 'Freshness & Offline Needs'; Detail = 'Expected `staleTime`, `gcTime`, polling intervals, and whether mutations require optimistic UI.' },
    @{ Field = 'Auth & Multi-Tab Rules'; Detail = 'How logout clears caches and whether state must persist to `localStorage` or sync across browser tabs.' }
)
$Checklist = @(
    'Typed query key factory and custom query/mutation hooks.',
    'Global `QueryClient` configuration with error-aware retry and logout reset.',
    'Focused Zustand store(s) with atomic selectors and safe persistence.',
    'Verified optimistic mutation rollback and zero duplicate network fetches.'
)

$WorkflowSteps = @(
    @{ Step = 'Classify State Ownership'; Actions = @('Audit every state variable and assign it to one of four owners: Server Cache (TanStack Query), URL (`searchParams`), Local Component (`useState`), or Client Store (Zustand).', 'Remove redundant `isLoading` / `error` / `data` boilerplate from client stores.') },
    @{ Step = 'Build Typed Query Key Factories and Hooks'; Actions = @('Create hierarchical query key factories (e.g., `orderKeys.all`, `orderKeys.list(filters)`, `orderKeys.detail(id)`).', 'Configure `QueryClient` defaults (`staleTime`, `retry` policy excluding 4xx errors) and wrap fetchers in typed custom hooks.') },
    @{ Step = 'Implement Mutations with Invalidation or Optimistic Rollback'; Actions = @('Use `useMutation` with `onSuccess` invalidating targeted query keys via `queryClient.invalidateQueries`.', 'For instant UI feedback, implement `onMutate` (`cancelQueries`, snapshot previous cache, `setQueryData`), `onError` rollback, and `onSettled` refetch.') },
    @{ Step = 'Structure Modular Zustand Stores'; Actions = @('Create focused stores or slice-based stores with actions colocated inside the store definition.', 'Use `persist` middleware selectively with `partialize` so ephemeral flags never pollute `localStorage`, and handle SSR hydration safely.') },
    @{ Step = 'Verify Cache Lifecycle and Render Performance'; Actions = @('Ensure user sign-out calls `queryClient.clear()` and resets sensitive Zustand slices.', 'Inspect TanStack Query Devtools and React Profiler to verify deduped requests and minimal component re-renders.') }
)
$Rules = @(
    'Selector Rule: never call `const state = useStore()` without a selector; always select primitives or use `useShallow` for multi-field picks.',
    '4xx Retry Rule: disable automatic query retries on HTTP 400, 401, 403, and 404 responses to avoid hammering failing endpoints.',
    'SSR Isolation Rule: in Next.js or SSR apps, instantiate `QueryClient` and Zustand stores per request or via Context Provider to prevent cross-user state leakage.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Client and Server State with TanStack Query and Zustand'
            Category = 'Frontend & Web Engineering'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
