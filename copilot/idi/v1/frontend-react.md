# IDI Pearl - Frontend React Project Documentation

**Last Updated**: 2026-02-26  
**Version**: 1.0  
**Module**: IDI Pearl - Life External Components

---

## Overview

This document describes the architecture, coding standards, best practices, and conventions for all React-based frontend development in the IDI Pearl project. It serves as the single source of truth for frontend developers working on any React feature within the Life module.

### Purpose

- Define consistent architecture patterns across all React features
- Document coding standards and conventions
- Provide guidance on state management, validation, and API integration
- Establish component design guidelines
- Ensure maintainability and consistency across the codebase

### Scope

This guide applies to:
- All React components in `life-external-components`
- All TypeScript interfaces and types
- REST service integration patterns
- Form validation and state management
- Date/time handling
- Internationalization (i18n)
- UI component usage

---

## Architecture Overview

### Technology Stack

- **React**: 17.0.0 (Functional components with Hooks)
- **TypeScript**: Strict typing enforced across all components
- **Form Management**: Formik + Yup for complex forms
- **UI Framework**: Material-UI 4.9.13
- **IDI Components**: `@pearl/ui`, `@pearl/core`, `@pearl/framework`
- **Date Handling**: `@pearl/date-utils`
- **Styling**: styled-components, Material-UI styling
- **State Management**: React Hooks (useState, useEffect, useCallback, useMemo)
- **Build Tool**: Nx workspace + Webpack

### Standard Project Structure

Every React feature should follow this structure:

```
feature-name/
├── FeatureNamePage.tsx              # Main page component
├── FeatureRestService.ts            # API service layer (useRestService)
├── useFeatureData.ts                # Business logic custom hook (optional)
├── dictionary.ts                    # Feature-level translations
├── FeaturePageStyle.ts              # Styled components
├── model/
│   └── FeatureModel.ts              # TypeScript interfaces & enums
├── utils/                           # Utility functions (optional)
│   └── helperFunctions.ts
└── components/                      # Child components
    ├── component-name/
    │   ├── ComponentName.tsx
    │   └── dictionary.ts            # Component-level translations
    └── ...
```

**Key Principles**:
- Each component lives in its own folder
- Each component has its own `dictionary.ts` for translations
- Models are centralized in the `model/` folder
- Utilities are shared in the `utils/` folder
- No nested component folders beyond 2 levels

---

## Page Component Patterns

### Standard Page Component Structure

Every page component should follow this template:

```typescript
import React, {useEffect, useState} from 'react';
import {useDictionary} from '@pearl/core';
import {dictionary} from './dictionary';
import RiskCirclesLoader from '../../../risk-loader/RiskCirclesLoader';

export const FeatureNamePage = () => {
  // 1. Dictionaries for internationalization
  const texts = useDictionary(dictionary);

  // 2. Services and business logic hooks
  const featureRestService = useFeatureRestService();
  const {helperFunction1, helperFunction2} = useFeatureData();

  // 3. State management
  const [data, setData] = useState<DataType | null>(null);
  const [loading, setLoading] = useState<boolean>(true);
  const [initialLoading, setInitialLoading] = useState<boolean>(true);

  // 4. Data loading on mount
  useEffect(() => {
    const loadData = async (): Promise<void> => {
      setInitialLoading(true);
      setLoading(true);
      const response = await featureRestService.fetchData();
      setData(response);
      setLoading(false);
      setInitialLoading(false);
    };
    loadData();
  }, []);

  // 5. Event handlers
  const handleAction = async (): Promise<void> => {
    // Business logic here
  };

  // 6. Render
  return (
    <PageWrapper>
      {initialLoading && <RiskCirclesLoader name="" text="טוען"/>}
      {!initialLoading && (
        <>
          {/* Page content */}
        </>
      )}
    </PageWrapper>
  );
};

export default FeatureNamePage;
```

### Key Principles

#### 1. **Dual Loading States**

Always use two separate loading states:

```typescript
const [loading, setLoading] = useState<boolean>(true);           // General operations
const [initialLoading, setInitialLoading] = useState<boolean>(true);  // Initial fetch only
```

**Purpose**:
- `initialLoading`: Shows loader overlay during first mount
- `loading`: Controls button states, form interactivity, subsequent operations

**Benefits**:
- Loader appears only once (initial load)
- User interactions don't trigger full-page loaders
- Better UX (no flashing loaders)

#### 2. **Data Loading Pattern**

Follow the established pattern from `Consultations.tsx`:

```typescript
useEffect(() => {
  const loadData = async (): Promise<void> => {
    setInitialLoading(true);
    setLoading(true);
    const response = await restService.fetchData();
    if (response) {
      setData(response);
    }
    setLoading(false);
    setInitialLoading(false);
  };
  loadData();
}, []);
```

**Rules**:
- Set both loading states before fetching
- Always clear both states after completion
- Handle errors gracefully (use try/finally if needed)
- Avoid chaining `.then()` unless necessary

