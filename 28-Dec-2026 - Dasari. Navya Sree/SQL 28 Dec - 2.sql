CREATE TABLE DimCategory
(
    CategoryKey INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50) UNIQUE NOT NULL
);
INSERT INTO DimCategory (CategoryName)
SELECT DISTINCT Category
FROM DimProduct;
ALTER TABLE DimProduct
ADD CategoryKey INT;
GO
ALTER TABLE DimProduct
ADD CONSTRAINT FK_Product_Category
FOREIGN KEY (CategoryKey)
REFERENCES DimCategory(CategoryKey);
UPDATE P
SET P.CategoryKey = C.CategoryKey
FROM DimProduct P
JOIN DimCategory C
    ON P.Category = C.CategoryName;