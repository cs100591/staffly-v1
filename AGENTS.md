# Staffly V1 - Agent Guidelines

## Agent Harness Methodology (Anthropic Style)

This project uses a **two-part agent system** for long-running development across multiple context windows.

### Initializer Agent (First Session Only)

The first agent run uses a specialized prompt to set up the environment:

**Run these commands first:**
```bash
./init.sh
```

**Then:**
1. Create `feature_list.json` with all required features marked as "pending"
2. Create `claude-progress.txt` for session logging
3. Set up git repository with initial commit
4. Create project directory structure
5. Install dependencies

### Coding Agent (All Subsequent Sessions)

Every new agent session follows this workflow:

#### Step 1: Get Your Bearings
```bash
pwd                          # Confirm working directory
cat claude-progress.txt      # Read recent work history
git log --oneline -10        # Check recent commits
```

#### Step 2: Read Feature List
```bash
cat feature_list.json | jq '.features[] | select(.status == "pending") | {id, priority, description}'
```

#### Step 3: Choose ONE Feature
- Pick the highest priority feature with status "pending"
- Focus ONLY on that single feature
- Do NOT try to implement multiple features at once

#### Step 4: Implement
- Write code following modular architecture rules
- Write tests for the feature
- Run tests: `flutter test` (or `npm test`)
- Run lint: `flutter analyze` (or `npm run lint`)

#### Step 5: Verify
- Test the feature works end-to-end
- Ensure no breaking changes
- Verify code quality

#### Step 6: Commit and Update
```bash
git add .
git commit -m "feat: [feature-id] brief description"
```

Update `feature_list.json`:
- Change status from "pending" to "completed"
- Do NOT remove or edit tests/steps

Update `claude-progress.txt`:
- Add session summary
- Note what was completed
- Mention any blockers

### Critical Rules

1. **ONE FEATURE AT A TIME** - Never attempt to implement multiple features simultaneously
2. **LEAVE CLEAN STATE** - Always commit working code before ending session
3. **UPDATE ARTIFACTS** - Always update feature_list.json and claude-progress.txt
4. **TEST BEFORE COMMIT** - All tests must pass before committing
5. **NO PREMATURE DECLARATION** - Don't mark project as complete until ALL features are done

### Feature Status Workflow

```
pending → in_progress → completed
```

- Only mark as "completed" after full testing
- Never skip tests or mark features done prematurely
- Use "in_progress" if a feature spans multiple sessions

### Project Files

| File | Purpose |
|------|---------|
| `feature_list.json` | Source of truth for all features and their status |
| `claude-progress.txt` | Session history and current status log |
| `init.sh` | Environment setup script |
| `AGENTS.md` | This file - architecture and workflow guidelines |

---

## Core Engineering Principle

The system MUST be built in strict modular architecture.

Each module must:
- Be independently testable
- Have its own service layer
- Not directly access other modules' internal logic
- Communicate only through defined interfaces
- Be upgradeable without rewriting the entire system

**AI-generated code must respect module boundaries.**
- No mixed logic
- No giant service files
- No cross-module data mutation

---

## Architecture Layers

Use Clean Architecture style:

1. **Presentation Layer** - UI components, controllers
2. **Application Layer (Use Cases)** - Orchestration, DTOs
3. **Domain Layer (Business Logic)** - Entities, value objects, domain services
4. **Infrastructure Layer** - Database, API, Stripe, PDF generation

**Strict separation required.**

---

## Core Modules (Independent)

Each module must exist in its own directory:

```
/modules
    /auth
    /workspace
    /leave
    /attendance
    /expense
    /approval
    /billing
    /pdf
    /verification
```

---

## Module Responsibilities

### AUTH MODULE

**Handles:**
- Login
- Registration
- Role assignment
- Workspace membership
- Access control middleware

**Must NOT contain business logic.**

---

### WORKSPACE MODULE

**Handles:**
- Workspace creation
- Settings
- Company info
- Logo upload
- Public holiday storage

**No leave calculation inside this module.**

---

### LEAVE MODULE (Core Engine)

**Contains:**
- LeavePolicy model
- LeaveTransaction model
- Accrual calculator
- Carry forward logic
- Reset logic
- Prorate calculation
- Half-day handling
- Balance snapshot generator

**All balance calculations must exist only here.**
- No UI logic
- No direct DB queries outside repository layer

---

### ATTENDANCE MODULE

**Contains:**
- Check-in/out logic
- Working hour calculation
- OT calculation
- OT rounding (full hour rule)
- Rest day detection
- Holiday detection
- Adjustment request handling

**Attendance must not modify Leave module directly.**

---

### APPROVAL MODULE

Generic approval engine.

**Used by:**
- Leave
- OT
- Expense
- Attendance edit

**Approval logic must be reusable.**
No business-specific code here.

---

### EXPENSE MODULE

**Handles:**
- Expense submission
- Receipt upload
- Approval integration

**No accounting logic.**

---

### BILLING MODULE

