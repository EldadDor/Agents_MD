# IDI Pearl Project - GitHub Copilot Instructions

## Project Overview

This is the **IDI Pearl** project, an enterprise insurance management system developed by Israeli Direct Insurance (IDI). The project is a **monorepo** combining Java backend services (Spring/Maven) with React/TypeScript frontend applications (Nx workspace).

**Stack:**
- **Backend:** Java 8+, Spring Framework, Maven, JAX-RS (not Spring MVC), custom VO Query framework
- **Frontend:** React 17, TypeScript, Material-UI 4.9, Nx monorepo, styled-components
- **Database:** SQL Server with custom query abstraction layer
- **Build:** Maven (backend), Nx/Webpack (frontend)

---

## Core Architecture Principles

### Backend Architecture

#### Always Use VO Query Pattern for Database Access
- **NEVER** write raw SQL strings in Java code
- **NEVER** use Hibernate Session, Query, or QueryUtils.createSQLQuery()
- **ALWAYS** create VO interfaces annotated with `@SQLRef` or `@SP`
- **ALWAYS** use `VOFactory.createValueObject()` to instantiate queries
- **ALWAYS** define parameters via `@Param` annotated setters in the VO interface
- **ALWAYS** define outputs via `@Output` or `@Property` annotated getters

**Example Query VO:**
```java
@SQLRef(refId = "getDistributionPopulation")
public interface GetDistributionPopulation extends Query {
    @Property @Param(name = "renewalYear")
    void setRenewalYear(Integer year);
    
    @Output
    DistributionPopulationStatusData getResult();
}
```

**Example DAO Usage:**
```java
GetDistributionPopulation vo = voFactory.createValueObject(GetDistributionPopulation.class);
vo.setRenewalYear(2026);
vo.execute();
return vo.getResult();
```

#### Service Layer Structure
- **Services** contain business logic and orchestration
- **DAOs** handle only data access via VO queries
- Use `@Service` for service classes
- Use `@IDIService` + `@ImplementedBy` for DAO interfaces
- Inject dependencies via `@Inject` (JSR-330), not `@Autowired`

#### Batch Operations
- Use `IDIBatchSqlUpdate` for batch updates (batch size: 1000)
- Create a VO Query interface for the update operation
- Call `getHandledObject()`, set parameters, then `update()`, finally `flush()`

**Example:**
```java
IDIBatchSqlUpdate batch = new IDIBatchSqlUpdate(UpdateDistribDateQuery.class);
batch.setBatchSize(1000);
for (Integer basketNr : basketNumbers) {
    UpdateDistribDateQuery q = (UpdateDistribDateQuery) batch.getHandledObject();
    q.setBasketNr(basketNr);
    q.setDistribDate(distribDate);
    batch.update();
}
batch.flush();
```

#### REST Services (JAX-RS, NOT Spring MVC)
- **ALWAYS** use JAX-RS annotations: `@Path`, `@GET`, `@POST`, `@Produces`, `@Consumes`
- **NEVER** use Spring MVC: `@RestController`, `@RequestMapping`, `ResponseEntity`, `@Valid`
- **NEVER** create inner DTO classes inside REST service classes
- **NEVER** perform manual Stream mapping inside REST methods
- REST services should only: call service → return result
- Place DTOs in dedicated `dto` package

**Example:**
```java
@Path("/distributionManagement")
public class DistributionManagementRestService {
    @Inject
    private DistributionManagementService service;
    
    @GET
    @Path("/")
    @Produces(MediaType.APPLICATION_JSON)
    public DistributionPopulationStatusResponse getData() {
        return service.getDistributionData();
    }
}
```

### Frontend Architecture

#### Component Structure
- Each component lives in its own dedicated folder
- Each component has its own `dictionary.ts` file for internationalization
- Use `const texts = useDictionary(dictionary);` to access text labels
- Import component dictionaries without aliasing: `import {dictionary} from './dictionary';`
- **NEVER** hard-code user-facing strings

**Example folder structure:**
```
distribution-management/
  components/
    overview-table/
      OverviewTable.tsx
      OverviewTableStyle.ts
      dictionary.ts
    summary-section/
      SummarySection.tsx
      SummarySectionStyle.ts
      dictionary.ts
```

#### Styling
- **ALWAYS** separate styling from component logic
- Create a dedicated `*Style.ts` file for each component (e.g., `OverviewTableStyle.ts`)
- Use `styled-components` for custom styling
- Import project shared styles from `life/web/libs/style/src/lib/BasicStyle` and `TableStyles`
- Prefer IDI internal components over raw Material-UI when available
- Examples: `IDIButton`, `IDICheckbox`, `IDIInputText`, `IDIDateTimePicker`, `IDILink`
- Use `@pearl/ui` and `@pearl/core` for internal components
- RTL (right-to-left) layout is default for Hebrew text

