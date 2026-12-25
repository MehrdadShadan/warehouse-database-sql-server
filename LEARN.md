# Learn this project in 7 days

About 25 minutes a day. First answer from memory, then look. Missed a day? Just continue.

## Day 1: Run it
Install SQL Server and Management Studio. Run files 01 to 04. If something fails, copy the exact error and ask for help.
**Explain:** What does this database do, in two sentences?

## Day 2: The tables
Read `01_create_tables.sql`. Draw the 5 tables on paper and connect them.
**Explain:** What is a primary key? What is a foreign key?

## Day 3: Break the rules
Try each of these and read the error message:
```sql
UPDATE pallets SET quantity = -5 WHERE pallet_id = 1;
UPDATE pallets SET location_id = 2 WHERE pallet_id = 1;
```
**Explain:** Which rule stopped each one?

## Day 4: JOIN
Study queries 1 and 4. In query 1, change `LEFT JOIN` to `JOIN`.
**Explain:** Which product disappeared, and why?

## Day 5: Groups and CTE
Study queries 2, 5 and 9. Close the file and write query 5 again from memory.
**Explain:** What is the difference between `WHERE` and `HAVING`?

## Day 6: Your own feature
Write query 13 yourself, without copying an answer:
- **Easy:** How many pallets are in each zone?
- **Medium:** Which employee shipped the most items in March?
- **Harder:** What was the busiest day of the week?

Add your question and answer to the README. This part is fully yours.

## Day 7: Practise the interview
Answer out loud, without notes:
1. What does this project do, and why did you choose a warehouse?
2. Why do you need separate tables for pallets and products?
3. What is the difference between `JOIN` and `LEFT JOIN`? Give an example from this project.
4. How do you find pallets nobody has moved for 30 days?
5. Did you use AI, and how? *(An honest answer: "Yes, for the first version. Then I studied every query and wrote number 13 myself.")*

If you can answer all five, it's ready for your CV.
