create or replace view blaze7.user_configuration as
select te."Name"                                  "Entity Name",
       tu."Username"                              "User Name",
       concat(tp."FirstName", ' ', tp."LastName") "Full Name",
       tp."Email1"                                "Email",
       case tu."StatusCode"
           when 0 then 'PndActive'
           when 1 then 'Active'
           when 2 then 'Disabled'
           when 3 then 'Suspended' end            "Status Code",
       case tu."DashOMS"
           when 1 then 'Dash OMS only'
           when 2 then 'Classic and Dash OMS' end "Access Permission",
       tu."CreateDate" as                         "Create Date"
from gnat_configuration."TUser" tu
         inner join gnat_configuration."TEntity" te on te."ID" = tu."EntityID"
         left join gnat_configuration."TPerson" tp on tp."PersonId" = tu."PersonID"
where tu."DashOMS" in (1, 2)

SELECT
    e.entity_name,
    u.username AS user_name,
    concat_ws(' ', p.first_name, p.last_name) AS full_name,
    u.email,
    CASE u.user_status
        WHEN 0 THEN 'Onboarding'
        WHEN 1 THEN 'Active'
        WHEN 3 THEN 'Suspended'
    END AS status_code,
    'Dash OMS only' AS access,
    NULL::timestamptz AS create_date
FROM blaze7_configuration."user" u
INNER JOIN blaze7_configuration.entity e
    ON e.entity_id = u.entity_id
LEFT JOIN blaze7_configuration.user_personal_data p
    ON p.user_id = u.user_id
ORDER BY e.entity_name, u.username;