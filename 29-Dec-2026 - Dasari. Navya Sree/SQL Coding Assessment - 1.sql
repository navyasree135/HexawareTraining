create Database LibraryDB;
Go

Use LibraryDB
GO

create table Authors ( 
AuthorId INT PRIMARY KEY IDENTITY(1,1),
AuthorName VARCHAR(100) NOT NULL,
Country VARCHAR(50) NOT NULL );

Create table Books(
BookId INT IDENTITY(1,1) PRIMARY KEY,
BookTitle VARCHAR(150) NOT NULL,
AuthorId INT NOT NULL REFERENCES Authors(AuthorId),
Category VARCHAR(50) NOT NULL,
Price DECIMAL(10,2) NOT NULL, CHECK (Price > 0),
AvailableCopies INT NOT NULL, CHECK (AvailableCopies >= 0)
);

Create Table Members(
MemberId INT PRIMARY KEY IDENTITY(1,1),
MemberName VARCHAR(100) NOT NULL,
Email VARCHAR(100) UNIQUE NOT NULL,
City VARCHAR(50) NOT NULL,
JoiningDate DATE DEFAULT GETDATE(),
IsActive BIT DEFAULT 1);

Create Table Borrowings(
BorrowId INT PRIMARY KEY IDENTITY(1,1),
MemberId INT NOT NULL REFERENCES Members(MemberId),
BookId INT NOT NULL REFERENCES Books(BookId),
BorrowDate DATE NOT NULL,
DueDate DATE NOT NULL,
ReturnDate DATE NULL,
FineAmount DECIMAL(10,2) DEFAULT 0, CHECK (FineAmount >= 0));

INSERT INTO Authors(AuthorName,Country)
Values
('James Clear', 'USA'), ('Robert Martin', 'USA'),
('A P J Abdul Kalam', 'India'), ('J K Rowling', 'UK'),
('Morgan Housel', 'USA'), ('Chetan Bhagat', 'India'),
('Paulo Coelho', 'Brazil'), ('George Orwell', 'UK');

INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies) VALUES
('Atomic Habits', 1, 'Self Help', 550, 10),
('Clean Code', 2, 'Programming', 850, 5),
('Clean Architecture', 2, 'Programming', 950, 3),
('Wings of Fire', 3, 'Biography', 350, 12),
('Ignited Minds', 3, 'Motivation', 300, 8),
('Harry Potter 1', 4, 'Fiction', 650, 6),
('Harry Potter 2', 4, 'Fiction', 700, 4),
('Psychology of Money', 5, 'Finance', 450, 15),
('Five Point Someone', 6, 'Fiction', 250, 7),
('Two States', 6, 'Fiction', 300, 0),
('The Alchemist', 7, 'Fiction', 400, 9),
('The Pilgrimage', 7, 'Fiction', 500, 2);

INSERT INTO Members (MemberName, Email, City, JoiningDate) VALUES
('Rahul', 'rahul@example.com', 'Hyderabad', '2025-01-10'),
('Ayesha', 'ayesha@example.com', 'Chennai', '2025-02-15'),
('Vikram', 'vikram@example.com', 'Mumbai', '2025-03-20'),
('Sneha', 'sneha@example.com', 'Hyderabad', '2025-04-12'),
('Arjun', 'arjun@example.com', 'Bangalore', '2025-05-18'),
('Fatima', 'fatima@example.com', 'Pune', '2025-06-25'),
('Kiran', 'kiran@example.com', 'Hyderabad', '2025-07-14'),
('Divya', 'divya@example.com', 'Chennai', '2025-08-30'),
('Imran', 'imran@example.com', 'Mumbai', '2025-09-11'),
('Neha', 'neha@example.com', 'Delhi', '2025-10-22');

INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate, ReturnDate, FineAmount)
VALUES
(1, 1, '2026-01-01', '2026-01-15', '2026-01-14', 0),
(2, 2, '2026-01-03', '2026-01-17', '2026-01-20', 30),
(3, 4, '2026-01-05', '2026-01-19', NULL, 0),
(4, 3, '2026-01-07', '2026-01-21', '2026-01-25', 40),
(1, 5, '2026-02-01', '2026-02-15', '2026-02-12', 0),
(5, 6, '2026-02-03', '2026-02-17', NULL, 0),
(6, 7, '2026-02-05', '2026-02-19', '2026-02-22', 30),
(7, 8, '2026-02-07', '2026-02-21', '2026-02-20', 0),
(2, 1, '2026-03-01', '2026-03-15', NULL, 0),
(3, 9, '2026-03-03', '2026-03-17', '2026-03-20', 30),
(4, 2, '2026-03-05', '2026-03-19', NULL, 0),
(8, 4, '2026-03-07', '2026-03-21', '2026-03-21', 0),
(1, 8, '2026-04-01', '2026-04-15', '2026-04-20', 50),
(5, 3, '2026-04-03', '2026-04-17', NULL, 0),
(6, 11, '2026-04-05', '2026-04-19', '2026-04-18', 0);


