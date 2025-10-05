----- Question 1

-- Q1. List top 5 customers by total order amount.
-- Retrieve the top 5 customers who have spent the most across all sales orders. Show CustomerID, CustomerName, and TotalSpent.


select TOP 5 so.CustomerID,c.Name as CustomerName, SUM(so.TotalAmount)  as TotalSpent
from dbo.Customer c
	inner join dbo.SalesOrder as so
		on c.CustomerID = so.CustomerID
group by so.CustomerID, c.Name
order by TotalSpent desc



-- Q2. Find the number of products supplied by each supplier.
-- Display SupplierID, SupplierName, and ProductCount. Only include suppliers that have more than 10 products.

select s.SupplierID, s.Name as SupplierName, count(p.ProductID) as ProductCount
from dbo.Supplier as s
inner join dbo.PurchaseOrder as po
    on s.SupplierID = po.SupplierID
inner join dbo.PurchaseOrderDetail pod
    on po.OrderID = pod.OrderID
inner join dbo.Product as p
    on pod.ProductID = p.ProductID
group by s.SupplierID, s.Name
having count(p.ProductID) > 10;




-- Q3. Identify products that have been ordered but never returned.
-- Show ProductID, ProductName, and total order quantity.

select p.ProductID, p.Name as ProductName, SUM(sod.Quantity) as TotalOrderQuantity
from dbo.Product as p
inner join dbo.SalesOrderDetail as sod
    on p.ProductID = sod.ProductID
where p.ProductID NOT IN (
    select rd.ProductID 
    from dbo.ReturnDetail rd
)
GROUP BY p.ProductID, p.Name;

---------


-- Q4. For each category, find the most expensive product.
-- Display CategoryID, CategoryName, ProductName, and Price. Use a subquery to get the max price per category.

select c.CategoryID, c.Name as CategoryName, p.Name as ProductName, p.Price
from dbo.Product as p
inner join dbo.Category as c
    on p.CategoryID = c.CategoryID
where p.Price = ( select MAX(p2.Price)
    from  dbo.Product as p2
    where p2.CategoryID = p.CategoryID
);




-- Q5. List all sales orders with customer name, product name, category, and supplier.
-- For each sales order, display:
-- OrderID, CustomerName, ProductName, CategoryName, SupplierName, and Quantity.

select so.OrderID, c.Name as CustomerName, p.Name as ProductName, ct.Name as CategoryName, sp.Name as SupplierName, od.Quantity
from dbo.Customer as c
	inner join dbo.SalesOrder as so
		on c.CustomerID = so.CustomerID
	inner join dbo.SalesOrderDetail as od
		on od.OrderID = so.OrderID
	inner join dbo.Product as p
		on p.ProductID = od.ProductID
	inner join dbo.Category as ct
		on ct.CategoryID = p.CategoryID
	inner join dbo.PurchaseOrderDetail as pod
		on pod.ProductID = p.ProductID
	inner join dbo.PurchaseOrder as po
		on po.OrderID = pod.OrderID
	inner join dbo.Supplier as sp
		on sp.SupplierID = po.SupplierID
order by so.OrderID;






-- Q6. Find all shipments with details of warehouse, manager, and products shipped.
-- Display:
-- ShipmentID, WarehouseName, ManagerName, ProductName, QuantityShipped, and TrackingNumber.

select sp.ShipmentID, lc.Name as WarehouseName, emp.Name as ManagerName , p.Name as ProductName, shd.Quantity , sp.TrackingNumber 
from dbo.Shipment as sp
	inner join dbo.Warehouse as w
		on w.WarehouseID = sp.WarehouseID
	inner join dbo.Employee as emp
		on w.ManagerID = emp.EmployeeID
	inner join dbo.ShipmentDetail as shd
		on shd.ShipmentID = sp.ShipmentID
	inner join dbo.Location as lc
		on lc.LocationID = w.LocationID
	inner join dbo.Product as p
		on p.ProductID = shd.ProductID



-- Q7. Find the top 3 highest-value orders per customer using RANK(). Display CustomerID, CustomerName, OrderID, and TotalAmount.

select Top 3 c.CustomerID, c.Name  as CustomerName , so.OrderID, so.TotalAmount, RANK() over(order by so.TotalAmount) from dbo.Customer as c
	inner join dbo.SalesOrder as so
		on so.CustomerID = c.CustomerID
	

-- Q8. For each product, show its sales history with the previous and next sales quantities 
-- (based on order date). Display ProductID, ProductName, OrderID, OrderDate, Quantity, PrevQuantity, and NextQuantity.

select p.ProductID, p.Name as ProductName, so.OrderID, so.OrderDate, sod.Quantity, LAG(sod.Quantity) OVER (partition by p.ProductID order by so.OrderDate) as PrevQuantity,
    LEAD(sod.Quantity) OVER (partition by p.ProductID order by so.OrderDate) as NextQuantity
from dbo.Product as p
	inner join dbo.SalesOrderDetail as sod
		on sod.ProductID = p.ProductID
	inner join dbo.SalesOrder as so
		on so.OrderID = sod.OrderID
order by p.ProductID, so.OrderDate;


		

-- Q9. Create a view named vw_CustomerOrderSummary that shows for each customer:
-- CustomerID, CustomerName, TotalOrders, TotalAmountSpent, and LastOrderDate.



CREATE VIEW vw_CustomerOrderSummary
as
select 
    c.CustomerID,
    c.Name as CustomerName,
    COUNT(so.OrderID) as TotalOrders,            
    SUM(so.TotalAmount) as TotalAmountSpent,     
    MAX(so.OrderDate) as LastOrderDate           
from dbo.Customer as c
inner join dbo.SalesOrder as so
    on so.CustomerID = c.CustomerID
group by c.CustomerID, c.Name;

SELECT * 
FROM vw_CustomerOrderSummary;

--

-- Q10. Write a stored procedure sp_GetSupplierSales that takes a SupplierID as input and returns the total sales amount 
-- for all products supplied by that supplier.

CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
as
begin
    SET NOCOUNT on;

    select 
        s.SupplierID,
        s.Name as SupplierName,
        SUM(sod.TotalAmount) as TotalSalesAmount
    from dbo.Supplier as s
    inner join dbo.PurchaseOrder as po
        on s.SupplierID = po.SupplierID
    inner join dbo.PurchaseOrderDetail as pod
        on po.OrderID = pod.OrderID
    inner join dbo.Product as p
        on pod.ProductID = p.ProductID
    inner join dbo.SalesOrderDetail as sod
        on p.ProductID = sod.ProductID
    inner join dbo.SalesOrder as so
        on sod.OrderID = so.OrderID
    where s.SupplierID = @SupplierID
    group by s.SupplierID, s.Name;
end;


execute sp_GetSupplierSales 1
