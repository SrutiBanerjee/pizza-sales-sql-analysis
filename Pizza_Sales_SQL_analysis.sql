create database Dominos;
use Dominos;
create table orders(order_id int primary key not null, order_date date not null, order_time time not null);
create table order_details(order_details_id int primary key not null, order_id int not null, pizza_id text not null, quantity int not null);
-- Retrieve the total number of orders placed.
select count(order_id) as total_orders from Orders;
-- Calculate the total revenue generated from pizza sales.
select round(sum(order_details.quantity * pizzas.price),2) as total_revenue_generated from order_details join pizzas on pizzas.pizza_id = order_details.pizza_id;
-- Identify the highest-priced pizza.
 select pizza_id, price from pizzas where price = (select max(price) from pizzas);
 select pizza_types.name, pizzas.price from pizza_types join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id where pizzas.price = (select max(pizzas.price) from pizzas);
  select pizza_types.name, pizzas.price from pizza_types join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id order by pizzas.price desc limit 1;
  -- Identify the most common pizza size ordered.
select pizzas.size, count(order_details.order_details_id) as Order_count from pizzas join order_details on pizzas.pizza_id = order_details.pizza_id group by pizzas.size order by count(order_details.order_details_id) desc;
--  List the top 5 most ordered pizza types along with their quantities.
select pizza_types.name, sum(order_details.quantity) as Total_Quantity from pizza_types join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.name order by Total_Quantity desc limit 5;
-- Join the necessary tables to find the total quantity of each pizza category ordered. 
select pizza_types.category, sum(order_details.quantity) as Total_Quantity from pizza_types join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.category order by Total_Quantity desc;
-- Determine the distribution of orders by hour of the day.
select hour(order_time) as Hour, count(order_id) as Total_Orders from Orders group by hour(order_time);
-- Join relevant tables to find the category-wise distribution of pizzas.
select category, count(name) as no_of_pizzas from pizza_types group by category;
-- Group the orders by date and calculate the average number of pizzas ordered per day.
select round(avg(total_no_of_pizzas_ordered)) as avg_no_of_pizzas_ordered from (select orders.order_date, sum(order_details.quantity) as total_no_of_pizzas_ordered from orders join order_details on orders.order_id = order_details.order_id group by orders.order_date) as order_quantity;
-- Determine the top 3 most ordered pizza types based on revenue. 
select pizza_types.name, sum((order_details.quantity * pizzas.price)) as revenue from pizza_types join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.name order by revenue desc limit 3;
-- Calculate the percentage contribution of each pizza type to total revenue.
select pizza_types.name, sum(pizzas.price * order_details.quantity) as revenue, round(((sum(pizzas.price * order_details.quantity)/(select sum(pizzas.price * order_details.quantity) from pizzas join order_details on pizzas.pizza_id = order_details.pizza_id))*100),2) as Percentage_revenue from pizzas join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.name order by Percentage_revenue desc;
-- Calculate the percentage contribution of each pizza type category to total revenue.
select pizza_types.category, round(sum(pizzas.price * order_details.quantity),2) as revenue, round(((sum(pizzas.price * order_details.quantity)/(select sum(pizzas.price * order_details.quantity) from pizzas join order_details on pizzas.pizza_id = order_details.pizza_id))*100),2) as Percentage_revenue from pizzas join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.category order by Percentage_revenue desc;
-- Analyze the cumulative revenue generated over time.
select order_date, revenue, round(sum(revenue) over(order by order_date),2) from(select orders.order_date, round(sum(pizzas.price * order_details.quantity),2) as revenue from orders join order_details on orders.order_id = order_details.order_id join pizzas on pizzas.pizza_id = order_details.pizza_id group by order_date) as daily_revenue order by order_date;
-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select category, name, revenue, pizza_rank from (select category, name, revenue, (row_number() over(partition by category order by revenue desc )) as pizza_rank from (select pizza_types.category, pizza_types.name, round(sum(pizzas.price * order_details.quantity)) as revenue from pizzas join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id join order_details on pizzas.pizza_id = order_details.pizza_id group by pizza_types.name, pizza_types.category) as revenue_generated) as ranked_pizzas where pizza_rank <=3 order by category, pizza_rank;
