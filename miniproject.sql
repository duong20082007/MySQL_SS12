create database mini_ss12;

use mini_ss12;

create table Users (
	user_id int primary key auto_increment, 
    username varchar(50) unique not null,
    password_user varchar(255) not null,
    email varchar(100) unique not null,
    created_at datetime default current_timestamp
); 

create table Posts (
	post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE
);

create table Comments (
	comment_id int primary key auto_increment,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references Posts(post_id) ON DELETE CASCADE, 
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE
);

create table Friends (
	user_id int,
    friend_id int,
    status varchar(20) check (status in ('pending','accepted')),
    primary key (user_id, friend_id),
    check (user_id != friend_id), 
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE,
    foreign key (friend_id) references Users(user_id) ON DELETE CASCADE
);

create table Likes (
	user_id int,
    post_id int,
    primary key (user_id, post_id),
    foreign key (user_id) references Users(user_id) ON DELETE CASCADE,
    foreign key (post_id) references Posts(post_id) ON DELETE CASCADE
);

INSERT INTO users(username,password_user, email) VALUES 
('Vu Anh Duc','123','vuanhduc@gmail.com'),
('Nguyen Hai Duong','123','haiduong@gmail.com'),
('Minh Hieu','123','minhhieu@gmail.com');

INSERT INTO posts(user_id, content) VALUES
(1, 'Hello world'),
(2, 'My first post'),
(3, 'Good morning');

INSERT INTO likes(user_id, post_id) VALUES
(2,1),
(3,1),
(1,2);

INSERT INTO comments(user_id, post_id, content) VALUES
(2,1,'Nice'),
(3,1,'Great'),
(1,2,'Cool');

INSERT INTO friends(user_id, friend_id, status) VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');
-- REQ-01
create view vw_UserInfo as
select user_id, username, email, created_at
from users;

-- REQ-02
create view vw_PostStatistics as
select 
	p.post_id, 
    p.content, 
    us.username,
    count(l.user_id) as total_like,
    count(c.comment_id) as total_comment
from posts p 
join users us on us.user_id = p.user_id 
left join likes l on l.post_id = p.post_id 
left join comments c on c.post_id = p.post_id 
group by p.post_id;

-- REQ-03
delimiter //
create procedure sp_AddUser (
	in p_username varchar(20),
    in p_password_user varchar(50),
	in p_email varchar(100),
    out message varchar(100)
)
begin 
	declare v_count int;
    
    select count(*) into v_count
    from Users
    where email = p_email;
    
    if v_count > 0 then 
		set message = 'Email đã được sử dụng'; 
	else 
		insert into Users(username, password_user, email)
        values (p_username, p_password_user, p_email);
		set message = 'Đăng ký thành công';
	end if; 
end //
delimiter ; 

-- REQ-04
delimiter // 
create procedure sp_CreatePost (
	in p_user_id int, 
    in p_content text, 
    out p_post_id int 
)

begin 
	insert into Posts(user_id, content)
    values (p_user_id, p_content);
    
    select max(post_id) into p_post_id
    from Posts
    where user_id = p_user_id ;
end //    
delimiter ;


-- REQ-05
delimiter // 
create procedure sp_GetFriendsPagination (
	in p_user_id int, 
    in p_limit int, 
    in p_offset int
)
begin 
	select 
		u.username, u.email
	from Users u 
    join Friends f on (u.user_id = f.friend_id or u.user_id = f.user_id)
    where (f.user_id = p_user_id or f.friend_id = p_user_id)
	and u.user_id != p_user_id 
	and f.status = 'accepted'
    limit p_limit offset p_offset;
end // 
delimiter ;

create index idx_posts_created_at on Posts(created_at );