**Example Style file:**
```typescript
import styled from 'styled-components';
import {TableWrapper} from 'life/web/libs/style/src/lib/TableStyles';

export const SectionWrapper = styled.div`
	margin-bottom: 2rem;
`;

export const CustomTable = styled(TableWrapper)`
	margin-top: 1rem;
	
	th {
		background: #f5f6fa;
	}
`;
```

#### React Patterns
- Use functional components with hooks
- Use `useRestService()` for API calls
- Use `useDictionary()` for internationalization
- **NEVER** use class components
- **NEVER** use `useCallback` or `useMemo` without performance justification
- **NEVER** use IIFE or complex inline logic inside JSX
- Prefer the existing local component style in the area you’re editing (match nearby files). For example, prefer inferred return types in component declarations (`export const UnrtTab = () => { ... }`) unless there’s a clear reason to annotate.

#### API Calls
- **ALWAYS** use `restService.get<T>()` or `restService.post<T>()`
- **NEVER** use raw `fetch()` or `axios` directly
- Chain methods: `.params()`, `.data()`, `.blockUI()`, `.execute()`
- Keep function calls on single lines (no unnecessary line breaks)

**Example:**
```typescript
const result = await restService.get<DistributionPopulationStatusResponse>('distributionManagement/').blockUI().execute();
```

```typescript
const result = await restService.post<DistributionScheduleResponse>('distributionManagement/saveDistributionSchedule').data(request).execute();
```

#### TypeScript Enums
- Define enums as real TypeScript enums, not type aliases
- Use numeric enums when mapping to Java enums

**Example:**
```typescript
export enum PopulationTypeEnum {
  REGULAR = 0,
  REMAINS = 1,
}
```

#### Table Components
- Follow established table patterns from existing components
- Use `@material-ui/core` Table components: `Table`, `TableBody`, `TableRow`, `TableCell`, `TableHead`
- Use `TableWrapper` from `life/web/libs/style/src/lib/TableStyles` for consistent styling
- Use `_.map()` from lodash for row iteration
- Keep markup minimal, no extra wrappers

---

## Forbidden Patterns

### Backend
- ❌ Raw SQL strings in Java code
- ❌ `Session.createSQLQuery()`
- ❌ `QueryUtils.createSQLQuery()`
- ❌ Hibernate `Query` objects
- ❌ `addParam()` or `addParamList()` methods
- ❌ `@RestController`, `@RequestMapping`, `ResponseEntity` (use JAX-RS)
- ❌ `@Autowired` (use `@Inject`)
- ❌ Inner DTO classes inside REST services
- ❌ Manual Stream mapping in REST layer

### Frontend
- ❌ Hard-coded user-facing strings
- ❌ Direct `dictionary.someKey` access (use `useDictionary()`)
- ❌ Raw `fetch()` or `axios` calls
- ❌ Class components
- ❌ IIFE in JSX: `{(() => { ... })()}`
- ❌ Unnecessary `useCallback` or `useMemo`
- ❌ Type aliases for enums (use `enum`)
- ❌ Comparing `PopulationTypeEnum[]` with `.includes()` (use `.indexOf() !== -1`)
- ❌ Defining styled-components inside `.tsx` files (use separate `*Style.ts` file)

---

## Required Internal Components

### Backend
- `VOFactory` – create VO query instances
- `Environment` – access user context, environment info
- `DateUtils` – date manipulation (e.g., `getYearOfDate()`, `stringToDate()`, `dateToString()`)
- `CentralExceptionHandler` – centralized error handling
- `IDIBatchSqlUpdate` – batch database updates

### Frontend
- `useRestService()` – API calls (@pearl/core)
- `useDictionary()` – internationalization (@pearl/core)
- `IDIBlockUI` – blocking UI during async operations (@pearl/core)
- `IDIButton`, `IDICheckbox`, `IDIInputText`, `IDIDateTimePicker`, `IDILink` – UI components (@pearl/ui)
- `parse`, `format`, `isAfter`, `isBefore` – date utilities (@pearl/date-utils)
- `RiskCirclesLoader` – loading indicator (life/web/libs/risk-loader)

---

## Data Access Rules

### Query Definition
1. Create a VO interface in the `query` package
2. Annotate with `@SQLRef(refId = "queryName")` or `@SP(name = "storedProcName")`
3. Define `@Param` setters for inputs (use `@Property` on getters)
4. Define `@Output` getters for outputs (single object) or return `List<T>` for collections
5. SQL queries go in XML `<query id="queryName">` files (no `<params>` block in XML)
6. Use `@placeholders` in SQL, matching `@Param(name="...")` exactly