SELECT * FROM Authors;

SELECT BookTitle,Price FROM Books;

SELECT * FROM Books 
Where Category = 'Fiction';

SELECT * FROM Books
Where price > 500;

SELECT * FROM Books
where price between 300 and 700;

SELECT * FROM Members
where City= 'Hyderabad';

SELECT * FROM Members
Where City in ('Hyderabad', 'Chennai');

SELECT * FROM Members
where MemberName like 'A%';

SELECT * FROM Books
where BookTitle Like  '%Clean%';

SELECT * FROM Books
WHERE AvailableCopies <5;

SELECT * FROM Books
where AvailableCopies =0;

SELECT TOP 5 * FROM Books
order by Price DESC;

SELECT Distinct Category From Books;

SELECT * FROM Books
ORDER BY PRICE DESC;

SELECT * FROM Members
WHere JoiningDate > '2025-06-01';

SELECT * FROM Borrowings
where ReturnDate is NULL;

Select * from Borrowings
where FineAmount >0;

Select * from Borrowings
where Borrowdate between '2026-02-01' AND '2026-02-28';

Select b.BookTitle,a.AuthorName
FROM Books b
INNER JOIN Authors a
on b.AuthorId = a.AuthorId;

Select b.BookTitle ,a.AuthorName,a.Country
from Books b
Inner join Authors a
on b.AuthorId = a.AuthorId;

Select m.MemberName, b.BookTitle
From Borrowings br
Inner join Members m 
on br.MemberId = m.MemberId
Inner Join Books b
on br.BookId=b.BookId;

select m.MemberName,b.BookTitle , br.Borrowdate
From Borrowings br
Inner Join Members m on br.MemberId= m.MemberId
Inner Join Books b on br.BookId= b.BookId;

SELECT m.MemberName, b.BookTitle, br.FineAmount
From Borrowings br
Inner join Members m on m.MemberId= br.MemberId and br.FineAmount>0
Inner join Books b on b.BookId=br.BookId;

Select b.BookTitle, m.MemberName, m.City from Borrowings br
Inner join Members m on m.MemberId = br.MemberId And m.City='Hyderabad'
Inner Join Books b on b.BookId = br.BookId ;

Select b.BookTitle,m.MemberName,b.Category
from borrowings br
inner join Members m on  br.MemberId= m.MemberId
inner join Books b on b.BookId = br.BookId and b.Category = 'Programming';

Select m.MemberName, b.BookTitle,a.AuthorName , br.BorrowDate
From Borrowings br
Inner join Members m on m.MemberId = br.MemberId
Inner join Books b on b.BookId=br.BookId
Inner join Authors a on b.AuthorId= a.AuthorId;

select * from Members m 
Left join Borrowings br on m.MemberId=br.MemberId;

Select m.MemberName , br.BorrowDate FROM Members m
Left join Borrowings br on m.MemberId= br.MemberId where br.BorrowDate IS NULL;

Select * from Books b 
Left join Borrowings br on b.BookId=br.BookId;

Select b.BookTitle ,br.BorrowDate from Books b
Left join Borrowings br on br.BookId=b.BookId where br.BorrowId IS NULL;

Select * from Authors a 
left join Books b on b.AuthorId = a.AuthorId where b.AuthorId IS NULL;

Select * from Books b
Right join Authors a on b.AuthorId=a.AuthorId;

Select * from Borrowings br
Right join Members m on m.MemberId=br.MemberId;

Select * from Authors a
Full outer join Books b on b.AuthorId=a.AuthorId; 

Select * from Authors a
Full outer join Books b on b.AuthorId = a.AuthorId
Where b.BookId is null or a.AuthorId is null;

SELECT m1.MemberName AS Member1, m2.MemberName AS Member2, m1.City
FROM Members m1
INNER JOIN Members m2
ON m1.City = m2.City
AND m1.MemberId < m2.MemberId;

SELECT b1.BookTitle AS Book1, b2.BookTitle AS Book2, b1.AuthorId
FROM Books b1
INNER JOIN Books b2
ON b1.AuthorId = b2.AuthorId
AND b1.BookId < b2.BookId;

SELECT m.MemberName, b.BookTitle
FROM Members m
CROSS JOIN Books b;