#### 3. **Conditional Rendering**

```typescript
return (
  <PageWrapper>
    {initialLoading && <RiskCirclesLoader name="" text="טוען"/>}
    {!initialLoading && (
      <>
        {/* Main content here */}
      </>
    )}
  </PageWrapper>
);
```

**Benefits**:
- Content doesn't render until data loads
- Clean separation of loading/loaded states
- Prevents flash of empty content

---

## Form Management with Formik

### When to Use Formik

Use Formik + Yup for:
- Complex forms with multiple fields
- Forms requiring validation
- Forms with dependent fields
- Forms with dynamic validation rules

### Basic Formik Setup

```typescript
import {IDIField, IDIForm} from '@pearl/ui';
import * as Yup from 'yup';

interface FormValues {
  field1: string;
  field2: number | null;
  field3: Date | undefined;
}

const initialValues: FormValues = {
  field1: '',
  field2: null,
  field3: undefined
};

const validationSchema = Yup.object().shape({
  field1: Yup.string().required('שדה חובה'),
  field2: Yup.number()
    .nullable(true)
    .typeError('מספרים בלבד')
    .required('שדה חובה')
    .min(0, 'חייב להיות חיובי'),
  field3: Yup.date()
    .required('שדה חובה')
    .min(new Date(), 'התאריך חייב להיות היום או מאוחר יותר')
});

export const FormPage = () => {
  const handleSubmit = async (values: FormValues): Promise<void> => {
    // Submit logic
  };

  return (
    <IDIForm
      initialValues={initialValues}
      validationSchema={validationSchema}
      validateOnChange={true}
      validateOnBlur={true}
      onSubmit={handleSubmit}
    >
      {(form) => (
        <>
          <IDIField name="field1">
            <IDIInputText />
          </IDIField>
          
          <IDIField name="field2">
            <IDIInputText type="number" />
          </IDIField>
          
          <IDIField name="field3">
            <StyledDateTimePicker />
          </IDIField>
          
          <IDIButton onClick={() => form.handleSubmit()}>
            שמור
          </IDIButton>
        </>
      )}
    </IDIForm>
  );
};
```

### Validation Context Pattern

Use validation context for dynamic validation rules:

```typescript
const [computedMax, setComputedMax] = useState<number | undefined>(undefined);

<IDIForm
  initialValues={initialValues}
  validationSchema={validationSchema}
  validationContext={{$computedMax: computedMax}}
  validateOnChange={true}
  validateOnBlur={true}
  onSubmit={handleSubmit}
>
  {/* Form fields */}
</IDIForm>

// In validation schema:
field2: Yup.number()
  .when('$computedMax', (max: number | undefined, schema: Yup.NumberSchema) => 
    typeof max === 'number' ? schema.max(max) : schema
  )
```

**Rules**:
- Prefix context variables with `$`
- Update context via state changes
- Use `.when()` for conditional validation
- Never use `.test()` unless absolutely necessary

### IDIField Integration

```typescript
<IDIField name="fieldName">
  <IDIInputText />
</IDIField>
```

**How it works**:
- `IDIField` injects `value`, `onChange`, `onBlur`, `error`, `errorMsg` into child
- Child component must accept these props
- Validation errors display automatically
- No manual state management needed

**Component prop requirements**:
```typescript
interface MyInputProps {
  value?: any;
  onChange?: (val: any) => void;
  onBlur?: (e: any) => void;
  error?: boolean;
  errorMsg?: string;
}
```

---

## REST Service Layer

### Standard REST Service Pattern

Every feature should have a dedicated REST service hook:

```typescript
import {useRestService} from '@pearl/core';
import {DataType, RequestType, ResponseType} from './model/FeatureModel';

export const useFeatureRestService = (): any => {
  const restService = useRestService();

  const fetchData = async (): Promise<DataType> =>
    await restService.get<DataType>('featureName/')
      .execute();

  const saveData = async (request: RequestType): Promise<ResponseType> =>
    await restService.post<ResponseType>('featureName/save')
      .data(request)
      .execute();

  const updateData = async (id: number, request: RequestType): Promise<ResponseType> =>
    await restService.put<ResponseType>(`featureName/${id}`)
      .data(request)
      .execute();

  return {fetchData, saveData, updateData};
};
```

### REST Service Rules

#### 1. **Always Use restService**

**✅ Correct**:
```typescript
const result = await restService.get<DataType>('endpoint/')
  .execute();
```

**❌ Wrong**:
```typescript
fetch('/api/endpoint');  // Never use raw fetch
axios.get('/api/endpoint');  // Never use axios directly
```

#### 2. **Method Chaining**

```typescript
// GET with params
const result = await restService.get<DataType>('endpoint/')
  .params({id: 123, type: 'regular'})
  .execute();

// POST with data
const result = await restService.post<ResponseType>('endpoint/save')
  .data(requestObject)
  .execute();

// With blockUI (shows blocking overlay)
const result = await restService.get<DataType>('endpoint/')
  .blockUI()
  .execute();
```

