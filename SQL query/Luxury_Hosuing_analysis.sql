# First we need to create the new database for this project.

CREATE DATABASE luxury_housing_bangalore;

USE luxury_housing_bangalore;


# So, we need to create the table structure for the cleaned csv file.
# Because before importing it, we need to give the structure of the tables and columns. So, that sql understands this column possess this kind of value.


CREATE TABLE luxury_housing_sales(
	Property_ID varchar(25) PRIMARY KEY,
    Micro_Market varchar(100),
    Project_Name varchar(150),
    Developer_Name varchar(150),
    Unit_Size_Sqft float,
    Configuration varchar(25),
    Ticket_Price_Cr float,
    Transaction_Type varchar(30),
    Buyer_Type varchar(50),
    Purchase_Quarter date,
    Connectivity_Score float,
    Amenity_Score float,
    Possession_Status varchar(50),
    Sales_Channel varchar(50),
    NRI_Buyer varchar(15),
    Locality_Infra_Score float,
    Avg_Traffic_Time_Min float,
    Buyer_Comments text,
    Booking_Flag int,
    Booking_Status varchar(35),
    Quarter int,
    Year int,
    Price_Per_Sqft float,
    Price_Band varchar(50),
    Size_Category varchar(50),
    Total_Score_Index float
);

# The table has been created with the proper column structure.
# Now we have to make the python-sql connection and then import the cleaned csv file to the created table.
# After importing the table we need to perform the 10 Business queries and find the insights from the queries.

USE luxury_housing_bangalore;

# Now we need to check whether the total cleaned data has been successfully imported into the sql.

# Sanity-check part:

select count(*) as total_records
from luxury_housing_sales;

# from the above the result, it clearly shows that the data has been imported successfully.

# Now check the booking_status distribution:

select Booking_Status, count(*) as count
from luxury_housing_sales
group by Booking_Status;

# Based on the above sanity check the booking status column also has proper data.

# Basic price validation:

select min(Ticket_Price_Cr) as minimum, max(Ticket_Price_Cr) as maximum, avg(Ticket_Price_Cr) as average
from luxury_housing_sales;

# The above price validation sanity check also done.

# Finally check whether there's any null values which is vulnerable for calculation in business questions.

select sum(Ticket_Price_Cr is null) as price_nulls, sum(Amenity_Score is null) as score_nulls
from luxury_housing_sales;

# From the above sanity check we have 0 nulls in both the sample columns. Now, we're good to go for 10 business queries:


# Question 1: 
# Market_Trends:
# How have luxury housing bookings changed quarter by quarter across micro-markets?

select
    Year,
    Quarter,
    Micro_Market,
    count(*) as Booking_Count
from luxury_housing_sales
where Booking_Flag = 1
group by Year, Quarter, Micro_Market
order by year, Quarter;



# Question 2:
# Builder Performance:
# Which builders have the highest total ticket sales and how do they rank in terms of average ticket size?

select 
    Developer_Name,
    Units_Sold,
    Total_Ticket_Sales,
    Avg_Ticket_Sizes,
    rank() over(order by Avg_Ticket_Sizes desc) as Avg_Ticket_Rank
from (
	select
        Developer_Name,
        count(*) as Units_Sold,
        sum(Ticket_Price_Cr) as Total_Ticket_Sales,
        avg(Ticket_Price_Cr) as Avg_Ticket_Sizes
	from luxury_housing_sales
    where Booking_Flag = 1
    group by Developer_Name
) t
order by Total_Ticket_Sales desc;


# Question 3:

# Amenity Impact

# Is there a correlation between amenity score and booking success rate?

select
     Amenity_Band,
     count(*) as Total_Projects,
     sum(Booking_Flag) as Booked_Projects,
     round(sum(Booking_Flag) / count(*) *100, 2) as Booking_Conversion_Rate
from( 
    select
          Amenity_Score,
		  Booking_Flag,
          case
              when Amenity_Score < 4 then 'Low'
			  when Amenity_Score between 4 and 7 then 'Medium'
              else 'High'
	      end as Amenity_Band
	from luxury_housing_sales
) t
group by Amenity_Band
order by Booking_Conversion_Rate;



# Question 4

# Booking Conversion

# Which micro-markets have the highest and lowest booking conversion rates?

select
     Micro_Market,
     count(*) as Total_Projects,
     sum(Booking_Flag) as Booked_Projects,
     round(sum(Booking_Flag) / Count(*) * 100, 2) as Booking_Conversion_Rate
from luxury_housing_sales
group by Micro_Market
order by Booking_Conversion_Rate desc;


# Question 5:

# Configuration Demand

# What are the most in-demand housing configurations (e.g., 3BHK, 4BHK)?

select
    Configuration,
    count(*) as Booked_Units
from luxury_housing_sales
where Booking_Flag = 1
group by configuration
order by Booked_Units desc;


# Question 6:

# Sales Channel Efficiency

# Which sales channels contribute most to successful bookings?

SELECT
    Sales_Channel,
    COUNT(*) AS Total_Leads,
    SUM(Booking_Flag) AS Successful_Bookings,
    ROUND(SUM(Booking_Flag) / COUNT(*) * 100, 2) AS Booking_Conversion_Rate
FROM luxury_housing_sales
GROUP BY Sales_Channel
ORDER BY Booking_Conversion_Rate DESC;





# Question 7:

# Quarterly Builder Contribution


# Which builders dominate the market each quarter?

select
     Year,
     Quarter,
     Developer_Name,
     sum(Ticket_Price_Cr) as Total_Ticket_Sales
from luxury_housing_sales
where Booking_Flag = 1
group by Year, Quarter, Developer_Name
order by Year, Quarter, Total_Ticket_Sales desc;


# Question 8:


# How does possession status affect buyer type and booking decisions?


SELECT
    Possession_Status,
    Buyer_Type,
    count(*) as Units,
    sum(Booking_Flag) as Booked_Units,
    ROUND(SUM(Booking_Flag) / COUNT(*) * 100, 2) AS Booking_Conversion_Rate
FROM luxury_housing_sales
GROUP BY
    Possession_Status,
    Buyer_Type
ORDER BY
    Possession_Status;
    
    
    
    
    
# Question 9:

# Geographical Insights


# Where are most luxury housing projects concentrated within Bangalore?


select
     Micro_Market,
     Count(*) as Total_Projects
from luxury_housing_sales
group by Micro_Market
order by Total_Projects desc;




# Question 10:

# Top Performers


# Who are the top 5 builders in terms of revenue and booking success?


SELECT
    Developer_Name,
    COUNT(*) AS Total_Units,
    SUM(Booking_Flag) AS Booked_Units,
    ROUND(SUM(Ticket_Price_Cr), 2) AS Total_Revenue_Cr,
    ROUND(SUM(Booking_Flag) / COUNT(*) * 100, 2) AS Booking_Conversion_Rate
FROM luxury_housing_sales
GROUP BY Developer_Name
ORDER BY Total_Revenue_Cr DESC, Booking_Conversion_Rate DESC
LIMIT 5;


    
    




     






















