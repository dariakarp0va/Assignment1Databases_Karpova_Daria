CREATE TABLE Clients (
    ClientID SERIAL PRIMARY KEY,
    ClientName VARCHAR(100),
    ClientSurname VARCHAR(100),
    Phone VARCHAR(20)
);

CREATE TABLE Pharmacies (
    PharmacyID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Address VARCHAR(200)
);

CREATE TABLE Medicines(
    Medicineid SERIAL PRIMARY KEY,
    MedicineName VARCHAR (100),
    Price DECIMAL (10, 2),
    requires_prescription BOOLEAN
);

CREATE TABLE Orders (
    OrderID SERIAL PRIMARY KEY,
    ClientID INT,
    PharmacyID INT,
    OrderDate DATE,
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (PharmacyID) REFERENCES Pharmacies(PharmacyID)
);

CREATE TABLE Order_Items (
    ItemID SERIAL PRIMARY KEY,
    OrderID int,
    MedicineID INT,
    Quantity int,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (MedicineID) REFERENCES Medicines(MedicineID)
);

INSERT INTO Clients (ClientName, ClientSurname, Phone) VALUES
('John', 'Smith', '+380501234567'),
('Jane', 'Doe', '+380671234567'),
('Michael', 'Johnson', '+380631234567'),
('Emily', 'Davis', '+380991234567');

INSERT INTO Pharmacies (Name, Address) VALUES
('HealthPlus Pharmacy', '10 Khreshchatyk St, Kyiv'),
('CityCare Pharmacy', '45 Beresteiskyi Ave, Kyiv'),
('PharmaCenter', '34 Vasylkivska St, Kyiv');

INSERT INTO Medicines (MedicineName, Price, requires_prescription) VALUES
('Ibuprofen 400mg', 85.50, FALSE),
('Amoxicillin', 150.00, TRUE),
('Vitamin C', 45.00, FALSE),
('Nimesil', 250.00, TRUE),
('Paracetamol', 35.20, FALSE);

INSERT INTO Orders (ClientID, PharmacyID, OrderDate) VALUES
(1, 1, '2026-06-15'),
(2, 3, '2026-06-16'),
(3, 2, '2026-06-16'),
(1, 2, '2026-06-17');

INSERT INTO Order_Items (OrderID, MedicineID, Quantity) VALUES
(1, 1, 2),
(1, 3, 1),
(1, 4, 2),
(2, 4, 1),
(3, 2, 1),
(3, 5, 2),
(4, 3, 3),
(4, 4, 2);


with JoinAllTables as (
    select
        p.name,
        m.medicinename,
        p.pharmacyid,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.MedicineID,
        m.Price,
        oi.Quantity,
        m.requires_prescription
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)

select
    clientid,
    pharmacyid,
    name,
    Concat (clientname, ' ', clientsurname) as Client,
    orderid,
    medicineid,
    medicinename,
    Sum(price * quantity) as sumOfMedicine
from JoinAllTables
where requires_prescription = false
group by clientid, pharmacyid, name, clientname, clientsurname, orderid, medicineid, medicinename
order by sumOfMedicine desc;

with JoinAllTables as (
    select
        p.name,
        p.pharmacyid,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.Price,
        oi.Quantity
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)
select
    clientid,
    pharmacyid,
    name,
    Concat (clientname, ' ', clientsurname) as Client,
    orderid,
    Sum(price * quantity) as sumOfOrder
from JoinAllTables
where pharmacyid in (1, 2)
group by clientid, pharmacyid, name, clientname, clientsurname, orderid
Having Sum(price * quantity) > 100
order by sumOfOrder desc;

with JoinAllTables as (
    select
        p.name AS pharmacy_name,
        p.pharmacyid,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.medicinename,
        oi.Quantity,
        m.requires_prescription
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)

select
    clientid,
    pharmacyid,
    pharmacy_name,
    medicinename,
    quantity,
    SUM(quantity) AS total_prescription_packages,
    Concat (clientname, ' ', clientsurname) as Client,
    orderid
from JoinAllTables
where requires_prescription = true
group by clientid, pharmacyid, pharmacy_name, clientname, clientsurname, orderid, medicinename, quantity
order by orderid desc;

with JoinAllTables as (
    select
        p.name AS pharmacy_name,
        p.pharmacyid,
        p.address,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.medicinename,
        oi.Quantity
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)

select
    clientid,
    pharmacyid,
    pharmacy_name,
    address,
    medicinename,
    Concat (clientname, ' ', clientsurname) as Client,
    orderid,
    Sum(quantity) AS total_nimesil_packages
from JoinAllTables
where medicinename = 'Nimesil'
group by clientid, pharmacyid, pharmacy_name, clientname, clientsurname, orderid, medicinename, address
order by orderid asc ;


with JoinAllTables as (
    select
        p.name AS pharmacy_name,
        p.address,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.medicinename,
        m.price,
        oi.Quantity
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)

select
    clientid,
    Concat (clientname, ' ', clientsurname) as Client,
    pharmacy_name,
    address,
    medicinename,
    orderid,
    Sum(price * quantity) over (partition by orderid) AS total_amount
from JoinAllTables
where clientid = 1
group by clientid, pharmacy_name, clientname, clientsurname, orderid, medicinename, address, price, quantity
order by orderid asc ;


with JoinAllTables as (
    select
        p.name AS pharmacy_name,
        p.pharmacyid,
        c.clientname,
        c.clientsurname,
        c.clientid,
        o.OrderID,
        m.medicinename,
        oi.Quantity,
        m.requires_prescription
    FROM Orders o
JOIN clients c ON o.clientid = c.clientid
JOIN Pharmacies p ON o.pharmacyid = p.pharmacyid
JOIN Order_Items oi ON o.orderid = oi.orderid
JOIN Medicines m ON oi.medicineid = m.medicineid
)

select
    clientid,
    Concat (clientname, ' ', clientsurname) as Client,
    pharmacyid,
    pharmacy_name,
    medicinename,
    requires_prescription ,
    quantity,
    SUM(quantity) AS total_prescription_packages,
    orderid
from JoinAllTables
where requires_prescription = true
group by clientid, pharmacyid, pharmacy_name, clientname, clientsurname, orderid, medicinename, quantity,requires_prescription

UNION ALL

select
    clientid,
    Concat (clientname, ' ', clientsurname) as Client,
    pharmacyid,
    pharmacy_name,
    medicinename,
    requires_prescription ,
    quantity,
    SUM(quantity) AS total_prescription_packages,
    orderid
from JoinAllTables
where requires_prescription = false
group by clientid, pharmacyid, pharmacy_name, clientname, clientsurname, orderid, medicinename, quantity, requires_prescription
order by orderid asc;