#### 3. **Type Safety**

Always provide generic type parameter:

```typescript
// ✅ Correct
const result = await restService.get<MyResponseType>('endpoint/').execute();

// ❌ Wrong
const result = await restService.get('endpoint/').execute();  // Type is 'any'
```

#### 4. **Single-Line Formatting**

```typescript
// ✅ Correct
const result = await restService.post<ResponseType>('endpoint/save').data(request).execute();

// ❌ Wrong (unnecessary line breaks)
const result = await restService
  .post<ResponseType>('endpoint/save')
  .data(request)
  .execute();
```

**Exception**: Use multi-line when params/data objects are complex:

```typescript
const result = await restService.post<ResponseType>('endpoint/save')
  .params({param1: value1, param2: value2, param3: value3})
  .data(complexRequestObject)
  .execute();
```

### API Response Handling

```typescript
// Simple response
const response = await restService.get<DataType>('endpoint/').execute();
setData(response);

// Response with error handling
try {
  const response = await restService.post<ResponseType>('endpoint/').data(request).execute();
  if (response.success) {
    // Handle success
  }
} catch (error) {
  // Handle error (restService handles most errors automatically)
}

// Response with .then()
restService.get<DataType>('endpoint/').execute()
  .then(response => {
    setData(response);
    processData(response);
  });
```

---

## Data Models & TypeScript

### Model File Structure

Place all interfaces, types, and enums in `model/` folder:

```typescript
// model/FeatureModel.ts

export enum StatusEnum {
  ACTIVE,
  INACTIVE,
  PENDING,
}

export interface DataItem {
  id: number;
  name: string;
  status: StatusEnum;
  createdDate: string;
}

export interface ListResponse {
  items: DataItem[];
  total: number;
}

export interface SaveRequest {
  name: string;
  status: StatusEnum;
}

export interface SaveResponse {
  success: boolean;
  message: string;
  id?: number;
}
```

### Enum Usage Rules

#### 1. **Define as Real TypeScript Enums**

**✅ Correct**:
```typescript
export enum PopulationTypeEnum {
  REGULAR,
  REMAINS,
}
```

**❌ Wrong**:
```typescript
export type PopulationTypeEnum = 'REGULAR' | 'REMAINS';  // Type alias
export const PopulationTypeEnum = {REGULAR: 0, REMAINS: 1};  // Object
```

#### 2. **Array Comparison with .indexOf()**

**✅ Correct**:
```typescript
if (selected.indexOf(StatusEnum.ACTIVE) !== -1) {
  // Do something
}
```

**❌ Wrong**:
```typescript
if (selected.includes(StatusEnum.ACTIVE)) {  // Does not work with enums
  // Do something
}
```

#### 3. **Enum Values**

Numeric enums by default:
```typescript
export enum StatusEnum {
  ACTIVE,    // 0
  INACTIVE,  // 1
  PENDING,   // 2
}
```

Explicit values when needed:
```typescript
export enum StatusEnum {
  ACTIVE = 1,
  INACTIVE = 2,
  PENDING = 3,
}
```

### Interface Naming Conventions

- Use `PascalCase` for interface names
- Suffix response types with `Response`
- Suffix request types with `Request`
- Suffix enums with `Enum`

```typescript
export interface UserData { }              // Data object
export interface UserListResponse { }      // API response
export interface SaveUserRequest { }       // API request
export enum UserStatusEnum { }             // Enum
```

---

## Date & Time Handling

### Date Utils Library

Always use `@pearl/date-utils`:

```typescript
import {parse, format, isAfter, isBefore, isValid, addDays} from '@pearl/date-utils';
```

### Common Operations

#### 1. **Parsing Dates**

```typescript
// Parse from string
const date = parse('15/02/2026 14:30:00', 'DD/MM/YYYY HH:mm:ss');

// Parse with different format
const date = parse('15/02/2026', 'DD/MM/YYYY');
```

#### 2. **Formatting Dates**

```typescript
// Format for display
const displayDate = format(new Date(), 'DD/MM/YYYY HH:mm');

// Format for API (with seconds)
const apiDate = format(new Date(), 'DD/MM/YYYY HH:mm:ss');

// Format date only
const dateOnly = format(new Date(), 'DD/MM/YYYY');
```

#### 3. **Date Comparisons**

```typescript
const now = new Date();
const futureDate = new Date(2026, 11, 31);

if (isAfter(futureDate, now)) {
  // futureDate is after now
}

if (isBefore(now, futureDate)) {
  // now is before futureDate
}
```

#### 4. **Date Validation**

```typescript
const scheduled = parse(userInput, 'DD/MM/YYYY HH:mm');

if (!scheduled || !isValid(scheduled)) {
  return 'תאריך לא תקין';
}

if (isBefore(scheduled, new Date())) {
  return 'התאריך חייב להיות היום או מאוחר יותר';
}
```

### Date State Management

Store dates as strings in component state, parse when needed:

