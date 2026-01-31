# Business Logic & Assumptions

1. Each user has exactly one signup date.
2. A user may generate multiple events.
3. Activation is defined as the first occurrence of a core event.
4. A user may have multiple purchases.
5. Revenue is recorded at the transaction level.
6. All timestamps are assumed to be in UTC.
7. Users without activation within 7 days are considered inactive.
8. Users without purchases within 30 days are non-converting.
