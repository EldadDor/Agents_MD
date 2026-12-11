BACKEND JAVA INSTRUCTIONS

applyTo: **/src/main/java/**/*.java

---

## Java Backend Rules

### Always Use VO Query Pattern
NEVER write SQL strings directly in Java code. ALWAYS use the VO Query abstraction layer.

#### Query Definition
1. Create a VO interface in the `query` package.
2. Annotate with `@SQLRef(refId = "queryName")` for SQL queries or `@SP(name = "storedProcName")` for stored procedures.
3. Define input parameters via `@Property` + `@Param(name="...")` annotated setters.
4. Define outputs via `@Output` annotated getters (single object) or return `List<T>` for collections.
5. The corresponding XML query file contains `<query id="queryName">` (no `<params>` block).
6. SQL uses `@placeholders` that exactly match `@Param(name="...")` names.

Example VO Interface:
```java
@SQLRef(refId = "getUserData")
public interface GetUserDataQuery extends Query {
  @Property @Param(name = "userId")
  void setUserId(String userId);

  @Output
  UserData getResult();
}
```

DAO Usage:
```java
GetUserDataQuery q = voFactory.createValueObject(GetUserDataQuery.class);
q.setUserId("12345");
q.execute();
return q.getResult();
```

### Forbidden Query Patterns
- Session.createSQLQuery()
- QueryUtils.createSQLQuery()
- Raw SQL strings in code: String sql = "SELECT ..."
- addParam() / addParamList()
- Hibernate Query objects

### Batch Operations
- ALWAYS use IDIBatchSqlUpdate for batch updates.
- Batch size 1000: `batch.setBatchSize(1000);`
- Create a VO Query interface for the update statement.
- Flow: getHandledObject() -> set params -> update() -> flush().

Example:
```java
IDIBatchSqlUpdate batch = new IDIBatchSqlUpdate(UpdateRecordQuery.class);
batch.setBatchSize(1000);
for (Long id : ids) {
  UpdateRecordQuery q = (UpdateRecordQuery) batch.getHandledObject();
  q.setRecordId(id);
  q.setUpdateDate(new Date());
  batch.update();
}
batch.flush();
```

### REST Services (JAX-RS Only)
Use JAX-RS annotations; do not use Spring MVC.

Allowed
- @Path, @GET, @POST, @PUT, @DELETE
- @Produces(MediaType.APPLICATION_JSON), @Consumes(MediaType.APPLICATION_JSON)
- @QueryParam, @PathParam

Forbidden
- @RestController, @RequestMapping, ResponseEntity, @Valid

Example:
```java
@Path("/users")
public class UserRestService {
  @Inject private UserService userService;

  @GET @Path("/{userId}") @Produces(MediaType.APPLICATION_JSON)
  public UserDto getUser(@PathParam("userId") String userId) {
    return userService.getUserById(userId);
  }
}
```

### Service Layer Structure
- Services: business logic & orchestration
- DAOs: data access via VO queries only
- Use @Service for service classes

Service/DAO Interface Annotations
- For every interface in backend/service or DAO layers:
    - Add @IDIService and @ImplementedBy("<full implementation class path>")
    - Import from com.idi.framework.vo.common.vo.annotations
    - Place annotations directly above the interface declaration (mirror existing examples)

### Dependency Injection
- Use @Inject (JSR-330), not @Autowired.

### Validation Rules
- Do not use @Min or any numeric-bound annotations in REST/DTO validation.
- Use only @NotNull and the same validation annotations already used in existing DTOs (mirror existing patterns).

### Date Handling
- DateUtils.getYearOfDate(new Date()) to get year
- DateUtils.stringToDate(String) / DateUtils.dateToString(Date)
- Keep java.util.Date in memory; convert to java.sql.Timestamp only for JDBC needs

### DTO Guidelines
- No inner DTO classes inside REST services
- No inline Stream mapping in REST
- Use standalone DTO classes under dto package
- REST should only call service and return result

DTO Exposure Rules
- Do not expose backend enums or internal row objects in REST responses
- REST returns only standalone DTOs under the dto package
- Conversion to DTO happens outside REST (service/mapper), never inline

History Endpoint Pattern
When implementing getHistory():
- No inner DTOs
- No inline DTO construction
- Return List<DistributionHistoryItemDto> under panels/distributionManagement/dto
- Perform mapping outside REST (service/mapper)

### Logging & Exception Handling
- SLF4J logger per class
- Levels: info / warn / error
- Central exception handling: CentralExceptionHandler.handleException(e)

### Naming Conventions
- Classes: PascalCase
- Interfaces: PascalCase + Ifc
- VO Queries: PascalCase + Query (e.g., GetUserDataQuery)
- Methods: camelCase
- Constants: UPPER_SNAKE_CASE
- Variables: camelCase, descriptive (avoid req, res, svc)

### File Headers
Every new Java file:
/*
* User: noao
* Date: DD/MM/YYYY
*
* Copyright (2005) IDI.
* This software is proprietary to Israeli Direct Insurance.
  */

---

## Summary Checklist
- [ ] VO Query (no raw SQL)
- [ ] JAX-RS (no Spring MVC)
- [ ] @Inject (no @Autowired)
- [ ] External DTOs only
- [ ] IDIBatchSqlUpdate (1000)
- [ ] DateUtils for date ops
- [ ] SLF4J logging
- [ ] Validation without @Min