### Parameter Binding
- **IN parameters:** `@Param(name="...")` on setter
- **OUT parameters:** `@Output` on getter (single row) or return `List<T>` (multi-row)
- **Enum mapping:** Use `@Param(type = SQLType.VARCHAR, convertion = EnumClass.class)` for enum parameters

### Example XML Query:
```xml
<query id="getDistributionPopulation">
  <sql><![CDATA[
    SELECT 
      COUNT(DISTINCT CASE WHEN is_remain = 0 THEN CLIENT END) AS TOTAL_POPULATION,
      COUNT(DISTINCT CASE WHEN is_remain = 0 AND has_success = 1 THEN CLIENT END) AS DISTRIBUTION_SUCCESS
    FROM ...
    WHERE RNL_YEAR = @renewalYear
  ]]></sql>
</query>
```

---

## Testing Requirements

- **DO NOT** create unit test files unless explicitly requested
- Follow existing test patterns if tests are required
- Backend tests use JUnit + Mockito
- Frontend tests use Jest + React Testing Library

---

## Security Guidelines

- **ALWAYS** use `environment.getUserID()` to get the current user
- **ALWAYS** validate user permissions before sensitive operations
- **NEVER** expose sensitive data in REST responses without authorization checks
- **NEVER** trust client-side data without server-side validation
- Use centralized exception handling (`CentralExceptionHandler`)

---

## Naming Conventions

### Backend (Java)
- **Packages:** lowercase, dot-separated (e.g., `com.idi.pearl.life.frontend.flow.panels`)
- **Classes:** PascalCase (e.g., `DistributionManagementService`)
- **Interfaces:** PascalCase + `Ifc` suffix for interfaces (e.g., `DistributionManagementDaoIfc`)
- **VO Queries:** PascalCase + `Query` suffix (e.g., `GetDistributionPopulationQuery`)
- **Methods:** camelCase (e.g., `getDistributionData()`)
- **Constants:** UPPER_SNAKE_CASE (e.g., `SUCCESS_MESSAGE_HE`)
- **Variables:** camelCase, descriptive names (avoid abbreviations like `req`, `res`, `sp`)

### Frontend (TypeScript)
- **Files:** PascalCase for components (e.g., `OverviewTable.tsx`), camelCase for utilities (e.g., `dateUtils.ts`)
- **Components:** PascalCase (e.g., `DistributionManagementPage`)
- **Functions:** camelCase (e.g., `handleSummary`)
- **Interfaces/Types:** PascalCase (e.g., `DistributionPopulationStatusResponse`)
- **Enums:** PascalCase, members UPPER_CASE (e.g., `PopulationTypeEnum.REGULAR`)
- **Model files:** end with `Model.ts` (e.g., `DistributionManagementModel.ts`)
- **Dictionary files:** named `dictionary.ts` or `dictionary.tsx`

---

## Code Style Conventions

### Backend
- Use **tabs** for indentation
- Place opening brace on same line: `if (...) {`
- Use SLF4J for logging: `Logger log = LoggerFactory.getLogger(ClassName.class);`
- Use `@Inject` for dependency injection (JSR-330)
- Use `@Service` for Spring-managed services
- Keep single-line setters/calls compact

### Frontend
- Use **tabs** for indentation
- Use arrow functions: `const handleSave = async (): Promise<void> => { ... };`
- Add semicolons at end of statements
- Keep function calls on single lines when possible: `restService.get<T>('url').blockUI().execute();`
- **NEVER** use shortened variable names (e.g., `req`, `res`, `sp`). Use full descriptive names.
- Compute derived values outside JSX, render conditionally inside
- Prefer the existing local component style in the area you’re editing (match nearby files). For example, prefer inferred return types in component declarations (`export const UnrtTab = () => { ... }`) unless there’s a clear reason to annotate.

**Example:**
```typescript
// ❌ Bad
const result = texts.someValue !== undefined ? texts.someValue : 'default';

// ✅ Good
const displayText = texts.someValue !== undefined ? texts.someValue : 'default';
```

---

## File Headers

**All Java files must include:**
```java
/*
 * User: <username>
 * Date: <DD/MM/YYYY>
 *
 * Copyright (2005) IDI. All rights reserved.
 * This software is a proprietary information of Israeli Direct Insurance.
 */
```

Replace `<username>` with the actual developer username (e.g., `noao`).

---

## Commit Message Guidelines