```typescript
// State
const [selectedDate, setSelectedDate] = useState<string | undefined>(undefined);

// Parse when validating
const validateDate = (dateStr: string | undefined): string => {
  if (!dateStr) return '';
  const parsed = parse(dateStr, 'DD/MM/YYYY HH:mm');
  if (!parsed) return 'תאריך לא תקין';
  // More validation...
  return '';
};

// Format for API
const apiValue = selectedDate 
  ? format(parse(selectedDate, 'DD/MM/YYYY HH:mm')!, 'DD/MM/YYYY HH:mm:ss') 
  : '';
```

### IDIDateTimePicker Usage

```typescript
import {StyledDateTimePicker} from './FeaturePageStyle';

<IDIField name="scheduledDateTime">
  <StyledDateTimePicker
    label={texts.dateTimeLabel}
    minDate={new Date()}
    maxDate={maxAllowedDate}
    withSeconds={false}
    disabled={isDisabled}
  />
</IDIField>
```

**Props**:
- `minDate`: Minimum selectable date
- `maxDate`: Maximum selectable date
- `withSeconds`: Include seconds picker
- `disabled`: Disable picker
- `label`: Picker label (from dictionary)

---

## Validation Patterns

### Yup Schema Patterns

#### 1. **Required String Field**

```typescript
fieldName: Yup.string()
  .required('שדה חובה')
  .min(3, 'חייב להכיל לפחות 3 תווים')
  .max(50, 'לא יותר מ-50 תווים')
```

#### 2. **Optional String Field**

```typescript
fieldName: Yup.string()
  .nullable(true)
  .notRequired()
```

#### 3. **Number Field**

```typescript
fieldName: Yup.number()
  .nullable(true)
  .typeError('מספרים בלבד')
  .required('שדה חובה')
  .integer('חייב להיות מספר שלם')
  .min(0, 'חייב להיות חיובי')
  .max(1000, 'לא יותר מ-1000')
```

#### 4. **Number with Context**

```typescript
fieldName: Yup.number()
  .nullable(true)
  .required('שדה חובה')
  .when('$maxValue', (max: number | undefined, schema: Yup.NumberSchema) =>
    typeof max === 'number' ? schema.max(max, `לא יותר מ-${max}`) : schema
  )
```

#### 5. **Date Field**

```typescript
fieldName: Yup.date()
  .transform((value, originalValue) => {
    const parsed = parse(String(originalValue), 'DD/MM/YYYY HH:mm:ss');
    return parsed || undefined;
  })
  .typeError('תאריך לא תקין')
  .required('שדה חובה')
  .min(new Date(), 'התאריך חייב להיות היום או מאוחר יותר')
```

#### 6. **Array Field**

```typescript
fieldName: Yup.array()
  .of(Yup.number())
  .required()
  .min(1, 'בחר לפחות פריט אחד')
```

#### 7. **Enum Field**

```typescript
fieldName: Yup.number()
  .oneOf([StatusEnum.ACTIVE, StatusEnum.INACTIVE], 'ערך לא חוקי')
  .required('שדה חובה')
```

### Custom Validation (Avoid .test() When Possible)

Only use `.test()` when `.when()` cannot solve the problem:

```typescript
// ✅ Prefer .when()
field1: Yup.number()
  .when('$computedValue', (computed, schema) =>
    typeof computed === 'number' ? schema.max(computed) : schema
  )

// ⚠️ Use .test() only if necessary
field1: Yup.number()
  .test('custom-rule', 'ערך לא תקין', function(value) {
    const {parent, options} = this;
    // Complex validation logic
    return true;
  })
```

---

## Internationalization (i18n)

### Dictionary Pattern

#### 1. **Create Dictionary File**

Every component must have `dictionary.ts`:

```typescript
// components/my-component/dictionary.ts
export const dictionary = {
  title: 'כותרת הקומפוננטה',
  saveButton: 'שמור',
  cancelButton: 'בטל',
  errorMessage: 'אירעה שגיאה',
  successMessage: 'הפעולה בוצעה בהצלחה'
};
```

#### 2. **Use Dictionary in Component**

```typescript
import {useDictionary} from '@pearl/core';
import {dictionary} from './dictionary';

export const MyComponent = () => {
  const texts = useDictionary(dictionary);

  return (
    <>
      <h1>{texts.title}</h1>
      <IDIButton>{texts.saveButton}</IDIButton>
    </>
  );
};
```

#### 3. **NEVER Access Dictionary Directly**

**✅ Correct**:
```typescript
const texts = useDictionary(dictionary);
<h1>{texts.title}</h1>
```

**❌ Wrong**:
```typescript
<h1>{dictionary.title}</h1>  // Never do this
```

### Multi-Dictionary Usage

When using multiple dictionaries:

```typescript
import {useDictionary} from '@pearl/core';
import {dictionary as mainDictionary} from './dictionary';
import {dictionary as childDictionary} from './components/child/dictionary';

const texts = useDictionary(mainDictionary);
const childTexts = useDictionary(childDictionary);

return (
  <>
    <h1>{texts.pageTitle}</h1>
    <ChildComponent label={childTexts.componentLabel} />
  </>
);
```

