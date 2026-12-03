USE master;
GO

IF DB_ID('Nova_store') IS NOT NULL
BEGIN
    ALTER DATABASE Nova_store SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Nova_store;
END
GO

CREATE DATABASE Nova_store;
GO

USE Nova_store;
GO

CREATE TABLE CUSTOMERS (
    CustomerId INT PRIMARY KEY IDENTITY(1,1),
    CustomerName VARCHAR(255) NOT NULL,
    CustomerEmail VARCHAR(255) UNIQUE NOT NULL,
    CustomerPhone VARCHAR(50) NULL,
    CustomerPassword VARCHAR(255) NOT NULL,
    Is_active BIT NOT NULL DEFAULT 1,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Admins (
    AdminId INT PRIMARY KEY IDENTITY(1,1),
    AdminName VARCHAR(255) NOT NULL,
    AdminEmail VARCHAR(255) UNIQUE NOT NULL,
    AdminPassword VARCHAR(255) NOT NULL,
    Is_active BIT NOT NULL DEFAULT 1,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Categories (
    CategoryId INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(255) NOT NULL,
    Image_Url VARCHAR(255) NULL,
    created_by INT NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Products (
    ProductId INT PRIMARY KEY IDENTITY(1,1),
    CategoryId INT NOT NULL,
    ProdutName VARCHAR(255) NOT NULL,
    Descraption VARCHAR(MAX) NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    OldPrice DECIMAL(10,2) NULL CHECK (OldPrice >= 0),
    Image_Url VARCHAR(255) NULL,
    badge VARCHAR(20) NULL CHECK (badge IN ('Best seller', 'Sale', 'New')),
    Stuck INT NOT NULL DEFAULT 0 CHECK (Stuck >= 0),
    Is_active BIT NOT NULL DEFAULT 1,
    created_by INT NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Carts (
    CartId INT PRIMARY KEY IDENTITY(1,1),
    CustomerId INT NOT NULL UNIQUE,
    Updated_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Cart_Items (
    CartId INT NOT NULL,
    ProductId INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity >= 1),
    CONSTRAINT PK_Cart_Items PRIMARY KEY (CartId, ProductId)
);
GO

CREATE TABLE WishList (
    CustomerId INT NOT NULL,
    ProductId INT NOT NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_WishList PRIMARY KEY (CustomerId, ProductId)
);
GO

CREATE TABLE ProductReviews (
    ReviewId INT PRIMARY KEY IDENTITY(1,1),
    ProductId INT NOT NULL,
    CustomerId INT NOT NULL,
    Rating TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment VARCHAR(1000) NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE ContactMessages (
    MessageId INT PRIMARY KEY IDENTITY(1,1),
    CustomerId INT NULL,
    MessageName VARCHAR(255) NOT NULL,
    MessageStatus VARCHAR(20) NULL DEFAULT 'New' CHECK (MessageStatus IN ('New', 'Read', 'Replied')),
    Handeld_by INT NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE ADDRESSES (
    AddressId INT PRIMARY KEY IDENTITY(1,1),
    CustomerId INT NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    Line1 VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    PostalCode VARCHAR(20) NULL,
    Country VARCHAR(60) NOT NULL,
    Phone VARCHAR(30) NOT NULL,
    Is_default BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Orders (
    OrderId INT PRIMARY KEY IDENTITY(1,1),
    OrderReferance VARCHAR(20) UNIQUE,
    CustomerId INT NOT NULL,
    AddressId INT NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    ShippingFee AS (
        CAST(CASE WHEN Subtotal >= 75 THEN 0 ELSE 5 END AS DECIMAL(10,2))
    ),
    Total DECIMAL(10,2) NOT NULL DEFAULT 0,
    OrderStatus VARCHAR(20) NULL DEFAULT 'pending' CHECK (OrderStatus IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
    Updated_by INT NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE OrderItems (
    Order_Item_Id INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    ProductName VARCHAR(255) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity >= 1)
);
GO

CREATE TABLE Payments (
    PaymentId INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    Methods VARCHAR(20) NULL CHECK (Methods IN ('card', 'cash_on_delivery', 'wallet')),
    PaymentStatus VARCHAR(20) NULL DEFAULT 'pending' CHECK (PaymentStatus IN ('pending', 'paid', 'failed', 'refunded')),
    Getway_rof VARCHAR(100) NULL,
    Created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO


ALTER TABLE OrderItems
ADD CONSTRAINT Fk_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE OrderItems
ADD CONSTRAINT Fk_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Payments
ADD CONSTRAINT Fk_Payments_Orders FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Orders
ADD CONSTRAINT Fk_Orders_Customer FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Orders
ADD CONSTRAINT Fk_Orders_address FOREIGN KEY (AddressId) REFERENCES ADDRESSES(AddressId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Orders
ADD CONSTRAINT Fk_Orders_Admins FOREIGN KEY (Updated_by) REFERENCES Admins(AdminId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE ADDRESSES
ADD CONSTRAINT Fk_ADDRESSES_Customer FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE ContactMessages
ADD CONSTRAINT Fk_ContactMessages_Customer FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE ContactMessages
ADD CONSTRAINT Fk_ContactMessages_Admins FOREIGN KEY (Handeld_by) REFERENCES Admins(AdminId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Categories
ADD CONSTRAINT Fk_Categories_Admins FOREIGN KEY (created_by) REFERENCES Admins(AdminId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Products
ADD CONSTRAINT Fk_Products_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE Products
ADD CONSTRAINT Fk_Products_Admins FOREIGN KEY (created_by) REFERENCES Admins(AdminId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE ProductReviews
ADD CONSTRAINT Fk_ProductReviews_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE ProductReviews
ADD CONSTRAINT Fk_ProductReviews_CUSTOMERS FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE Carts
ADD CONSTRAINT Fk_Carts_Customers FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE Cart_Items
ADD CONSTRAINT Fk_CartItems_Carts FOREIGN KEY (CartId) REFERENCES Carts(CartId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE Cart_Items
ADD CONSTRAINT Fk_CartItems_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
ON DELETE NO ACTION ON UPDATE NO ACTION;

ALTER TABLE WishList
ADD CONSTRAINT Fk_WishList_Customers FOREIGN KEY (CustomerId) REFERENCES CUSTOMERS(CustomerId)
ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE WishList
ADD CONSTRAINT Fk_WishList_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
ON DELETE NO ACTION ON UPDATE NO ACTION;
GO