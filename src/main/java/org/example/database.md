create table roles
(
id       serial primary key,
roleName varchar unique not null
);

create table users
(
id       serial primary key,
fullName varchar check (length(fullName) >= 5),
phone    varchar unique check ( length(phone) = 9 ),
role_id  int default null,
foreign key (role_id) references roles (id) on delete
set default
);

create table groups
(
id        serial primary key,
groupName varchar check (length(groupName) >= 3),
mentor_id int           default null,
foreign key (mentor_id) references users (id) on delete
set default,
createdAt date not null default now()
);

create table students
(
id        serial primary key,
user_id   int,
group_id  int,
createdAt date    not null default now(),
active    boolean not null default false,
foreign key (user_id) references users (id) on delete
cascade,
foreign key (group_id) references groups (id) on delete
cascade
);

insert into roles(roleName)
values ('Student'),
('Mentor');

create view students10 as
select s.id        as studnet_id,
u.fullName  as student_fullName,
s.createdAt as studnet_createdAt,
g.groupName as groupName,
u.fullName  as mentor_fullName
from students s
join users u on u.id = s.user_id
join groups g on s.group_id = g.id
join roles r on r.id = u.role_id
where r.roleName = 'Mentor'
order by studnet_id desc
limit 10
;

create materialized view mostStudentsGroups as
select g.id as group_id, groupName, g.createdAt, count(s.id) as studentCount
from groups g
join students s on g.id = s.group_id
group by g.id
order by studentCount
limit 3
;-- both views created like blue directory in database

create function groupOfMentor(u_mentor_id int)
returns table
(
mentor_id       int,
mentor_fullName varchar,
groupName       varchar,
group_createdAt date,
studentCount    int
)
as
$$
begin
return query
select g.mentor_id, u.fullName, g.groupName, g.createdAt, count(s.id)
from groups g
join students s on g.id = s.group_id
join users u on u_mentor_id = u.id
join roles r on u.role_id = r.id
group by g.mentor_id, groupName, u.fullName, g.createdAt;
end;
$$ language plpgsql;

select * from groupOfMentor(1);-- to use function

create procedure studentActivitor(group_id int)
language plpgsql as
$$
begin
if (select s.group_id from students s) = group_id then
update students set active = true where active is false;
end if;
end;
$$;

call studentActivitor(1);-- to use procedure

create function beforeUpdateStudent()
returns trigger as
$$
begin

    return null;
end;
$$ language plpgsql;

create function beforeUpdateGroup()
returns trigger as
$$
begin

    return null;
end;
$$ language plpgsql;

create trigger beforeUpdateStudentGroupCheck
before update
on students
for each row
execute function beforeUpdateStudent();

create trigger beforeUpdateStudentGroupCheck
before update
on groups
for each row
execute function beforeUpdateGroup();

insert into students(user_id, group_id, createdAt, active)
VALUES (4,4,'12/12/2021',false); -- to use trigger and function that returns trigger

insert into groups(groupName, mentor_id, createdAt)
VALUES ('asd', 4,' 12/12/2002'); -- to use trigger and function that returns trigger