**Handles:**
- Stripe integration
- Plan validation
- Feature gating
- Employee limit enforcement

**Feature limits must be checked here, not in UI.**

---

### PDF MODULE

**Handles:**
- Official form rendering
- Snapshot formatting
- Signature hashing
- Layout templates

**Must be backend-generated only.**

---

### VERIFICATION MODULE

**Handles:**
- Verification code generation
- Hash creation
- Public verification endpoint

**No business logic outside verification.**

---

## Domain Rules

All calculations must live inside domain services.

**Examples:**
- `LeaveCalculator`
- `AttendanceCalculator`
- `OvertimeCalculator`
- `CarryForwardCalculator`

**Never calculate in:**
- Controller
- UI
- Repository

---

## AI Code Generation Rules

When generating code:

1. **Generate per-module files**
2. **No cross-import from unrelated modules**
3. **Shared utilities go into `/core`**
4. **Shared models go into `/shared`**

**If a feature touches multiple modules:**
- Create interface layer
- Do not merge modules

---

## Folder Example (Flutter Structure)

```
lib/
  core/
    utils/
    constants/
    base/
  modules/
    leave/
      domain/
      data/
      presentation/
    attendance/
      domain/
      data/
      presentation/
    approval/
    billing/
```

---

## Testing Requirements

Each module must include:
- Unit test for calculation logic
- Edge case test
- Decimal precision test
- Time zone test (attendance)

**Leave engine must be testable without UI.**

---

## Upgrade Readiness Requirements

System must support future:
- Multi-workspace enablement
- Advanced approval routing
- Payroll integration (external)
- Add-on modules

**Without rewriting Leave or Attendance core.**

---

## Strict Anti-Pattern Rules

**DO NOT:**
- Put leave + attendance logic in same service
- Store final balances directly
- Use floating numbers for time
- Directly mutate records without transaction logs
- Mix Stripe logic inside UI

---

## Performance Design

**Use indexed fields:**
- `workspace_id`
- `employee_id`

**Use background jobs for:**
- Monthly accrual
- Yearly reset

**Never compute full history on every request.**

---

## Build Commands

When working on this codebase:

1. Run lint before committing:
   ```bash
   flutter analyze
   # or
   npm run lint
   ```

2. Run tests before committing:
   ```bash
   flutter test
   # or
   npm test
   ```

3. Type checking:
   ```bash
   dart analyze
   # or
   npx tsc --noEmit
   ```

---

## Final Build Instruction

Build Staffly V1 as a modular SaaS platform.

The architecture must prioritize:
- Maintainability
- Upgrade safety
- Logical clarity
- Financial accuracy
- Auditability

**Do not optimize prematurely.**
**Do not merge modules for speed.**

---

# STAFFLY BRAND DESIGN SYSTEM

## Brand Personality

Staffly is:
- Calm
- Professional
- Trustworthy
- Clean
- Not flashy
- Not emotional

Staffly is NOT:
- Startup toy
- AI showcase
- Complex enterprise ERP

## Color System

### Primary
- **Deep Navy**: `#1E2A38`

### Secondary
- **Cool Gray**: `#F4F6F8`, `#E5E9EE`

### Success
- **Muted Green**: `#2E7D5B`

### Warning
- **Soft Amber**: `#C49A2C`

### Danger
- **Muted Red**: `#B94A48`

**FORBIDDEN:**
- Gradients
- High saturation blue
- Purple
- Neon colors

## Typography

### Primary Font
- Inter / SF Pro style

### Hierarchy
- H1 – SemiBold
- H2 – Medium
- Body – Regular
- Caption – Light

Maintain whitespace. Avoid dense UI.

## UI Rules

- Card-based layout
- Light shadows
- Moderate border radius (8px)
- Maximum 2 primary action buttons
- Don't stack features

**Target feeling:** "Quiet professional tool"

---

# COMPLETE UX FLOW DOCUMENT

## APP UX FLOW

### 1️⃣ Onboarding

Step 1 – Create account
Step 2 – Workspace name
Step 3 – Leave policy basic
Step 4 – Add employee
Step 5 – Opening balance
Step 6 – Done → Dashboard

### 2️⃣ Dashboard

**Today:**
- Pending approvals
- Today's attendance
- Upcoming leave

**This Month:**
- Leave summary
- OT summary

### 3️⃣ Leave Flow

**Employee:**
Apply Leave → Select type → Date range → Half day option → Submit

**Admin:**
Approve → Snapshot auto-calculated → Status updated

### 4️⃣ Attendance Flow

- Check In
- Check Out
- If OT ≥ 1h → Popup → Submit OT
- Manual Edit → Submit Adjustment → Approval required

### 5️⃣ Expense Flow

Submit → Upload receipt → Approval

## WEB UX FLOW

Web handles:
- Advanced Leave Policy
- Timeline
- Excel export
- Billing
- Company header settings
- Audit log

### Web Sidebar

1. Dashboard
2. People
3. Leave
4. Attendance
5. Expense
6. Reports
7. Billing
8. Settings
