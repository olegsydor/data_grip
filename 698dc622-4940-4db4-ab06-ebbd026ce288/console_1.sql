drop foreign table if exists staging.v_user_configuration;

import foreign schema blaze7 limit to (v_user_configuration)
    from server blaze7_uat
    into staging;

select * from staging.v_user_configuration;

drop function if exists dash360.report_configured_users;
create or replace function dash360.report_configured_users(in_blazeentitieslist int4[], in_status int4[] default null::int4[])
    returns table
            (
                "Entity Name"       text,
                "User Name"         text,
                "Full Name"         text,
                "Email"             text,
                "Status Code"       text,
                "Access Permission" text,
                "Create Date"       timestamp
            )
    language sql
as
$$
    select entity_name                           as "Entity Name",
           username                              as "User Name",
           concat_ws(' ', first_name, last_name) as "Full Name",
           email                                 as "Email",
           case user_status
               when 0 then 'PndActive'
               when 1 then 'Active'
               when 2 then 'Disabled'
               when 3 then 'Suspended' end          "Status Code",
           'Dash OMS only'                       as "Access Permission",
           null::timestamp                       as "Create Date"
    from staging.v_user_configuration
    where true
      and case when in_status is null then true else user_status = any (in_status) end
      and entity_id = any (in_blazeentitieslist);
$$;

select * from dash360.report_configured_users('{1, 2}', '{1,2,3}')