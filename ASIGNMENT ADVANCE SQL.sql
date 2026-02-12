/* 	QUESTION 1-  What is a Common Table Expression (CTE), and how does it improve SQL query readability? 
 ANSWER - a Common Table Expression (CTE) is essentially a temporary result set that you can reference within a SELECT, INSERT, UPDATE, or DELETE statement.-- Think of it as creating a "named variable" for a query. Instead of writing a massive, nested subquery that makes your eyes cross,
 you define the CTE at the top of your script using the WITH keyword, and then use it just like a regular table.
 Think of it as creating a "named variable" for a query.
 Instead of writing a massive, nested subquery that makes your eyes cross, you define the CTE at the top of your script using the WITH keyword, and then use it just like a regular table.
 
 / * QUESTION 2: Why are some views updatable while others are read-only? Explain with an example.
 - ANSWER In SQL, a view is essentially a stored query that acts like a virtual table. Whether or not you can run an UPDATE, INSERT, or DELETE on that view depends entirely on traceability.
The database engine must be able to map a specific row in the view back to exactly one specific row in the underlying physical table. If that connection is "blurred" by logic, the view becomes read-only.
Updatable Views (The Simple Mirror)
A view is updatable if it has a 1-to-1 relationship with the source table. If you change a value in the view, the database knows exactly which cell in the original table to modify.

Requirements for an Updatable View:

It pulls from a single table.

It includes the primary key of that table.

It contains no aggregations or distinct values.

Example:
Imagine a table Employees. You create a view called Active_Employees that just filters for people who haven't quit.

SQL
CREATE VIEW Active_Employees AS
SELECT EmployeeID, Name, Salary 
FROM Employees
WHERE Status = 'Active';
If you update the Salary in this view, the database just looks at the EmployeeID and updates the Employees table. Easy.
2. Read-Only Views (The "Blurred" Logic)
A view becomes read-only when the database cannot "reverse-engineer" the data. If the data in the view is a summary or a combination of many rows, the engine doesn't know which physical row to target.
Common triggers for Read-Only Views:
Aggregations: Functions like SUM(), AVG(), or COUNT().
The DISTINCT keyword: Which collapses multiple identical rows into one.
GROUP BY or HAVING clauses: Which group data.
: While some SQL dialects allow updates on joined views under strict conditions, many default to read-only to prevent data corruption.
The "Instead Of" Trigger Workaround
If you have a complex read-only view but absolutely must make it updatable, most modern databases (like PostgreSQL or SQL Server) allow you to use an INSTEAD OF Trigger.
This is a piece of code that intercepts your UPDATE command and tells the database exactly how to handle it (e.g., "When I update this view, go update Table A and Table B manually").
/* 
-- QUESTION 3 . What advantages do stored procedures offer compared to writing raw SQL queries repeatedly?
-- ANSWER Think of it as: A Microwave Button.
If you want to cook popcorn, you could manually set the power level to 80%, set the timer for 2 minutes and 10 seconds, and hit start every single time. That is Raw SQL.
A Stored Procedure is the "Popcorn" button on the microwave.
Someone (the developer) already programmed all the complex steps inside that button.
Now, you just push it once. It’s faster, you won't make a mistake, and you don't have to remember the settings.

-- QUESTION 4  What is the purpose of triggers in a database? Mention one use case where a trigger is essential.
 ANSWER - The main purpose of a trigger is to ensure that no matter who changes the data—whether it's a website user, an admin, or a different automated script—the same rules are always followed.
Automation: You don't have to remember to run a second query; the database does it for you.
Data Integrity: It prevents "illegal" data from entering the system even if the application code has a bug.
Logging: It keeps a secret "paper trail" of everything that happens.

-- QUESTION 5  Explain the need for data modelling and normalization when designing a database.
 ANSWER Before you write a single line of SQL, you need a plan. Data modeling is the process of defining what "things" (entities) you are tracking and how they talk to each other.
The Need:
Clarity: It ensures everyone agrees on what a "Customer" or an "Order" actually means.
Efficiency: It prevents you from building a system that can't handle real-world scenarios (like a customer having two different shipping addresses).

2. Normalization: Cleaning the Mess
Normalization is a step-by-step process used to organize data to reduce redundancy (repeating the same info) and improve integrity (making sure info stays accurate).
Why we need it (The "Bad Design" Problems)
Imagine a single spreadsheet where you list every sale. Every time "John Doe" buys a coffee, you type his name, his phone number, and his email.
Wasted Space: You’ve typed "John Doe" and his phone number 100 times.
Update Nightmare: If John changes his phone number, you have to find and change all 100 rows. If you miss one, the data is now "broken."
Deletion Danger: If you delete John’s only order, you accidentally delete his contact info from your system entirely.

3. How Normalization Works (The Easy Way)
We usually follow three main "Rules" (called Normal Forms):
1st Normal Form (1NF): No "lists" in one cell. Every cell should hold exactly one piece of info.
2nd Normal Form (2NF): Separate different "themes." Don't put Customer info and Product info in the same table. Give them their own tables.
3rd Normal Form (3NF): No "middle-man" data. If a piece of info (like City) depends on another piece of info (like Zip Code), move the Zip/City logic to its own lookup table.;/*
















create database advancesql;
use advancesql;

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');

-- QUESTION 6 Write a CTE to calculate the total revenue for each product  (Revenues = Price × Quantity), and return only products where  revenue > 3000.
 -- ANSWER -- 
 WITH ProductRevenue AS (
    SELECT 
        p.ProductName,
        (p.Price * s.Quantity) AS TotalRevenue
    FROM Products p
    JOIN Sales s ON p.ProductID = s.ProductID
)
SELECT 
    ProductName, 
    TotalRevenue
FROM ProductRevenue
WHERE TotalRevenue > 3000;


-- QUESTION 7 . Create a view named that shows:  Category, TotalProducts, AveragePrice.
-- ANSWER 

CREATE VIEW CategorySummary AS
SELECT 
    Category, 
    COUNT(ProductID) AS TotalProducts, 
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

-- QUESTION 8 . Create an updatable view containing ProductID, ProductName, and Price.  Then update the price of ProductID = 1 using the view.
-- ANSWER 
UPDATE ProductQuickEdit
SET Price = 1350.00
WHERE ProductID = 1;

-- QUESTION 9 Create a stored procedure that accepts a category name and returns all products belonging to that category.
-- ANSWER
CREATE PROCEDURE GetProductsByCategory as CategoryName
AS
BEGIN
    SELECT 
        ProductID, 
        ProductName, 
        Price
    FROM Products
    WHERE Category = @CategoryName;
END;

-- QUESTION 10 