---

## Component Design Guidelines

### Component Structure

```typescript
import React from 'react';
import {useDictionary} from '@pearl/core';
import {dictionary} from './dictionary';

export interface ComponentNameProps {
  prop1: string;
  prop2: number;
  onAction: () => void;
}

const ComponentName = ({prop1, prop2, onAction}: ComponentNameProps) => {
  const texts = useDictionary(dictionary);

  const handleClick = (): void => {
    // Logic here
    onAction();
  };

  return (
    <div>
      {/* Component markup */}
    </div>
  );
};

export default ComponentName;
```

### Component Props Rules

#### 1. **Define Interface**

Always define props interface:

```typescript
export interface MyComponentProps {
  required: string;
  optional?: number;
  callback: (value: string) => void;
}
```

#### 2. **Destructure Props**

```typescript
// ✅ Correct
const MyComponent = ({required, optional, callback}: MyComponentProps) => {
  // Use props directly
};

// ❌ Wrong
const MyComponent = (props: MyComponentProps) => {
  return <div>{props.required}</div>;  // Don't use props.X everywhere
};
```

#### 3. **Optional Props with Defaults**

```typescript
const MyComponent = ({
  required,
  optional = 10,
  callback
}: MyComponentProps) => {
  // optional has default value 10
};
```

### Event Handlers

#### 1. **Arrow Functions**

```typescript
const handleClick = (): void => {
  // Logic
};

const handleChange = (value: string): void => {
  // Logic
};
```

#### 2. **Async Handlers**

```typescript
const handleSave = async (): Promise<void> => {
  const result = await saveData();
  // Process result
};
```

#### 3. **Inline vs. Declared**

```typescript
// ✅ Declared (preferred for complex logic)
const handleClick = (): void => {
  doSomething();
  doAnotherThing();
};
<IDIButton onClick={handleClick}>Save</IDIButton>

// ✅ Inline (OK for simple cases)
<IDIButton onClick={() => setOpen(true)}>Open</IDIButton>

// ❌ Wrong (avoid complex inline logic)
<IDIButton onClick={() => {
  doSomething();
  doAnotherThing();
  calculateValue();
}}>Save</IDIButton>
```

### Conditional Rendering

#### 1. **Simple Boolean**

```typescript
{isVisible && <Component />}
```

#### 2. **Ternary**

```typescript
{isLoading ? <Loader /> : <Content />}
```

#### 3. **Multiple Conditions**

```typescript
// ✅ Compute outside JSX
const showContent = !isLoading && hasData && isAuthorized;

return (
  <>
    {showContent && <Content />}
  </>
);

// ❌ Wrong (complex inline logic)
{!isLoading && hasData && isAuthorized && <Content />}
```

#### 4. **NEVER Use IIFE**

**❌ Wrong**:
```typescript
{(() => {
  if (condition1) return <Component1 />;
  if (condition2) return <Component2 />;
  return <Component3 />;
})()}
```

**✅ Correct**:
```typescript
const renderContent = (): React.ReactNode => {
  if (condition1) return <Component1 />;
  if (condition2) return <Component2 />;
  return <Component3 />;
};

return <>{renderContent()}</>;
```

---

## IDI UI Components

### Standard IDI Components

Always prefer IDI components over raw Material-UI:

| IDI Component | Use For |
|---------------|---------|
| `IDIButton` | All buttons |
| `IDIInputText` | Text/number inputs |
| `IDICheckbox` | Checkboxes |
| `IDIDateTimePicker` | Date/time selection |
| `IDILink` | Clickable links |
| `IDIForm` | Formik wrapper |
| `IDIField` | Formik field wrapper |
| `IDISelect` | Dropdowns |
| `IDIDialog` | Modal dialogs |

### Component Usage Examples

#### IDIButton

```typescript
<IDIButton onClick={handleSave} disabled={!canSave}>
  {texts.saveButton}
</IDIButton>
```

#### IDIInputText

```typescript
<IDIField name="userName">
  <IDIInputText 
    type="text"
    placeholder={texts.placeholder}
  />
</IDIField>

// Number input
<IDIField name="amount">
  <IDIInputText 
    type="number"
    min={0}
    max={100}
  />
</IDIField>
```

#### IDICheckbox

```typescript
<IDICheckbox
  checked={isChecked}
  onChange={(e: React.ChangeEvent<HTMLInputElement>) => setIsChecked(e.target.checked)}
  label={texts.checkboxLabel}
/>
```

#### IDILink

```typescript
<IDILink onClick={() => setOpen(!open)}>
  {texts.linkText}
</IDILink>
```

---

## Styling with styled-components

### Create Styled Components File

```typescript
// FeaturePageStyle.ts
import styled from 'styled-components';
import {IDIDateTimePicker} from '@pearl/ui';

export const PageWrapper = styled.div`
  padding: 24px;
  max-width: 1200px;
  margin: 0 auto;
