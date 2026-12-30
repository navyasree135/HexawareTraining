IF DB_ID(N'StudentMarksLab') IS NULL
    EXEC(N'CREATE DATABASE StudentMarksLab');
GO
USE StudentMarksLab;
GO
IF DB_NAME() <> N'StudentMarksLab'
    THROW 50000, 'Select StudentMarksLab before continuing.', 1;

IF OBJECT_ID(N'dbo.Students') IS NOT NULL OR OBJECT_ID(N'dbo.Courses') IS NOT NULL
    THROW 50001, 'Tables already exist. No data was changed.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE dbo.Courses (
    CourseId INT PRIMARY KEY,
    CourseName VARCHAR(30) NOT NULL
);

CREATE TABLE dbo.Students (
    StudentId INT NOT NULL,
    StudentName VARCHAR(30) NOT NULL,
    CourseId INT NOT NULL REFERENCES dbo.Courses(CourseId),
    Marks INT NOT NULL CHECK (Marks BETWEEN 0 AND 100)
);

INSERT INTO dbo.Courses (CourseId, CourseName)
VALUES (1, 'SQL'), (2, 'Python'), (3, 'Java'), (4, 'Angular');

INSERT INTO dbo.Students (StudentId, StudentName, CourseId, Marks)
VALUES
(1, 'Asha',  1, 95),
(2, 'Bilal', 1, 90),
(3, 'Diya',  1, 90),
(4, 'Kabir', 1, 80),
(5, 'Meera', 1, 80),
(6, 'Ravi',  1, 75),
(7, 'Sara',  2, 95),
(8, 'Arun',  2, 85),
(9, 'Zoya',  2, 85),
(10,'John',  2, 65),
(11,'Isha',  3, 88),
(12,'Omar',  3, 68);

COMMIT TRANSACTION;

SELECT * FROM dbo.Courses ORDER BY CourseId;
SELECT * FROM dbo.Students ORDER BY StudentId;

Select * from Students
Order by Marks DESC;

Select * from Students
Where Marks >=85;

SELECT S.StudentName, C.CourseName
FROM dbo.Students AS S
INNER JOIN dbo.Courses AS C ON S.CourseId = C.CourseId;

Select s.StudentName, c.CourseName from Students s
Inner Join Courses c on c.CourseId=s.CourseId 
where c.CourseName='Python';

Select s.StudentName , s.Marks, c.CourseName 
from Students s
Inner join Courses c on s.CourseId = c.CourseId
Where s.Marks>=90;

Select * from Courses c
Left join Students s on c.CourseId=s.CourseId;

Select * from Courses c
Left join Students s on c.CourseId=s.CourseId
where s.StudentId is null;

SELECT
    COUNT(CASE WHEN c.CourseName = 'SQL' THEN s.StudentId END) AS [SQL],
    COUNT(CASE WHEN c.CourseName = 'Python' THEN s.StudentId END) AS [Python],
    COUNT(CASE WHEN c.CourseName = 'Java' THEN s.StudentId END) AS [Java],
    COUNT(CASE WHEN c.CourseName = 'Angular' THEN s.StudentId END) AS [Angular]
FROM Courses c
LEFT JOIN Students s ON c.CourseId = s.CourseId;

SELECT StudentName, Marks
FROM dbo.Students
WHERE Marks = (SELECT MAX(Marks) FROM dbo.Students);

Select s.studentName, s.Marks
from Students s
where Marks=(SELECT MIN(Marks) from Students);

Select s.studentName , s.Marks
from Students s
where Marks >=(Select Avg(Marks) from students);

Select s.StudentName ,s.CourseId, c.CourseName
From Students s
Inner join Courses c on s.CourseId= c.CourseId
where c.CourseName = 'Java';

Select Max(Marks) as SecondHigh from Students 
where Marks< (Select Max(Marks) from Students);

SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum
FROM dbo.Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;


Select StudentName,Marks,RANK() OVER (Order by Marks DESC) AS RankNum
From Students;

Select StudentName , Marks, DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
From Students;

Select StudentName , Marks, DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum,
RANK() OVER (Order by Marks DESC) AS RankNum
From Students;

Select StudentId,StudentName , Marks, DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum,
RANK() OVER (Order by Marks DESC) AS RankNum
From Students;

SELECT
    StudentName,
    Marks,
    ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
    RANK() OVER (ORDER BY Marks DESC) AS RankNum,
    DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM dbo.Students
WHERE CourseId = 2
ORDER BY Marks DESC, StudentId;

CREATE UNIQUE CLUSTERED INDEX IX_StudentId
ON dbo.Students(StudentId);

SELECT * FROM dbo.Students WITH (FORCESCAN)
WHERE StudentId = 4;

SELECT * FROM dbo.Students WITH (FORCESEEK)
WHERE StudentId = 4;

SELECT
    StudentName,
    Marks,
    ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
    RANK() OVER (ORDER BY Marks DESC) AS RankNum,
    DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM dbo.Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;

SELECT
    StudentName,
    Marks,
    ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
    RANK() OVER (ORDER BY Marks DESC) AS RankNum,
    DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM dbo.Students
WHERE CourseId = 2
ORDER BY Marks DESC, StudentId;

