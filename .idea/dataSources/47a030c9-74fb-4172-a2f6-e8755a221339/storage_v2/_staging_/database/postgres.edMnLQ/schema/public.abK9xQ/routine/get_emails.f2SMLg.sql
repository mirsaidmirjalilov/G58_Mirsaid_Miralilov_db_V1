create function get_emails()
    returns TABLE(email text)
as
$$
begin
    return query
        select u.email
        from users u;
end;
$$ language plpgsql;

alter function get_emails() owner to postgres;