`;

export const ContentWrapper = styled.div`
  background: #fff;
  padding: 16px;
  border-radius: 4px;
`;

export const StyledDateTimePicker = styled(IDIDateTimePicker)`
  width: 100%;
  margin-bottom: 16px;
`;

export const FlexWrapper = styled.div`
  display: flex;
  gap: 16px;
  align-items: flex-start;
  
  &.al-end {
    align-items: flex-end;
  }
`;
```

### Using Styled Components

```typescript
import {PageWrapper, ContentWrapper, StyledDateTimePicker} from './FeaturePageStyle';

export const FeaturePage = () => {
  return (
    <PageWrapper>
      <ContentWrapper>
        <StyledDateTimePicker />
      </ContentWrapper>
    </PageWrapper>
  );
};
```

### Styling Rules

1. **Keep styles in separate file** (`FeaturePageStyle.ts`)
2. **Use semantic names** (`PageWrapper`, not `Container1`)
3. **Support RTL** (no explicit `left`/`right`, use `margin: 0 auto`)
4. **Use theme spacing** (8px grid: 8, 16, 24, 32)
5. **Extend IDI components** when styling them

---

## State Management Best Practices

### When to Use State

```typescript
// ✅ Use state for:
const [userInput, setUserInput] = useState<string>('');           // User input
const [isOpen, setIsOpen] = useState<boolean>(false);            // UI state
const [data, setData] = useState<DataType | null>(null);         // Fetched data
const [loading, setLoading] = useState<boolean>(true);           // Operation state

// ❌ Don't use state for:
const derivedValue = data ? data.length : 0;                     // Computed values
const isValid = userInput.length > 0;                            // Derived booleans
```

### Derived State

Compute values outside JSX:

```typescript
const MyComponent = ({data}: Props) => {
  // ✅ Compute outside JSX
  const total = data.reduce((sum, item) => sum + item.value, 0);
  const hasItems = data.length > 0;
  const firstItem = data[0];

  return (
    <>
      <div>Total: {total}</div>
      {hasItems && <ItemList items={data} />}
    </>
  );
};
```

### State Update Patterns

#### 1. **Simple Update**

```typescript
const [count, setCount] = useState<number>(0);

setCount(5);  // Set to value
setCount(prev => prev + 1);  // Update based on previous
```

#### 2. **Object State**

```typescript
const [formData, setFormData] = useState({name: '', age: 0});

// ❌ Wrong (mutates state)
formData.name = 'John';

// ✅ Correct (immutable update)
setFormData(prev => ({...prev, name: 'John'}));
```

#### 3. **Array State**

```typescript
const [items, setItems] = useState<string[]>([]);

// Add item
setItems(prev => [...prev, newItem]);

// Remove item
setItems(prev => prev.filter(item => item !== itemToRemove));

// Update item
setItems(prev => prev.map(item => 
  item.id === targetId ? {...item, updated: true} : item
));
```

#### 4. **Optimized Updates**

Avoid unnecessary re-renders:

```typescript
// ✅ Only update if value actually changed
setMaxAllowedDate(prev => {
  const prevTime = prev ? prev.getTime() : undefined;
  const nextTime = nextDate ? nextDate.getTime() : undefined;
  return prevTime !== nextTime ? nextDate : prev;
});
```

---

## Custom Hooks

### When to Create Custom Hooks

Create custom hooks for:
- Reusable logic across multiple components
- Complex business logic
- Data fetching patterns
- Form validation helpers

### Custom Hook Template

```typescript
// useFeatureData.ts
import {useState, useEffect} from 'react';
import {useDictionary} from '@pearl/core';
import {dictionary} from './components/some-component/dictionary';

export const useFeatureData = (): any => {
  const texts = useDictionary(dictionary);

  const helperFunction1 = (param: string): string => {
    // Logic here
    return result;
  };

  const helperFunction2 = (param: number): boolean => {
    // Logic here
    return result;
  };

  return {helperFunction1, helperFunction2};
};
```

### Custom Hook Usage

```typescript
import {useFeatureData} from './useFeatureData';

export const FeaturePage = () => {
  const {helperFunction1, helperFunction2} = useFeatureData();

  const result = helperFunction1('test');
  // Use helpers
};
```

### Custom Hook Rules

1. **Start with `use`** (e.g., `useFeatureData`, `useFormValidation`)
2. **Return object** with named exports
3. **Don't manage component state** in hooks (unless it's the hook's purpose)
4. **Keep focused** on one responsibility

---

## Error Handling

### API Error Handling

```typescript
// restService handles errors automatically
// No manual try/catch needed for most cases

const fetchData = async (): Promise<void> => {
  const response = await restService.get<DataType>('endpoint/').execute();
  setData(response);
};
```

### Manual Error Handling (When Needed)

