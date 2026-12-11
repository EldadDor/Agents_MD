DATABASE QUERY INSTRUCTIONS

applyTo: **/query/**/*.{java,xml}

---

## VO Query Framework Rules
All database access must use the VO Query abstraction. Direct SQL in Java code is strictly forbidden.

## Java VO Interface
Structure:
```java
@SQLRef(refId = "getDistributionPopulation")
public interface GetDistributionPopulation extends Query {
  @Property @Param(name = "renewalYear")
  void setRenewalYear(Integer year);

  @Output
  DistributionPopulationStatusData getResult();
}
```

Rules for VO Interface:
1. Extends com.idi.framework.util.jdbc.api.Query.
2. Annotation: @SQLRef(refId="queryId") for SQL or @SP(name="storedProcName") for procedures.
3. Input parameters: setters with @Property + @Param(name="paramName").
4. Output (Single Row): getter returning POJO with @Output.
5. Output (Multiple Rows): getter returning List<POJO> with @Output.
6. Naming: interface names end with Query (e.g., GetUserDataQuery).
7. Param alignment: place @Param(name="...") only on VO setters; the name must match XML placeholders exactly.

POJO Mapping:
- Annotate POJO getters with exact SQL column aliases, e.g., @Param(name="TOTAL_POPULATION").
- For SingleRow mappings, use Integer (wrapper) for numeric fields; do not use primitive int.
- POJOs implement Serializable and have public setters.

## XML Query Definition
Core Rules:
1. No <params> block in XML; parameters are defined only in the Java VO interface.
2. Use @placeholders in SQL (e.g., @renewalYear), not :paramName.
3. <query id="queryName"> must match @SQLRef(refId="queryName") exactly.
4. Use uppercase SQL aliases for mapping (e.g., AS TOTAL_POPULATION).
5. Wrap SQL in <![CDATA[ ... ]]> .

Insert Pattern (No <params> in XML):
- XML contains only the SQL and the query id; inserts have no outputs.

Example XML:
```xml
<query id="insertDistributionHistory" type="SingleRow">
  <sql><![CDATA[
    INSERT INTO H_DISTRIB_HISTORY
      (RENEWAL_YEAR, POPULATION_TYPE, DISTRIB_COUNT, DISTRIB_TIME, INSERT_USER, INSERT_DATE)
    VALUES
      (@renewalYear, @populationType, @distribCount, @distribTime, @insertUser, GETDATE())
  ]]></sql>
</query>
```

VO Interface (setters only; names match placeholders):
```java
@SQLRef(refId = "insertDistributionHistory")
public interface InsertDistributionHistoryQuery extends Query {
  @Property @Param(name = "renewalYear")    void setRenewalYear(Integer v);
  @Property @Param(name = "populationType") void setPopulationType(Integer v);
  @Property @Param(name = "distribCount")   void setDistribCount(Integer v);
  @Property @Param(name = "distribTime")    void setDistribTime(Date v);
  @Property @Param(name = "insertUser")     void setInsertUser(String v);
}
```

## DAO Usage Patterns
Instantiate and Execute:
```java
@Inject private VOFactory voFactory;
public DistributionPopulationStatusData getDistributionPopulation(int renewalYear) {
  GetDistributionPopulation vo = voFactory.createValueObject(GetDistributionPopulation.class);
  vo.setRenewalYear(renewalYear);
  vo.execute();
  return vo.getResult();
}
```

List Results:
```java
public List<HistoryRow> getHistory(Integer year) {
  GetHistoryRecordsQuery q = voFactory.createValueObject(GetHistoryRecordsQuery.class);
  q.setYear(year);
  q.execute();
  return q.getRows();
}
```

Batch Operations:
- Use IDIBatchSqlUpdate with batch size 1000.
```java
public void batchUpdateDistribDate(Date distribDate, List<Integer> basketNumbers) {
  if (basketNumbers == null || basketNumbers.isEmpty()) return;
  IDIBatchSqlUpdate batch = new IDIBatchSqlUpdate(UpdateDistribDateQuery.class);
  batch.setBatchSize(1000);
  for (Integer basketNr : basketNumbers) {
    UpdateDistribDateQuery q = (UpdateDistribDateQuery) batch.getHandledObject();
    q.setBasketNr(basketNr);
    q.setDistribDate(distribDate);
    batch.update();
  }
  batch.flush();
}
```

## Enum Parameters
- On VO setters: @Param(type = SQLType.VARCHAR, convertion = MyEnum.class).
- On POJO getters for enum output fields: use the same convertion with the SQL alias.

## Consistency Checks
- After changing VO/XML, scan the module for outdated param names and fix mismatches (e.g., RENEWAL_YEAR vs. renewalYear).
- Ensure @SQLRef(refId="...") matches the XML <query id="..."> exactly.

---

## Summary Checklist
- [ ] VO interface with @SQLRef/@SP + setters annotated with @Param
- [ ] XML <query id="..."> with @placeholders; no <params> block
- [ ] Output mapping with @Output + @Param(name="ALIAS") in POJO getters
- [ ] Wrapper types (Integer) for SingleRow numeric fields
- [ ] VOFactory.createValueObject() + execute() in DAOs
- [ ] IDIBatchSqlUpdate (1000) for batch
- [ ] Consistency checks for names/ids
