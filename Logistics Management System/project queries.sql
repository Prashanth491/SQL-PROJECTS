select * from customer;
select * from employee_details;
select * from employee_manages_shipment;
select * from membership;
select * from payment_details;
select * from shipment_details;
select * from status;

-- Count the customer base based on customer type to identify current customer preferences and sort them in descending order.

select Customer_type,count(*) as Total_Customer
from customer
group by customer_type
order by Total_Customer desc; 

-- Count the customer base based on their status of payment in descending order.

select payment_status,count(*) as Total_Customer
from payment_details
group by Payment_Status
order by Total_Customer desc; 

-- Count the customer base based on their payment mode in descending order of count.

select  Payment_mode,count(*) as Total_Customer
from payment_details
group by Payment_Mode
order by Total_Customer desc;

-- Count the customers as per shipment domain in descending order.

select shipment_Domain,count(*) as Total_Customer
from shipment_details
group by shipment_Domain
order by Total_Customer desc;

-- Count the customer according to shipment type in descending order of count.

select shipment_Type,count(*) as Total_Customer
from shipment_details
group by shipment_Type
order by Total_Customer desc;

-- Explore employee count based on the designation-wise count of employees' IDs in descending order

select emp_Designation,count(*) as Total_Employees
from employee_details
group by Emp_Designation
order by Total_employees desc; 

-- Branch-wise count of employees for efficiency of deliveries in descending order.

select emp_Branch,count(*) as Total_Employees 
from employee_details
group by Emp_Branch
order by Total_employees desc; 

-- Finding CustomerID, MemebershipID, Customer Name and tenure for those customers whose membership is 365 days

select C.Customer_id,c.Customer_name,M.Membership_id,timestampdiff(day,m.Start_Date,m.End_Date) as Tenure
from Customer c
join membership m on m.Membership_id=c.membership_id
where timestampdiff(day,m.Start_Date,m.End_Date) = 365;

-- Find the membership start and end dates for customers whose 'Current Status' is 'Not Delivered'.

select c.customer_id,c.customer_name,m.start_date,m.end_date
from membership m
join customer c on m.Membership_id=c.Membership_id
where c.Customer_id in (select s.customer_id
						from shipment_details s
                        join employee_manages_shipment ems on ems.Shipment_id=s.Shipment_id
                        join status st on st.Status_Shipment_id= ems.Status_Shipment_id
                        where st.Current_status="Delivered");
                        
-- Considering average payment amount based on customer type having payment mode as COD in descending order

select Customer_type,round(avg(amount),0) as Average_Amount,payment_mode
from (
select c.customer_type,p.payment_mode,p.amount
from customer c
join payment_details p on c.customer_id=p.customer_id
where p.payment_mode="CASH ON DELIVERY"
) as cod
group by customer_type
order by Average_Amount desc;

-- Calculate the average payment amount based on payment mode where the payment date is not null.

 select payment_mode,round(avg(amount),0) as Averag_Amount
 from
 (
 	select amount,Payment_Mode
    from payment_details
    where payment_date >="2025-06-03"
 ) as date
 group by Payment_Mode;
 
 -- Calculate the average shipment weight based on payment_status where shipment content does not start with "H."
 
 select payment_status,concat(round(avg(shipment_weight),0)," Kg") as Average_Weigth
 from
 (
	select s.shipment_weight,s.Shipment_Content,p.Payment_Status
    from shipment_details s
    join payment_details p on p.Shipment_id=s.Shipment_id
	where Shipment_Content not like "H%"
 ) as total
 group by payment_status;
 
 -- Retrieve the names and designations of all employees in the 'HYD' E_Branch.
 
 select Emp_name,Emp_designation
 from employee_details
 where Emp_Branch like "HYD%";
 
 
 -- Find the membership start and end dates for customers with 'Paid' payment status.
 
 select c.customer_id,m.start_date,m.end_date
 from customer c
 join payment_details p on c.customer_id=p.customer_id
 join membership m on m.Membership_id=c.Membership_id
 where payment_status="Paid";
 
 -- List the clients who have made 'Card Payment' and have a 'Regular' service type.
 
select customer_id,customer_name,payment_mode,Shipment_type
from
(select s.shipment_type,p.payment_mode,p.customer_id,c.customer_name
 from shipment_details s
 join payment_details p on p.shipment_id=s.Shipment_id
 join customer c on c.customer_id=p.customer_id
 where Shipment_Type="Regular" and Payment_Mode="Card Payment")as total;
 
 -- Calculate the average shipment weight for each shipment domain (International and Domestic).
 select shipment_domain,round(avg(shipment_weight),2) as Averge_Weight
 from shipment_details
 group by Shipment_Domain;
 
 -- Identify the shipment with the highest charges and the corresponding client's name.
 
 select customer_id,customer_name,Shipment_Charges
 from(select c.customer_name,c.customer_id,shipment_charges,
	  rank() over(order by shipment_charges desc)as rnk
      from shipment_details s
      join customer c on c.customer_id=s.customer_id) as ranked
where rnk=1;

select c.customer_id,c.customer_name,s.Shipment_Charges
from shipment_details s
join customer c on c.customer_id=s.customer_id
order by s.Shipment_Charges desc
limit 1;

-- Count the number of shipments with the 'Express' service type that are yet to be delivered 

select s.Shipment_Type,count(*)as Total_shipment
from shipment_details s
join status u on s.Shipment_id=u.Status_Shipment_id
where Shipment_Type="Express" and current_status="pending";

-- List the clients who have 'Not Paid' payment status and are based in 'CA'.

select s.customer_id,p.payment_status,e.emp_branch
from shipment_details s
join employee_manages_shipment ems on s.Shipment_id=ems.Shipment_id
join payment_details p on s.Customer_id=p.Customer_id
join employee_details e on e.emp_id=ems.emp_id
where payment_status="Not Paid" and emp_branch like "%BLR%";

-- Retrieve the current status and delivery date of shipments managed by employees with the designation 'Delivery Boy'. 

select st.current_status,st.delivery_date
from employee_details e
join employee_manages_shipment s on e.emp_id=s.emp_id
join status st on st.Status_Shipment_id=s.Status_Shipment_id
where emp_designation="Delivery Boy";

-- Write a query to identify the top 3 customers who paid the highest total shipment charges, but only for shipments that have been delivered.

with Top3customers as (
    select sum(Shipment_Charges)as total_charges,customer_id,
    rank() over(order by sum(Shipment_Charges) desc) as rnk
    from shipment_details
    group by Customer_id
)
select c.customer_name,c.customer_id,t.total_charges,t.rnk
from top3customers t
join customer c on t.customer_id = c.customer_id
where t.rnk<=3;

select c.customer_id,c.customer_name,sum(s.shipment_charges) as Total_charges
from customer c
join shipment_details s on s.Customer_id=c.Customer_id
group by Customer_id,Customer_Name
order by total_charges desc
limit 3;