```typescript
const fetchData = async (): Promise<void> => {
  try {
    const response = await restService.get<DataType>('endpoint/').execute();
    setData(response);
  } catch (error) {
    // Handle specific error
    console.error('Failed to fetch data', error);
  } finally {
    setLoading(false);  // Always cleanup
  }
};
```

### Form Validation Errors

```typescript
// Handled automatically by IDIField
<IDIField name="fieldName">
  <IDIInputText />
</IDIField>
// Error displays below input when validation fails
```

### User-Facing Error Messages

```typescript
// Use dictionary for error messages
export const dictionary = {
  errorGeneric: 'אירעה שגיאה, נסה שוב',
  errorNetwork: 'אין חיבור לאינטרנט',
  errorInvalidInput: 'הקלט לא תקין'
};

// Display to user
if (!isValid) {
  alert(texts.errorInvalidInput);
}
```

---

## Performance Optimization

### When to Optimize

⚠️ **Only optimize when you have a performance problem**

Don't use `useCallback`/`useMemo` prematurely.

### useMemo

Use for expensive computations:

```typescript
const expensiveValue = useMemo(() => {
  return complexCalculation(data);
}, [data]);  // Only recalculate when data changes
```

### useCallback

Use for callbacks passed to memoized child components:

```typescript
const handleChange = useCallback((value: string) => {
  setValue(value);
}, []);  // Stable reference

<MemoizedChildComponent onChange={handleChange} />
```

### Avoid Over-Optimization

```typescript
// ❌ Unnecessary
const simple = useMemo(() => data.length, [data]);

// ✅ Just compute it
const simple = data.length;
```

---

## Testing Guidelines

### Unit Testing

**Note**: Per project standards, unit tests are **NOT created unless explicitly requested**.

### Manual Testing Checklist

For every feature, verify:

- [ ] Initial load displays loader correctly
- [ ] Data fetches successfully
- [ ] Loader disappears after data loads
- [ ] All user interactions work
- [ ] Form validation triggers correctly
- [ ] Error messages display in Hebrew
- [ ] Success messages display correctly
- [ ] All buttons enable/disable correctly
- [ ] Date pickers enforce constraints
- [ ] API requests send correct format
- [ ] RTL layout works correctly

---

## Code Review Checklist

Before submitting code, ensure:

### Architecture
- [ ] Component follows standard structure
- [ ] Separate `RestService.ts` file exists
- [ ] Models in `model/` folder
- [ ] Each component has own `dictionary.ts`

### TypeScript
- [ ] All types defined (no `any` except in specific cases)
- [ ] Interfaces for all props
- [ ] Enums are real TypeScript enums

### State Management
- [ ] Dual loading states used correctly
- [ ] State updates are immutable
- [ ] Derived values computed, not stored

### API Integration
- [ ] Uses `restService` (not fetch/axios)
- [ ] Proper type parameters
- [ ] Single-line method calls where possible

### Validation
- [ ] Yup schema for forms
- [ ] Context for dynamic validation
- [ ] No manual validation in components

### Internationalization
- [ ] `useDictionary()` used everywhere
- [ ] No hard-coded Hebrew strings
- [ ] Dictionary keys are descriptive

### Components
- [ ] IDI components used over Material-UI
- [ ] Props interfaces defined
- [ ] Event handlers use arrow functions
- [ ] No IIFE in JSX

### Styling
- [ ] Styled components in separate file
- [ ] RTL-compatible
- [ ] Semantic names

### Date Handling
- [ ] Uses `@pearl/date-utils`
- [ ] Correct format strings
- [ ] Validation for past dates

---

## Common Pitfalls to Avoid

### 1. **Direct Dictionary Access**

**❌ Wrong**:
```typescript
<h1>{dictionary.title}</h1>
```

**✅ Correct**:
```typescript
const texts = useDictionary(dictionary);
<h1>{texts.title}</h1>
```

### 2. **Raw Fetch/Axios**

**❌ Wrong**:
```typescript
fetch('/api/endpoint');
axios.get('/api/endpoint');
```

**✅ Correct**:
```typescript
restService.get<DataType>('endpoint/').execute();
```

### 3. **Enum .includes()**

**❌ Wrong**:
```typescript
if (selected.includes(StatusEnum.ACTIVE)) { }
```

**✅ Correct**:
```typescript
if (selected.indexOf(StatusEnum.ACTIVE) !== -1) { }
```

### 4. **IIFE in JSX**

**❌ Wrong**:
```typescript
{(() => {
  if (condition) return <Component1 />;
  return <Component2 />;
})()}
```

**✅ Correct**:
```typescript
const renderComponent = (): React.ReactNode => {
  if (condition) return <Component1 />;
  return <Component2 />;
};
{renderComponent()}
```

### 5. **Inline Complex Logic**

**❌ Wrong**:
```typescript
<IDIButton disabled={!form.isValid || !data || loading || items.length === 0}>
```

**✅ Correct**:
```typescript
const canSubmit = form.isValid && data && !loading && items.length > 0;
<IDIButton disabled={!canSubmit}>
```