SELECT count(BookTitle) As TotalBooks from Books;

Select Sum(AvailableCopies)As Available from Books;

Select Max(Price) AS Highest from Books;

Select Min(Price)AS Lowest From Books;

Select AVG(Price) As AvgPrice From Books;

Select Sum(FineAmount) as TotalFineAmt from Borrowings;

SELECT City, COUNT(*) AS MemberCount
FROM Members
GROUP BY City;

Select Category ,Count(*) As CategoryCount
FROM Books
Group By Category;

Select Category , Avg(Price) as AvgPrice
From Books
Group by Category;

SELECT a.AuthorName, COUNT(b.BookId) AS BookCount
FROM Authors a
LEFT JOIN Books b ON a.AuthorId = b.AuthorId
GROUP BY a.AuthorId, a.AuthorName;

SELECT m.MemberId, m.MemberName, COUNT(br.BorrowId) AS BorrowingCount
FROM Members m
LEFT JOIN Borrowings br ON m.MemberId = br.MemberId
GROUP BY m.MemberId, m.MemberName;

SELECT m.MemberId, m.MemberName, COUNT(br.BorrowId) AS BorrowingCount
FROM Members m
INNER JOIN Borrowings br ON m.MemberId = br.MemberId
GROUP BY m.MemberId, m.MemberName
HAVING COUNT(br.BorrowId) > 1;

SELECT Category, COUNT(*) AS TitleCount
FROM Books
GROUP BY Category
HAVING COUNT(*) > 2;

SELECT m.MemberId, m.MemberName, COALESCE(SUM(br.FineAmount), 0) AS TotalFine
FROM Members m
LEFT JOIN Borrowings br ON m.MemberId = br.MemberId
GROUP BY m.MemberId, m.MemberName;

SELECT TOP 1 WITH TIES b.BookId, b.BookTitle, COUNT(br.BorrowId) AS BorrowCount
FROM Books b
INNER JOIN Borrowings br ON b.BookId = br.BookId
GROUP BY b.BookId, b.BookTitle
ORDER BY COUNT(br.BorrowId) DESC;

SELECT SUM(Price * AvailableCopies) AS TotalInventoryValue
FROM Books;

SELECT MAX(Price) AS SecondHighestPrice
FROM Books
WHERE Price < (SELECT MAX(Price) FROM Books);

SELECT BookId, BookTitle, Price
FROM Books
WHERE Price > (SELECT AVG(Price) FROM Books);

SELECT b.Category, b.BookId, b.BookTitle, b.Price
FROM Books b
WHERE b.Price = (
    SELECT MAX(b2.Price)
    FROM Books b2
    WHERE b2.Category = b.Category
);

SELECT m.MemberId, m.MemberName, COUNT(DISTINCT b.Category) AS CategoryCount
FROM Members m
INNER JOIN Borrowings br ON m.MemberId = br.MemberId
INNER JOIN Books b ON br.BookId = b.BookId
GROUP BY m.MemberId, m.MemberName
HAVING COUNT(DISTINCT b.Category) > 1;

SELECT m.MemberId, m.MemberName
FROM Members m
INNER JOIN Borrowings br ON m.MemberId = br.MemberId
GROUP BY m.MemberId, m.MemberName
HAVING SUM(CASE WHEN br.FineAmount > 0 THEN 1 ELSE 0 END) = 0;

SELECT br.BorrowId, b.BookId, b.BookTitle, m.MemberName, br.BorrowDate, br.DueDate
FROM Borrowings br
INNER JOIN Books b ON br.BookId = b.BookId
INNER JOIN Members m ON br.MemberId = m.MemberId
WHERE br.ReturnDate IS NULL
  AND br.DueDate < '2026-12-29';

SELECT
    br.BorrowId,
    b.BookTitle,
    m.MemberName,
    br.DueDate,
    CASE
        WHEN br.DueDate < '2026-12-29' THEN DATEDIFF(DAY, br.DueDate, '2026-12-29')
        ELSE 0
    END AS OverdueDays,
    CASE
        WHEN br.DueDate < '2026-12-29' THEN DATEDIFF(DAY, br.DueDate, '2026-12-29') * 10
        ELSE 0
    END AS PendingFine
FROM Borrowings br
INNER JOIN Books b ON br.BookId = b.BookId
INNER JOIN Members m ON br.MemberId = m.MemberId
WHERE br.ReturnDate IS NULL;

