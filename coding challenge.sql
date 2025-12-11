-- --------------------------------------DAY 1 CODING CHALLENGE------------------------------------------------------
create database if not exists socialmediaDB;
use socialmediaDB;
create table users(
user_id int ,
username varchar(50),
full_name varchar(100),
email varchar(100),
created_at datetime
);
alter table users add column bio varchar(255);
alter table users add constraint pk_user primary key(user_id);
rename table users to app_users;
rename table app_users to users;
drop table if exists temp_table;
show tables;

-- ----------------------------------------DAY 2 CODING CHALLENGE------------------------------------------------------

create table posts(
post_id int auto_increment primary key,
user_id int,
caption text,
posted_at datetime default current_timestamp,
foreign key(user_id)references users(user_id)
);


create table followers(
follower_id int,
following_id int,
follow_date datetime default current_timestamp,
foreign key(follower_id)references users(user_id),
foreign key(following_id)references users(user_id)
);


insert into users(user_id,username,full_name,email,created_at,bio)
values
(1,"hari_01","hari","hari@gmail.com",now(),"tech lover"),
(2,"ram_02","ram","ram@gmail.com",now(),"food blogger"),
(3,"sita_03","sita","sita@gmail.com",now(),"traveller"),
(4,"john_04","john","john@gmail.com",now(),"photographer"),
(5,"mani_05","mani","mani@gmail.com",now(),"fitness coach");



insert into posts(user_id,caption)
values
(1,"good morning everyone!"),
(2,"trying new foods today!"),
(3,"my travel diaries begin."),
(4,"captured a beautiful sunset."),
(5,"workout completed!");

update users
set bio="aspiring data analyst & tech enthusiast"
where user_id=1;

delete from posts
where post_id=3;
-- ---------------------------------------------DAY 3 CODING CHALLENGE----------------------------------------------------
select * from users
where username like 'a%';

select * from posts
where posted_at between '2024-01-01' and '2024-12-31';

select * from posts
where caption is null;

select * from users
where email like"%@gmail.com"
or email like "%@hotmail.com"
or email like "%@yahoo.com";

-- ---------------------------------------- DAY 4 CODING CHALLENGE-----------------------------------------------------------
use socialmediaDB;
select u.user_id,
u.username,
count(p.post_id)as total_posts
 from users u
left join posts p	
on u.user_id=p.user_id
group by u.user_id,u.username
order by total_posts desc
limit 5;

select date(posted_at) as post_date,
count(*) as total_post from posts
group by date(posted_at)
having count(*)>10
order by post_date;

create table department(
department_id int primary key,
department_name varchar(100) not null);

insert into department(department_id,department_name)
values
(1,"HR"),
(2,"Finance"),
(3,"Engineering"),
(4,"sales"),
(5,"marketing");

create table employees(
employee_id int primary key,
first_name varchar(50),
last_name varchar(50),
department_id int,
manager_id int,
salary decimal(10,2),
join_date date,
foreign key(department_id)references department(department_id),
foreign key(manager_id)references employees(employee_id));

insert into employees(employee_id,first_name,last_name,department_id,manager_id,salary,join_date)
values
(1,"john",'smith',3,NULL,120000,"2018-03-10"),
(2,"Sarah", "Johnson", 3, 1, 95000, "2019-07-15"),  -- Manager (Engineering)
(3,"Michael", "Brown", 3, 1, 88000, "2021-01-05"),
(4,"Emily", "Davis", 2, NULL, 110000,"2017-11-01"),  -- Manager (Finance)
(5,"David", "Wilson", 2, 4, 67000, "2020-04-20"),
(6,"Sophia", "Miller", 1, NULL, 75000,"2022-08-11"), -- Manager (HR)
(7,"Daniel", "Taylor", 1, 6, 52000, "2023-01-12"),
(8,"Olivia", "Anderson", 4, NULL, 90000,"2019-09-30"), -- Manager (Sales)
(9,"James", "Thomas", 4, 8, 58000, "2020-06-25"),
(10,"Ava", "Jackson", 5, NULL, 65000,"2023-05-18"),    -- Marketing
(11,"Liam", "White", 5, 10, 48000,"2023-11-12"),
(12,"Noah", "Harris", NULL, NULL, 40000,"2021-12-01");    -- No department assigned

select * from employees;
select first_name,last_name,salary from employees;

-- -------------------------------------------day 5 coding challenge---------------------------------------------------
use socialmediaDB;
create table comments(
comment_id int primary key auto_increment,
post_id int,
user_id int,
comment_text varchar(500),
commented_at datetime default current_timestamp,
foreign key (post_id) references posts(post_id),
foreign key(user_id) references users(user_id));

create table likes (
like_id int primary key,
post_id int,
user_id int,
liked_at datetime default current_timestamp,
foreign key (post_id) references posts(post_id),
foreign key(user_id) references users(user_id));

select p.post_id,
u.username,
p.caption,
count(distinct l.like_id)as total_likes,
count(distinct c.comment_id)as total_comments
 from posts p
 join users u
on p.user_id=u.user_id
left join likes l
on p.post_id=l.post_id
left join comments c
on p.post_id=c.post_id
group by p.post_id,u.username,p.caption
order by p.post_id;

select username,upper(username) as username_upper from users;
select post_id,posted_at,monthname(posted_at) as month_name from posts;
select post_id,caption,length(caption)as caption_length from posts;
select user_id from likes
union
select user_id from comments;

CREATE FUNCTION GetUserEngagement(u_id INT)
RETURNS INT
DETERMINISTIC
reads sql data
return(
    (SELECT ifnull(COUNT(*),0) from likes where user_id=u_id)+
    (SELECT ifnull(COUNT(*),0) from comments where user_id=u_id)
    );
    
    select user_id,username,followers from users
    where followers > (
    select avg(followers) from users);

    SELECT u.user_id, u.username, COUNT(f.follower_id) AS followers
FROM users u
JOIN followers f ON u.user_id = f.following_id
GROUP BY u.user_id, u.username
HAVING followers > (
    SELECT AVG(cnt) 
    FROM (
	SELECT COUNT(*) AS cnt
	FROM followers
	GROUP BY following_id
    ) AS x
);

DELIMITER $$

CREATE PROCEDURE GetPostsByUsername(IN p_username VARCHAR(100))
BEGIN
    SELECT p.post_id, u.username, p.caption, p.posted_at
    FROM posts p
    INNER JOIN users u ON p.user_id = u.user_id
    WHERE u.username = p_username;
END $$

DELIMITER ;

CREATE OR REPLACE VIEW post_summary AS
SELECT 
    p.post_id,
    u.username,
    p.caption,
    (SELECT COUNT(*) FROM likes l WHERE l.post_id = p.post_id) AS total_likes,
    (SELECT COUNT(*) FROM comments c WHERE c.post_id = p.post_id) AS total_comments
FROM posts p
JOIN users u ON p.user_id = u.user_id;

 CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
 DELIMITER $$

CREATE TRIGGER after_like_insert
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    INSERT INTO notifications(user_id, message)
    VALUES (
        NEW.user_id,
        CONCAT('You liked post ID ', NEW.post_id)
    );
END $$

DELIMITER ;