### 6. **Single Loading State**

**❌ Wrong**:
```typescript
const [loading, setLoading] = useState(true);
// Used for both initial load AND save operations
```

**✅ Correct**:
```typescript
const [loading, setLoading] = useState(true);           // Operations
const [initialLoading, setInitialLoading] = useState(true);  // Initial load
```

### 7. **Mutation of State**

**❌ Wrong**:
```typescript
data.items.push(newItem);
setData(data);
```

**✅ Correct**:
```typescript
setData(prev => ({...prev, items: [...prev.items, newItem]}));
```

---

## File Naming Conventions

### Components

- **Page Components**: `FeatureNamePage.tsx`
- **Child Components**: `ComponentName.tsx`
- **Styled Components**: `FeaturePageStyle.ts`
- **Dictionary**: `dictionary.ts`
- **Models**: `FeatureModel.ts`
- **REST Service**: `FeatureRestService.ts`
- **Custom Hook**: `useFeatureName.ts`
- **Utilities**: `helperFunctions.ts`

### Folders

- **lowercase-with-dashes**: `feature-name/`, `component-name/`
- **No camelCase or PascalCase** in folder names

---

## Import Organization

Organize imports in this order:

```typescript
// 1. React imports
import React, {useEffect, useState} from 'react';

// 2. External libraries
import * as Yup from 'yup';
import {format, parse} from '@pearl/date-utils';

// 3. IDI Pearl libraries
import {useDictionary} from '@pearl/core';
import {IDIField, IDIForm, IDIButton} from '@pearl/ui';

// 4. Local imports
import {dictionary} from './dictionary';
import {FeatureModel, StatusEnum} from './model/FeatureModel';
import {useFeatureRestService} from './FeatureRestService';
import {useFeatureData} from './useFeatureData';
import {PageWrapper, ContentWrapper} from './FeaturePageStyle';
import ChildComponent from './components/child-component/ChildComponent';
```

---

## Documentation Standards

### Component Documentation

Add JSDoc comments for complex components:

```typescript
/**
 * FeatureNamePage - Main page for feature X
 * 
 * Displays data table and allows user to create/edit items.
 * Validates input before saving to backend.
 * 
 * @example
 * <FeatureNamePage />
 */
export const FeatureNamePage = () => {
  // ...
};
```

### Function Documentation

```typescript
/**
 * Calculate maximum allowed date based on selection
 * 
 * @param selected - Array of selected enum values
 * @param renewalYear - Current renewal year
 * @returns Maximum date or null if no selection
 */
export const calculateMaxDate = (
  selected: SelectionEnum[],
  renewalYear: number
): Date | null => {
  // ...
};
```

---

## Git Commit Guidelines

### Commit Message Format

```
feat: Add user profile page
fix: Correct date validation in form
refactor: Extract validation logic to hook
style: Update button styling
docs: Update frontend-react.md
```

### Commit Types

- `feat`: New feature
- `fix`: Bug fix
- `refactor`: Code refactoring
- `style`: Styling changes
- `docs`: Documentation
- `test`: Tests
- `chore`: Build/config changes

---

## Troubleshooting Guide

### Common Issues

#### 1. **Loader Doesn't Disappear**

**Symptom**: RiskCirclesLoader stays visible  
**Cause**: `setInitialLoading(false)` never called  
**Solution**: Add `.finally(() => setInitialLoading(false))`

#### 2. **Validation Not Triggering**

**Symptom**: Errors don't appear  
**Cause**: Missing `validateOnChange`/`validateOnBlur`  
**Solution**: Add to `<IDIForm>` props

#### 3. **Enum Comparison Fails**

**Symptom**: `.includes()` doesn't work  
**Cause**: Using `.includes()` with enum  
**Solution**: Use `.indexOf() !== -1`

#### 4. **Date Picker Shows Wrong Date**

**Symptom**: Date format incorrect  
**Cause**: Wrong format string  
**Solution**: Use `DD/MM/YYYY HH:mm:ss`

#### 5. **API Request Fails**

**Symptom**: 404/500 errors  
**Cause**: Wrong endpoint or request format  
**Solution**: Check backend REST service path

---

## Additional Resources

### Internal Documentation

- **Backend Documentation**: See `distribution-management-queries.xml` for query examples
- **IDI Components**: Check `@pearl/ui` source code for component props
- **Framework Utilities**: See `@pearl/core` for helper functions

### External References

- **React Docs**: https://react.dev/
- **TypeScript**: https://www.typescriptlang.org/docs/
- **Formik**: https://formik.org/docs/overview
- **Yup**: https://github.com/jquense/yup
- **Material-UI 4.9**: https://v4.mui.com/

---

## Contact & Support

For questions about frontend architecture or standards:

- **Team**: IDI Pearl Development
- **Documentation**: This file (`frontend-react.md`)
- **Code Reviews**: Follow checklist above

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-02-26 | Initial general documentation |

---

**End of Documentation**