SELECT TOP 1 WITH TIES a.AuthorId, a.AuthorName, COUNT(br.BorrowId) AS BorrowCount
FROM Authors a
INNER JOIN Books b ON a.AuthorId = b.AuthorId
INNER JOIN Borrowings br ON b.BookId = br.BookId
GROUP BY a.AuthorId, a.AuthorName
ORDER BY COUNT(br.BorrowId) DESC;

SELECT TOP 3
    m.MemberId,
    m.MemberName,
    COUNT(br.BorrowId) AS BorrowCount,
    ROW_NUMBER() OVER (ORDER BY COUNT(br.BorrowId) DESC, m.MemberId ASC) AS MemberRank
FROM Members m
LEFT JOIN Borrowings br ON m.MemberId = br.MemberId
GROUP BY m.MemberId, m.MemberName
ORDER BY BorrowCount DESC, m.MemberId ASC;

SELECT
    m.MemberName,
    m.City,
    b.BookTitle,
    a.AuthorName,
    br.BorrowDate,
    br.DueDate,
    br.ReturnDate,
    br.FineAmount,
    CASE
        WHEN br.ReturnDate IS NOT NULL AND br.ReturnDate <= br.DueDate THEN 'Returned on Time'
        WHEN br.ReturnDate IS NOT NULL AND br.ReturnDate > br.DueDate THEN 'Returned Late'
        WHEN br.ReturnDate IS NULL AND br.DueDate < '2026-12-29' THEN 'Overdue'
        ELSE 'Currently Borrowed'
    END AS BorrowStatus
FROM Borrowings br
INNER JOIN Members m ON br.MemberId = m.MemberId
INNER JOIN Books b ON br.BookId = b.BookId
INNER JOIN Authors a ON b.AuthorId = a.AuthorId;

DECLARE @RobinAuthorId INT;
INSERT INTO Authors (AuthorName, Country)
VALUES ('Robin Sharma', 'Canada');
SET @RobinAuthorId = SCOPE_IDENTITY();
INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies)
VALUES
    ('The 5 AM Club', @RobinAuthorId, 'Self Help', 600, 10),
    ('The Monk Who Sold His Ferrari', @RobinAuthorId, 'Self Help', 450, 8);

INSERT INTO Members (MemberName, Email, City)
VALUES
    ('Zaid', 'zaid@example.com', 'Hyderabad'),
    ('Kavya', 'kavya@example.com', 'Bangalore');

INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate, ReturnDate)
VALUES (
    (SELECT TOP 1 MemberId FROM Members WHERE MemberName = 'Zaid' AND Email = 'zaid@example.com' ORDER BY MemberId DESC),
    (SELECT TOP 1 BookId FROM Books WHERE BookTitle = 'The 5 AM Club' ORDER BY BookId DESC),
    '2026-12-20',
    '2027-01-03',
    NULL
);

UPDATE Books
SET Price = 650
WHERE BookTitle = 'Atomic Habits';

UPDATE Books
SET Price = Price * 1.10
WHERE Category = 'Programming';

UPDATE Books
SET Price = Price * 0.95
WHERE Category = 'Fiction';

UPDATE Members
SET City = 'Bangalore'
WHERE MemberName = 'Rahul';

UPDATE Members
SET IsActive = 0
WHERE MemberName = 'Neha';

UPDATE Books
SET AvailableCopies = AvailableCopies + 5
WHERE BookTitle = 'Clean Code';

UPDATE Books
SET AvailableCopies = 10
WHERE BookTitle = 'Two States';

UPDATE Books
SET AvailableCopies = AvailableCopies - 1
WHERE BookTitle = 'The 5 AM Club';

UPDATE Borrowings
SET ReturnDate = '2026-01-25'
WHERE BorrowId = 3;

UPDATE Borrowings
SET FineAmount = CASE
    WHEN ReturnDate > DueDate THEN DATEDIFF(DAY, DueDate, ReturnDate) * 10
    ELSE 0
END
WHERE BorrowId = 3;

DELETE FROM Members
WHERE MemberName = 'Kavya';

DELETE FROM Members
WHERE IsActive = 0
  AND NOT EXISTS (
      SELECT 1
      FROM Borrowings br
      WHERE br.MemberId = Members.MemberId
  );

DELETE FROM Books
WHERE BookTitle = 'The Pilgrimage';

DELETE FROM Authors
WHERE NOT EXISTS (
    SELECT 1
    FROM Books b
    WHERE b.AuthorId = Authors.AuthorId
);

DELETE FROM Borrowings
WHERE ReturnDate IS NOT NULL
  AND ReturnDate < '2026-02-01';

DELETE FROM Authors
WHERE AuthorId = (SELECT TOP 1 AuthorId FROM Books WHERE AuthorId IS NOT NULL);