- Use imperative mood: "Add feature" not "Added feature"
- Be concise and descriptive
- Reference ticket numbers when applicable: "IDI-12345: Fix distribution date validation"
- Separate subject from body with a blank line
- Limit subject line to 50 characters
- Wrap body at 72 characters

---

## Date/Time Handling

### Backend
- Use `DateUtils.getYearOfDate(new Date())` to get current year
- Use `DateUtils.stringToDate(String)` to parse date strings
- Use `DateUtils.dateToString(Date)` to format dates
- Store dates as `java.util.Date` in memory
- Convert to `java.sql.Timestamp` only when passing to JDBC batch operations

### Frontend
- Use `@pearl/date-utils` functions: `parse()`, `format()`, `isAfter()`, `isBefore()`
- Format: `'DD/MM/YYYY HH:mm'` for date-time strings
- Store date values as strings in component state
- Use `parse()` to convert strings to Date objects for validation

---

## Error Handling

### Backend
- Wrap risky operations in try-catch
- Log errors using SLF4J: `log.error("message", exception);`
- Use `CentralExceptionHandler.handleException(e)` for centralized handling
- Return meaningful error responses to frontend (include `success: false` + `message`)

### Frontend
- Display user-friendly error messages from dictionary
- Use `IDIBlockUI` to show loading state during async operations
- Show inline errors for form validation (avoid alerts when possible)

---

## When Adding New Features

1. **Backend:**
   - **Include proper file header** with actual username (e.g., `noao`) and current date
   - Define DTO in `dto` package (separate class files)
   - Create VO Query interface in `query` package
   - Create/update XML query definitions
   - Implement DAO method using VO pattern
   - Implement Service method with business logic
   - Create JAX-RS REST endpoint
   - Ensure proper dependency injection with `@Inject`

2. **Frontend:**
   - Create component folder structure with dedicated files
   - Create `Model.ts` for DTOs/types in `model` folder
   - Create `dictionary.ts` for text labels
   - Create `*Style.ts` for styled-components (separate from `.tsx`)
   - Use `useRestService()` for API calls
   - Use `useDictionary()` for internationalization
   - Use IDI internal components (IDIButton, IDIInputText, etc.)
   - Keep JSX clean (compute values outside, render inside)

---

## Common Pitfalls to Avoid

1. **Backend:** Writing SQL strings in Java code instead of using VO Query pattern
2. **Backend:** Using Spring MVC annotations instead of JAX-RS
3. **Backend:** Creating inner DTOs inside REST services
4. **Backend:** Using "copilot" or placeholder names in file headers (use actual developer username like `noao`)
5. **Frontend:** Hard-coding user-facing strings instead of using dictionary
6. **Frontend:** Using raw fetch() instead of restService
7. **Frontend:** Using .includes() on enum arrays (use .indexOf() instead)
8. **Frontend:** Using IIFE or complex logic inside JSX
9. **Frontend:** Forgetting to use `useDictionary()` and accessing `dictionary.*` directly
10. **Frontend:** Defining styled-components inside `.tsx` files instead of separate `*Style.ts` file
11. **Both:** Using abbreviated variable names (`req`, `res`, `sp`) instead of descriptive names
12. **Both:** Creating test files without explicit request

---

## References

- **Internal Libraries:** `@pearl/core`, `@pearl/ui`, `@pearl/date-utils`, `@pearl/framework`, `@policy/life`
- **Framework Docs:** Refer to IDI internal documentation for VO Query framework details
- **Material-UI Version:** 4.9.13 (check version-specific API docs)
- **React Version:** 17.0.0

---

## Summary: Key Rules

### Backend
✅ **ALWAYS** include file header with actual username and date (not "copilot")  
✅ **ALWAYS** use VO Query pattern for database access  
✅ **ALWAYS** use JAX-RS (not Spring MVC) for REST endpoints  
✅ **ALWAYS** use `@Inject` for dependency injection  
✅ **ALWAYS** place DTOs in dedicated `dto` package (no inner classes)  
✅ **ALWAYS** use `IDIBatchSqlUpdate` for batch operations (batch size: 1000)  

### Frontend
✅ **ALWAYS** use `useDictionary()` for text labels  
✅ **ALWAYS** use `restService.get/post` for API calls  
✅ **ALWAYS** use IDI internal components when available  
✅ **ALWAYS** create dedicated folder per component with own dictionary  
✅ **ALWAYS** separate styling to dedicated `*Style.ts` file  
✅ **ALWAYS** use full descriptive variable names  
✅ **ALWAYS** compute derived values outside JSX  

---

**This document is the primary reference for all code generation and refactoring in the IDI Pearl project.**
